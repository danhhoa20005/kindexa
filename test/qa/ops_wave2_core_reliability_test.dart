import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/bootstrap.dart';
import 'package:school_mobile/core/config/app_build_info.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/network/api_response.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemTokenStorage implements TokenStorage {
  String? _token;
  @override
  Future<void> clear() async => _token = null;
  @override
  Future<String?> readToken() async => _token;
  @override
  Future<void> writeToken(String token) async => _token = token;
}

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;
  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

void main() {
  const testConfig = AppConfig(environment: AppEnvironment.development, apiBaseUrl: 'http://127.0.0.1:5001/api/v1');

  tearDown(() async {
    await resetDependencies();
  });

  group('OPS-02 Startup Reliability, Single-Flight Retry & Safe Recovery UI', () {
    test('OPS-NEW-003: configureDependencies supports single-flight & clean retry without duplicate crash', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final f1 = configureDependencies(testConfig, tokenStorage: _MemTokenStorage(), networkInfo: _AlwaysOnline());
      final f2 = configureDependencies(testConfig, tokenStorage: _MemTokenStorage(), networkInfo: _AlwaysOnline());
      await Future.wait([f1, f2]);
      expect(sl.isRegistered<AppConfig>(), isTrue);

      // Clean retry after reset or transient re-run succeeds without ArgumentError.
      await expectLater(
        configureDependencies(testConfig, tokenStorage: _MemTokenStorage(), networkInfo: _AlwaysOnline()),
        completes,
      );
      expect(sl.isRegistered<PreferencesStorage>(), isTrue);
    });

    test(
      'BootstrapRunner fails closed on AppConfigException without retry and degrades optional hooks safely',
      () async {
        var diCalled = 0;
        final failClosedRunner = BootstrapRunner(
          configLoader: () => throw const AppConfigException('HTTP forbidden in prod'),
          dependencyInitializer: (_) async => diCalled++,
        );
        final fault = await failClosedRunner.runAttempt();
        expect(fault, isNotNull);
        expect(fault!.kind, BootstrapFaultKind.configuration);
        expect(fault.canRetry, isFalse);
        expect(diCalled, 0);

        // Optional platform channel exception MUST NOT fail startup.
        final optionalDegradedRunner = BootstrapRunner(
          configLoader: () => testConfig,
          optionalPlatformInitializer: () async => throw PlatformException(code: 'CHANNEL_UNAVAILABLE'),
          dependencyInitializer: (_) async => diCalled++,
        );
        final ok = await optionalDegradedRunner.runAttempt();
        expect(ok, isNull);
        expect(diCalled, 1);
      },
    );

    testWidgets('BootstrapRecoveryHost renders 320dp @ 200% without overflow and transitions on single-flight retry', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      var attempts = 0;
      final runner = BootstrapRunner(
        configLoader: () => testConfig,
        optionalPlatformInitializer: () async {},
        dependencyInitializer: (_) async {
          attempts++;
          if (attempts == 1) {
            throw PlatformException(code: 'PREFS_LOCKED', message: 'Disk busy at https://10.0.0.1/secret');
          }
        },
      );

      final firstFault = await runner.runAttempt();
      expect(firstFault, isNotNull);
      expect(firstFault!.canRetry, isTrue);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
          child: BootstrapRecoveryHost(
            initialFault: firstFault,
            runner: runner,
            recoveredBuilder: (_) => const MaterialApp(home: Scaffold(body: Text('RECOVERED_MAIN_APP'))),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.textContaining('10.0.0.1'), findsNothing);
      expect(find.textContaining('BOOT_STORAGE_IO'), findsOneWidget);

      final retryBtn = find.byKey(const ValueKey<String>('bootstrap.retry'));
      await tester.ensureVisible(retryBtn);
      await tester.pumpAndSettle();
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('RECOVERED_MAIN_APP'), findsOneWidget);
    });

    testWidgets('OPS-NEW-002: installGlobalErrorHandlers installs non-leaking ErrorWidget.builder', (tester) async {
      final prevBuilder = ErrorWidget.builder;
      addTearDown(() => ErrorWidget.builder = prevBuilder);
      RedactedLogger.installGlobalErrorHandlers();

      final details = FlutterErrorDetails(
        exception: Exception('Internal failure at https://10.0.0.12/api/v1 token=secret123 phone=0912345678'),
        stack: StackTrace.current,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Builder(builder: (_) => ErrorWidget.builder(details))),
        ),
      );

      expect(find.textContaining('10.0.0.12'), findsNothing);
      expect(find.textContaining('secret123'), findsNothing);
      expect(find.textContaining('0912345678'), findsNothing);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });
  });

  group('OPS-03 API Contract, Strict Safety Lists & Seeded Property Fuzzing', () {
    test('OPS-NEW-006: requireStrictDataList & StudentMapper reject corrupted allergy/picker/list records', () {
      final corruptedPayload = <String, Object?>{
        'success': true,
        'data': <Object?>[
          <String, Object?>{'_id': 'stu_1', 'fullName': 'Bé An'},
          'corrupted-allergy-row',
          null,
        ],
      };
      expect(
        () => requireStrictDataList(corruptedPayload),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      // Child medical allergy payload corrupted to non-list or non-Map/String element MUST fail closed.
      expect(
        () => StudentMapper.detail(<String, Object?>{
          '_id': 'stu_1',
          'fullName': 'Bé An',
          'allergies': <String, Object?>{'unexpected': true},
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => StudentMapper.detail(<String, Object?>{
          '_id': 'stu_1',
          'fullName': 'Bé An',
          'allergies': <Object?>[999, false],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test('OPS-NEW-004: strictInt rejects fractional doubles and _parseStrictMoney rejects overflow/fractions', () {
      final map = <String, Object?>{
        'wholeDouble': 12.0,
        'fractionalCount': 3.7,
        'hugeDouble': 1e25,
        'fractionalMoney': 15000.75,
        'overflowMoney': 1e25,
        'validMoney': '2500000',
      };
      expect(map.strictInt('wholeDouble'), 12);
      expect(map.strictInt('fractionalCount'), isNull);
      expect(map.strictInt('hugeDouble'), isNull);
      expect(map.integer('hugeDouble'), isNull); // never throws UnsupportedError on 1e25
      expect(map.requireNonNegativeMoney('validMoney'), 2500000);
      expect(
        () => map.requireMoney('fractionalMoney'),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
      expect(
        () => map.requireMoney('overflowMoney'),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test('OPS-NEW-005: PageInfo.fromJson clamps negative values and prevents infinite pagination on empty total', () {
      final contradictory = PageInfo.fromJson(const <String, Object?>{
        'page': -2,
        'limit': -20,
        'total': 0,
        'totalPages': 5,
      }, fallbackCount: 0);
      expect(contradictory.page, 1);
      expect(contradictory.limit, 0);
      expect(contradictory.total, 0);
      expect(contradictory.hasMore, isFalse);
    });

    test('Seeded deterministic fuzzing (seed=20261208, 250 cases) never crashes JsonReader or PageInfo', () {
      final rng = Random(20261208);
      Object? randomVal([int depth = 0]) {
        switch (rng.nextInt(9)) {
          case 0:
            return null;
          case 1:
            return rng.nextBool();
          case 2:
            return rng.nextInt(200000) - 100000;
          case 3:
            return (rng.nextDouble() - 0.5) * 1e26;
          case 4:
            return double.nan;
          case 5:
            return double.infinity;
          case 6:
            return 'str_${rng.nextInt(999)}';
          case 7:
            return depth > 1 ? const <Object?>[] : List<Object?>.generate(3, (_) => randomVal(depth + 1));
          default:
            return depth > 1
                ? const <String, Object?>{}
                : <String, Object?>{'_id': randomVal(depth + 1), 'v': randomVal(depth + 1)};
        }
      }

      for (var i = 0; i < 250; i++) {
        final sample = <String, Object?>{
          'page': randomVal(),
          'limit': randomVal(),
          'total': randomVal(),
          'totalPages': randomVal(),
          'money': randomVal(),
          'id': randomVal(),
          'dt': randomVal(),
        };
        final page = PageInfo.fromJson(sample, fallbackCount: rng.nextInt(20) - 5);
        expect(page.page, greaterThanOrEqualTo(1));
        expect(page.limit, greaterThanOrEqualTo(0));
        expect(page.total, greaterThanOrEqualTo(0));
        expect(page.totalPages, greaterThanOrEqualTo(1));
        // Safe optional readers never throw unexpected runtime exceptions
        sample.str('id');
        sample.id('id');
        sample.integer('page');
        sample.strictInt('page');
        sample.dateTime('dt');
        try {
          sample.requireNonNegativeMoney('money');
        } on AppException catch (e) {
          expect(e.failure, isA<MalformedResponseFailure>());
        }
      }
    });
  });

  group('OPS-04 Storage Type-Safety, Interrupted Migration & Multi-Isolate Reload', () {
    test('OPS-NEW-007: SharedPreferencesStorage survives wrong-typed legacy keys & migrates atomically', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'theme_mode': 'DARK',
        'settings.locale': 999, // corrupted type -> cleaned without wiping valid theme_mode
        'settings.haptics': 'false', // coerced to bool false
        'app_update.lastAutoCheckMs': '1700000000000', // coerced to int
        'auth.jwt': 'forbidden_legacy_token_in_prefs', // forbidden sensitive key -> purged!
        'student.cache': 'forbidden_child_pii', // forbidden sensitive key -> purged!
      });
      final prefs = await SharedPreferences.getInstance();

      // Simulate interrupted migration crashing right before commit: schemaVersion MUST remain 0.
      await expectLater(
        SharedPreferencesStorage.open(
          prefs,
          beforeCommitHook: () async => throw StateError('Simulated process kill mid-migration'),
        ),
        throwsStateError,
      );
      expect(PreferencesMigrator.readSchemaVersion(prefs), 0);

      // Re-running migration completes idempotently and commits schemaVersion = 2.
      final storage = await SharedPreferencesStorage.open(prefs);
      expect(storage.schemaVersion, PreferencesMigrator.targetSchemaVersion);
      expect(storage.themeMode, 'dark');
      expect(storage.localeCode, isNull);
      expect(storage.hapticsEnabled, isFalse);
      expect(storage.lastUpdateAutoCheckMs, 1700000000000);
      expect(prefs.containsKey('auth.jwt'), isFalse);
      expect(prefs.containsKey('student.cache'), isFalse);
      await expectLater(storage.reload(), completes);
    });
  });

  group('OPS-05 AppBuildInfo Provenance & Hex SHA Sanitization', () {
    test('OPS-NEW-009: AppBuildInfo exposes synchronized fullVersion and rejects non-hex gitSha payloads', () {
      expect(AppBuildInfo.appVersion, '0.3.3');
      expect(AppBuildInfo.buildNumber, 11);
      expect(AppBuildInfo.fullVersion, '0.3.3+11');
      expect(AppBuildInfo.displayVersion, 'v0.3.3');
      expect(
        AppBuildInfo.sanitizeGitSha('688D8591609866381B2C524E6D5AE0FEA8189BFD'),
        '688d8591609866381b2c524e6d5ae0fea8189bfd',
      );
      expect(AppBuildInfo.sanitizeGitSha('https://evil.example/leak'), isEmpty);
      expect(AppBuildInfo.sanitizeGitSha('not-a-sha!'), isEmpty);
    });
  });
}
