import '../../../../core/network/api_response.dart';
import '../../domain/entities/chat_entities.dart';

/// Mapper DTO `/chat/*` — đối chiếu response thật (docs/02_API_CONTRACT.md, mục Chat).
abstract final class ChatMapper {
  static bool _resolveIsHomeroom(JsonMap json, JsonMap other) {
    if (json['isHomeroom'] case final bool v) return v;
    if (other['isHomeroom'] case final bool v) return v;
    final roleTag = (json.str('teacherRole') ?? json.str('assignmentRole') ?? '').toLowerCase();
    if (roleTag == 'support' || roleTag == 'assistant' || roleTag == 'co_teacher') return false;
    final pos = (other.str('position') ?? other.obj('profile')?.str('position') ?? '').toLowerCase();
    if (pos == 'assistant_teacher') return false;
    return true;
  }

  static Conversation conversation(JsonMap json) {
    final other = json.obj('otherUser') ?? const <String, Object?>{};
    final profile = other.obj('profile') ?? const <String, Object?>{};
    final student = json.obj('student') ?? const <String, Object?>{};
    final otherName = profile.str('fullName');
    return Conversation(
      id: json.id('_id') ?? '',
      otherUserId: other.id('_id') ?? json.id('otherUser') ?? '',
      otherName: (otherName == null || otherName.isEmpty) ? other.strOr('username') : otherName,
      studentId: student.id('_id') ?? json.id('student') ?? '',
      studentName: student.strOr('fullName'),
      className: student.strOr('className'),
      lastMessageText: json.strOr('lastMessageText'),
      lastMessageAt: json.dateTime('lastMessageAt'),
      unreadCount: json.intOr('unreadCount'),
      archived: json.boolOr('archived'),
      isHomeroom: _resolveIsHomeroom(json, other),
    );
  }

  static ChatContact contact(JsonMap json) => ChatContact(
    userId: json.id('userId') ?? '',
    fullName: json.strOr('fullName'),
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    className: json.strOr('className'),
    isHomeroom: _resolveIsHomeroom(json, json),
  );

  static ChatMessage message(JsonMap json) {
    final deleted = json.boolOr('deleted') || json['deletedAt'] != null;
    return ChatMessage(
      id: json.id('_id') ?? '',
      senderId: json.id('senderId') ?? '',
      // SECURITY: tin đã xóa không hiển thị nội dung cũ dù server có trả.
      body: deleted ? '' : json.strOr('body'),
      createdAt: json.dateTime('createdAt'),
      readAt: json.dateTime('readAt'),
      edited: json.boolOr('edited') || json['editedAt'] != null,
      deleted: deleted,
    );
  }

  static UnreadConversationSummary unreadSummary(JsonMap json) => UnreadConversationSummary(
    conversationId: json.id('conversationId') ?? json.id('_id') ?? '',
    count: json.intOr('count'),
    latestAt: json.dateTime('latestAt'),
    senderName: json.strOr('senderName'),
    studentName: json.strOr('studentName'),
  );

  static UnreadChatSnapshot unreadSnapshot(JsonMap json) {
    final rawItems = json['data'];
    final summaries = <UnreadConversationSummary>[];
    if (rawItems is List) {
      for (final raw in rawItems) {
        if (raw is JsonMap) {
          final parsed = unreadSummary(raw);
          if (parsed.conversationId.isNotEmpty && parsed.count > 0) {
            summaries.add(parsed);
          }
        }
      }
    }
    return UnreadChatSnapshot(
      total: json.intOr('total'),
      conversations: List<UnreadConversationSummary>.unmodifiable(summaries),
    );
  }
}
