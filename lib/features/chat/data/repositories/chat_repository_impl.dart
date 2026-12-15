import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../mappers/chat_mapper.dart';

/// Triển khai [ChatRepository] qua `/chat/*`.
///
/// SECURITY: Không lưu tin nhắn xuống đĩa và không log nội dung tin nhắn.
class ChatRepositoryImpl implements ChatRepository, ChatUnreadDetailsRepository, ChatSafetyModerationRepository {
  const ChatRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<ConversationPage>> getConversations({
    int page = 1,
    int limit = 20,
    bool archived = false,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.conversations,
        query: {'page': page, 'limit': limit, if (archived) 'archived': 'true'},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(ChatMapper.conversation).toList(growable: false);
      final info = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: items.length);
      return ConversationPage(items: items, page: info.page, hasMore: info.hasMore);
    });
  }

  @override
  Future<Result<Conversation>> getConversation(String id, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.conversation(id), cancellation: cancellation);
      return ChatMapper.conversation(requireDataMap(body));
    });
  }

  @override
  Future<Result<List<ChatContact>>> getContacts({String? search, Cancellation? cancellation}) {
    return guardResult(() async {
      // NOTE (R7): Backend phân trang 50 liên hệ/trang; tự động tải tiếp các trang còn lại
      // (giới hạn an toàn tối đa 10 trang = 500 liên hệ) và gộp không trùng theo cặp `(userId, studentId)`.
      final trimmed = search?.trim();
      const maxPages = 10;
      final merged = <ChatContact>[];
      final seenKeys = <String>{};
      var page = 1;
      while (page <= maxPages) {
        final body = await _client.get(
          ApiEndpoints.chatContacts,
          query: {
            if (page > 1) 'page': page,
            'limit': 50,
            if (trimmed != null && trimmed.isNotEmpty) 'search': trimmed,
          },
          cancellation: cancellation,
        );
        final batch = requireDataList(body).map(ChatMapper.contact).toList(growable: false);
        var addedInBatch = 0;
        for (final contact in batch) {
          if (seenKeys.add(contact.key)) {
            merged.add(contact);
            addedInBatch++;
          }
        }
        final info = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: batch.length);
        if (!info.hasMore || batch.isEmpty || addedInBatch == 0) break;
        page++;
      }
      return List<ChatContact>.unmodifiable(merged);
    });
  }

  @override
  Future<Result<String>> openConversation({required String userId, required String studentId}) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.conversations, body: {'userId': userId, 'studentId': studentId});
      final id = requireDataMap(body).id('_id');
      if (id == null) throw const AppException(MalformedResponseFailure(message: 'Missing conversation ID'));
      return id;
    });
  }

  @override
  Future<Result<MessageBatch>> getMessages(
    String conversationId, {
    String? before,
    int limit = 30,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.conversationMessages(conversationId),
        query: {'limit': limit, 'before': before},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(ChatMapper.message).toList(growable: false);
      return MessageBatch(items: items, hasMore: requireMap(body).boolOr('hasMore'));
    });
  }

  @override
  Future<Result<ChatMessage>> sendMessage(String conversationId, String body) {
    return guardResult(() async {
      final res = await _client.post(ApiEndpoints.conversationMessages(conversationId), body: {'body': body});
      return ChatMapper.message(requireDataMap(res));
    });
  }

  @override
  Future<Result<ChatMessage>> editMessage(String conversationId, String messageId, String body) {
    return guardResult(() async {
      final res = await _client.patch(
        ApiEndpoints.conversationMessage(conversationId, messageId),
        body: {'body': body},
      );
      return ChatMapper.message(requireDataMap(res));
    });
  }

  @override
  Future<Result<ChatMessage>> deleteMessage(String conversationId, String messageId) {
    return guardResult(() async {
      final res = await _client.delete(ApiEndpoints.conversationMessage(conversationId, messageId));
      return ChatMapper.message(requireDataMap(res));
    });
  }

  @override
  Future<Result<int>> markRead(String conversationId, {String? upTo}) {
    return guardResult(() async {
      final res = await _client.patch(ApiEndpoints.conversationRead(conversationId), body: {'upTo': ?upTo});
      return requireMap(res).intOr('unreadCount');
    });
  }

  @override
  Future<Result<int>> getUnreadCount({Cancellation? cancellation}) async {
    final snapshot = await getUnreadSnapshot(cancellation: cancellation);
    return snapshot.map((s) => s.total);
  }

  @override
  Future<Result<UnreadChatSnapshot>> getUnreadSnapshot({Cancellation? cancellation}) {
    return guardResult(() async {
      final res = await _client.get(ApiEndpoints.chatUnread, cancellation: cancellation);
      return ChatMapper.unreadSnapshot(requireMap(res));
    });
  }

  @override
  Future<Result<bool>> setArchived(String conversationId, {bool archived = true}) {
    return guardResult(() async {
      final res = await _client.patch(ApiEndpoints.conversationArchive(conversationId), body: {'archived': archived});
      return requireMap(res).boolOr('archived', archived);
    });
  }

  @override
  Future<Result<bool>> reportMessage({
    required String conversationId,
    required String messageId,
    required String reason,
    String note = '',
  }) {
    return guardResult(() async {
      final trimmedNote = note.trim();
      final res = await _client.post(
        ApiEndpoints.chatReports,
        body: {
          'conversationId': conversationId.trim(),
          'messageId': messageId.trim(),
          'reason': reason.trim(),
          if (trimmedNote.isNotEmpty) 'note': trimmedNote,
        },
      );
      final receipt = requireMap(res);
      final hasSuccess = receipt.containsKey('success');
      final data = receipt['data'];
      final nested = data is Map<String, Object?> ? data : null;
      final topId = receipt['reportId'];
      final nestedId = nested?['reportId'];
      final validTopId = topId is String && topId.trim().isNotEmpty;
      final validNestedId = nestedId is String && nestedId.trim().isNotEmpty;
      final invalidReportId =
          (receipt.containsKey('reportId') && !validTopId) ||
          (nested?.containsKey('reportId') == true && !validNestedId);
      // Existing endpoints acknowledge with a boolean or the documented reportId.
      // An explicit rejection/malformed success must never fall back to an ID.
      if ((hasSuccess && receipt['success'] != true) ||
          invalidReportId ||
          (!hasSuccess && !validTopId && !validNestedId)) {
        throw const AppException(MalformedResponseFailure(message: 'Chat report was not acknowledged'));
      }
      return true;
    });
  }

  @override
  Future<Result<Set<String>>> getBlockedUserIds({Cancellation? cancellation}) {
    return guardResult(() async {
      final res = await _client.get(ApiEndpoints.chatBlocks, cancellation: cancellation);
      final ids = <String>{};
      for (final item in requireDataList(res)) {
        final blockedId = item.id('blockedUserId');
        if (blockedId != null && blockedId.isNotEmpty) {
          ids.add(blockedId);
        }
      }
      return Set<String>.unmodifiable(ids);
    });
  }

  @override
  Future<Result<bool>> setUserBlocked({
    required String blockedUserId,
    String? conversationId,
    bool blocked = true,
    String reason = 'other',
  }) {
    return guardResult(() async {
      final cleanUserId = blockedUserId.trim();
      if (blocked) {
        final cleanConvId = conversationId?.trim();
        await _client.post(
          ApiEndpoints.chatBlocks,
          body: {
            'blockedUserId': cleanUserId,
            if (cleanConvId != null && cleanConvId.isNotEmpty) 'conversationId': cleanConvId,
            'reason': reason.trim().isEmpty ? 'other' : reason.trim(),
          },
        );
        return true;
      }
      await _client.delete(ApiEndpoints.chatBlockByUser(cleanUserId));
      return false;
    });
  }
}
