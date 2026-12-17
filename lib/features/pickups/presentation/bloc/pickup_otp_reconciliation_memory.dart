/// Bộ nhớ đối soát tạm trong RAM cho các yêu cầu xác minh OTP đón hộ bị gián đoạn mạng/timeout (`R5`).
///
/// SECURITY:
/// - Chỉ lưu `challengeId` và thời điểm hết hạn `expiresAt` trong RAM để giữ cảnh báo chờ đối soát
///   khi giáo viên đóng rồi mở lại bảng trong thời hạn hiệu lực.
/// - Tuyệt đối không lưu mã OTP 6 chữ số, họ tên, số điện thoại hay bất kỳ PII nào.
/// - Tự động thu hồi khi yêu cầu hết hạn, khi đã đối soát/xác minh xong hoặc khi kết thúc phiên đăng nhập.
final class PickupOtpReconciliationMemory {
  PickupOtpReconciliationMemory._();

  static final Map<String, ({DateTime? expiresAt, String? studentId})> _entriesByChallengeId = {};

  static void markUnknown(String challengeId, {DateTime? expiresAt, String? studentId}) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty) return;
    final cleanStudentId = studentId?.trim();
    _entriesByChallengeId[trimmed] = (
      expiresAt: expiresAt?.toUtc(),
      studentId: (cleanStudentId == null || cleanStudentId.isEmpty) ? null : cleanStudentId,
    );
  }

  static bool isUnknown(String challengeId, {DateTime? now}) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty || !_entriesByChallengeId.containsKey(trimmed)) return false;
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final expUtc = _entriesByChallengeId[trimmed]?.expiresAt;
    if (expUtc != null && !currentUtc.isBefore(expUtc)) {
      _entriesByChallengeId.remove(trimmed);
      return false;
    }
    return true;
  }

  static void clearChallenge(String? challengeId) {
    final trimmed = challengeId?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      _entriesByChallengeId.remove(trimmed);
    }
  }

  /// Chỉ xóa các yêu cầu đối soát thuộc danh sách học sinh của lớp vừa tải tươi
  /// (hoặc các bản ghi không gắn `studentId`), giữ nguyên đối soát đang chờ ở lớp khác.
  static void clearForRosterStudents(Set<String> rosterStudentIds) {
    _entriesByChallengeId.removeWhere(
      (_, entry) => entry.studentId == null || rosterStudentIds.contains(entry.studentId),
    );
  }

  static void clear() => _entriesByChallengeId.clear();
}
