import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_contacts_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_draft_memory.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/pages/chat_thread_page.dart';
import 'package:school_mobile/features/chat/presentation/pages/conversations_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockChatRepo extends Mock implements ChatRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockConversationsBloc extends MockBloc<ConversationsEvent, ConversationsState> implements ConversationsBloc {}

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

const _parentSession = AuthSession(
  user: AuthUser(id: 'p1', username: 'parent_ngoc', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Kindexa A', status: 'active'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(ChatDraftMemory.clearAll);

  group('ChatRepositoryImpl.getUnreadSnapshot & ChatDraftMemory', () {
    test('ánh xạ đầy đủ danh sách hội thoại chưa đọc từ GET /chat/unread và cờ archived', () async {
      final client = _MockApiClient();
      final repo = ChatRepositoryImpl(client);
      when(() => client.get(ApiEndpoints.chatUnread, cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'total': 3,
          'data': [
            {
              'conversationId': '65f000000000000000000001',
              'count': 2,
              'latestAt': '2026-12-07T02:30:00.000Z',
              'senderName': 'Cô Lan Phương',
              'studentName': 'Nguyễn Minh Anh',
            },
            {
              'conversationId': '65f000000000000000000002',
              'count': 1,
              'latestAt': '2026-12-07T01:15:00.000Z',
              'senderName': 'Cô Thu Hà',
              'studentName': 'Nguyễn Gia Huy',
            },
          ],
        },
      );

      final res = await repo.getUnreadSnapshot();
      expect(res.isSuccess, isTrue);
      final snap = res.valueOrNull!;
      expect(snap.total, 3);
      expect(snap.conversations.length, 2);
      expect(snap.conversations.first.senderName, 'Cô Lan Phương');
      expect(snap.conversations.first.studentName, 'Nguyễn Minh Anh');
    });

    test('ChatDraftMemory giữ nháp trong RAM theo conversationId và xóa sạch khi purgeSessionImageCaches', () {
      ChatDraftMemory.write('c1', 'Nhờ cô cho bé uống ấm nhé');
      expect(ChatDraftMemory.read('c1'), 'Nhờ cô cho bé uống ấm nhé');
      ChatDraftMemory.write('c1', '   ');
      expect(ChatDraftMemory.read('c1'), isEmpty);

      ChatDraftMemory.write('c2', 'Bản nháp phiên cũ');
      purgeSessionImageCaches();
      expect(ChatDraftMemory.read('c2'), isEmpty);
    });
  });

  group('ConversationsBloc, ChatContactsBloc & ChatThreadBloc nâng cao', () {
    late _MockChatRepo repo;

    setUp(() {
      repo = _MockChatRepo();
    });

    blocTest<ConversationsBloc, ConversationsState>(
      'lọc Chưa đọc (ConversationsUnreadOnlyChanged) chỉ giữ các hội thoại có unreadCount > 0',
      setUp: () {
        when(
          () => repo.getConversations(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            archived: any(named: 'archived'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            ConversationPage(
              page: 1,
              hasMore: false,
              items: [
                Conversation(
                  id: 'c-read',
                  otherUserId: 't1',
                  otherName: 'Cô Mai',
                  studentId: 's1',
                  studentName: 'Bé An',
                  unreadCount: 0,
                ),
                Conversation(
                  id: 'c-unread',
                  otherUserId: 't2',
                  otherName: 'Cô Lan',
                  studentId: 's2',
                  studentName: 'Bé Bình',
                  unreadCount: 2,
                ),
              ],
            ),
          ),
        );
      },
      build: () => ConversationsBloc(GetConversations(repo), chatRepository: repo),
      act: (bloc) async {
        bloc.add(const ConversationsStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ConversationsUnreadOnlyChanged(true));
      },
      verify: (bloc) {
        expect(bloc.state.unreadConversationsCount, 1);
        expect(bloc.state.visible.map((c) => c.id).toList(), ['c-unread']);
      },
    );

    blocTest<ChatContactsBloc, ChatContactsState>(
      'Phụ huynh nhiều con lọc danh bạ theo tên bé (ChatContactsStudentFilterChanged)',
      setUp: () {
        when(
          () => repo.getContacts(
            search: any(named: 'search'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            ChatContact(
              userId: 't1',
              fullName: 'Cô Lan',
              studentId: 's1',
              studentName: 'Bé Minh Anh',
              className: 'Mầm 1',
            ),
            ChatContact(
              userId: 't2',
              fullName: 'Cô Hà',
              studentId: 's2',
              studentName: 'Bé Gia Huy',
              className: 'Chồi 2',
            ),
          ]),
        );
      },
      build: () => ChatContactsBloc(GetChatContacts(repo), OpenConversation(repo), searchDebounce: Duration.zero),
      act: (bloc) async {
        bloc.add(const ChatContactsStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ChatContactsStudentFilterChanged('Bé Gia Huy'));
      },
      verify: (bloc) {
        expect(bloc.state.availableStudentNames, ['Bé Gia Huy', 'Bé Minh Anh']);
        expect(bloc.state.visible.map((c) => c.fullName).toList(), ['Cô Hà']);
      },
    );

    blocTest<ChatThreadBloc, ChatThreadState>(
      'ghi nhận initialFirstUnreadId khi mở hội thoại và hỗ trợ bỏ lưu trữ tại chỗ (archived: false)',
      setUp: () {
        when(() => repo.getConversation('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            Conversation(
              id: 'c1',
              otherUserId: 't1',
              otherName: 'Cô Lan',
              studentId: 's1',
              studentName: 'Bé Minh Anh',
              unreadCount: 1,
              archived: true,
            ),
          ),
        );
        when(
          () => repo.getMessages(
            'c1',
            before: any(named: 'before'),
            limit: any(named: 'limit'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            MessageBatch(
              hasMore: false,
              items: [
                ChatMessage(id: 'm1', senderId: 'p1', body: 'Chào cô ạ', createdAt: DateTime.utc(2026, 12, 7, 1)),
                ChatMessage(
                  id: 'm2',
                  senderId: 't1',
                  body: 'Bé vào lớp ngoan ạ',
                  createdAt: DateTime.utc(2026, 12, 7, 2),
                ),
              ],
            ),
          ),
        );
        when(() => repo.markRead('c1', upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(0));
        when(() => repo.setArchived('c1', archived: false)).thenAnswer((_) async => const Result.success(false));
      },
      build: () => ChatThreadBloc(
        getConversation: GetConversation(repo),
        getMessages: GetMessages(repo),
        sendMessage: SendMessage(repo),
        editMessage: EditMessage(repo),
        deleteMessage: DeleteMessage(repo),
        markRead: MarkConversationRead(repo),
        chatRepository: repo,
        pollInterval: const Duration(hours: 1),
      ),
      act: (bloc) async {
        bloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'p1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const ChatConversationArchived(archived: false));
      },
      verify: (bloc) {
        expect(bloc.state.initialFirstUnreadId, 'm2');
        expect(bloc.state.conversation?.archived, isFalse);
        expect(bloc.state.unarchivedTick, 1);
      },
    );
  });

  group('Giao diện Chat Giáo viên ↔ Phụ huynh hoàn chỉnh (bao gồm 320x568 @ 200%)', () {
    late _MockAuthBloc authBloc;
    late _MockConversationsBloc conversationsBloc;
    late _MockChatThreadBloc threadBloc;

    setUp(() {
      authBloc = _MockAuthBloc();
      conversationsBloc = _MockConversationsBloc();
      threadBloc = _MockChatThreadBloc();
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
    });

    Widget wrap(Widget child, {double textScale = 1.0}) => MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      builder: (context, content) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: content!,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ConversationsBloc>.value(value: conversationsBloc),
          BlocProvider<ChatThreadBloc>.value(value: threadBloc),
        ],
        child: child,
      ),
    );

    testWidgets(
      'ChatThreadView hiển thị Đã xem · HH:mm, vạch Tin nhắn chưa đọc, banner lưu trữ, sửa trực tiếp tại ô nhập',
      (tester) async {
        when(() => threadBloc.state).thenReturn(
          ChatThreadState(
            conversationId: 'c1',
            myUserId: 'p1',
            status: LoadStatus.success,
            initialFirstUnreadId: 'm-teacher',
            conversation: const Conversation(
              id: 'c1',
              otherUserId: 't1',
              otherName: 'Cô Lan Phương',
              studentId: 's1',
              studentName: 'Bé Minh Anh',
              className: 'Lớp Mầm 1',
              archived: true,
            ),
            items: [
              ThreadItem(
                key: 'm-mine',
                message: ChatMessage(
                  id: 'm-mine',
                  senderId: 'p1',
                  body: 'Nhờ cô theo dõi bé sáng nay ạ',
                  createdAt: DateTime.utc(2026, 12, 7, 1, 0),
                  readAt: DateTime.utc(2026, 12, 7, 1, 5),
                ),
              ),
              ThreadItem(
                key: 'm-teacher',
                message: ChatMessage(
                  id: 'm-teacher',
                  senderId: 't1',
                  body: 'Cô đã nhận thông tin của gia đình ạ',
                  createdAt: DateTime.utc(2026, 12, 7, 1, 6),
                ),
              ),
            ],
          ),
        );

        await tester.pumpWidget(wrap(const ChatThreadView(conversationId: 'c1')));
        await tester.pumpAndSettle();

        // 1. Trạng thái Đã xem · 08:05 (UTC+7) thay vì chỉ Đã gửi.
        expect(find.textContaining('Đã xem · 08:05'), findsOneWidget);
        // 2. Vạch đánh dấu Tin nhắn chưa đọc & banner hội thoại lưu trữ.
        expect(find.text('Tin nhắn chưa đọc'), findsOneWidget);
        expect(find.text('Cuộc trò chuyện này đang ở mục Đã lưu trữ.'), findsOneWidget);

        // 3. Nhấn giữ tin nhắn đến của giáo viên -> hiện Sao chép tin nhắn (không hiện Xóa/Sửa).
        await tester.longPress(find.text('Cô đã nhận thông tin của gia đình ạ'));
        await tester.pumpAndSettle();
        expect(find.text('Sao chép tin nhắn'), findsOneWidget);
        expect(find.text('Xóa tin nhắn'), findsNothing);
        Navigator.of(tester.element(find.text('Sao chép tin nhắn'))).pop();
        await tester.pumpAndSettle();

        // 4. Nhấn giữ tin nhắn của mình -> chọn Chỉnh sửa tin nhắn -> mở chế độ sửa trực tiếp trong ChatComposer.
        await tester.longPress(find.text('Nhờ cô theo dõi bé sáng nay ạ'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Chỉnh sửa tin nhắn'));
        await tester.pumpAndSettle();
        expect(find.text('Đang chỉnh sửa tin nhắn'), findsOneWidget);

        await tester.enterText(find.byType(TextField), 'Nhờ cô theo dõi bé sáng và trưa nay ạ');
        await tester.pump();
        await tester.tap(find.byTooltip('Lưu'));
        await tester.pump();
        verify(() => threadBloc.add(const ChatMessageEdited('m-mine', 'Nhờ cô theo dõi bé sáng và trưa nay ạ')))
            .called(1);
      },
    );

    testWidgets('ConversationsView & ChatThreadView không tràn khung ở 320x568 @ 200% phóng chữ', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      ChatDraftMemory.write('c1', 'Đang gõ dở tin nhắn cho cô');
      when(() => conversationsBloc.state).thenReturn(
        ConversationsState(
          status: LoadStatus.success,
          items: [
            Conversation(
              id: 'c1',
              otherUserId: 't1',
              otherName: 'Cô Nguyễn Thị Lan Phương',
              studentId: 's1',
              studentName: 'Bé Trần Nguyễn Minh Anh',
              className: 'Lớp Mầm Non 1',
              lastMessageText: 'Tin cũ',
              lastMessageAt: DateTime.utc(2026, 12, 7, 2),
              unreadCount: 4,
            ),
          ],
          lastUpdated: DateTime(2026, 12, 7, 9),
        ),
      );

      await tester.pumpWidget(wrap(const ConversationsView(), textScale: 2.0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Chưa đọc (1)'), findsOneWidget);
      expect(find.text('Giáo viên chủ nhiệm'), findsOneWidget);
      expect(find.text('[Nháp] Đang gõ dở tin nhắn cho cô'), findsOneWidget);

      when(() => threadBloc.state).thenReturn(
        const ChatThreadState(
          conversationId: 'c1',
          myUserId: 'p1',
          status: LoadStatus.empty,
          conversation: Conversation(
            id: 'c1',
            otherUserId: 't1',
            otherName: 'Cô Nguyễn Thị Lan Phương',
            studentId: 's1',
            studentName: 'Bé Trần Nguyễn Minh Anh',
            className: 'Lớp Mầm Non 1',
          ),
        ),
      );

      await tester.pumpWidget(wrap(const ChatThreadView(conversationId: 'c1'), textScale: 2.0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Nhờ cô lưu ý giúp bé hôm nay ạ'), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });
  });
}
