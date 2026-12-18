import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_build_info.dart';
import '../../../../core/crypto/sha256_hasher.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/network/failure_mapper.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/app_release_info.dart';
import '../../domain/repositories/app_update_repository.dart';

/// Triển khai [AppUpdateRepository] truy vấn siêu dữ liệu phát hành qua HTTPS công khai,
/// tải tệp `.apk` chính thức kèm kiểm chứng SHA-256 streaming và kích hoạt trình cài đặt Android nội bộ.
///
/// SECURITY (`AUD-01`, `AUD-02`, `AUD-11`, `AUD-12`):
/// - Dùng [Dio] độc lập (không gắn `AuthInterceptor`), tuyệt đối không gửi JWT nhà trường ra ngoài.
/// - Bắt buộc URL khớp `/releases/download/<tagName>/`, giới hạn `<= 180 MiB`, chữ ký ZIP `PK\x03\x04`
///   và mã băm SHA-256 đã xác minh (cả lúc tải mới và lúc dùng lại cache).
/// - Mọi lỗi I/O hệ thống tệp đều quy về [StorageFailure], tuyệt đối không rò ngoại lệ thô hoặc fallback `/tmp`.
class AppUpdateRepositoryImpl extends AppUpdateRepository {
  AppUpdateRepositoryImpl({
    required PreferencesStorage preferences,
    Dio? dio,
    MethodChannel? installerChannel,
    String? fallbackCacheDirPath,
    bool? isAndroidOverride,
    List<String>? supportedAbisOverride,
    String currentVersion = defaultAppVersion,
  }) : _prefs = preferences,
       _dio = dio ?? _createReleaseDio(),
       _ownsDio = dio == null,
       _installerChannel = installerChannel ?? const MethodChannel(installerChannelName),
       _fallbackCacheDirPath = fallbackCacheDirPath,
       _isAndroidOverride = isAndroidOverride,
       _supportedAbisOverride = supportedAbisOverride,
       _currentVersion = AppReleaseInfo.normalizeVersion(currentVersion) {
    _attachPendingInstallHandler(_installerChannel, _pendingInstallController);
  }

  static const String defaultAppVersion = AppBuildInfo.appVersion;
  static const String installerChannelName = 'vn.kindexa.app/app_installer';
  static const String latestReleaseEndpoint = 'https://api.github.com/repos/danhhoa20005/kindexa/releases/latest';
  static const Duration _metadataTimeout = Duration(seconds: 8);
  static const Duration _apkReceiveTimeout = Duration(minutes: 4);
  static const int _maxRedirectHops = 4;
  static const int _maxChecksumFileBytes = 64 * 1024;
  static const List<String> _knownAbis = <String>['arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86'];

  static const Set<String> _allowedDownloadHosts = <String>{
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
    'github-releases.githubusercontent.com',
  };

  final PreferencesStorage _prefs;
  final Dio _dio;
  final bool _ownsDio;
  final MethodChannel _installerChannel;
  final String? _fallbackCacheDirPath;
  final bool? _isAndroidOverride;
  final List<String>? _supportedAbisOverride;
  final String _currentVersion;
  final StreamController<Result<ApkInstallOutcome>> _pendingInstallController =
      StreamController<Result<ApkInstallOutcome>>.broadcast();
  int _partFileSeq = 0;

  static Dio _createReleaseDio() {
    return Dio(
      BaseOptions(
        connectTimeout: _metadataTimeout,
        receiveTimeout: _metadataTimeout,
        sendTimeout: _metadataTimeout,
        responseType: ResponseType.json,
        followRedirects: false,
        headers: const {'Accept': 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28'},
      ),
    );
  }

  void dispose() {
    _detachPendingInstallHandler(_installerChannel);
    unawaited(_pendingInstallController.close());
    if (_ownsDio) {
      _dio.close(force: true);
    }
  }

  @override
  Stream<Result<ApkInstallOutcome>> get pendingInstallResults => _pendingInstallController.stream;

  @override
  bool get supportsDirectInstall => _isAndroidOverride ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  @override
  String get currentVersion => _currentVersion;

  @override
  String? get dismissedVersion => _prefs.dismissedUpdateVersion;

  @override
  DateTime? get lastAutoCheckAt => _prefs.lastUpdateAutoCheckAt;

  @override
  Future<void> dismissVersion(String version) async {
    final normalized = AppReleaseInfo.normalizeVersion(version);
    try {
      await _prefs.setDismissedUpdateVersion(normalized);
    } on Object catch (e, st) {
      RedactedLogger.log('Failed to persist dismissed update version', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> markAutoChecked(DateTime at) async {
    try {
      await _prefs.setLastUpdateAutoCheckAt(at);
    } on Object catch (e, st) {
      RedactedLogger.log('Failed to persist lastAutoCheckAt', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async {
    if (cancellation != null && cancellation.isCancelled) {
      return const Result.failure(CancelledFailure());
    }
    final cancelToken = _bindCancelToken(cancellation);
    try {
      final response = await _dio.get<Object?>(
        latestReleaseEndpoint,
        cancelToken: cancelToken,
        options: Options(headers: const {'Accept': 'application/vnd.github+json'}),
      );
      return await _parseReleasePayload(response.data, cancelToken: cancelToken);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const Result.success(null);
      }
      return Result.failure(mapDioException(e));
    } on FormatException {
      return const Result.failure(MalformedResponseFailure());
    }
  }

  @override
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async {
    if (!supportsDirectInstall) {
      return const Result.failure(ModuleUnavailableFailure());
    }
    final rawUrl = release.apkDownloadUrl?.trim() ?? '';
    if (!AppReleaseInfo.isValidOfficialApkDownloadUrl(rawUrl, expectedTag: release.tagName)) {
      return const Result.failure(ValidationFailure(code: 'INVALID_APK_URL'));
    }
    final sizeBytes = release.apkSizeBytes;
    if (sizeBytes == null || sizeBytes <= 0 || sizeBytes > AppReleaseInfo.maxApkSizeBytes) {
      return const Result.failure(ValidationFailure(code: 'APK_SIZE_EXCEEDED'));
    }
    final expectedSha256 = AppReleaseInfo.normalizeSha256(release.apkSha256);
    if (expectedSha256 == null) {
      return const Result.failure(ValidationFailure(code: 'MISSING_APK_DIGEST'));
    }
    if (cancellation?.isCancelled ?? false) {
      return const Result.failure(CancelledFailure());
    }

    File? partFile;
    try {
      final dir = await _resolveUpdateCacheDirectory();
      final safeVersion = AppReleaseInfo.normalizeVersion(release.version).replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
      final targetFile = File('${dir.path}/kindexa-v$safeVersion.apk');
      if (await _isUsableCachedApk(targetFile, expectedBytes: sizeBytes, expectedSha256: expectedSha256)) {
        onProgress?.call(sizeBytes, sizeBytes);
        return Result.success(targetFile.path);
      }

      await _pruneOldUpdateFiles(dir, keepName: targetFile.uri.pathSegments.last);
      partFile = File('${targetFile.path}.part.${++_partFileSeq}');
      final cancelToken = _bindCancelToken(cancellation);

      final streamResponse = await _openAllowlistedStream(rawUrl, cancelToken, timeout: _apkReceiveTimeout);
      final body = streamResponse.data;
      if (body == null) {
        return const Result.failure(MalformedResponseFailure());
      }
      final headerTotal = int.tryParse(streamResponse.headers.value(Headers.contentLengthHeader) ?? '') ?? -1;
      if (headerTotal > AppReleaseInfo.maxApkSizeBytes || (headerTotal > 0 && headerTotal != sizeBytes)) {
        return const Result.failure(ValidationFailure(code: 'APK_SIZE_MISMATCH'));
      }
      await _writeVerifiedStreamToFile(
        stream: body.stream,
        partFile: partFile,
        expectedTotal: sizeBytes,
        expectedSha256: expectedSha256,
        onProgress: onProgress,
        cancellation: cancellation,
      );
      if (cancellation?.isCancelled ?? false) {
        await _deleteQuietly(partFile);
        return const Result.failure(CancelledFailure());
      }
      await partFile.rename(targetFile.path);
      return Result.success(targetFile.path);
    } on FileSystemException catch (e, st) {
      if (partFile != null) await _deleteQuietly(partFile);
      RedactedLogger.log('APK filesystem error', name: 'app_update', error: e, stackTrace: st);
      return const Result.failure(StorageFailure(code: 'APK_STORAGE_IO_ERROR'));
    } on DioException catch (e) {
      if (partFile != null) await _deleteQuietly(partFile);
      return Result.failure(mapDioException(e));
    } on AppException catch (e) {
      if (partFile != null) await _deleteQuietly(partFile);
      return Result.failure(e.failure);
    } on Object catch (e, st) {
      if (partFile != null) await _deleteQuietly(partFile);
      RedactedLogger.log('APK download failed', name: 'app_update', error: e, stackTrace: st);
      return const Result.failure(UnknownFailure(code: 'APK_DOWNLOAD_FAILED'));
    }
  }

  @override
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath, {String? expectedSha256}) async {
    if (!supportsDirectInstall || filePath.trim().isEmpty) {
      return const Result.failure(ModuleUnavailableFailure());
    }
    final normalizedSha = AppReleaseInfo.normalizeSha256(expectedSha256);
    if (expectedSha256 != null && normalizedSha == null) {
      return const Result.failure(ValidationFailure(code: 'MISSING_APK_DIGEST'));
    }
    try {
      final status = await _installerChannel.invokeMethod<String>('installApk', <String, Object?>{
        'filePath': filePath.trim(),
        'expectedSha256': ?normalizedSha,
      });
      return switch (status) {
        'launched' => const Result.success(ApkInstallOutcome.launched),
        'permission_required' => const Result.success(ApkInstallOutcome.permissionRequired),
        _ => const Result.failure(UnknownFailure(code: 'INSTALLER_UNAVAILABLE')),
      };
    } on MissingPluginException {
      return const Result.failure(ModuleUnavailableFailure());
    } on PlatformException catch (e, st) {
      RedactedLogger.log('Native APK installer error: ${e.code}', name: 'app_update', error: e, stackTrace: st);
      return Result.failure(UnknownFailure(code: e.code.isEmpty ? 'INSTALL_FAILED' : e.code));
    }
  }

  @override
  Future<void> cancelPendingInstall() async {
    if (!supportsDirectInstall) return;
    try {
      await _installerChannel.invokeMethod<void>('cancelPendingInstall');
    } on MissingPluginException {
      // Kênh native không bật ở môi trường test hoặc bản Store.
    } on PlatformException catch (e, st) {
      RedactedLogger.log(
        'Failed to cancel pending native install: ${e.code}',
        name: 'app_update',
        error: e,
        stackTrace: st,
      );
    }
  }

  static CancelToken _bindCancelToken(Cancellation? cancellation) => _bindUpdateCancelToken(cancellation);

  Future<Response<ResponseBody>> _openAllowlistedStream(
    String initialUrl,
    CancelToken cancelToken, {
    required Duration timeout,
  }) async {
    var currentUri = Uri.parse(initialUrl);
    for (var hop = 0; hop <= _maxRedirectHops; hop++) {
      if (currentUri.scheme != 'https' || !_allowedDownloadHosts.contains(currentUri.host.toLowerCase())) {
        throw const AppException(MalformedResponseFailure());
      }
      final response = await _dio.getUri<ResponseBody>(
        currentUri,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          followRedirects: false,
          receiveTimeout: timeout,
          headers: const {'Accept': 'application/octet-stream'},
          validateStatus: (code) => code != null && ((code >= 200 && code < 300) || (code >= 301 && code <= 308)),
        ),
      );
      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) return response;
      unawaited(response.data?.stream.drain<void>().catchError((Object _) {}));
      final location = response.headers.value('location')?.trim() ?? '';
      if (location.isEmpty) throw const AppException(MalformedResponseFailure());
      currentUri = currentUri.resolve(location);
    }
    throw const AppException(MalformedResponseFailure());
  }

  Future<void> _writeVerifiedStreamToFile({
    required Stream<Uint8List> stream,
    required File partFile,
    required int expectedTotal,
    required String expectedSha256,
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async {
    await _deleteQuietly(partFile);
    await partFile.parent.create(recursive: true);
    final sink = partFile.openWrite();
    var received = 0;
    final headerBytes = <int>[];
    final hasher = Sha256Hasher();
    try {
      await for (final chunk in stream) {
        if (cancellation?.isCancelled ?? false) throw const AppException(CancelledFailure());
        received += chunk.length;
        if (received > AppReleaseInfo.maxApkSizeBytes || (expectedTotal > 0 && received > expectedTotal)) {
          throw const AppException(ValidationFailure(code: 'APK_SIZE_EXCEEDED'));
        }
        if (headerBytes.length < 4) {
          final needed = 4 - headerBytes.length;
          headerBytes.addAll(chunk.take(needed));
        }
        hasher.add(chunk);
        sink.add(chunk);
        onProgress?.call(received, expectedTotal);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    final validZipMagic =
        headerBytes.length == 4 &&
        headerBytes[0] == 0x50 &&
        headerBytes[1] == 0x4B &&
        headerBytes[2] == 0x03 &&
        headerBytes[3] == 0x04;
    if (!validZipMagic || received <= 0 || (expectedTotal > 0 && received != expectedTotal)) {
      throw const AppException(MalformedResponseFailure());
    }
    final actualSha256 = hasher.closeHex();
    if (actualSha256 != expectedSha256) {
      throw const AppException(ValidationFailure(code: 'APK_SHA256_MISMATCH'));
    }
  }

  Future<Directory> _resolveUpdateCacheDirectory() async {
    final overridePath = _fallbackCacheDirPath;
    if (overridePath != null && overridePath.isNotEmpty) {
      final dir = Directory(overridePath);
      await dir.create(recursive: true);
      return dir;
    }
    try {
      final nativePath = await _installerChannel.invokeMethod<String>('getUpdateCacheDir');
      if (nativePath != null && nativePath.trim().isNotEmpty) {
        final dir = Directory(nativePath.trim());
        await dir.create(recursive: true);
        return dir;
      }
    } on MissingPluginException {
      throw const AppException(StorageFailure(code: 'UPDATE_CACHE_DIR_UNAVAILABLE'));
    } on PlatformException {
      throw const AppException(StorageFailure(code: 'UPDATE_CACHE_DIR_UNAVAILABLE'));
    }
    // SECURITY (AUD-11): Tuyệt đối không fallback sang Directory.systemTemp dùng chung trên thiết bị thật.
    throw const AppException(StorageFailure(code: 'UPDATE_CACHE_DIR_UNAVAILABLE'));
  }

  Future<Result<AppReleaseInfo?>> _parseReleasePayload(Object? data, {required CancelToken cancelToken}) async {
    if (data is! Map) {
      return const Result.failure(MalformedResponseFailure());
    }
    if (data['draft'] == true || data['prerelease'] == true) {
      return const Result.success(null);
    }
    final rawTag = data['tag_name'];
    final rawUrl = data['html_url'];
    if (rawTag is! String || rawTag.trim().isEmpty || rawUrl is! String) {
      return const Result.failure(MalformedResponseFailure());
    }

    final htmlUrl = rawUrl.trim();
    if (!AppReleaseInfo.isValidOfficialReleaseUrl(htmlUrl)) {
      return const Result.failure(MalformedResponseFailure());
    }

    final tagName = rawTag.trim();
    final version = AppReleaseInfo.normalizeVersion(tagName);
    if (AppReleaseInfo.compareSemver(version, _currentVersion) == null) {
      return const Result.failure(MalformedResponseFailure());
    }

    final rawBody = data['body'];
    final releaseNotes = rawBody is String ? rawBody.trim() : '';
    final rawPublished = data['published_at'];
    final publishedAt = rawPublished is String ? DateTime.tryParse(rawPublished) : null;
    final apkAsset = await _extractVerifiedApkAsset(data['assets'], tagName: tagName, cancelToken: cancelToken);

    return Result.success(
      AppReleaseInfo(
        tagName: tagName,
        version: version,
        releaseNotes: releaseNotes,
        htmlUrl: htmlUrl,
        publishedAt: publishedAt,
        apkDownloadUrl: apkAsset?.url,
        apkFileName: apkAsset?.name,
        apkSizeBytes: apkAsset?.size,
        apkSha256: apkAsset?.sha256,
      ),
    );
  }

  Future<({String url, String name, int size, String sha256})?> _extractVerifiedApkAsset(
    Object? rawAssets, {
    required String tagName,
    required CancelToken cancelToken,
  }) async {
    if (rawAssets is! List) return null;
    final apkCandidates = <({String url, String name, int size, String? inlineDigest, bool hasInvalidDigest})>[];
    final sidecarCandidates = <({String url, String name})>[];

    for (final item in rawAssets) {
      if (item is! Map) continue;
      final rawUrl = item['browser_download_url'];
      final rawName = item['name'];
      if (rawUrl is! String || rawName is! String) continue;
      final url = rawUrl.trim();
      final name = rawName.trim();
      if (url.isEmpty || name.isEmpty) continue;

      if (name.toLowerCase().endsWith('.apk')) {
        if (!AppReleaseInfo.isValidOfficialApkDownloadUrl(url, expectedTag: tagName)) continue;
        final rawSize = item['size'];
        if (rawSize is! int || rawSize <= 0 || rawSize > AppReleaseInfo.maxApkSizeBytes) continue;
        final rawDigest = item['digest'];
        String? inlineSha;
        var invalidDigest = false;
        if (rawDigest != null) {
          if (rawDigest is String && rawDigest.trim().toLowerCase().startsWith('sha256:')) {
            inlineSha = AppReleaseInfo.normalizeSha256(rawDigest);
            if (inlineSha == null) invalidDigest = true;
          } else {
            invalidDigest = true;
          }
        }
        apkCandidates.add((
          url: url,
          name: name,
          size: rawSize,
          inlineDigest: inlineSha,
          hasInvalidDigest: invalidDigest,
        ));
      } else if (_isOfficialChecksumAsset(url: url, name: name, tagName: tagName, rawSize: item['size'])) {
        sidecarCandidates.add((url: url, name: name));
      }
    }

    final selected = await _disambiguateApkCandidate(apkCandidates);
    if (selected == null || selected.hasInvalidDigest) return null;

    var resolvedSha = selected.inlineDigest;
    if (sidecarCandidates.isNotEmpty) {
      final sidecarResult = await _resolveSidecarSha256(
        apkName: selected.name,
        sidecars: sidecarCandidates,
        cancelToken: cancelToken,
      );
      if (sidecarResult.failed) return null;
      final sidecarSha = sidecarResult.sha256;
      if (resolvedSha != null && sidecarSha != null && resolvedSha != sidecarSha) {
        // Bất đồng giữa digest của GitHub asset và tệp checksum đính kèm -> fail-closed.
        return null;
      }
      resolvedSha ??= sidecarSha;
    }

    if (resolvedSha == null) return null;
    return (url: selected.url, name: selected.name, size: selected.size, sha256: resolvedSha);
  }

  Future<({String url, String name, int size, String? inlineDigest, bool hasInvalidDigest})?> _disambiguateApkCandidate(
    List<({String url, String name, int size, String? inlineDigest, bool hasInvalidDigest})> candidates,
  ) async {
    if (candidates.isEmpty) return null;
    if (candidates.length == 1) return candidates.single;

    final deviceAbis = await _resolveSupportedAbis();
    for (final abi in deviceAbis) {
      final matches = candidates.where((c) => _extractAbiFromFileName(c.name) == abi).toList(growable: false);
      if (matches.length == 1) return matches.single;
      if (matches.length > 1) return null;
    }

    final explicitUniversal = candidates
        .where((c) => c.name.toLowerCase().contains('universal') && _extractAbiFromFileName(c.name) == null)
        .toList(growable: false);
    if (explicitUniversal.length == 1) return explicitUniversal.single;

    return null;
  }

  Future<List<String>> _resolveSupportedAbis() async {
    final override = _supportedAbisOverride;
    if (override != null) return override;
    if (!supportsDirectInstall) return const <String>[];
    try {
      final raw = await _installerChannel.invokeListMethod<String>('getSupportedAbis');
      return raw?.where((e) => e.trim().isNotEmpty).map((e) => e.trim().toLowerCase()).toList(growable: false) ??
          const <String>[];
    } on Object {
      return const <String>[];
    }
  }

  Future<({String? sha256, bool failed})> _resolveSidecarSha256({
    required String apkName,
    required List<({String url, String name})> sidecars,
    required CancelToken cancelToken,
  }) async {
    String? agreedSha;
    for (final sidecar in sidecars) {
      final lower = sidecar.name.toLowerCase();
      final isExactApkSidecar = lower == '${apkName.toLowerCase()}.sha256';
      final isManifest = lower == 'sha256sums.txt' || lower == 'sha256sums' || lower == 'checksums.txt';
      if (!isExactApkSidecar && !isManifest) continue;
      final content = await _fetchAllowlistedText(sidecar.url, cancelToken);
      if (content == null) return (sha256: null, failed: true);
      final parsed = parseSha256FromChecksumManifest(
        content,
        apkFileName: apkName,
        allowBareSingleHash: isExactApkSidecar,
      );
      if (parsed == null || (agreedSha != null && agreedSha != parsed)) {
        return (sha256: null, failed: true);
      }
      agreedSha = parsed;
    }
    return (sha256: agreedSha, failed: false);
  }

  Future<String?> _fetchAllowlistedText(String url, CancelToken cancelToken) async {
    try {
      final streamResp = await _openAllowlistedStream(url, cancelToken, timeout: _metadataTimeout);
      final body = streamResp.data;
      if (body == null) return null;
      final bytes = <int>[];
      await for (final chunk in body.stream) {
        bytes.addAll(chunk);
        if (bytes.length > _maxChecksumFileBytes) return null;
      }
      return utf8.decode(bytes, allowMalformed: false);
    } on Object {
      return null;
    }
  }

  @visibleForTesting
  static String? parseSha256FromChecksumManifest(
    String content, {
    required String apkFileName,
    bool allowBareSingleHash = false,
  }) => _parseChecksumManifest(content, apkFileName: apkFileName, allowBareSingleHash: allowBareSingleHash);
}

CancelToken _bindUpdateCancelToken(Cancellation? cancellation) {
  final cancelToken = CancelToken();
  if (cancellation != null) {
    unawaited(
      cancellation.whenCancelled.then((_) {
        if (!cancelToken.isCancelled) cancelToken.cancel('cancelled');
      }),
    );
  }
  return cancelToken;
}

Future<bool> _isUsableCachedApk(File file, {required int expectedBytes, required String expectedSha256}) async {
  try {
    if (!file.existsSync()) return false;
    final length = await file.length();
    if (length < 4 || length != expectedBytes || length > AppReleaseInfo.maxApkSizeBytes) {
      await _deleteQuietly(file);
      return false;
    }
    final head = await file.openRead(0, 4).fold<List<int>>(<int>[], (acc, b) => acc..addAll(b));
    final validMagic = head.length == 4 && head[0] == 0x50 && head[1] == 0x4B && head[2] == 0x03 && head[3] == 0x04;
    if (!validMagic) {
      await _deleteQuietly(file);
      return false;
    }
    final digest = await Sha256Hasher.hexOfStream(file.openRead());
    if (digest != expectedSha256) {
      await _deleteQuietly(file);
      return false;
    }
    return true;
  } on FileSystemException {
    await _deleteQuietly(file);
    return false;
  }
}

Future<void> _pruneOldUpdateFiles(Directory dir, {required String keepName}) async {
  if (!dir.existsSync()) return;
  await for (final entity in dir.list(followLinks: false)) {
    if (entity is File && entity.uri.pathSegments.last != keepName) {
      await _deleteQuietly(entity);
    }
  }
}

Future<void> _deleteQuietly(File file) async {
  try {
    if (file.existsSync()) await file.delete();
  } on Object {
    // Bỏ qua lỗi xóa tệp tạm.
  }
}

String? _extractAbiFromFileName(String fileName) {
  final lower = fileName.toLowerCase();
  for (final abi in AppUpdateRepositoryImpl._knownAbis) {
    if (lower.contains(abi)) return abi;
  }
  return null;
}

bool _isOfficialChecksumAsset({
  required String url,
  required String name,
  required String tagName,
  required Object? rawSize,
}) {
  if (rawSize is! int || rawSize <= 0 || rawSize > AppUpdateRepositoryImpl._maxChecksumFileBytes) return false;
  final trimmed = url.trim();
  if (!trimmed.startsWith(AppReleaseInfo.officialDownloadHttpsPrefix)) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != 'github.com' ||
      uri.userInfo.isNotEmpty ||
      uri.query.isNotEmpty ||
      uri.fragment.isNotEmpty ||
      uri.pathSegments.length != 6 ||
      uri.pathSegments[0] != 'danhhoa20005' ||
      uri.pathSegments[1] != 'kindexa' ||
      uri.pathSegments[2] != 'releases' ||
      uri.pathSegments[3] != 'download' ||
      Uri.decodeComponent(uri.pathSegments[4]).trim() != tagName) {
    return false;
  }
  final lower = name.toLowerCase();
  return lower == 'sha256sums.txt' ||
      lower == 'sha256sums' ||
      lower == 'checksums.txt' ||
      lower.endsWith('.apk.sha256');
}

String? _parseChecksumManifest(String content, {required String apkFileName, bool allowBareSingleHash = false}) {
  final lines = const LineSplitter()
      .convert(content)
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !l.startsWith('#'))
      .toList(growable: false);
  if (allowBareSingleHash && lines.length == 1) {
    final tokens = lines.single.split(RegExp(r'\s+'));
    final candidate = AppReleaseInfo.normalizeSha256(tokens.first);
    if (candidate != null && (tokens.length == 1 || _cleanManifestTarget(tokens.last) == apkFileName)) {
      return candidate;
    }
  }
  String? matched;
  for (final line in lines) {
    final match = RegExp(r'^([0-9A-Fa-f]{64})\s+\*?(.+)$').firstMatch(line);
    if (match == null) continue;
    final hash = AppReleaseInfo.normalizeSha256(match.group(1));
    final target = _cleanManifestTarget(match.group(2) ?? '');
    if (hash == null || target != apkFileName) continue;
    if (matched != null && matched != hash) return null;
    matched = hash;
  }
  return matched;
}

String _cleanManifestTarget(String raw) {
  final trimmed = raw.trim().replaceFirst(RegExp(r'^\*'), '');
  final slashIdx = trimmed.lastIndexOf('/');
  return slashIdx == -1 ? trimmed : trimmed.substring(slashIdx + 1);
}

void _attachPendingInstallHandler(MethodChannel channel, StreamController<Result<ApkInstallOutcome>> controller) {
  try {
    channel.setMethodCallHandler((call) async {
      if (call.method != 'onPendingInstallResult' || controller.isClosed) return;
      final parsed = _parsePendingInstallResult(call.arguments);
      if (parsed != null) controller.add(parsed);
    });
  } on Object {
    // Môi trường unit test thuần Dart chưa khởi tạo ServicesBinding.
  }
}

void _detachPendingInstallHandler(MethodChannel channel) {
  try {
    channel.setMethodCallHandler(null);
  } on Object {
    // Bỏ qua khi chưa có ServicesBinding.
  }
}

Result<ApkInstallOutcome>? _parsePendingInstallResult(Object? rawArgs) {
  if (rawArgs is! Map) return null;
  final status = rawArgs['status'];
  if (status == 'launched') {
    return const Result.success(ApkInstallOutcome.launched);
  }
  if (status == 'failed') {
    final rawCode = rawArgs['code'];
    final code = (rawCode is String && rawCode.trim().isNotEmpty) ? rawCode.trim() : 'INSTALL_FAILED';
    return Result.failure(UnknownFailure(code: code));
  }
  return null;
}
