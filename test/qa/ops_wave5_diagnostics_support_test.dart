import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/diagnostics/safe_diagnostics.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/localization/l10n.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

void main() {
  group('OPS-11 Safe Diagnostics, Log Redaction & Bilingual Error Taxonomy', () {
    test('OPS-NEW-014b: RedactedLogger & SafeDiagnosticSummary scrub ObjectId, UUID, JWT, FID, OTP & child PII', () {
      const fakeJwt = 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ1MTIzIn0.sig_secret_token_value';
      const dirtyLog =
          'GET https://chaosin3d.io.vn/api/v1/students/65f1a2b3c4d5e6f7a8b9c0d1?token=$fakeJwt&fid=fcm_install_99 '
          'uuid=550e8400-e29b-41d4-a716-446655440000 phone=0912345678 email=parent@school.vn mã OTP: 482910';
      final redacted = RedactedLogger.redact(dirtyLog);

      expect(redacted, isNot(contains('65f1a2b3c4d5e6f7a8b9c0d1')));
      expect(redacted, isNot(contains('550e8400-e29b-41d4-a716-446655440000')));
      expect(redacted, isNot(contains(fakeJwt)));
      expect(redacted, isNot(contains('fcm_install_99')));
      expect(redacted, isNot(contains('0912345678')));
      expect(redacted, isNot(contains('parent@school.vn')));
      expect(redacted, isNot(contains('482910')));

      final summary = SafeDiagnosticSummary.fromContext(
        failure: const ServerFailure(
          message: 'Bé Nguyễn Văn An (stu_998877) lỗi học phí 4.500.000đ',
          code: 'INVOICE_SYNC_ERR',
          requestId: 'req-20261208-xyz9',
        ),
        rawRoute: '/parent/tuition/65f1a2b3c4d5e6f7a8b9c0d1/student/550e8400-e29b-41d4-a716-446655440000?otp=482910',
        channel: 'store',
        platformOverride: TargetPlatform.android,
      );
      final report = summary.formatReport();

      expect(summary.routePattern, '/parent/tuition/:id/student/:id');
      expect(report, contains('version: 0.3.3+11'));
      expect(report, contains('category: server_unavailable'));
      expect(report, contains('code: INVOICE_SYNC_ERR'));
      expect(report, contains('route: /parent/tuition/:id/student/:id'));
      expect(report, contains('request_id: req-20261208-xyz9'));
      expect(report, isNot(contains('Nguyễn Văn An')));
      expect(report, isNot(contains('4.500.000')));
      expect(report, isNot(contains('65f1a2b3c4d5e6f7a8b9c0d1')));
      expect(report, isNot(contains('482910')));
    });

    test('All 8 OPS-11 error categories resolve to non-empty VI and EN localized messages', () async {
      final vi = await AppLocalizations.delegate.load(const Locale('vi'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));

      const samples = <Failure>[
        NetworkFailure(),
        MaintenanceFailure(code: 'MAINTENANCE_MODE'),
        UnauthorizedFailure(code: 'SESSION_REVOKED'),
        ForbiddenFailure(code: 'FORBIDDEN'),
        ValidationFailure(code: 'INVALID_INPUT'),
        ModuleUnavailableFailure(code: 'MODULE_OFF'),
        TimeoutFailure(isMutation: true),
        VersionIncompatibleFailure(code: 'CLIENT_UPDATE_REQUIRED'),
      ];

      final categories = samples.map(SafeDiagnosticSummary.classifyFailure).toSet();
      expect(categories.length, 8);

      for (final f in samples) {
        final viMsg = failureMessage(vi, f, preferServerMessage: false);
        final enMsg = failureMessage(en, f, preferServerMessage: false);
        expect(viMsg.trim(), isNotEmpty);
        expect(enMsg.trim(), isNotEmpty);
        expect(viMsg, isNot(equals(enMsg)));
      }
    });

    testWidgets('AppErrorState exposes preview-before-copy Safe Diagnostics at 320dp @ 200%', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 720), textScaler: TextScaler.linear(2.0)),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: AppErrorState(
                  failure: ServerFailure(code: 'ERR_502', requestId: 'req-778899'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final openBtn = find.byKey(const ValueKey<String>('errorState.openDiagnostics'));
      expect(openBtn, findsOneWidget);
      await tester.ensureVisible(openBtn);
      await tester.tap(openBtn);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey<String>('diagnostics.preview')), findsOneWidget);
      expect(find.textContaining('req-778899'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('diagnostics.copy')), findsOneWidget);
    });

    testWidgets('AccountPage Security & Support exposes preview-before-copy Safe Diagnostics without leaking PII', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final settingsBloc = _MockSettingsBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(
              id: '65f1a2b3c4d5e6f7a8b9c0d1',
              username: '0912345678',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Phụ Huynh Bé An',
            ),
            tenant: Tenant(id: '65f1a2b3c4d5e6f7a8b9c0d2', code: 'KINDEXA', name: 'Kindexa', status: 'active'),
          ),
        ),
      );
      when(() => settingsBloc.state).thenReturn(const SettingsState());

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(body: AccountPage()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final legalHeader = find.text('Support & legal');
      await tester.scrollUntilVisible(legalHeader, 200);
      await tester.ensureVisible(legalHeader);
      await tester.pumpAndSettle();
      await tester.tap(legalHeader);
      await tester.pumpAndSettle();

      final diagRow = find.byKey(const ValueKey<String>('account.openDiagnostics'));
      await tester.scrollUntilVisible(diagRow, 200);
      await tester.ensureVisible(diagRow);
      await tester.pumpAndSettle();
      expect(diagRow, findsOneWidget);
      await tester.tap(diagRow);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey<String>('diagnostics.preview')), findsOneWidget);
      expect(find.textContaining('route: /parent/account'), findsOneWidget);
      expect(find.textContaining('0912345678'), findsNothing);
      expect(find.textContaining('65f1a2b3c4d5e6f7a8b9c0d1'), findsNothing);
    });
  });
}
