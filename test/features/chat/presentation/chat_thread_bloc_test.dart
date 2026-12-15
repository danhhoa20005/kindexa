import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';

class _MockChatRepo extends Mock implements ChatRepository {}

const _conv = Conversation(
  id: 'c1',
  otherUserId: 't1',
  otherName: 'Cô Mai',
  studentId: 's1',
  studentName: 'Bé Gia Hân',
  className: 'Lớp Mầm 1',
  unreadCount: 1,
);

final _m1 = ChatMessage(id: 'm1', senderId: 't1', body: 'Xin chào', createdAt: DateTime.utc(2026, 11, 30, 8));
final _m2 = ChatMessage(id: 'm2', senderId: 'u1', body: 'Chào cô', createdAt: DateTime.utc(2026, 11, 30, 8, 5));
final _m0 = ChatMessage(id: 'm0', senderId: 'u1', body: 'Tin cũ hơn', createdAt: DateTime.utc(2026, 11, 29, 9));

void main() {
  late _MockChatRepo repo;

  setUp(() {
    repo = _MockChatRepo();
    when(() => repo.getConversation('c1', cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success(_conv));
    when(() => repo.markRead('c1', upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(0));
  });

  ChatThreadBloc build({
    Duration pollInterval = const Duration(seconds: 10),
    Duration maxPollInterval = const Duration(seconds: 60),
  }) => ChatThreadBloc(
    getConversation: GetConversation(repo),
    getMessages: GetMessages(repo),
    sendMessage: SendMessage(repo),
    editMessage: EditMessage(repo),
    deleteMessage: DeleteMessage(repo),
    markRead: MarkConversationRead(repo),
    pollInterval: pollInterval,
    maxPollInterval: maxPollInterval,
  );

  group('ChatThreadBloc — tải & phân trang cursor', () {
    blocTest<ChatThreadBloc, ChatThreadState>(
      'mở luồng tải header + tin nhắn, đánh dấu đã đọc và bật timer polling',
      setUp: () =>
          when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: true))),
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        expect(b.isPollingActive, isTrue);
      },
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.conversation, _conv);
        expect(b.state.items.map((i) => i.message.id), ['m1', 'm2']);
        expect(b.state.hasMore, isTrue);
        // NOTE: blocTest gọi close() trước verify() nên timer polling phải đã tắt.
        expect(b.isPollingActive, isFalse);
        verify(() => repo.markRead('c1', upTo: 'm2')).called(1);
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'cuộn lên tải tin cũ theo cursor before = oldestServerId và ghép đúng thứ tự',
      setUp: () {
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: true)));
        when(
          () => repo.getMessages(
            'c1',
            before: 'm1',
            limit: 30,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(MessageBatch(items: [_m0, _m1], hasMore: false)));
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatOlderRequested());
      },
      verify: (b) {
        expect(b.state.items.map((i) => i.message.id), ['m0', 'm1', 'm2']);
        expect(b.state.hasMore, isFalse);
        verify(
          () => repo.getMessages(
            'c1',
            before: 'm1',
            limit: 30,
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
      },
    );
  });

  group('ChatThreadBloc — gửi tin, lỗi không tự retry, chặn double submit', () {
    blocTest<ChatThreadBloc, ChatThreadState>(
      'gửi thất bại → hiện trạng thái failed, KHÔNG tự gửi lại; chỉ gửi lại khi bấm thủ công',
      setUp: () {
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));
        var attempt = 0;
        when(() => repo.sendMessage('c1', 'Tin thử')).thenAnswer((_) async {
          attempt++;
          if (attempt == 1) return const Result.failure(ServerFailure(message: 'Bad gateway', statusCode: 502));
          return const Result.success(ChatMessage(id: 'm99', senderId: 'u1', body: 'Tin thử'));
        });
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatMessageSubmitted('Tin thử'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
        // Xác nhận sau khi chờ vẫn KHÔNG tự gửi lại.
        verify(() => repo.sendMessage('c1', 'Tin thử')).called(1);
        final failedKey = b.state.items.last.key;
        expect(b.state.items.last.delivery, DeliveryState.failed);
        expect(b.state.items.last.failure, const ServerFailure(message: 'Bad gateway', statusCode: 502));

        // Người dùng bấm gửi lại thủ công → thành công.
        b.add(ChatMessageRetried(failedKey));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.items.last.delivery, DeliveryState.sent);
        expect(b.state.items.last.message.id, 'm99');
        verify(() => repo.sendMessage('c1', 'Tin thử')).called(1);
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'bấm gửi liên tiếp khi đang gửi chỉ gửi 1 request (droppable)',
      setUp: () {
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));
        when(() => repo.sendMessage('c1', any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return const Result.success(ChatMessage(id: 'm3', senderId: 'u1', body: 'Một lần'));
        });
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b
          ..add(const ChatMessageSubmitted('Một lần'))
          ..add(const ChatMessageSubmitted('Lần hai bị bỏ'));
      },
      wait: const Duration(milliseconds: 60),
      verify: (b) {
        verify(() => repo.sendMessage('c1', 'Một lần')).called(1);
        verifyNever(() => repo.sendMessage('c1', 'Lần hai bị bỏ'));
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'sửa và xóa tin của mình cập nhật đúng item trong luồng',
      setUp: () {
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1, _m2], hasMore: false)));
        when(() => repo.editMessage('c1', 'm2', 'Chào cô Mai')).thenAnswer(
          (_) async => const Result.success(ChatMessage(id: 'm2', senderId: 'u1', body: 'Chào cô Mai', edited: true)),
        );
        when(
          () => repo.deleteMessage('c1', 'm2'),
        ).thenAnswer((_) async => const Result.success(ChatMessage(id: 'm2', senderId: 'u1', body: '', deleted: true)));
      },
      build: build,
      act: (b) async {
        b.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const ChatMessageEdited('m2', 'Chào cô Mai'));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.items.last.message.body, 'Chào cô Mai');
        expect(b.state.items.last.message.edited, isTrue);
        b.add(const ChatMessageDeleted('m2'));
      },
      verify: (b) {
        expect(b.state.items.last.message.deleted, isTrue);
        expect(b.state.items.last.message.body, '');
      },
    );
  });

  group('ChatThreadBloc — polling vòng đời & đóng timer', () {
    test('dừng polling khi app xuống nền, tiếp tục khi quay lại và hủy sạch khi close()', () async {
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));

      final bloc = build(pollInterval: const Duration(milliseconds: 40));
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.isPollingActive, isTrue);

      // Ẩn màn hình / xuống nền → dừng timer ngay.
      bloc.add(const ChatThreadVisibilityChanged(visible: false));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.isPollingActive, isFalse);

      clearInteractions(repo);
      await Future<void>.delayed(const Duration(milliseconds: 80));
      verifyNever(
        () => repo.getMessages(
          any(),
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      );

      // Quay lại foreground → poll ngay và bật lại timer.
      bloc.add(const ChatThreadVisibilityChanged(visible: true));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      verify(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation'))).called(1);
      expect(bloc.isPollingActive, isTrue);

      // Đóng BLoC → hủy timer.
      await bloc.close();
      expect(bloc.isPollingActive, isFalse);
    });

    test('polling lỗi kích hoạt backoff và không thay màn bằng lỗi', () async {
      var calls = 0;
      final secondPoll = Completer<void>();
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async {
            calls++;
            if (calls == 1) return Result.success(MessageBatch(items: [_m1], hasMore: false));
            if (!secondPoll.isCompleted) secondPoll.complete();
            return const Result.failure(NetworkFailure());
          });

      final bloc = build(
        pollInterval: const Duration(milliseconds: 20),
        maxPollInterval: const Duration(milliseconds: 120),
      );
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await secondPoll.future.timeout(const Duration(seconds: 2));
      await Future<void>.delayed(Duration.zero);

      expect(calls, greaterThanOrEqualTo(2));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.items.single.message.id, 'm1');
      expect(bloc.isPollingActive, isTrue);

      await bloc.close();
      expect(bloc.isPollingActive, isFalse);
    });

    test(
      'T-R08-01/02: TimeoutFailure chuyển DeliveryState.unknown, giữ clientMessageId và tự đối chiếu khi refresh',
      () async {
        final now = DateTime.now();
        var getMessagesCount = 0;
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async {
              getMessagesCount++;
              if (getMessagesCount == 1) {
                return Result.success(MessageBatch(items: [_m1], hasMore: false));
              }
              // Lần refresh trả về tin đã được server lưu trước khi timeout.
              return Result.success(
                MessageBatch(
                  items: [
                    _m1,
                    ChatMessage(id: 'm_srv', senderId: 'u1', body: 'Tin timeout', createdAt: now),
                  ],
                  hasMore: false,
                ),
              );
            });
        when(() => repo.sendMessage('c1', 'Tin timeout'))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

        final bloc = build(pollInterval: const Duration(seconds: 60));
        addTearDown(bloc.close);
        bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const ChatMessageSubmitted('Tin timeout'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.items.last.delivery, DeliveryState.unknown);
        expect(bloc.state.items.last.clientMessageId, isNotNull);
        verify(() => repo.sendMessage('c1', 'Tin timeout')).called(1);

        // Người dùng bấm "Kiểm tra lại" (refresh) → tự đối chiếu bản server, không trùng bong bóng.
        bloc.add(const ChatThreadRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.items.where((i) => i.message.body == 'Tin timeout').length, 1);
        expect(bloc.state.items.last.delivery, DeliveryState.sent);
        expect(bloc.state.items.last.message.id, 'm_srv');
      },
    );

    test('T-R09-01: markRead lỗi không khóa mốc đã đọc; lần poll kế tiếp thử lại và chốt sau khi thành công', () async {
      var markCalls = 0;
      when(() => repo.markRead('c1', upTo: 'm1')).thenAnswer((_) async {
        markCalls++;
        if (markCalls == 1) return const Result.failure(NetworkFailure());
        return const Result.success(1);
      });
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(MessageBatch(items: [_m1], hasMore: false)));

      final bloc = build(pollInterval: const Duration(seconds: 60));
      addTearDown(bloc.close);
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(markCalls, 1);

      // Poll kế tiếp phải gọi lại markRead vì lần đầu thất bại.
      bloc.add(const ChatPollTicked());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(markCalls, 2);

      // Sau khi đã xác nhận thành công, poll thêm với cùng m1 không gọi lặp nữa.
      bloc.add(const ChatPollTicked());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(markCalls, 2);
    });

    test('T-R09-02: refresh lỗi mạng tạm thời vẫn đặt lại lịch polling có backoff, không làm chết polling', () async {
      var calls = 0;
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async {
            calls++;
            if (calls == 1) return Result.success(MessageBatch(items: [_m1], hasMore: false));
            if (calls == 2) return const Result.failure(NetworkFailure());
            return Result.success(MessageBatch(items: [_m1, _m2], hasMore: false));
          });

      final bloc = build(
        pollInterval: const Duration(milliseconds: 30),
        maxPollInterval: const Duration(milliseconds: 120),
      );
      addTearDown(bloc.close);
      bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      bloc.add(const ChatThreadRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.failure, isA<NetworkFailure>());
      expect(bloc.isPollingActive, isTrue);

      // Chờ backoff timer tự chạy và phục hồi dữ liệu mới.
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(bloc.state.items.map((i) => i.message.id), ['m1', 'm2']);
    });

    test('STATE-04: không markRead khi không hiển thị (_visible=false) và dừng polling khi ForbiddenFailure', () async {
      var pollCount = 0;
      when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async {
            pollCount++;
            if (pollCount == 1) return Result.success(MessageBatch(items: [_m1], hasMore: false));
            return const Result.failure(ForbiddenFailure());
          });

      final bloc = build(pollInterval: const Duration(milliseconds: 30));
      addTearDown(bloc.close);
      bloc
        ..add(const ChatThreadVisibilityChanged(visible: false))
        ..add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(() => repo.markRead(any(), upTo: any(named: 'upTo')));

      // Bật lại visible -> gọi poll lần 2 trả ForbiddenFailure -> phải tắt polling vĩnh viễn.
      bloc.add(const ChatThreadVisibilityChanged(visible: true));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.isPollingActive, isFalse);
    });

    test(
      'STATE-04: đối chiếu DeliveryState.unknown ngay cả khi poll đã chèn tin server trước lúc POST timeout',
      () async {
        final now = DateTime.now();
        final sendCompleter = Completer<Result<ChatMessage>>();
        var calls = 0;
        when(() => repo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async {
              calls++;
              if (calls == 1) return Result.success(MessageBatch(items: [_m1], hasMore: false));
              return Result.success(
                MessageBatch(
                  items: [
                    _m1,
                    ChatMessage(id: 'm_srv_poll', senderId: 'u1', body: 'Tin đến trước timeout', createdAt: now),
                  ],
                  hasMore: false,
                ),
              );
            });
        when(() => repo.sendMessage('c1', 'Tin đến trước timeout')).thenAnswer((_) => sendCompleter.future);

        final bloc = build(pollInterval: const Duration(seconds: 60));
        addTearDown(bloc.close);
        bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1'));
        await Future<void>.delayed(Duration.zero);

        bloc.add(const ChatMessageSubmitted('Tin đến trước timeout'));
        await Future<void>.delayed(Duration.zero);

        // Poll chạy trong lúc POST chưa trả về và chèn m_srv_poll vào danh sách trước.
        bloc.add(const ChatPollTicked());
        await Future<void>.delayed(const Duration(milliseconds: 15));

        // POST timeout sau đó → item thành unknown; lần refresh tiếp theo phải loại bản unknown trùng.
        sendCompleter.complete(const Result<ChatMessage>.failure(TimeoutFailure(isMutation: true)));
        await Future<void>.delayed(const Duration(milliseconds: 15));

        bloc.add(const ChatThreadRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 20));

        final matches = bloc.state.items.where((i) => i.message.body == 'Tin đến trước timeout').toList();
        expect(matches, hasLength(1));
        expect(matches.single.delivery, DeliveryState.sent);
        expect(matches.single.message.id, 'm_srv_poll');
      },
    );
  });
}
