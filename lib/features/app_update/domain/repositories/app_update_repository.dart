import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/app_release_info.dart';

typedef ApkDownloadProgressCallback = void Function(int receivedBytes, int totalBytes);

/// Hợp đồng kiểm tra bản phát hành mới, tải gói `.apk` chính thức và kích hoạt trình cài đặt Android.
abstract class AppUpdateRepository {
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation});

  String get currentVersion;

  String? get dismissedVersion;

  Future<void> dismissVersion(String version);

  DateTime? get lastAutoCheckAt;

  Future<void> markAutoChecked(DateTime at);

  /// `true` trên thiết bị Android khi kênh tự cập nhật nội bộ được bật.
  bool get supportsDirectInstall => false;

  /// Tải tệp `.apk` của [release] về thư mục đệm riêng của ứng dụng kèm kiểm tra chữ ký ZIP, kích thước và SHA-256.
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async => const Result.failure(ModuleUnavailableFailure());

  /// Mở trình cài đặt gói hệ thống của Android cho tệp [filePath] đã tải xong (kèm xác thực [expectedSha256] ở tầng native).
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath, {String? expectedSha256}) async =>
      const Result.failure(ModuleUnavailableFailure());

  /// Xóa yêu cầu cài đặt đang chờ quyền (`pendingInstallRequest`) ở tầng native khi người dùng hủy hoặc đăng xuất.
  Future<void> cancelPendingInstall() async {}

  /// Luồng kết quả tự xác minh và mở trình cài đặt từ `MainActivity.onResume` sau khi cấp quyền hệ thống.
  Stream<Result<ApkInstallOutcome>> get pendingInstallResults => const Stream<Result<ApkInstallOutcome>>.empty();
}
