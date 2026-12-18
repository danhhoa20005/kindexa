/// Danh tính phiên tối thiểu `(tenantId, userId)` để cô lập bộ nhớ OTP trong RAM giữa các tài khoản/trường.
typedef PickupOtpAccountScope = ({String tenantId, String userId});

/// Bộ nhớ đối soát tạm trong RAM cho các yêu cầu xác minh OTP đón hộ bị gián đoạn mạng/timeout (`R5`).
///
/// SECURITY:
/// - Phân vùng chặt theo `(tenantId, userId)` của phiên hiện tại và xóa sạch khi đăng xuất (`SessionEvents`).
/// - Chỉ lưu `challengeId` và thời điểm hết hạn `expiresAt` trong RAM để giữ cảnh báo chờ đối soát
///   khi giáo viên đóng rồi mở lại bảng trong thời hạn hiệu lực.
/// - Tuyệt đối không lưu mã OTP 6 chữ số, họ tên, số điện thoại hay bất kỳ PII nào.
/// - Tự động thu hồi khi yêu cầu hết hạn, khi đã đối soát/xác minh xong hoặc khi kết thúc phiên đăng nhập.
final class PickupOtpReconciliationMemory {
  PickupOtpReconciliationMemory._();

  static const String _unscopedKey = '__default__';

  static final Map<String, Map<String, ({DateTime? expiresAt, String? studentId})>> _byScope = {};
  static PickupOtpAccountScope? Function()? _accountResolver;

  /// Gắn hàm phân giải `(tenantId, userId)` từ tầng phiên đăng nhập hiện tại.
  static void configureAccountResolver(PickupOtpAccountScope? Function()? resolver) {
    _accountResolver = resolver;
  }

  /// Trả về khóa phân vùng bộ nhớ theo `(tenantId, userId)` hiện hành.
  static String resolveScopeKey({String? tenantId, String? userId}) {
    if (tenantId != null || userId != null) {
      final t = (tenantId ?? '').trim();
      final u = (userId ?? '').trim();
      if (t.isNotEmpty || u.isNotEmpty) return '$t::$u';
    }
    final resolved = _accountResolver?.call();
    if (resolved != null) {
      final t = resolved.tenantId.trim();
      final u = resolved.userId.trim();
      if (t.isNotEmpty || u.isNotEmpty) return '$t::$u';
    }
    return _unscopedKey;
  }

  static void markUnknown(
    String challengeId, {
    DateTime? expiresAt,
    String? studentId,
    String? tenantId,
    String? userId,
  }) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty) return;
    final cleanStudentId = studentId?.trim();
    final scopeKey = resolveScopeKey(tenantId: tenantId, userId: userId);
    final entries = _byScope.putIfAbsent(scopeKey, () => {});
    entries[trimmed] = (
      expiresAt: expiresAt?.toUtc(),
      studentId: (cleanStudentId == null || cleanStudentId.isEmpty) ? null : cleanStudentId,
    );
  }

  static bool isUnknown(String challengeId, {DateTime? now, String? tenantId, String? userId}) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty) return false;
    final scopeKey = resolveScopeKey(tenantId: tenantId, userId: userId);
    final entries = _byScope[scopeKey];
    if (entries == null || !entries.containsKey(trimmed)) return false;
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final expUtc = entries[trimmed]?.expiresAt;
    if (expUtc != null && !currentUtc.isBefore(expUtc)) {
      entries.remove(trimmed);
      if (entries.isEmpty) _byScope.remove(scopeKey);
      return false;
    }
    return true;
  }

  static void clearChallenge(String? challengeId, {String? tenantId, String? userId}) {
    final trimmed = challengeId?.trim();
    if (trimmed == null || trimmed.isEmpty) return;
    final scopeKey = resolveScopeKey(tenantId: tenantId, userId: userId);
    final entries = _byScope[scopeKey];
    if (entries == null) return;
    entries.remove(trimmed);
    if (entries.isEmpty) _byScope.remove(scopeKey);
  }

  /// Chỉ xóa các yêu cầu đối soát thuộc danh sách học sinh của lớp vừa tải tươi
  /// (hoặc các bản ghi không gắn `studentId`), giữ nguyên đối soát đang chờ ở lớp khác.
  static void clearForRosterStudents(Set<String> rosterStudentIds, {String? tenantId, String? userId}) {
    final scopeKey = resolveScopeKey(tenantId: tenantId, userId: userId);
    final entries = _byScope[scopeKey];
    if (entries == null) return;
    entries.removeWhere((_, entry) => entry.studentId == null || rosterStudentIds.contains(entry.studentId));
    if (entries.isEmpty) _byScope.remove(scopeKey);
  }

  static void clearScope({required String tenantId, required String userId}) {
    _byScope.remove(resolveScopeKey(tenantId: tenantId, userId: userId));
  }

  static void clear() => _byScope.clear();
}
