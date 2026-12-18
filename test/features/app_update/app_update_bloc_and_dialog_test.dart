import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/crypto/sha256_hasher.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/lucian_copy_button.dart';
import 'package:school_mobile/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:school_mobile/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _FakeAppUpdateRepository extends AppUpdateRepository {
  _FakeAppUpdateRepository({
    this.dismissedVersion,
    this.lastAutoCheckAt,
    this.directInstallSupported = false,
    this.onDownloadApk,
    this.onLaunchInstaller,
    required this.onCheck,
  });

  @override
  String get currentVersion => '0.1.0';

  @override
  bool get supportsDirectInstall => directInstallSupported;

  final bool directInstallSupported;

  @override
  String? dismissedVersion;

  @override
  DateTime? lastAutoCheckAt;

  int checkCalls = 0;
  int downloadCalls = 0;
  int installCalls = 0;
  Future<Result<AppReleaseInfo?>> Function(Cancellation? cancellation) onCheck;
  Future<Result<String>> Function(AppReleaseInfo release, ApkDownloadProgressCallback? onProgress)? onDownloadApk;
  Future<Result<ApkInstallOutcome>> Function(String filePath)? onLaunchInstaller;

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) {
    checkCalls++;
    return onCheck(cancellation);
  }

  @override
  Future<void> dismissVersion(String version) async {
    dismissedVersion = AppReleaseInfo.normalizeVersion(version);
  }

  @override
  Future<void> markAutoChecked(DateTime at) async {
    lastAutoCheckAt = at;
  }

  @override
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) {
    downloadCalls++;
    final handler = onDownloadApk;
    if (handler != null) return handler(release, onProgress);
    return super.downloadReleaseApk(release, onProgress: onProgress, cancellation: cancellation);
  }

  @override
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath, {String? expectedSha256}) {
    installCalls++;
    final handler = onLaunchInstaller;
    if (handler != null) return handler(filePath);
    return super.launchApkInstaller(filePath, expectedSha256: expectedSha256);
  }
}

const _release020 = AppReleaseInfo(
  tagName: 'v0.2.0',
  version: '0.2.0',
  releaseNotes: '- Bổ sung đối chiếu thực đơn theo lớp\n- Tối ưu hiệu năng chuyển tài khoản',
  htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.0',
);

const _release030 = AppReleaseInfo(
  tagName: 'v0.3.0',
  version: '0.3.0',
  releaseNotes: '- Phiên bản mới 0.3.0',
  htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.3.0',
);

const _parentSession = AuthSession(
  user: AuthUser(
    id: 'p1',
    username: '0901234567',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Chị Trần Thị Ngọc',
  ),
  tenant: Tenant(id: 't1', code: 'KINDEXA-A', name: 'Mầm non Kindexa A', status: 'active'),
);

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(CancelToken());
    registerFallbackValue(Options());
    registerFallbackValue(Uri.parse('https://github.com'));
  });

  group('FR-020: AppReleaseInfo SemVer & HTTPS Release URL Validation', () {
    test('so sánh đúng SemVer major.minor.patch, tiền tố v, build metadata và pre-release', () {
      const candidate = AppReleaseInfo(
        tagName: 'v0.2.0',
        version: '0.2.0',
        releaseNotes: '',
        htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.0',
      );
      expect(candidate.isNewerThan('0.1.0'), isTrue);
      expect(candidate.isNewerThan('v0.1.9+12'), isTrue);
      expect(candidate.isNewerThan('0.2.0'), isFalse);
      expect(candidate.isNewerThan('v0.2.0+5'), isFalse);
      expect(candidate.isNewerThan('0.3.0'), isFalse);
      expect(candidate.isNewerThan('0.2.0-rc.1'), isTrue);
      expect(candidate.isNewerThan('invalid-version'), isFalse);

      expect(AppReleaseInfo.compareSemver('1.0.0', '0.9.9'), greaterThan(0));
      expect(AppReleaseInfo.compareSemver('0.1.0-beta.1', '0.1.0'), lessThan(0));
      expect(AppReleaseInfo.compareSemver('abc', '0.1.0'), isNull);
    });

    test('chỉ chấp nhận URL HTTPS thuộc kho GitHub chính thức và từ chối HTTP/domain lạ/tệp APK', () {
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl('https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.0'),
        isTrue,
      );
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl('http://github.com/danhhoa20005/kindexa/releases/tag/v0.2.0'),
        isFalse,
      );
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl('https://evil.example.com/danhhoa20005/kindexa/releases/tag/v0.2.0'),
        isFalse,
      );
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl('https://github.com/other-org/kindexa/releases/tag/v0.2.0'),
        isFalse,
      );
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl(
          'https://github.com/danhhoa20005/kindexa/../other/releases/tag/v0.2.0',
        ),
        isFalse,
      );
      expect(
        AppReleaseInfo.isValidOfficialReleaseUrl(
          'https://github.com/danhhoa20005/kindexa/releases/download/v0.2.0/app-release.apk',
        ),
        isFalse,
      );
    });
  });

  group('FR-020: AppUpdateRepositoryImpl', () {
    late SharedPreferencesStorage prefs;
    late _MockDio dio;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      dio = _MockDio();
    });

    test('parse bản phát hành hợp lệ, lưu dismissedVersion/lastAutoCheckAt và xử lý 404 an toàn', () async {
      final repo = AppUpdateRepositoryImpl(preferences: prefs, dio: dio);
      when(
        () => dio.get<Object?>(
          AppUpdateRepositoryImpl.latestReleaseEndpoint,
          cancelToken: any(named: 'cancelToken'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Object?>(
          requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
          statusCode: 200,
          data: {
            'tag_name': 'v0.2.0',
            'body': '  Cập nhật mới  ',
            'html_url': 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.0',
            'published_at': '2026-12-05T10:00:00Z',
            'draft': false,
            'prerelease': false,
          },
        ),
      );

      final ok = await repo.checkLatestRelease();
      expect(ok.isSuccess, isTrue);
      expect(ok.valueOrNull?.version, '0.2.0');
      expect(ok.valueOrNull?.releaseNotes, 'Cập nhật mới');

      final t0 = DateTime.utc(2026, 12, 5, 11);
      await repo.markAutoChecked(t0);
      await repo.dismissVersion('v0.2.0');
      expect(repo.lastAutoCheckAt, t0);
      expect(repo.dismissedVersion, '0.2.0');

      // 404 (kho chưa có release công khai) trả về Success(null), không báo lỗi giả.
      when(
        () => dio.get<Object?>(
          AppUpdateRepositoryImpl.latestReleaseEndpoint,
          cancelToken: any(named: 'cancelToken'),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
          response: Response<Object?>(
            requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
            statusCode: 404,
          ),
          type: DioExceptionType.badResponse,
        ),
      );
      final notPublishedYet = await repo.checkLatestRelease();
      expect(notPublishedYet.isSuccess, isTrue);
      expect(notPublishedYet.valueOrNull, isNull);
    });

    test('từ chối html_url ngoài kho chính thức hoặc trỏ tới tệp .apk', () async {
      final repo = AppUpdateRepositoryImpl(preferences: prefs, dio: dio);
      when(
        () => dio.get<Object?>(
          AppUpdateRepositoryImpl.latestReleaseEndpoint,
          cancelToken: any(named: 'cancelToken'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Object?>(
          requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
          statusCode: 200,
          data: {
            'tag_name': 'v0.2.0',
            'body': 'Fake link',
            'html_url': 'https://github.com/danhhoa20005/kindexa/releases/download/v0.2.0/app.apk',
          },
        ),
      );

      final res = await repo.checkLatestRelease();
      expect(res.failureOrNull, isA<MalformedResponseFailure>());
    });

    test(
      'trích xuất asset .apk hợp lệ, theo dõi redirect HTTPS allowlist, kiểm tra magic PK và gọi installer',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('hoanang_apk_test_');
        addTearDown(() async {
          if (tempDir.existsSync()) await tempDir.delete(recursive: true);
        });

        const channel = MethodChannel(AppUpdateRepositoryImpl.installerChannelName);
        String? methodCalled;
        String? installedPath;
        String nextNativeStatus = 'launched';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
          call,
        ) async {
          methodCalled = call.method;
          final args = call.arguments as Map<Object?, Object?>?;
          installedPath = args?['filePath'] as String?;
          return nextNativeStatus;
        });
        addTearDown(
          () =>
              TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
        );

        final repo = AppUpdateRepositoryImpl(
          preferences: prefs,
          dio: dio,
          fallbackCacheDirPath: tempDir.path,
          isAndroidOverride: true,
        );
        addTearDown(repo.dispose);

        const apkUrl = 'https://github.com/danhhoa20005/kindexa/releases/download/v0.2.2/kindexa-v0.2.2.apk';
        const cdnUrl = 'https://objects.githubusercontent.com/github-production-release-asset/kindexa-v0.2.2.apk';
        final validZipPayload = Uint8List.fromList(<int>[0x50, 0x4B, 0x03, 0x04, 0x01, 0x02, 0x03, 0x04]);
        final validZipSha256 = Sha256Hasher.hexOfBytes(validZipPayload);
        final checksumPayload = Uint8List.fromList(utf8.encode('$validZipSha256  kindexa-v0.2.2.apk\n'));

        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse('$apkUrl.sha256'),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: '$apkUrl.sha256'),
            statusCode: 200,
            data: ResponseBody(Stream<Uint8List>.fromIterable([checksumPayload]), 200),
          ),
        );

        when(
          () => dio.get<Object?>(
            AppUpdateRepositoryImpl.latestReleaseEndpoint,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Object?>(
            requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
            statusCode: 200,
            data: {
              'tag_name': 'v0.2.2',
              'body': 'Bản phát hành có đính kèm APK',
              'html_url': 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.2',
              'draft': false,
              'prerelease': false,
              'assets': [
                {'name': 'checksums.txt', 'browser_download_url': '$apkUrl.sha256', 'size': 64},
                {
                  'name': 'kindexa-v0.2.2.apk',
                  'browser_download_url': apkUrl,
                  'size': validZipPayload.length,
                  'digest': 'sha256:$validZipSha256',
                },
              ],
            },
          ),
        );

        final checkRes = await repo.checkLatestRelease();
        final parsedRelease = checkRes.valueOrNull!;
        expect(parsedRelease.hasDirectApk, isTrue);
        expect(parsedRelease.apkDownloadUrl, apkUrl);
        expect(parsedRelease.apkSizeBytes, validZipPayload.length);

        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse(apkUrl),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: apkUrl),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': [cdnUrl],
            }),
          ),
        );

        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse(cdnUrl),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: cdnUrl),
            statusCode: 200,
            headers: Headers.fromMap({
              Headers.contentLengthHeader: ['${validZipPayload.length}'],
            }),
            data: ResponseBody(Stream<Uint8List>.fromIterable([validZipPayload]), 200),
          ),
        );

        final progressSteps = <(int, int)>[];
        final dlRes = await repo.downloadReleaseApk(
          parsedRelease,
          onProgress: (received, total) => progressSteps.add((received, total)),
        );
        expect(dlRes.isSuccess, isTrue);
        expect(progressSteps.last, (validZipPayload.length, validZipPayload.length));
        final savedFile = File(dlRes.valueOrNull!);
        expect(savedFile.existsSync(), isTrue);

        final installRes = await repo.launchApkInstaller(savedFile.path);
        expect(installRes.valueOrNull, ApkInstallOutcome.launched);
        expect(methodCalled, 'installApk');
        expect(installedPath, savedFile.path);

        nextNativeStatus = 'permission_required';
        final permRes = await repo.launchApkInstaller(savedFile.path);
        expect(permRes.valueOrNull, ApkInstallOutcome.permissionRequired);

        // Redirect sang domain không nằm trong allowlist hoặc payload HTML giả mạo đều bị chặn.
        const untrustedRelease = AppReleaseInfo(
          tagName: 'v0.2.3',
          version: '0.2.3',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.3',
          apkDownloadUrl: 'https://github.com/danhhoa20005/kindexa/releases/download/v0.2.3/kindexa-v0.2.3.apk',
          apkSizeBytes: 128,
          apkSha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        );
        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse(untrustedRelease.apkDownloadUrl!),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: untrustedRelease.apkDownloadUrl!),
            statusCode: 302,
            headers: Headers.fromMap({
              'location': ['https://evil-cdn.example.com/payload.apk'],
            }),
          ),
        );
        final blockedRedirect = await repo.downloadReleaseApk(untrustedRelease);
        expect(blockedRedirect.failureOrNull, isA<MalformedResponseFailure>());

        // Sidecar checksums.txt bất đồng với inline digest -> fail-closed (hasDirectApk == false).
        final tamperedChecksum = Uint8List.fromList(
          utf8.encode('e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  kindexa-v0.2.2.apk\n'),
        );
        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse('$apkUrl.sha256'),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: '$apkUrl.sha256'),
            statusCode: 200,
            data: ResponseBody(Stream<Uint8List>.fromIterable([tamperedChecksum]), 200),
          ),
        );
        final conflictCheck = await repo.checkLatestRelease();
        expect(conflictCheck.valueOrNull?.hasDirectApk, isFalse);

        // Callback onPendingInstallResult từ MainActivity.onResume chuyển BLoC sang installerLaunched / failed.
        final bloc = AppUpdateBloc(repository: repo);
        addTearDown(bloc.close);
        final savedRelease = AppReleaseInfo(
          tagName: 'v0.2.2',
          version: '0.2.2',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.2',
          apkDownloadUrl: apkUrl,
          apkFileName: 'kindexa-v0.2.2.apk',
          apkSizeBytes: validZipPayload.length,
          apkSha256: validZipSha256,
        );
        nextNativeStatus = 'permission_required';
        bloc.add(AppUpdateInstallRequested(savedRelease));
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(bloc.state.installStatus, AppUpdateInstallStatus.permissionRequired);

        const codec = StandardMethodCodec();
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
          AppUpdateRepositoryImpl.installerChannelName,
          codec.encodeMethodCall(const MethodCall('onPendingInstallResult', <String, Object?>{'status': 'launched'})),
          (_) {},
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.installStatus, AppUpdateInstallStatus.installerLaunched);
      },
    );
  });

  group('FR-020: AppUpdateBloc (6h throttle, dismissed version, silent auto error & manual check)', () {
    test('giới hạn tự động kiểm tra 6 giờ/lần và tôn trọng phiên bản đã chọn Để sau', () async {
      var currentNow = DateTime.utc(2026, 12, 5, 8, 0);
      var latest = _release020;
      final repo = _FakeAppUpdateRepository(onCheck: (_) async => Result.success(latest));
      final bloc = AppUpdateBloc(repository: repo, now: () => currentNow);
      addTearDown(bloc.close);

      // Lần 1 lúc 08:00 -> phát hiện v0.2.0, autoPromptTick = 1.
      bloc.add(const AppUpdateAutoCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(repo.checkCalls, 1);
      expect(bloc.state.autoPromptTick, 1);
      expect(bloc.state.availableRelease, _release020);

      // Lần 2 lúc 10:00 (chưa đủ 6 giờ) -> bị chặn bởi throttle, không gọi mạng thêm.
      currentNow = DateTime.utc(2026, 12, 5, 10, 0);
      bloc.add(const AppUpdateAutoCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(repo.checkCalls, 1);
      expect(bloc.state.autoPromptTick, 1);

      // Người dùng chọn "Để sau" cho v0.2.0.
      bloc.add(const AppUpdateDismissed('v0.2.0'));
      await Future<void>.delayed(Duration.zero);
      expect(repo.dismissedVersion, '0.2.0');

      // Lần 3 lúc 15:00 (> 6 giờ) vẫn là v0.2.0 -> gọi mạng nhưng không bật lại hộp thoại.
      currentNow = DateTime.utc(2026, 12, 5, 15, 0);
      bloc.add(const AppUpdateAutoCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(repo.checkCalls, 2);
      expect(bloc.state.autoPromptTick, 1);

      // Lần 4 lúc 22:00 (> 6 giờ tiếp theo) có bản v0.3.0 mới hơn -> bật thông báo autoPromptTick = 2.
      latest = _release030;
      currentNow = DateTime.utc(2026, 12, 5, 22, 0);
      bloc.add(const AppUpdateAutoCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(repo.checkCalls, 3);
      expect(bloc.state.autoPromptTick, 2);
      expect(bloc.state.availableRelease, _release030);
    });

    test('tự động kiểm tra hoàn toàn im lặng khi mất mạng, còn kiểm tra thủ công vượt throttle & dismissed', () async {
      var shouldFail = true;
      var releaseToReturn = _release020;
      final repo = _FakeAppUpdateRepository(
        dismissedVersion: '0.2.0',
        lastAutoCheckAt: DateTime.utc(2026, 12, 5, 10, 0),
        onCheck: (_) async => shouldFail ? const Result.failure(NetworkFailure()) : Result.success(releaseToReturn),
      );
      final bloc = AppUpdateBloc(repository: repo, now: () => DateTime.utc(2026, 12, 5, 18, 0));
      addTearDown(bloc.close);

      // Auto check gặp lỗi mạng -> 0 thay đổi state, không làm phiền người dùng.
      bloc.add(const AppUpdateAutoCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.autoPromptTick, 0);
      expect(bloc.state.manualCheckResultTick, 0);

      // Manual check khi đang có v0.2.0 (dù trước đó đã Để sau và vừa mới check < 6h) -> vẫn mở hộp thoại!
      shouldFail = false;
      repo.lastAutoCheckAt = DateTime.utc(2026, 12, 5, 17, 55);
      bloc.add(const AppUpdateManualCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.manualStatus, AppUpdateManualStatus.updateAvailable);
      expect(bloc.state.manualCheckResultTick, 1);
      expect(bloc.state.availableRelease, _release020);

      // Manual check khi đã ở phiên bản mới nhất (v0.1.0) -> báo upToDate.
      releaseToReturn = const AppReleaseInfo(
        tagName: 'v0.1.0',
        version: '0.1.0',
        releaseNotes: '',
        htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.1.0',
      );
      bloc.add(const AppUpdateManualCheckRequested());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.manualStatus, AppUpdateManualStatus.upToDate);
      expect(bloc.state.manualCheckResultTick, 2);
      expect(bloc.state.availableRelease, isNull);
    });
  });

  group('FR-020: AppUpdateDialog & AccountPage Manual Update Flow', () {
    testWidgets('showAppUpdateDialog hiển thị đầy đủ ở 320x568 Dark 200% và xử lý Để sau / Đóng', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var remindedLater = false;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(320, 568), textScaler: TextScaler.linear(2.0), disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => showAppUpdateDialog(
                      ctx,
                      release: _release020,
                      currentVersion: 'v0.1.0',
                      onRemindLater: () => remindedLater = true,
                    ),
                    child: const Text('Mở cập nhật'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mở cập nhật'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      expect(find.text('Có phiên bản mới'), findsOneWidget);
      expect(find.text('Hiện tại: v0.1.0'), findsOneWidget);
      expect(find.text('Mới nhất: v0.2.0'), findsOneWidget);
      expect(find.textContaining('Bổ sung đối chiếu thực đơn theo lớp'), findsOneWidget);
      expect(find.text(_release020.htmlUrl), findsOneWidget);
      expect(find.byType(LucianCopyButton), findsOneWidget);

      final remindBtn = find.text('Để sau');
      await tester.ensureVisible(remindBtn);
      await tester.tap(remindBtn);
      await tester.pumpAndSettle();
      expect(remindedLater, isTrue);
      expect(find.text('Có phiên bản mới'), findsNothing);
    });

    testWidgets('AccountPage bấm Kiểm tra cập nhật báo SnackBar khi mới nhất và mở hộp thoại khi có bản mới', (
      tester,
    ) async {
      final authBloc = _MockAuthBloc();
      final settingsBloc = _MockSettingsBloc();
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
      when(() => settingsBloc.state).thenReturn(const SettingsState());

      AppReleaseInfo? nextRelease;
      final repo = _FakeAppUpdateRepository(onCheck: (_) async => Result.success(nextRelease));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<SettingsBloc>.value(value: settingsBloc),
            BlocProvider<AppUpdateBloc>(create: (_) => AppUpdateBloc(repository: repo)),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AccountPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Mở khối "Hỗ trợ & pháp lý" (mặc định đóng gọn) rồi bấm "Kiểm tra cập nhật" -> hiện SnackBar xác nhận đã mới nhất.
      final legalHeader = find.text('Hỗ trợ & pháp lý');
      await tester.scrollUntilVisible(legalHeader, 200);
      await tester.ensureVisible(legalHeader);
      await tester.pumpAndSettle();
      await tester.tap(legalHeader);
      await tester.pumpAndSettle();

      final checkRow = find.text('Kiểm tra cập nhật');
      await tester.scrollUntilVisible(checkRow, 200);
      await tester.ensureVisible(checkRow);
      await tester.pumpAndSettle();
      await tester.tap(checkRow);
      await tester.pumpAndSettle();
      expect(find.text('Bạn đang sử dụng phiên bản mới nhất (v0.1.0).'), findsOneWidget);

      // 2. Bấm lại khi server có v0.2.0 -> mở hộp thoại cập nhật và lưu Để sau.
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first)).clearSnackBars();
      nextRelease = _release020;
      await tester.tap(checkRow);
      await tester.pumpAndSettle();
      expect(find.text('Có phiên bản mới'), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(repo.dismissedVersion, '0.2.0');
    });

    testWidgets('Android có gói .apk chính thức hiển thị nút Cập nhật ngay, tiến trình tải và tự mở trình cài đặt', (
      tester,
    ) async {
      const apkRelease = AppReleaseInfo(
        tagName: 'v0.2.2',
        version: '0.2.2',
        releaseNotes: 'Tự động tải và cài đặt bản mới',
        htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.2.2',
        apkDownloadUrl: 'https://github.com/danhhoa20005/kindexa/releases/download/v0.2.2/kindexa-v0.2.2.apk',
        apkFileName: 'kindexa-v0.2.2.apk',
        apkSizeBytes: 100 * 1024 * 1024,
        apkSha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      String? launchedPath;
      final finishDownload = Completer<void>();
      final repo = _FakeAppUpdateRepository(
        directInstallSupported: true,
        onCheck: (_) async => const Result.success(apkRelease),
        onDownloadApk: (rel, onProgress) async {
          onProgress?.call(50 * 1024 * 1024, 100 * 1024 * 1024);
          await finishDownload.future;
          onProgress?.call(100 * 1024 * 1024, 100 * 1024 * 1024);
          return const Result.success('/cache/app_updates/kindexa-v0.2.2.apk');
        },
        onLaunchInstaller: (path) async {
          launchedPath = path;
          return const Result.success(ApkInstallOutcome.launched);
        },
      );
      final bloc = AppUpdateBloc(repository: repo);

      await tester.pumpWidget(
        BlocProvider<AppUpdateBloc>(
          create: (_) => bloc,
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () =>
                        showAppUpdateDialog(ctx, release: apkRelease, currentVersion: '0.2.1', updateBloc: bloc),
                    child: const Text('Mở hộp thoại'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở hộp thoại'));
      await tester.pumpAndSettle();

      expect(find.text('Cập nhật ngay'), findsOneWidget);
      await tester.tap(find.text('Cập nhật ngay'));
      await tester.pump();
      expect(find.textContaining('50%'), findsOneWidget);

      finishDownload.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(repo.downloadCalls, 1);
      expect(repo.installCalls, 1);
      expect(launchedPath, '/cache/app_updates/kindexa-v0.2.2.apk');
      expect(bloc.state.installStatus, AppUpdateInstallStatus.installerLaunched);
    });
  });
}
