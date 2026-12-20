import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/diagnostics/redacted_error_reporter.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/platform/external_link_launcher.dart';
import 'package:school_mobile/core/widgets/safe_diagnostics_sheet.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/support_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/terms_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

void main() {
  const testChannel = MethodChannel('vn.kindexa.app/test_legal_links');
  late List<String> launchedUrls;
  late bool shouldSucceed;

  final storeConfig = AppConfig.parse(
    env: 'prod',
    channel: 'store',
    baseUrl: 'https://api.kindexa.vn/api/v1',
    isReleaseMode: true,
    enforceStoreUrls: true,
    privacyPolicyUrl: 'https://kindexa.vn/privacy',
    termsUrl: 'https://kindexa.vn/terms',
    supportUrl: 'https://kindexa.vn/support',
    accountDeletionUrl: 'https://kindexa.vn/account-deletion',
  );

  Widget wrap(Widget home, {Locale locale = const Locale('vi')}) => MaterialApp(
    locale: locale,
    theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  setUp(() {
    launchedUrls = <String>[];
    shouldSucceed = true;
    RedactedErrorReporter.instance.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(testChannel, (
      call,
    ) async {
      if (call.method == 'openExternalUrl') {
        final args = call.arguments as Map<Object?, Object?>;
        launchedUrls.add(args['url']! as String);
        return shouldSucceed;
      }
      return false;
    });
  });

  tearDown(() {
    RedactedErrorReporter.instance.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(testChannel, null);
  });

  testWidgets('PrivacyPage distinguishes account lock vs deletion and opens external HTTPS links directly', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        PrivacyPage(
          configOverride: storeConfig,
          linkLauncher: const ExternalLinkLauncher(channel: testChannel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('1. Tạm khóa'), findsOneWidget);
    expect(find.textContaining('2. Xóa tài khoản cá nhân'), findsOneWidget);

    final openPrivacyBtn = find.byKey(const ValueKey<String>('privacy.openLink.0'));
    await tester.ensureVisible(openPrivacyBtn);
    await tester.pumpAndSettle();
    await tester.tap(openPrivacyBtn);
    await tester.pumpAndSettle();

    expect(launchedUrls, ['https://kindexa.vn/privacy']);

    shouldSucceed = false;
    final openDeletionBtn = find.byKey(const ValueKey<String>('privacy.openLink.3'));
    await tester.ensureVisible(openDeletionBtn);
    await tester.pumpAndSettle();
    await tester.tap(openDeletionBtn);
    await tester.pumpAndSettle();

    expect(launchedUrls.last, 'https://kindexa.vn/account-deletion');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('TermsPage opens configured HTTPS terms link directly', (tester) async {
    await tester.pumpWidget(
      wrap(
        TermsPage(
          configOverride: storeConfig,
          linkLauncher: const ExternalLinkLauncher(channel: testChannel),
        ),
        locale: const Locale('en'),
      ),
    );
    await tester.pumpAndSettle();

    final openTermsBtn = find.byKey(const ValueKey<String>('terms.openLink.0'));
    await tester.ensureVisible(openTermsBtn);
    await tester.pumpAndSettle();
    await tester.tap(openTermsBtn);
    await tester.pumpAndSettle();

    expect(launchedUrls, ['https://kindexa.vn/terms']);
  });

  testWidgets('SupportPage opens configured HTTPS support link and launches SafeDiagnosticsSheet', (tester) async {
    await tester.pumpWidget(
      wrap(
        SupportPage(
          configOverride: storeConfig,
          linkLauncher: const ExternalLinkLauncher(channel: testChannel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final openSupportBtn = find.byKey(const ValueKey<String>('support.openLink.0'));
    await tester.ensureVisible(openSupportBtn);
    await tester.pumpAndSettle();
    await tester.tap(openSupportBtn);
    await tester.pumpAndSettle();
    expect(launchedUrls, ['https://kindexa.vn/support']);

    final diagBtn = find.byKey(const ValueKey<String>('support.openDiagnostics'));
    await tester.ensureVisible(diagBtn);
    await tester.pumpAndSettle();
    await tester.tap(diagBtn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Kindexa'), findsWidgets);
  });

  testWidgets('SafeDiagnosticsSheet displays latest RedactedErrorReporter fault when opened without explicit failure', (
    tester,
  ) async {
    RedactedErrorReporter.instance.recordFailure(
      const TimeoutFailure(isMutation: true, requestId: 'req-9988'),
      rawRoute: '/teacher/pickups/65f0c9b7e4b0a1c2d3e4f5a6',
    );

    await tester.pumpWidget(
      wrap(
        Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showSafeDiagnosticsSheet(ctx, channelOverride: 'store'),
                child: const Text('Open Diagnostics'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open Diagnostics'));
    await tester.pumpAndSettle();

    expect(find.textContaining('category: unknown_write_outcome'), findsOneWidget);
    expect(find.textContaining('code: MUTATION_TIMEOUT'), findsOneWidget);
    expect(find.textContaining('route: /teacher/pickups/:id'), findsOneWidget);
    expect(find.textContaining('request_id: req-9988'), findsOneWidget);
  });
}
