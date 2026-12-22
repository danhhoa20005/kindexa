import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'chat_thread_event.dart';
part 'chat_thread_merge.dart';
part 'chat_thread_polling_part.dart';
part 'chat_thread_state.dart';

/// Quản lý một luồng trò chuyện: tải lịch sử theo cursor `before`, gửi tin
/// (không tự retry khi lỗi), sửa/xóa tin của mình, lưu trữ hội thoại và polling foreground có backoff.
class ChatThreadBloc extends Bloc<ChatThreadEvent, ChatThreadState> {
  ChatThreadBloc({
    required GetConversation getConversation,
    required GetMessages getMessages,
    required SendMessage sendMessage,
    required EditMessage editMessage,
    required DeleteMessage deleteMessage,
    required MarkConversationRead markRead,
    ChatRepository? chatRepository,
    Duration pollInterval = const Duration(seconds: 10),
    Duration maxPollInterval = const Duration(seconds: 60),
  }) : _getConversation = getConversation,
       _getMessages = getMessages,
       _sendMessage = sendMessage,
       _editMessage = editMessage,
       _deleteMessage = deleteMessage,
       _markRead = markRead,
       _chatRepository = chatRepository,
       _pollInterval = pollInterval,
       _maxPollInterval = maxPollInterval,
       super(const ChatThreadState()) {
    on<ChatThreadStarted>(_onStarted, transformer: restartable());
    on<ChatThreadRefreshed>(_onRefreshed, transformer: restartable());
    on<ChatOlderRequested>(_onOlderRequested, transformer: droppable());
    on<ChatOutgoingEvent>(_onOutgoing, transformer: droppable());
    on<ChatFailedMessageDiscarded>(_onDiscardFailed);
    on<ChatMessageActionEvent>(_onMessageAction, transformer: sequential());
    on<ChatConversationModerationEvent>(_onConversationModeration, transformer: droppable());
    on<_ChatMarkReadConfirmed>(_onMarkReadConfirmed);
    on<ChatPollTicked>(_onPollTicked, transformer: droppable());
    on<ChatThreadExternalInvalidated>(_onExternalInvalidated, transformer: restartable());
    on<ChatThreadVisibilityChanged>(_onVisibilityChanged);
  }

  final GetConversation _getConversation;
  final GetMessages _getMessages;
  final SendMessage _sendMessage;
  final EditMessage _editMessage;
  final DeleteMessage _deleteMessage;
  final MarkConversationRead _markRead;
  final ChatRepository? _chatRepository;
  final Duration _pollInterval;
  final Duration _maxPollInterval;

  Cancellation? _loadCancellation;
  Cancellation? _olderCancellation;
  Cancellation? _pollCancellation;
  Timer? _pollTimer;
  bool _visible = true;
  int _consecutivePollErrors = 0;
  int _localSeq = 0;
  int _generation = 0;
  int _scopeGeneration = 0;
  String? _confirmedMarkReadId;
  String? _inflightMarkReadId;
  String? _queuedMarkReadId;
  bool _blocksEndpointUnavailable = false;

  /// Phục vụ kiểm thử: xác nhận timer polling đã dừng khi ẩn màn hình hoặc đóng BLoC.
  @visibleForTesting
  bool get isPollingActive => _pollTimer?.isActive ?? false;

  Future<void> _onStarted(ChatThreadStarted event, Emitter<ChatThreadState> emit) async {
    _stopPolling();
    _loadCancellation?.cancel();
    _olderCancellation?.cancel();
    final cancellation = _loadCancellation = Cancellation();
    final generation = ++_generation;
    ++_scopeGeneration;
    _consecutivePollErrors = 0;
    _confirmedMarkReadId = null;
    _inflightMarkReadId = null;
    _queuedMarkReadId = null;

    emit(ChatThreadState(conversationId: event.conversationId, myUserId: event.myUserId, status: LoadStatus.loading));

    final convFuture = _getConversation(event.conversationId, cancellation: cancellation);
    final msgFuture = _getMessages(event.conversationId, cancellation: cancellation);
    final blockedFuture = _blocksEndpointUnavailable
        ? null
        : _chatRepository?.getBlockedUserIdsOrEmpty(cancellation: cancellation);
    final convResult = await convFuture;
    final msgResult = await msgFuture;
    final blockedRes = await blockedFuture;
    if (blockedRes?.failureOrNull is ModuleUnavailableFailure) {
      _blocksEndpointUnavailable = true;
    }
    final blockedIds = blockedRes?.valueOrNull ?? const <String>{};
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;

    final conversation = convResult.valueOrNull;
    final isBlocked = conversation != null && blockedIds.contains(conversation.otherUserId);
    if (conversation != null && conversation.id.isNotEmpty && conversation.id != event.conversationId) {
      emit(state.copyWith(status: LoadStatus.failure, failure: const ForbiddenFailure()));
      return;
    }
    final convFailure = convResult.failureOrNull;
    if (convFailure != null && convFailure is! CancelledFailure && msgResult.failureOrNull == null) {
      // Nếu không còn quyền/không tìm thấy hội thoại thì báo lỗi rõ.
      if (convFailure is NotFoundFailure || convFailure is ForbiddenFailure) {
        emit(state.copyWith(status: LoadStatus.failure, failure: convFailure));
        return;
      }
    }

    msgResult.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, conversation: conversation, failure: failure));
      },
      (batch) {
        final items = _dedupeAndOrderServerItems(batch.items.map(_serverItem));
        String? firstUnreadId;
        for (final entry in items) {
          final m = entry.message;
          if (m.id.isNotEmpty && m.senderId != event.myUserId && m.readAt == null && !m.deleted) {
            firstUnreadId = m.id;
            break;
          }
        }
        emit(
          state.copyWith(
            status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            conversation: conversation,
            items: items,
            hasMore: batch.hasMore,
            loadingOlder: false,
            lastUpdated: DateTime.now(),
            initialFirstUnreadId: firstUnreadId,
            clearInitialFirstUnreadId: firstUnreadId == null,
            isConversationBlocked: isBlocked,
            isBlockedByMe: isBlocked,
            moderationSupported: !_blocksEndpointUnavailable,
            clearFailure: true,
          ),
        );
        _markReadIfNeeded(batch.items, conversation?.unreadCount ?? 0);
        _schedulePoll();
      },
    );
  }

  Future<void> _onRefreshed(ChatThreadRefreshed event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    _pollCancellation?.cancel();
    _loadCancellation?.cancel();
    _olderCancellation?.cancel();
    final cancellation = _loadCancellation = Cancellation();
    final generation = ++_generation;
    final unknownKeysBeforeRefresh = state.items
        .where((i) => i.delivery == DeliveryState.unknown)
        .map((i) => i.key)
        .toSet();
    final hasLoaded = state.status.hasContent || state.status == LoadStatus.empty || state.conversation != null;
    emit(
      state.copyWith(
        status: hasLoaded ? LoadStatus.refreshing : LoadStatus.loading,
        loadingOlder: false,
        clearFailure: true,
      ),
    );

    Conversation? conversation = state.conversation;
    if (conversation == null) {
      final convRes = await _getConversation(state.conversationId, cancellation: cancellation);
      if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
      conversation = convRes.valueOrNull;
    }

    final blockedFuture = _blocksEndpointUnavailable
        ? null
        : _chatRepository?.getBlockedUserIdsOrEmpty(cancellation: cancellation);
    final result = await _getMessages(state.conversationId, cancellation: cancellation);
    final blockedResult = await blockedFuture;
    if (blockedResult?.failureOrNull is ModuleUnavailableFailure) {
      _blocksEndpointUnavailable = true;
    }
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;

    // Làm mới trạng thái chặn: chỉ cập nhật khi đọc danh sách chặn thành công.
    final blockedIds = blockedResult?.valueOrNull;
    final otherUserId = conversation?.otherUserId ?? '';
    final blockedByMe = blockedIds == null ? state.isBlockedByMe : blockedIds.contains(otherUserId);
    final conversationBlocked = blockedIds == null ? state.isConversationBlocked : blockedByMe;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final fatal = failure is ForbiddenFailure || failure is NotFoundFailure || failure.isSessionInvalidated;
        final fallbackStatus = (hasLoaded && !fatal)
            ? (state.items.isEmpty ? LoadStatus.empty : LoadStatus.success)
            : LoadStatus.failure;
        emit(state.copyWith(status: fallbackStatus, conversation: conversation, failure: failure));
        if (fatal) {
          _stopPolling();
        } else if (hasLoaded) {
          // RELIABILITY (HN-R09): Không để polling chết sau lỗi refresh tạm thời.
          _consecutivePollErrors++;
          _schedulePoll();
        }
      },
      (batch) {
        _consecutivePollErrors = 0;
        final merged = _mergeLatestBatch(state.items, batch, state.hasMore);
        final reconciledItems = unknownKeysBeforeRefresh.isEmpty
            ? merged.items
            : List<ThreadItem>.unmodifiable(
                merged.items.map(
                  (item) => item.delivery == DeliveryState.unknown && unknownKeysBeforeRefresh.contains(item.key)
                      ? item.copyWith(delivery: DeliveryState.failed)
                      : item,
                ),
              );
        emit(
          state.copyWith(
            status: reconciledItems.isEmpty ? LoadStatus.empty : LoadStatus.success,
            conversation: conversation,
            items: reconciledItems,
            hasMore: merged.hasMore,
            lastUpdated: DateTime.now(),
            isConversationBlocked: conversationBlocked,
            isBlockedByMe: blockedByMe,
            moderationSupported: !_blocksEndpointUnavailable,
            clearFailure: true,
          ),
        );
        _markReadIfNeeded(batch.items, conversation?.unreadCount ?? 0);
        _schedulePoll();
      },
    );
  }

  Future<void> _onOlderRequested(ChatOlderRequested event, Emitter<ChatThreadState> emit) async {
    final beforeId = state.oldestServerId;
    if (!state.hasMore ||
        state.loadingOlder ||
        beforeId == null ||
        state.conversationId.isEmpty ||
        state.status != LoadStatus.success) {
      return;
    }
    final convId = state.conversationId;
    final generation = _generation;
    _olderCancellation?.cancel();
    final cancellation = _olderCancellation = Cancellation();
    emit(state.copyWith(loadingOlder: true, clearFailure: true));
    final result = await _getMessages(convId, before: beforeId, cancellation: cancellation);
    if (cancellation.isCancelled || generation != _generation || convId != state.conversationId || emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingOlder: false, failure: failure is CancelledFailure ? null : failure)),
      (batch) {
        final locals = state.items.where((i) => i.isLocal).toList(growable: false);
        final server = state.items.where((i) => !i.isLocal).toList(growable: false);
        final known = server.map((i) => i.message.id).toSet();
        final older = batch.items.where((m) => !known.contains(m.id)).map(_serverItem);
        final mergedServer = _dedupeAndOrderServerItems([...older, ...server]);
        emit(
          state.copyWith(
            items: List<ThreadItem>.unmodifiable([...mergedServer, ...locals]),
            hasMore: batch.hasMore,
            loadingOlder: false,
          ),
        );
      },
    );
  }

  Future<void> _onOutgoing(ChatOutgoingEvent event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    switch (event) {
      case ChatMessageSubmitted(:final body):
        if (!ChatRules.isValidBody(body)) return;
        final trimmed = body.trim();
        final seq = ++_localSeq;
        final localKey = 'local-$seq';
        final clientMessageId = 'msg-${DateTime.now().microsecondsSinceEpoch}-$seq';
        final pending = ThreadItem(
          key: localKey,
          message: ChatMessage(id: '', senderId: state.myUserId, body: trimmed, createdAt: DateTime.now()),
          delivery: DeliveryState.sending,
          clientMessageId: clientMessageId,
        );
        emit(state.copyWith(status: LoadStatus.success, items: [...state.items, pending], clearFailure: true));
        await _deliverLocal(localKey, trimmed, emit);
      case ChatMessageRetried(:final localKey):
        final existing = state.items.where((i) => i.key == localKey && i.delivery == DeliveryState.failed).firstOrNull;
        if (existing == null) return;
        final updated = _replaceItem(
          state.items,
          localKey,
          existing.copyWith(delivery: DeliveryState.sending, clearFailure: true),
        );
        emit(state.copyWith(items: updated, clearFailure: true));
        await _deliverLocal(localKey, existing.message.body, emit);
    }
  }

  Future<void> _deliverLocal(String localKey, String body, Emitter<ChatThreadState> emit) async {
    final convId = state.conversationId;
    final scopeGen = _scopeGeneration;
    final result = await _sendMessage(convId, body);
    if (scopeGen != _scopeGeneration || convId != state.conversationId || emit.isDone) return;
    result.fold(
      // SECURITY/UX (HN-R08): Không tự gửi lại; tách biệt timeout/mất mạng/lỗi phân tích phản hồi
      // (unknown — yêu cầu kiểm tra trước khi gửi lại để tránh trùng tin) khỏi lỗi xác định (failed).
      (failure) {
        final isAmbiguous = failure.isUnknownWriteOutcome;
        final nextState = isAmbiguous ? DeliveryState.unknown : DeliveryState.failed;
        final updated = state.items
            .map((item) => item.key == localKey ? item.copyWith(delivery: nextState, failure: failure) : item)
            .toList(growable: false);
        final blockedByServer = failure is ForbiddenFailure && failure.code == 'CHAT_CONVERSATION_BLOCKED';
        emit(
          state.copyWith(items: updated, isConversationBlocked: blockedByServer ? true : state.isConversationBlocked),
        );
      },
      (sent) {
        final alreadyFromPoll = state.items.any((i) => !i.isLocal && i.message.id == sent.id);
        final updated = <ThreadItem>[];
        for (final item in state.items) {
          if (item.key == localKey) {
            if (!alreadyFromPoll) updated.add(_serverItem(sent));
          } else {
            updated.add(item);
          }
        }
        final wasArchived = state.archived || (state.conversation?.archived ?? false);
        final currentConv = state.conversation;
        final updatedConv = wasArchived && currentConv != null
            ? Conversation(
                id: currentConv.id,
                otherUserId: currentConv.otherUserId,
                otherName: currentConv.otherName,
                studentId: currentConv.studentId,
                studentName: currentConv.studentName,
                className: currentConv.className,
                lastMessageText: sent.body,
                lastMessageAt: sent.createdAt ?? currentConv.lastMessageAt,
                lastMessageByMe: true,
                unreadCount: currentConv.unreadCount,
                archived: false,
                isHomeroom: currentConv.isHomeroom,
                otherRelationLabel: currentConv.otherRelationLabel,
                studentCode: currentConv.studentCode,
                studentAllergies: currentConv.studentAllergies,
              )
            : currentConv;
        emit(
          state.copyWith(
            status: LoadStatus.success,
            conversation: updatedConv,
            archived: wasArchived ? false : null,
            unarchivedTick: wasArchived ? state.unarchivedTick + 1 : null,
            items: updated,
            lastUpdated: DateTime.now(),
            clearInitialFirstUnreadId: true,
          ),
        );
        if (wasArchived) {
          _schedulePoll();
        }
      },
    );
  }

  void _onDiscardFailed(ChatFailedMessageDiscarded event, Emitter<ChatThreadState> emit) {
    final next = state.items.where((i) => !(i.key == event.localKey && i.isFailedOrUnknown)).toList(growable: false);
    emit(state.copyWith(status: next.isEmpty ? LoadStatus.empty : LoadStatus.success, items: next));
  }

  Future<void> _onMessageAction(ChatMessageActionEvent event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    if (event is ChatMessageEdited && !ChatRules.isValidBody(event.body)) return;
    final convId = state.conversationId;
    final scopeGen = _scopeGeneration;
    emit(state.copyWith(actionStatus: SubmitStatus.submitting, clearActionFailure: true));
    if (event is ChatMessageReported) {
      if (_chatRepository case final ChatSafetyModerationRepository safetyRepo) {
        final reportRes = await safetyRepo.reportMessage(
          conversationId: convId,
          messageId: event.messageId,
          reason: event.reason,
          note: event.note,
        );
        if (scopeGen != _scopeGeneration || convId != state.conversationId || emit.isDone) return;
        reportRes.fold(
          (failure) {
            if (failure is ModuleUnavailableFailure) {
              _blocksEndpointUnavailable = true;
            }
            emit(
              state.copyWith(
                actionStatus: SubmitStatus.failure,
                actionFailure: failure,
                moderationSupported: !_blocksEndpointUnavailable,
              ),
            );
          },
          (acknowledged) => emit(
            acknowledged
                ? state.copyWith(actionStatus: SubmitStatus.success, reportSubmittedTick: state.reportSubmittedTick + 1)
                : state.copyWith(
                    actionStatus: SubmitStatus.failure,
                    actionFailure: const MalformedResponseFailure(message: 'Chat report was not acknowledged'),
                  ),
          ),
        );
      } else {
        emit(state.copyWith(actionStatus: SubmitStatus.failure, actionFailure: const ModuleUnavailableFailure()));
      }
      return;
    }
    final result = switch (event) {
      ChatMessageEdited(:final messageId, :final body) => await _editMessage(convId, messageId, body),
      ChatMessageDeleted(:final messageId) => await _deleteMessage(convId, messageId),
      ChatMessageReported() => throw StateError('Handled above'),
    };
    if (scopeGen != _scopeGeneration || convId != state.conversationId || emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(actionStatus: SubmitStatus.failure, actionFailure: failure)),
      (updated) => emit(
        state.copyWith(
          actionStatus: SubmitStatus.success,
          items: _replaceServerMessage(state.items, updated),
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    ++_scopeGeneration;
    _stopPolling();
    _loadCancellation?.cancel();
    _olderCancellation?.cancel();
    return super.close();
  }
}
