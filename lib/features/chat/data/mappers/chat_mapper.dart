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
    if (pos == 'assistant_teacher' || pos == 'support_teacher') return false;
    final badge = (other.str('relationLabel') ?? other.str('roleBadge') ?? json.str('relationLabel') ?? '')
        .toLowerCase();
    if (badge.contains('phụ lớp') ||
        badge.contains('bảo mẫu') ||
        badge.contains('chuyên biệt') ||
        badge.contains('dạy thay') ||
        badge.contains('trợ giảng') ||
        badge.contains('phụ tá') ||
        badge.contains('support') ||
        badge.contains('assistant') ||
        badge.contains('substitute')) {
      return false;
    }
    return true;
  }

  static List<String> _extractStudentAllergies(JsonMap student) {
    final raw = student['allergies'];
    if (raw is! List) return const [];
    final names = <String>[];
    for (final entry in raw) {
      String name = '';
      if (entry is String) {
        name = entry.trim();
      } else if (entry is Map<String, Object?>) {
        name = (entry.str('allergen') ?? entry.str('name') ?? '').trim();
      }
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return List<String>.unmodifiable(names);
  }

  static Conversation conversation(JsonMap json) {
    final other = json.obj('otherUser') ?? const <String, Object?>{};
    final profile = other.obj('profile') ?? const <String, Object?>{};
    final student = json.obj('student') ?? const <String, Object?>{};
    final otherName = profile.str('fullName');
    final relLabel = other.strOr('relationLabel').trim();
    final roleBadge = other.strOr('roleBadge').trim();
    return Conversation(
      id: json.id('_id') ?? '',
      otherUserId: other.id('_id') ?? json.id('otherUser') ?? '',
      otherName: (otherName == null || otherName.isEmpty) ? other.strOr('username') : otherName,
      studentId: student.id('_id') ?? json.id('student') ?? '',
      studentName: student.strOr('fullName'),
      className: student.strOr('className'),
      lastMessageText: json.strOr('lastMessageText'),
      lastMessageAt: json.dateTime('lastMessageAt'),
      lastMessageByMe: json.boolOr('lastMessageByMe'),
      unreadCount: json.intOr('unreadCount'),
      archived: json.boolOr('archived'),
      isHomeroom: _resolveIsHomeroom(json, other),
      otherRelationLabel: relLabel.isNotEmpty ? relLabel : roleBadge,
      studentCode: student.strOr('studentCode').trim(),
      studentAllergies: _extractStudentAllergies(student),
    );
  }

  static ChatContact contact(JsonMap json) {
    final relLabel = json.strOr('relationLabel').trim();
    final roleBadge = json.strOr('roleBadge').trim();
    return ChatContact(
      userId: json.id('userId') ?? '',
      fullName: json.strOr('fullName'),
      studentId: json.id('studentId') ?? '',
      studentName: json.strOr('studentName'),
      className: json.strOr('className'),
      isHomeroom: _resolveIsHomeroom(json, json),
      relationLabel: relLabel.isNotEmpty ? relLabel : roleBadge,
      phone: (json.str('phone') ?? json.obj('profile')?.str('phone') ?? '').trim(),
    );
  }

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
      isMineHint: switch (json['isMine']) {
        final bool v => v,
        _ => null,
      },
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
