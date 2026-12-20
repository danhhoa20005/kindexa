import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/auth/presentation/pages/login_page.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_safety_dialog.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/support_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/terms_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChatRepo extends Mock implements ChatRepository {}

Widget _wrap({required Widget child, Locale locale = const Locale('vi')}) => MaterialApp(
  theme: AppTheme.build(RoleTheme.parent, Brightness.light),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  group('HN-007 & HN-008 Pre-login legal routes, PrivacyPage, TermsPage & Support UX', () {
    test('resolveRedirect cho phép mở /privacy, /terms và /support trước khi đăng nhập (không ép về /login)', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, AppPaths.privacy), isNull);
      expect(resolveRedirect(signedOut, AppPaths.terms), isNull);
      expect(resolveRedirect(signedOut, AppPaths.support), isNull);
      expect(resolveRedirect(signedOut, AppPaths.privacy, needsOnboarding: true), isNull);
      expect(resolveRedirect(signedOut, AppPaths.terms, needsOnboarding: true), isNull);
      expect(resolveRedirect(signedOut, AppPaths.support, needsOnboarding: true), isNull);
    });

    testWidgets('LoginPage có chân trang Quyền riêng tư, Điều khoản, Hỗ trợ điều hướng mượt trước đăng nhập', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));

      final router = GoRouter(
        initialLocation: AppPaths.login,
        routes: [
          GoRoute(path: AppPaths.login, builder: (_, _) => const LoginPage()),
          GoRoute(path: AppPaths.privacy, builder: (_, _) => const PrivacyPage()),
          GoRoute(path: AppPaths.terms, builder: (_, _) => const TermsPage()),
          GoRoute(path: AppPaths.support, builder: (_, _) => const SupportPage()),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<AuthBloc>.value(
          value: authBloc,
          child: MaterialApp.router(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quyền riêng tư'), findsOneWidget);
      expect(find.text('Điều khoản sử dụng'), findsOneWidget);
      expect(find.text('Hỗ trợ'), findsOneWidget);

      await tester.ensureVisible(find.text('Quyền riêng tư'));
      await tester.tap(find.text('Quyền riêng tư'));
      await tester.pumpAndSettle();
      expect(find.byType(PrivacyPage), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Điều khoản sử dụng'));
      await tester.tap(find.text('Điều khoản sử dụng'));
      await tester.pumpAndSettle();
      expect(find.byType(TermsPage), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Hỗ trợ'));
      await tester.tap(find.text('Hỗ trợ'));
      await tester.pumpAndSettle();
      expect(find.text('Hỗ trợ & liên hệ nhà trường'), findsOneWidget);
      await tester.tap(find.text('Mở Trung tâm hỗ trợ'));
      await tester.pumpAndSettle();
      expect(find.byType(SupportPage), findsOneWidget);
      expect(find.text('Tài khoản, mật khẩu & thu hồi thiết bị'), findsOneWidget);
    });

    testWidgets('PrivacyPage hiển thị rõ phân tách quyền dữ liệu & thông báo trung thực khi chưa cấu hình URL', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(480, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const unconfigured = AppConfig(environment: AppEnvironment.development, apiBaseUrl: 'http://localhost:3000/api');
      await tester.pumpWidget(_wrap(child: const PrivacyPage(configOverride: unconfigured)));
      await tester.pumpAndSettle();

      expect(find.text('Quyền dữ liệu & xóa tài khoản'), findsOneWidget);
      expect(find.textContaining('Hồ sơ học sinh, điểm danh và sức khỏe'), findsOneWidget);
      expect(find.textContaining('chưa được cấu hình'), findsOneWidget);

      const configured = AppConfig(
        environment: AppEnvironment.production,
        apiBaseUrl: 'https://api.kindexa.vn/api',
        privacyPolicyUrl: 'https://kindexa.vn/privacy',
        termsUrl: 'https://kindexa.vn/terms',
        supportUrl: 'https://kindexa.vn/support',
        accountDeletionUrl: 'https://kindexa.vn/account-deletion',
      );
      await tester.pumpWidget(_wrap(child: const PrivacyPage(configOverride: configured)));
      await tester.pumpAndSettle();

      expect(find.text('https://kindexa.vn/privacy'), findsOneWidget);
      expect(find.text('https://kindexa.vn/account-deletion'), findsOneWidget);
      expect(find.textContaining('chưa được cấu hình'), findsNothing);
    });

    testWidgets(
      'PrivacyPage bản EN khớp hoàn toàn ngữ nghĩa VI (có tài khoản/xóa tài khoản) & TermsPage có miễn trừ y tế',
      (tester) async {
        tester.view.physicalSize = const Size(480, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(_wrap(locale: const Locale('en'), child: const PrivacyPage()));
        await tester.pumpAndSettle();

        expect(find.text('Data rights & account deletion'), findsOneWidget);
        expect(find.textContaining('request account deletion'), findsOneWidget);

        await tester.pumpWidget(_wrap(locale: const Locale('en'), child: const TermsPage()));
        await tester.pumpAndSettle();
        expect(find.text('Terms of use'), findsOneWidget);
        expect(find.text('Non-medical disclaimer for health records'), findsOneWidget);
        expect(find.textContaining('do NOT constitute a medical device, medical diagnosis'), findsOneWidget);
        expect(find.text('Child handover safety & guardian verification'), findsOneWidget);
        expect(find.text('Tuition statements & in-person school services'), findsOneWidget);
      },
    );

    testWidgets('PrivacyPage, TermsPage và SupportPage không tràn ở 320dp @ 200% cỡ chữ', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const configured = AppConfig(
        environment: AppEnvironment.production,
        apiBaseUrl: 'https://api.kindexa.vn/api',
        privacyPolicyUrl: 'https://kindexa.vn/privacy',
        termsUrl: 'https://kindexa.vn/terms',
        supportUrl: 'https://kindexa.vn/support',
        accountDeletionUrl: 'https://kindexa.vn/account-deletion',
      );

      for (final page in const <Widget>[
        PrivacyPage(configOverride: configured),
        TermsPage(configOverride: configured),
        SupportPage(configOverride: configured),
      ]) {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
            child: _wrap(child: page),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('HN-009 Chat Archive & School Safety Dialog', () {
    test('ConversationsBloc gọi ChatRepository.setArchived thật và ẩn hội thoại chỉ sau khi server xác nhận', () async {
      final repo = _MockChatRepo();
      const conv = Conversation(
        id: 'c1',
        otherUserId: 't1',
        otherName: 'Cô Lan',
        studentId: 's1',
        studentName: 'Bé Bông',
        className: 'Lớp Mầm',
        lastMessageText: 'Chào phụ huynh',
        unreadCount: 1,
      );
      when(
        () => repo.getConversations(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(ConversationPage(items: [conv], page: 1, hasMore: false)));
      when(() => repo.setArchived('c1', archived: true)).thenAnswer((_) async => const Result.success(true));

      final bloc = ConversationsBloc(GetConversations(repo), chatRepository: repo);
      addTearDown(bloc.close);

      bloc.add(const ConversationsStarted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.items.length, 1);

      bloc.add(const ConversationArchiveRequested('c1'));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.items, isEmpty);
      expect(bloc.state.archiveSuccessTick, 1);
      verify(() => repo.setArchived('c1', archived: true)).called(1);
    });

    testWidgets('showChatSafetyDialog hiển thị hướng dẫn an toàn & kênh phản ánh chính thức (không tạo nút chặn giả)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          child: Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(onPressed: () => showChatSafetyDialog(ctx), child: const Text('OPEN_SAFETY')),
            ),
          ),
        ),
      );
      await tester.tap(find.text('OPEN_SAFETY'));
      await tester.pumpAndSettle();

      expect(find.text('An toàn khi nhắn tin'), findsOneWidget);
      expect(find.textContaining('Ban Giám hiệu'), findsOneWidget);
    });
  });
}
