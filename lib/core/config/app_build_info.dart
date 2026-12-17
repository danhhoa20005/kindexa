/// Nguồn sự thật phiên bản và định danh bản dựng ứng dụng dùng chung toàn hệ thống (`OPS-05`).
///
/// Mặc định đồng bộ tuyệt đối với trường `version:` trong `pubspec.yaml` (`0.3.2+10`) và được
/// kiểm chứng tự động bởi `tools/verify_version_provenance.py` trong cổng chất lượng & CI phát hành.
abstract final class AppBuildInfo {
  static const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: '0.3.2');
  static const int buildNumber = int.fromEnvironment('APP_BUILD_NUMBER', defaultValue: 10);
  static const String fullVersion = '$appVersion+$buildNumber';
  static const String displayVersion = 'v$appVersion';

  static const String _rawGitSha = String.fromEnvironment('APP_GIT_SHA');
  static final RegExp _hexShaPattern = RegExp(r'^[0-9a-fA-F]{7,40}$');

  /// Trả về mã commit Git (7–40 ký tự hex viết thường) hoặc chuỗi rỗng nếu chưa truyền / không hợp lệ.
  /// SECURITY: Chỉ chấp nhận ký tự thập lục phân thuần túy để ngăn chèn URL/bí mật qua `--dart-define`.
  static String sanitizeGitSha(String raw) {
    final trimmed = raw.trim();
    if (!_hexShaPattern.hasMatch(trimmed)) return '';
    return trimmed.toLowerCase();
  }

  static String get gitSha => sanitizeGitSha(_rawGitSha);

  static String get shortGitSha {
    final clean = gitSha;
    if (clean.isEmpty) return 'local';
    return clean.length > 8 ? clean.substring(0, 8) : clean;
  }
}
