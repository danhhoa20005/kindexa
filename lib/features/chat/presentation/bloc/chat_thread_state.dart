part of 'chat_thread_bloc.dart';

/// Trạng thái gửi của một dòng tin nhắn trên màn hình (HN-R08).
///
/// - [unknown]: request `POST /messages` quá thời gian chờ — chưa chắc server đã lưu hay chưa,
///   UI yêu cầu người dùng kiểm tra lại (refresh) trước khi quyết định gửi lại để tránh trùng tin.
enum DeliveryState { sent, sending, unknown, failed }

/// Một dòng trong luồng tin nhắn: tin đã lưu trên server hoặc tin cục bộ đang gửi/chưa rõ/lỗi.
final class ThreadItem extends Equatable {
  const ThreadItem({
    required this.key,
    required this.message,
    this.delivery = DeliveryState.sent,
    this.failure,
    this.clientMessageId,
  });

  /// ID server với tin đã gửi; `local-N` với tin cục bộ.
  final String key;
  final ChatMessage message;
  final DeliveryState delivery;
  final Failure? failure;

  /// Mã ổn định phía client cho từng tin nhắn logic (giữ nguyên khi người dùng bấm gửi lại).
  final String? clientMessageId;

  bool get isLocal => delivery != DeliveryState.sent;
  bool get isFailedOrUnknown => delivery == DeliveryState.failed || delivery == DeliveryState.unknown;

  ThreadItem copyWith({
    DeliveryState? delivery,
    Failure? failure,
    bool clearFailure = false,
    String? clientMessageId,
  }) => ThreadItem(
    key: key,
    message: message,
    delivery: delivery ?? this.delivery,
    failure: clearFailure ? null : (failure ?? this.failure),
    clientMessageId: clientMessageId ?? this.clientMessageId,
  );

  @override
  List<Object?> get props => [key, message, delivery, failure, clientMessageId];
}

final class ChatThreadState extends Equatable {
  const ChatThreadState({
    this.conversationId = '',
    this.myUserId = '',
    this.status = LoadStatus.initial,
    this.conversation,
    this.items = const [],
    this.hasMore = false,
    this.loadingOlder = false,
    this.failure,
    this.actionStatus = SubmitStatus.idle,
    this.actionFailure,
    this.lastUpdated,
    this.archiving = false,
    this.archived = false,
    this.unarchivedTick = 0,
    this.markReadTick = 0,
    this.initialFirstUnreadId,
    this.isConversationBlocked = false,
    this.isBlockedByMe = false,
    this.moderationSupported = true,
    this.reportSubmittedTick = 0,
    this.blockUpdatedTick = 0,
  });

  final String conversationId;
  final String myUserId;
  final LoadStatus status;
  final Conversation? conversation;

  /// Thứ tự cũ → mới; tin cục bộ (đang gửi/chưa rõ/lỗi) luôn ở cuối.
  final List<ThreadItem> items;
  final bool hasMore;
  final bool loadingOlder;

  /// Lỗi tải (màn lỗi khi chưa có dữ liệu, SnackBar khi đã có).
  final Failure? failure;

  /// Trạng thái sửa/xóa tin.
  final SubmitStatus actionStatus;
  final Failure? actionFailure;
  final DateTime? lastUpdated;
  final bool archiving;
  final bool archived;
  final int unarchivedTick;
  final int markReadTick;

  /// ID tin nhắn đến chưa đọc đầu tiên tại thời điểm vừa mở cuộc trò chuyện (hiển thị vạch "Tin nhắn chưa đọc").
  final String? initialFirstUnreadId;

  /// `true` khi cuộc trò chuyện 1:1 đang bị khóa gửi tin do thiết lập chặn an toàn (`/chat/blocks`).
  final bool isConversationBlocked;

  /// `true` khi chính người dùng hiện tại chặn người đối diện (chỉ khi đó mới được bấm "Bỏ chặn").
  final bool isBlockedByMe;

  /// `false` khi máy chủ báo `501 MODULE_NOT_IMPLEMENTED` cho `/chat/blocks` hoặc `/chat/reports` (`PT-P0-08`, `PT-P1-06`).
  final bool moderationSupported;
  final int reportSubmittedTick;
  final int blockUpdatedTick;

  bool get isSending => items.any((i) => i.delivery == DeliveryState.sending);

  bool isMine(ChatMessage message) => message.isMineHint ?? (myUserId.isNotEmpty && message.senderId == myUserId);

  /// ID tin đã lưu cũ nhất (cursor `before`).
  String? get oldestServerId {
    for (final item in items) {
      if (!item.isLocal && item.message.id.isNotEmpty) return item.message.id;
    }
    return null;
  }

  /// ID tin đã lưu mới nhất (mốc `upTo` khi đánh dấu đã đọc).
  String? get newestServerId {
    for (final item in items.reversed) {
      if (!item.isLocal && item.message.id.isNotEmpty) return item.message.id;
    }
    return null;
  }

  ChatThreadState copyWith({
    String? conversationId,
    String? myUserId,
    LoadStatus? status,
    Conversation? conversation,
    List<ThreadItem>? items,
    bool? hasMore,
    bool? loadingOlder,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? actionStatus,
    Failure? actionFailure,
    bool clearActionFailure = false,
    DateTime? lastUpdated,
    bool? archiving,
    bool? archived,
    int? unarchivedTick,
    int? markReadTick,
    String? initialFirstUnreadId,
    bool clearInitialFirstUnreadId = false,
    bool? isConversationBlocked,
    bool? isBlockedByMe,
    bool? moderationSupported,
    int? reportSubmittedTick,
    int? blockUpdatedTick,
  }) {
    return ChatThreadState(
      conversationId: conversationId ?? this.conversationId,
      myUserId: myUserId ?? this.myUserId,
      status: status ?? this.status,
      conversation: conversation ?? this.conversation,
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      loadingOlder: loadingOlder ?? this.loadingOlder,
      failure: clearFailure ? null : (failure ?? this.failure),
      actionStatus: actionStatus ?? this.actionStatus,
      actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      archiving: archiving ?? this.archiving,
      archived: archived ?? this.archived,
      unarchivedTick: unarchivedTick ?? this.unarchivedTick,
      markReadTick: markReadTick ?? this.markReadTick,
      initialFirstUnreadId: clearInitialFirstUnreadId ? null : (initialFirstUnreadId ?? this.initialFirstUnreadId),
      isConversationBlocked: isConversationBlocked ?? this.isConversationBlocked,
      isBlockedByMe: isBlockedByMe ?? this.isBlockedByMe,
      moderationSupported: moderationSupported ?? this.moderationSupported,
      reportSubmittedTick: reportSubmittedTick ?? this.reportSubmittedTick,
      blockUpdatedTick: blockUpdatedTick ?? this.blockUpdatedTick,
    );
  }

  @override
  List<Object?> get props => [
    conversationId,
    myUserId,
    status,
    conversation,
    items,
    hasMore,
    loadingOlder,
    failure,
    actionStatus,
    actionFailure,
    lastUpdated,
    archiving,
    archived,
    unarchivedTick,
    markReadTick,
    initialFirstUnreadId,
    isConversationBlocked,
    isBlockedByMe,
    moderationSupported,
    reportSubmittedTick,
    blockUpdatedTick,
  ];
}
