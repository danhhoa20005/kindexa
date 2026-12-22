part of 'chat_thread_bloc.dart';

/// Phần polling foreground có backoff mũ và đánh dấu đã đọc an toàn của [ChatThreadBloc] (HN-R09).
extension _ChatThreadPollingHandlers on ChatThreadBloc {
  Future<void> _onPollTicked(ChatPollTicked event, Emitter<ChatThreadState> emit) {
    return _syncLatestQuietly(emit);
  }

  Future<void> _onExternalInvalidated(ChatThreadExternalInvalidated event, Emitter<ChatThreadState> emit) async {
    final targetConvId = event.conversationId?.trim();
    if (targetConvId != null && targetConvId.isNotEmpty && targetConvId != state.conversationId) {
      return;
    }
    _pollTimer?.cancel();
    _pollTimer = null;
    await _syncLatestQuietly(emit);
  }

  Future<void> _syncLatestQuietly(Emitter<ChatThreadState> emit) async {
    if (!_visible || state.conversationId.isEmpty) return;
    if (state.status == LoadStatus.loading || state.status == LoadStatus.failure) return;

    _pollCancellation?.cancel();
    final cancellation = _pollCancellation = Cancellation();
    final convId = state.conversationId;
    final generation = _generation;
    final result = await _getMessages(convId, cancellation: cancellation);
    if (cancellation.isCancelled ||
        generation != _generation ||
        !_visible ||
        convId != state.conversationId ||
        emit.isDone) {
      return;
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        if (failure is ForbiddenFailure || failure is NotFoundFailure || failure.isSessionInvalidated) {
          _stopPolling();
          emit(state.copyWith(failure: failure));
          return;
        }
        // NOTE: Backoff mũ khi lỗi mạng/server để tránh xả request nền.
        _consecutivePollErrors++;
        _schedulePoll();
      },
      (batch) {
        _consecutivePollErrors = 0;
        final merged = _mergeLatestBatch(state.items, batch, state.hasMore);
        emit(
          state.copyWith(
            status: merged.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            items: merged.items,
            hasMore: merged.hasMore,
            lastUpdated: DateTime.now(),
          ),
        );
        _markReadIfNeeded(batch.items, 0);
        _schedulePoll();
      },
    );
  }

  void _onVisibilityChanged(ChatThreadVisibilityChanged event, Emitter<ChatThreadState> emit) {
    _visible = event.visible;
    if (!_visible) {
      _stopPolling();
      return;
    }
    if (state.conversationId.isNotEmpty && (state.status.hasContent || state.status == LoadStatus.empty)) {
      _pollTimer?.cancel();
      _pollTimer = null;
      _consecutivePollErrors = 0;
      if (!isClosed) add(const ChatPollTicked());
    }
  }

  void _schedulePoll() {
    _pollTimer?.cancel();
    _pollTimer = null;
    if (!_visible || isClosed || state.conversationId.isEmpty) return;
    final factor = 1 << _consecutivePollErrors.clamp(0, 4);
    final minMs = _pollInterval.inMilliseconds;
    final maxMs = _maxPollInterval.inMilliseconds < minMs ? minMs : _maxPollInterval.inMilliseconds;
    final delayMs = (minMs * factor).clamp(minMs, maxMs);
    _pollTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!isClosed && _visible) add(const ChatPollTicked());
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _pollCancellation?.cancel();
    _pollCancellation = null;
  }

  /// Chỉ chốt mốc đã đọc SAU KHI server xác nhận thành công (HN-R09).
  /// Nếu lần gọi trước thất bại, lần poll/refresh sau sẽ tự thử đánh dấu lại;
  /// nếu có tin mới hơn đến lúc đang gọi, gộp vào [_queuedMarkReadId] để chạy ngay tiếp theo.
  void _markReadIfNeeded(List<ChatMessage> serverMessages, int initialUnread) {
    if (!_visible || state.conversationId.isEmpty || serverMessages.isEmpty) return;
    final newest = serverMessages.last;
    if (newest.id.isEmpty || newest.id == _confirmedMarkReadId) return;
    final hasUnreadFromOther =
        initialUnread > 0 || serverMessages.any((m) => m.senderId != state.myUserId && m.readAt == null && !m.deleted);
    if (!hasUnreadFromOther) return;
    if (_inflightMarkReadId != null) {
      if (_inflightMarkReadId != newest.id) {
        _queuedMarkReadId = newest.id;
      }
      return;
    }
    unawaited(_dispatchMarkRead(state.conversationId, newest.id, _generation));
  }

  Future<void> _dispatchMarkRead(String convId, String messageId, int generation) async {
    _inflightMarkReadId = messageId;
    try {
      final res = await _markRead(convId, upTo: messageId);
      if (isClosed || generation != _generation || convId != state.conversationId) return;
      if (res.isSuccess) {
        _confirmedMarkReadId = messageId;
        if (!isClosed) add(const _ChatMarkReadConfirmed());
      }
    } on Object {
      // NOTE: Đánh dấu đã đọc là thao tác phụ trợ — không ném unhandled async error,
      // giữ nguyên _confirmedMarkReadId để lần đồng bộ kế tiếp tự thử lại.
    } finally {
      if (_inflightMarkReadId == messageId) {
        _inflightMarkReadId = null;
      }
      final nextId = _queuedMarkReadId;
      _queuedMarkReadId = null;
      if (nextId != null &&
          nextId != _confirmedMarkReadId &&
          _visible &&
          !isClosed &&
          generation == _generation &&
          convId == state.conversationId) {
        unawaited(_dispatchMarkRead(convId, nextId, generation));
      }
    }
  }

  void _onMarkReadConfirmed(_ChatMarkReadConfirmed event, Emitter<ChatThreadState> emit) {
    emit(state.copyWith(markReadTick: state.markReadTick + 1));
  }

  Future<void> _onConversationModeration(ChatConversationModerationEvent event, Emitter<ChatThreadState> emit) async {
    switch (event) {
      case ChatConversationArchived():
        await _onArchived(event, emit);
      case ChatUserBlockToggled():
        await _onBlockToggled(event, emit);
    }
  }

  Future<void> _onBlockToggled(ChatUserBlockToggled event, Emitter<ChatThreadState> emit) async {
    final targetUserId = event.blockedUserId.trim();
    if (state.conversationId.isEmpty || targetUserId.isEmpty) return;
    if (_chatRepository case final ChatSafetyModerationRepository safetyRepo) {
      final convId = state.conversationId;
      final scopeGen = _scopeGeneration;
      emit(state.copyWith(actionStatus: SubmitStatus.submitting, clearActionFailure: true));
      final res = await safetyRepo.setUserBlocked(
        blockedUserId: targetUserId,
        conversationId: convId,
        blocked: event.blocked,
        reason: event.reason,
      );
      if (scopeGen != _scopeGeneration || convId != state.conversationId || emit.isDone) return;
      res.fold(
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
        (isNowBlocked) => emit(
          state.copyWith(
            actionStatus: SubmitStatus.success,
            isConversationBlocked: isNowBlocked,
            isBlockedByMe: isNowBlocked,
            blockUpdatedTick: state.blockUpdatedTick + 1,
          ),
        ),
      );
    }
  }

  Future<void> _onArchived(ChatConversationArchived event, Emitter<ChatThreadState> emit) async {
    final repo = _chatRepository;
    if (repo == null || state.conversationId.isEmpty || state.archiving) return;
    final convId = state.conversationId;
    final scopeGen = _scopeGeneration;
    emit(state.copyWith(archiving: true, actionStatus: SubmitStatus.submitting, clearActionFailure: true));
    final result = await repo.setArchived(convId, archived: event.archived);
    if (scopeGen != _scopeGeneration || convId != state.conversationId || emit.isDone) return;
    result.fold(
      (failure) => emit(state.copyWith(archiving: false, actionStatus: SubmitStatus.failure, actionFailure: failure)),
      (_) {
        final currentConv = state.conversation;
        final updatedConv = currentConv == null
            ? null
            : Conversation(
                id: currentConv.id,
                otherUserId: currentConv.otherUserId,
                otherName: currentConv.otherName,
                studentId: currentConv.studentId,
                studentName: currentConv.studentName,
                className: currentConv.className,
                lastMessageText: currentConv.lastMessageText,
                lastMessageAt: currentConv.lastMessageAt,
                lastMessageByMe: currentConv.lastMessageByMe,
                unreadCount: currentConv.unreadCount,
                archived: event.archived,
                isHomeroom: currentConv.isHomeroom,
                otherRelationLabel: currentConv.otherRelationLabel,
                studentCode: currentConv.studentCode,
                studentAllergies: currentConv.studentAllergies,
              );
        if (event.archived) {
          _stopPolling();
          emit(
            state.copyWith(
              archiving: false,
              archived: true,
              conversation: updatedConv,
              actionStatus: SubmitStatus.success,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            archiving: false,
            archived: false,
            conversation: updatedConv,
            unarchivedTick: state.unarchivedTick + 1,
            actionStatus: SubmitStatus.success,
          ),
        );
      },
    );
  }
}
