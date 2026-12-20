import 'package:equatable/equatable.dart';

import '../../../../core/utils/vietnamese_search.dart';

/// Một cuộc trò chuyện phụ huynh ↔ giáo viên gắn với một học sinh.
class Conversation extends Equatable {
  const Conversation({
    required this.id,
    required this.otherUserId,
    required this.otherName,
    required this.studentId,
    required this.studentName,
    this.className = '',
    this.lastMessageText = '',
    this.lastMessageAt,
    this.lastMessageByMe = false,
    this.unreadCount = 0,
    this.archived = false,
    this.isHomeroom = true,
    this.otherRelationLabel = '',
    this.studentCode = '',
    this.studentAllergies = const [],
  });

  final String id;
  final String otherUserId;
  final String otherName;
  final String studentId;
  final String studentName;
  final String className;
  final String lastMessageText;
  final DateTime? lastMessageAt;
  final bool lastMessageByMe;
  final int unreadCount;
  final bool archived;

  /// `true` khi giáo viên đối diện là giáo viên chủ nhiệm của lớp học sinh (`S-17`).
  final bool isHomeroom;
  final String otherRelationLabel;
  final String studentCode;
  final List<String> studentAllergies;

  /// Tìm kiếm phía client theo tên người nhận, tên bé, lớp hoặc đoạn xem trước tin nhắn.
  bool matches(String query) {
    final q = query.trim();
    if (q.isEmpty) return true;
    return VietnameseSearch.contains(otherName, q) ||
        VietnameseSearch.contains(studentName, q) ||
        VietnameseSearch.contains(className, q) ||
        VietnameseSearch.contains(lastMessageText, q);
  }

  @override
  List<Object?> get props => [
    id,
    otherUserId,
    otherName,
    studentId,
    studentName,
    className,
    lastMessageText,
    lastMessageAt,
    lastMessageByMe,
    unreadCount,
    archived,
    isHomeroom,
    otherRelationLabel,
    studentCode,
    studentAllergies,
  ];
}

/// Một trang danh sách hội thoại.
class ConversationPage extends Equatable {
  const ConversationPage({required this.items, required this.page, required this.hasMore});

  final List<Conversation> items;
  final int page;
  final bool hasMore;

  @override
  List<Object?> get props => [items, page, hasMore];
}

/// Tóm tắt một cuộc trò chuyện đang có tin nhắn chưa đọc từ `GET /chat/unread`.
///
/// SECURITY: Chỉ mang tên người gửi, tên học sinh, số lượng chưa đọc và thời điểm mới nhất
/// (không mang nội dung tin nhắn nhạy cảm ra màn hình khóa hệ điều hành).
class UnreadConversationSummary extends Equatable {
  const UnreadConversationSummary({
    required this.conversationId,
    required this.count,
    this.latestAt,
    this.senderName = '',
    this.studentName = '',
  });

  final String conversationId;
  final int count;
  final DateTime? latestAt;
  final String senderName;
  final String studentName;

  @override
  List<Object?> get props => [conversationId, count, latestAt, senderName, studentName];
}

/// Ảnh chụp tổng hợp tin nhắn chưa đọc toàn phiên (`total` + tối đa 10 hội thoại mới nhất).
class UnreadChatSnapshot extends Equatable {
  const UnreadChatSnapshot({required this.total, this.conversations = const []});

  final int total;
  final List<UnreadConversationSummary> conversations;

  @override
  List<Object?> get props => [total, conversations];
}

/// Người có thể nhắn tin (giáo viên chủ nhiệm hoặc phụ huynh) theo từng học sinh.
class ChatContact extends Equatable {
  const ChatContact({
    required this.userId,
    required this.fullName,
    required this.studentId,
    required this.studentName,
    this.className = '',
    this.isHomeroom = true,
    this.relationLabel = '',
    this.phone = '',
  });

  final String userId;
  final String fullName;
  final String studentId;
  final String studentName;
  final String className;
  final bool isHomeroom;
  final String relationLabel;
  final String phone;

  String get key => '$userId:$studentId';

  @override
  List<Object?> get props => [userId, fullName, studentId, studentName, className, isHomeroom, relationLabel, phone];
}

/// Tin nhắn đã lưu trên server.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.body,
    this.createdAt,
    this.readAt,
    this.edited = false,
    this.deleted = false,
    this.isMineHint,
  });

  final String id;
  final String senderId;
  final String body;
  final DateTime? createdAt;
  final DateTime? readAt;
  final bool edited;
  final bool deleted;
  final bool? isMineHint;

  @override
  List<Object?> get props => [id, senderId, body, createdAt, readAt, edited, deleted, isMineHint];
}

/// Một lô tin nhắn (cũ → mới) và cờ còn tin cũ hơn.
class MessageBatch extends Equatable {
  const MessageBatch({required this.items, required this.hasMore});

  final List<ChatMessage> items;
  final bool hasMore;

  @override
  List<Object?> get props => [items, hasMore];
}
