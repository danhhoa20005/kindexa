import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/navigation/role_nav_registry.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/platform/external_link_launcher.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_message_actions.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_safety_dialog.dart';
import 'package:school_mobile/features/settings/presentation/widgets/facebook_menu_all_shortcuts.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChatThreadBloc extends MockBloc<ChatThreadEvent, ChatThreadState> implements ChatThreadBloc {}

class _MockSafetyChatRepo extends Mock implements ChatRepository, ChatSafetyModerationRepository {}

void main() {
  const testLinkChannel = MethodChannel('vn.kindexa.app/test_chat_safety_links');
  late List<String> openedUrls;
  String? lastClipboardText;

  const parentSession = AuthSession(
    user: AuthUser(
      id: 'u-parent-1',
      username: 'ph01',
      fullName: 'Phụ huynh An',
      role: UserRole.parent,
      rawRole: 'parent',
    ),
    tenant: Tenant(id: 't-1', code: 'KDX', name: 'Mầm Non Kindexa', status: 'active'),
  );
  const teacherSession = AuthSession(
    user: AuthUser(id: 'u-teacher-1', username: 'gv01', fullName: 'Cô Lan', role: UserRole.teacher, rawRole: 'teacher'),
    tenant: Tenant(id: 't-1', code: 'KDX', name: 'Mầm Non Kindexa', status: 'active'),
  );

  Widget wrap(Widget home, {Locale locale = const Locale('vi')}) => MaterialApp(
    locale: locale,
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  setUp(() {
    openedUrls = <String>[];
    lastClipboardText = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(testLinkChannel, (
      call,
    ) async {
      if (call.method == 'openExternalUrl') {
        final args = call.arguments as Map<Object?, Object?>;
        openedUrls.add(args['url']! as String);
        return true;
      }
      return false;
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          final map = call.arguments as Map<Object?, Object?>;
          lastClipboardText = map['text']?.toString();
        }
        return null;
      },
    );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(testLinkChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
    if (GetIt.instance.isRegistered<AppConfig>()) {
      GetIt.instance.unregister<AppConfig>();
    }
  });

  group('HN9-013 / FR-013 AppConfig.enableChat build kill-switch across tabs, shortcuts, and routes', () {
    test('resolveRedirect blocks /parent/messages, /parent/chat/*, /teacher/messages, and /teacher/chat/* when chatEnabled=false', () {
      const parentAuth = AuthState(status: AuthStatus.authenticated, session: parentSession);
      const teacherAuth = AuthState(status: AuthStatus.authenticated, session: teacherSession);

      expect(resolveRedirect(parentAuth, AppPaths.parentMessages, chatEnabled: false), AppPaths.parentHome);
      expect(
        resolveRedirect(parentAuth, '/parent/chat/65f0c9b7e4b0a1c2d3e4f5a6', chatEnabled: false),
        AppPaths.moduleUnavailable,
      );
      expect(resolveRedirect(parentAuth, '/parent/contacts', chatEnabled: false), AppPaths.moduleUnavailable);

      expect(resolveRedirect(teacherAuth, AppPaths.teacherMessages, chatEnabled: false), AppPaths.teacherHome);
      expect(
        resolveRedirect(teacherAuth, '/teacher/chat/65f0c9b7e4b0a1c2d3e4f5a6', chatEnabled: false),
        AppPaths.moduleUnavailable,
      );
      expect(resolveRedirect(teacherAuth, '/teacher/contacts', chatEnabled: false), AppPaths.moduleUnavailable);
    });

    testWidgets(
      'hides Messages tab, TenantModuleGate(chat), and Menu search shortcut when AppConfig.enableChat is false',
      (tester) async {
        GetIt.instance.registerSingleton<AppConfig>(
          const AppConfig(
            environment: AppEnvironment.production,
            apiBaseUrl: 'https://api.kindexa.vn/api/v1',
            enableChat: false,
          ),
        );

        final visibleParent = RoleNavRegistry.visibleDestinations(
          role: UserRole.parent,
          user: parentSession.user,
          tenant: parentSession.tenant,
          chatEnabled: isBuildChatEnabled(),
        );
        expect(visibleParent.any((d) => d.isChatTab), isFalse);

        late List<String> searchTitles;
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (ctx) {
                searchTitles = FacebookAllShortcutsCatalog.searchShortcuts(
                  ctx,
                  UserRole.parent,
                  user: parentSession.user,
                  tenant: parentSession.tenant,
                ).map((s) => s.title).toList();
                return const TenantModuleGate(module: 'chat', child: Text('CHAT_CONTENT_SHOULD_HIDE'));
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('CHAT_CONTENT_SHOULD_HIDE'), findsNothing);
        expect(searchTitles, isNot(contains('Tin nhắn')));
      },
    );
  });

  group('HN9-013 / FR-013 Incoming chat message report/safety escalation & direct support launch', () {
    testWidgets(
      'incoming message long-press exposes Report/Safety action, opens safety dialog, copies zero-PII template, and opens support URL',
      (tester) async {
        final bloc = _MockChatThreadBloc();
        when(() => bloc.state)
            .thenReturn(const ChatThreadState(conversationId: '65f0c9b7e4b0a1c2d3e4f5a6', myUserId: 'u-parent-1'));

        const incomingItem = ThreadItem(
          key: 'm-incoming-1',
          message: ChatMessage(
            id: '65f0c9b7e4b0a1c2d3e4f5b7',
            senderId: 'u-teacher-1',
            body: 'Sensitive message about Bé Minh Anh 0912345678',
          ),
        );

        const configWithSupport = AppConfig(
          environment: AppEnvironment.production,
          apiBaseUrl: 'https://api.kindexa.vn/api/v1',
          supportUrl: 'https://kindexa.vn/support',
        );

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showChatMessageActions(
                      ctx,
                      item: incomingItem,
                      bloc: bloc,
                      canEditOrDelete: false,
                      isIncoming: true,
                      configOverride: configWithSupport,
                      linkLauncher: const ExternalLinkLauncher(channel: testLinkChannel),
                    ),
                    child: const Text('OPEN_INCOMING_ACTIONS'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_INCOMING_ACTIONS'));
        await tester.pumpAndSettle();

        final reportTile = find.byKey(const ValueKey<String>('chat.action.reportSafety'));
        expect(reportTile, findsOneWidget);
        expect(find.text('Chỉnh sửa tin nhắn'), findsNothing);

        await tester.tap(reportTile);
        await tester.pumpAndSettle();

        // Safety dialog opened:
        expect(find.text('An toàn khi nhắn tin'), findsOneWidget);

        // Copy redacted template (must contain zero PII / zero message body / zero raw 24-hex IDs):
        final copyTemplateBtn = find.byKey(const ValueKey<String>('chat.safety.copyTemplate'));
        expect(copyTemplateBtn, findsOneWidget);
        await tester.ensureVisible(copyTemplateBtn);
        await tester.pumpAndSettle();
        await tester.tap(copyTemplateBtn);
        await tester.pumpAndSettle();

        expect(lastClipboardText, isNotNull);
        expect(lastClipboardText, contains('Kindexa Safety Escalation Report'));
        expect(lastClipboardText, isNot(contains('Minh Anh')));
        expect(lastClipboardText, isNot(contains('0912345678')));
        expect(lastClipboardText, isNot(contains('65f0c9b7e4b0a1c2d3e4f5a6')));
        expect(lastClipboardText, isNot(contains('65f0c9b7e4b0a1c2d3e4f5b7')));

        // Re-open dialog to test direct support URL opening:
        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showChatSafetyDialog(
                      ctx,
                      configOverride: configWithSupport,
                      linkLauncher: const ExternalLinkLauncher(channel: testLinkChannel),
                    ),
                    child: const Text('OPEN_SAFETY_DIRECT'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OPEN_SAFETY_DIRECT'));
        await tester.pumpAndSettle();

        final openSupportBtn = find.byKey(const ValueKey<String>('chat.safety.openSupport'));
        expect(openSupportBtn, findsOneWidget);
        await tester.tap(openSupportBtn);
        await tester.pumpAndSettle();

        expect(openedUrls, ['https://kindexa.vn/support']);
      },
    );

    testWidgets(
      'T054a: ChatSafetyDialog chọn lý do và phát sự kiện ChatMessageReported + ChatUserBlockToggled chuẩn xác',
      (tester) async {
        final mockBloc = _MockChatThreadBloc();
        when(() => mockBloc.state).thenReturn(
          const ChatThreadState(
            conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
            myUserId: 'u-parent-1',
            isConversationBlocked: false,
          ),
        );

        await tester.pumpWidget(
          wrap(
            Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showChatSafetyDialog(
                      ctx,
                      bloc: mockBloc,
                      targetMessageId: '65f0c9b7e4b0a1c2d3e4f5b7',
                      counterpartUserId: 'u-teacher-1',
                      isBlocked: mockBloc.state.isConversationBlocked,
                    ),
                    child: const Text('OPEN_MODERATION_DIALOG'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('OPEN_MODERATION_DIALOG'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('chat.safety.reasonDropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quấy rối hoặc ngôn từ thiếu tôn trọng').last);
        await tester.pumpAndSettle();
        final submitBtn = find.byKey(const ValueKey<String>('chat.safety.submitReport'));
        await tester.ensureVisible(submitBtn);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        verify(() => mockBloc.add(const ChatMessageReported('65f0c9b7e4b0a1c2d3e4f5b7', reason: 'harassment')))
            .called(1);

        await tester.tap(find.text('OPEN_MODERATION_DIALOG'));
        await tester.pumpAndSettle();
        final blockBtn = find.byKey(const ValueKey<String>('chat.safety.toggleBlock'));
        await tester.ensureVisible(blockBtn);
        await tester.tap(blockBtn);
        await tester.pumpAndSettle();

        verify(
          () => mockBloc.add(
            const ChatUserBlockToggled(blockedUserId: 'u-teacher-1', blocked: true, reason: 'inappropriate_content'),
          ),
        ).called(1);
      },
    );

    test('T054b: ChatThreadBloc thực thi POST /chat/reports, POST/DELETE /chat/blocks và tự khóa khi nhận 403 CHAT_CONVERSATION_BLOCKED', () async {
      final repo = _MockSafetyChatRepo();
      const conv = Conversation(
        id: '65f0c9b7e4b0a1c2d3e4f5a6',
        otherUserId: 'u-teacher-1',
        otherName: 'Cô Lan',
        studentId: 's-1',
        studentName: 'Bé An Nhiên',
        className: 'Mầm 1',
        lastMessageText: 'Xin chào',
        unreadCount: 0,
      );

      when(() => repo.getConversation(any(), cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(conv));
      when(
        () => repo.getMessages(
          any(),
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          MessageBatch(
            items: [ChatMessage(id: '65f0c9b7e4b0a1c2d3e4f5b7', senderId: 'u-teacher-1', body: 'Tin nhắn cần báo cáo')],
            hasMore: false,
          ),
        ),
      );
      when(() => repo.getBlockedUserIds(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<String>{}));
      when(() => repo.markRead(any(), upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(0));
      when(
        () => repo.reportMessage(
          conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
          messageId: '65f0c9b7e4b0a1c2d3e4f5b7',
          reason: 'harassment',
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => const Result.success(true));
      when(
        () => repo.setUserBlocked(
          blockedUserId: 'u-teacher-1',
          conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
          blocked: true,
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => const Result.success(true));
      when(
        () => repo.setUserBlocked(
          blockedUserId: 'u-teacher-1',
          conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
          blocked: false,
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async => const Result.success(false));
      when(() => repo.sendMessage('65f0c9b7e4b0a1c2d3e4f5a6', any()))
          .thenAnswer((_) async => const Result.failure(ForbiddenFailure(code: 'CHAT_CONVERSATION_BLOCKED')));

      final realBloc = ChatThreadBloc(
        getConversation: GetConversation(repo),
        getMessages: GetMessages(repo),
        sendMessage: SendMessage(repo),
        editMessage: EditMessage(repo),
        deleteMessage: DeleteMessage(repo),
        markRead: MarkConversationRead(repo),
        chatRepository: repo,
        pollInterval: const Duration(hours: 1),
      )..add(const ChatThreadStarted(conversationId: '65f0c9b7e4b0a1c2d3e4f5a6', myUserId: 'u-parent-1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));

      when(
        () => repo.reportMessage(
          conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
          messageId: '65f0c9b7e4b0a1c2d3e4f5b7',
          reason: 'harassment',
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => const Result.success(false));
      realBloc.add(const ChatMessageReported('65f0c9b7e4b0a1c2d3e4f5b7', reason: 'harassment'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(realBloc.state.actionStatus, SubmitStatus.failure);
      expect(realBloc.state.reportSubmittedTick, 0);
      when(
        () => repo.reportMessage(
          conversationId: '65f0c9b7e4b0a1c2d3e4f5a6',
          messageId: '65f0c9b7e4b0a1c2d3e4f5b7',
          reason: 'harassment',
          note: any(named: 'note'),
        ),
      ).thenAnswer((_) async => const Result.success(true));

      realBloc.add(const ChatMessageReported('65f0c9b7e4b0a1c2d3e4f5b7', reason: 'harassment'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(realBloc.state.actionStatus, SubmitStatus.success);
      expect(realBloc.state.reportSubmittedTick, 1);

      realBloc.add(const ChatUserBlockToggled(blockedUserId: 'u-teacher-1', blocked: true));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(realBloc.state.isConversationBlocked, isTrue);
      expect(realBloc.state.blockUpdatedTick, 1);

      realBloc.add(const ChatUserBlockToggled(blockedUserId: 'u-teacher-1', blocked: false));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(realBloc.state.isConversationBlocked, isFalse);

      realBloc.add(const ChatMessageSubmitted('Tin nhắn thử gửi khi đối phương vừa bật chặn'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(realBloc.state.isConversationBlocked, isTrue);

      await realBloc.close();
    });
  });
}
