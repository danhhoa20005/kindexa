import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/navigation/role_nav_registry.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/shell/role_shell_scaffold.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockNotificationsRepo extends Mock implements NotificationsRepository {}

class _MockChatRepo extends Mock implements ChatRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

AuthUser _user(UserRole role, {String id = 'u1', String position = ''}) => AuthUser(
  id: id,
  username: '${role.name}_$id',
  role: role,
  rawRole: role.name,
  fullName: 'User $id',
  position: position,
);

Tenant _tenant({String id = 't1', List<String> enabledModules = const [], bool configured = true}) => Tenant(
  id: id,
  code: 'SCHOOL-$id',
  name: 'Trường $id',
  status: 'active',
  enabledModules: enabledModules,
  moduleGateConfigured: configured,
);

void main() {
  group('HN-019 RoleNavRegistry & RouteGuard', () {
    test('ẩn tab theo enabledModules và luôn giữ Menu làm điểm rơi cuối cùng', () {
      final parentTenant = _tenant(enabledModules: const [TenantModules.students]);
      final parentVisible = RoleNavRegistry.visibleDestinations(
        role: UserRole.parent,
        user: _user(UserRole.parent),
        tenant: parentTenant,
      );
      expect(parentVisible.map((d) => d.path).toList(), [AppPaths.parentHome, AppPaths.parentAccount]);

      // Kế toán bị tắt hoàn toàn finance & hr → chỉ còn duy nhất tab Menu.
      final lockedTenant = _tenant(enabledModules: const [TenantModules.notifications]);
      final accVisible = RoleNavRegistry.visibleDestinations(
        role: UserRole.accountant,
        user: _user(UserRole.accountant),
        tenant: lockedTenant,
      );
      expect(accVisible.map((d) => d.path).toList(), [AppPaths.accountantAccount]);
      expect(
        RoleNavRegistry.firstVisiblePath(
          role: UserRole.accountant,
          user: _user(UserRole.accountant),
          tenant: lockedTenant,
        ),
        AppPaths.accountantAccount,
      );

      // Deep link vào tab bị tắt của Kế toán chuyển về Menu, không bypass.
      final accState = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(user: _user(UserRole.accountant), tenant: lockedTenant),
      );
      expect(resolveRedirect(accState, AppPaths.accountantTuition), AppPaths.accountantAccount);
      expect(resolveRedirect(accState, AppPaths.accountantAccount), isNull);
    });

    test('HN9-010: tách biệt hiển thị tab Phê duyệt giữa Hiệu trưởng và Phó Hiệu trưởng theo phân hệ và hỗ trợ cờ chatEnabled', () {
      final principal = _user(UserRole.principal, position: 'principal');
      final vicePrincipal = _user(UserRole.principal, position: 'vice_principal');

      // Trường chỉ bật finance: Hiệu trưởng thấy Phê duyệt, Phó Hiệu trưởng ẩn Phê duyệt.
      final financeOnlyTenant = _tenant(enabledModules: const [TenantModules.finance]);
      final prinVisible = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: principal,
        tenant: financeOnlyTenant,
      );
      final vpVisible = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: vicePrincipal,
        tenant: financeOnlyTenant,
      );
      expect(prinVisible.any((d) => d.path == AppPaths.principalApprovals), isTrue);
      expect(vpVisible.any((d) => d.path == AppPaths.principalApprovals), isFalse);

      final vpAuth = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(user: vicePrincipal, tenant: financeOnlyTenant),
      );
      expect(resolveRedirect(vpAuth, AppPaths.principalApprovals), AppPaths.principalHome);

      // Khi trường bật procurement: Phó Hiệu trưởng thấy Phê duyệt để duyệt mua sắm cấp 1.
      final procOnlyTenant = _tenant(enabledModules: const [TenantModules.procurement]);
      final vpOnProc = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: vicePrincipal,
        tenant: procOnlyTenant,
      );
      expect(vpOnProc.any((d) => d.path == AppPaths.principalApprovals), isTrue);

      // Trường chỉ bật attendance + feedback: Phó Hiệu trưởng thấy Phê duyệt, Hiệu trưởng ẩn Phê duyệt.
      final vpOnlyTenant = _tenant(enabledModules: const [TenantModules.attendance, TenantModules.feedback]);
      final prinOnVpTenant = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: principal,
        tenant: vpOnlyTenant,
      );
      final vpOnVpTenant = RoleNavRegistry.visibleDestinations(
        role: UserRole.principal,
        user: vicePrincipal,
        tenant: vpOnlyTenant,
      );
      expect(prinOnVpTenant.any((d) => d.path == AppPaths.principalApprovals), isFalse);
      expect(vpOnVpTenant.any((d) => d.path == AppPaths.principalApprovals), isTrue);

      final prinAuth = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(user: principal, tenant: vpOnlyTenant),
      );
      expect(resolveRedirect(prinAuth, AppPaths.principalApprovals), AppPaths.principalHome);

      // Khi chatEnabled == false, tab Tin nhắn bị ẩn dù tenant bật module chat.
      final chatTenant = _tenant(enabledModules: const [TenantModules.chat]);
      final parentNoChat = RoleNavRegistry.visibleDestinations(
        role: UserRole.parent,
        user: _user(UserRole.parent),
        tenant: chatTenant,
        chatEnabled: false,
      );
      expect(parentNoChat.any((d) => d.path == AppPaths.parentMessages), isFalse);
    });

    test('APP-02 / HN-027-M3: HR tab Lương/Tin nội bộ yêu cầu module hr; /timesheets & /internal-notices dùng hrInternalAnyOf', () {
      final notifOnlyTenant = _tenant(enabledModules: const [TenantModules.notifications]);
      final hrUser = _user(UserRole.hr);
      final hrVisible = RoleNavRegistry.visibleDestinations(role: UserRole.hr, user: hrUser, tenant: notifOnlyTenant);
      expect(hrVisible.map((d) => d.path).toList(), [AppPaths.hrAccount]);

      final hrAuth = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(user: hrUser, tenant: notifOnlyTenant),
      );
      expect(resolveRedirect(hrAuth, AppPaths.hrPayroll), AppPaths.hrAccount);
      // APP-02: /timesheets và /internal-notices mở khi có notifications hoặc hr (khớp backend /hr/internal/*).
      expect(resolveRedirect(hrAuth, StaffTimekeepingPaths.internalNoticesFor(UserRole.hr)), isNull);
      expect(resolveRedirect(hrAuth, StaffTimekeepingPaths.timesheetsFor(UserRole.hr)), isNull);

      // Chặn khi tắt cả hr lẫn notifications.
      final lockedAuth = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: hrUser,
          tenant: _tenant(enabledModules: const []),
        ),
      );
      expect(
        resolveRedirect(lockedAuth, StaffTimekeepingPaths.internalNoticesFor(UserRole.hr)),
        AppPaths.moduleUnavailable,
      );
      expect(resolveRedirect(lockedAuth, StaffTimekeepingPaths.timesheetsFor(UserRole.hr)), AppPaths.moduleUnavailable);
    });

    testWidgets('Menu ẩn hoàn toàn lối tắt an ninh cổng với nhân viên hỗ trợ cả khi hiển thị lẫn khi tìm kiếm', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final settingsBloc = _MockSettingsBloc();
      when(() => settingsBloc.state).thenReturn(const SettingsState());
      when(() => authBloc.state).thenReturn(
        AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: _user(UserRole.guard, position: 'nurse'),
            tenant: _tenant(configured: false),
          ),
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AccountPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Phối hợp nhà trường'), findsOneWidget);
      expect(find.text('Chấm công & chế độ cá nhân'), findsOneWidget);
      expect(find.text('Trực cổng'), findsNothing);
      expect(find.text('Đón trả'), findsNothing);
      expect(find.text('Khách & Hàng'), findsNothing);
      expect(find.text('Sự cố & Ca'), findsNothing);

      await tester.tap(find.byTooltip('Tìm trong Menu'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'không gian');
      await tester.pumpAndSettle();
      expect(find.text('Không gian'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'trực cổng');
      await tester.pumpAndSettle();
      expect(find.text('Trực cổng'), findsNothing);
    });

    testWidgets('RoleShellScaffold tự động chuyển về nhánh hiển thị đầu khi nhánh hiện tại bị ẩn trực tiếp', (
      tester,
    ) async {
      final visibleNotifier = ValueNotifier<List<int>>(const [0, 1, 4]);
      addTearDown(visibleNotifier.dispose);

      final router = GoRouter(
        initialLocation: AppPaths.parentCare,
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => ValueListenableBuilder<List<int>>(
              valueListenable: visibleNotifier,
              builder: (_, visible, _) => RoleShellScaffold(
                shell: shell,
                visibleBranchIndices: visible,
                destinations: [
                  for (final branch in visible)
                    ShellDestination(label: 'Tab $branch', icon: Icons.circle_outlined, selectedIcon: Icons.circle),
                ],
              ),
            ),
            branches: [
              for (final entry in const [
                (AppPaths.parentHome, 'BRANCH_0'),
                (AppPaths.parentCare, 'BRANCH_1'),
                (AppPaths.parentPickup, 'BRANCH_2'),
                (AppPaths.parentMessages, 'BRANCH_3'),
                (AppPaths.parentAccount, 'BRANCH_4'),
              ])
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: entry.$1,
                      builder: (_, _) => Center(child: Text(entry.$2)),
                    ),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BRANCH_1'), findsOneWidget);

      // Revalidation vô hiệu hóa branch 1 → shell phải tự nhảy về branch 0 không crash.
      visibleNotifier.value = const [0, 4];
      await tester.pumpAndSettle();
      expect(find.text('BRANCH_0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('HN-021 UnreadBadgesBloc & SessionScope isolation', () {
    late _MockNotificationsRepo notificationsRepo;
    late _MockChatRepo chatRepo;

    setUp(() {
      notificationsRepo = _MockNotificationsRepo();
      chatRepo = _MockChatRepo();
    });

    blocTest<UnreadBadgesBloc, UnreadBadgesState>(
      'tải đúng số chưa đọc thông báo & tin nhắn khi phân hệ bật và chặn chat cho vai trò không được phép',
      setUp: () {
        when(
          () => notificationsRepo.getNotifications(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            unreadOnly: any(named: 'unreadOnly'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(NotificationPage(items: [], unreadCount: 7, page: 1, hasMore: false)),
        );
        when(() => chatRepo.getUnreadCount(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(4));
      },
      build: () => UnreadBadgesBloc(notificationsRepository: notificationsRepo, chatRepository: chatRepo),
      act: (bloc) async {
        bloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: false));
      },
      verify: (bloc) {
        expect(bloc.state.notificationsUnread, 7);
        expect(bloc.state.chatUnread, 0);
        verify(() => chatRepo.getUnreadCount(cancellation: any(named: 'cancellation'))).called(1);
      },
    );

    blocTest<UnreadBadgesBloc, UnreadBadgesState>(
      'UnreadNotificationsSynced cập nhật đồng bộ tức thời khi đánh dấu đã đọc',
      build: () => UnreadBadgesBloc(notificationsRepository: notificationsRepo, chatRepository: chatRepo),
      act: (bloc) => bloc
        ..add(const UnreadNotificationsSynced(5))
        ..add(const UnreadNotificationsSynced(-3)),
      expect: () => const [
        UnreadBadgesState(notificationsUnread: 5, notificationsLoaded: true),
        UnreadBadgesState(notificationsUnread: 0, notificationsLoaded: true),
      ],
    );

    testWidgets('SessionScope tạo lại UnreadBadgesBloc khi đổi tenant/tài khoản, không rò badge cũ', (tester) async {
      await sl.reset();
      addTearDown(sl.reset);

      var notifCount = 9;
      var chatCount = 3;
      when(
        () => notificationsRepo.getNotifications(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async =>
            Result.success(NotificationPage(items: const [], unreadCount: notifCount, page: 1, hasMore: false)),
      );
      when(() => chatRepo.getUnreadCount(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => Result.success(chatCount));
      sl
        ..registerFactory<ChildSelectorBloc>(() {
          final b = _MockChildSelectorBloc();
          when(() => b.state).thenReturn(const ChildSelectorState());
          return b;
        })
        ..registerFactory<ClassSelectorBloc>(() {
          final b = _MockClassSelectorBloc();
          when(() => b.state).thenReturn(const ClassSelectorState());
          return b;
        })
        ..registerFactory<UnreadBadgesBloc>(
          () => UnreadBadgesBloc(notificationsRepository: notificationsRepo, chatRepository: chatRepo),
        );

      final authBloc = _MockAuthBloc();
      final sessionA = AuthSession(
        user: _user(UserRole.parent, id: 'uA'),
        tenant: _tenant(id: 'tA', enabledModules: const [TenantModules.notifications, TenantModules.chat]),
      );
      final sessionB = AuthSession(
        user: _user(UserRole.accountant, id: 'uB'),
        tenant: _tenant(id: 'tB', enabledModules: const [TenantModules.notifications]),
      );

      final stateA = AuthState(status: AuthStatus.authenticated, session: sessionA);
      final stateB = AuthState(status: AuthStatus.authenticated, session: sessionB);
      final controller = StreamController<AuthState>.broadcast();
      addTearDown(controller.close);
      whenListen(authBloc, controller.stream, initialState: stateA);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp(
            home: SessionScope(
              child: Builder(
                builder: (ctx) {
                  final n = watchNotificationUnreadCount(ctx);
                  final c = watchChatUnreadCount(ctx);
                  return Text('N:$n C:$c');
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('N:9 C:3'), findsOneWidget);

      // Đổi sang tenant B (Kế toán — không có chat, thông báo = 1): badge cũ (9, 3) phải được xóa sạch.
      notifCount = 1;
      chatCount = 99;
      when(() => authBloc.state).thenReturn(stateB);
      controller.add(stateB);
      await tester.pumpAndSettle();
      expect(find.text('N:1 C:0'), findsOneWidget);
    });
  });
}
