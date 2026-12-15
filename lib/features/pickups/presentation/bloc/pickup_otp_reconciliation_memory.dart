/// Bộ nhớ đối soát tạm trong RAM cho các yêu cầu xác minh OTP đón hộ bị gián đoạn mạng/timeout (`R5`).
///
/// SECURITY:
/// - Chỉ lưu `challengeId` và thời điểm hết hạn `expiresAt` trong RAM để giữ cảnh báo chờ đối soát
///   khi giáo viên đóng rồi mở lại bảng trong thời hạn hiệu lực.
/// - Tuyệt đối không lưu mã OTP 6 chữ số, họ tên, số điện thoại hay bất kỳ PII nào.
/// - Tự động thu hồi khi yêu cầu hết hạn, khi đã đối soát/xác minh xong hoặc khi kết thúc phiên đăng nhập.
final class PickupOtpReconciliationMemory {
  PickupOtpReconciliationMemory._();

  static final Map<String, DateTime?> _unknownExpiryByChallengeId = {};

  static void markUnknown(String challengeId, {DateTime? expiresAt}) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty) return;
    _unknownExpiryByChallengeId[trimmed] = expiresAt?.toUtc();
  }

  static bool isUnknown(String challengeId, {DateTime? now}) {
    final trimmed = challengeId.trim();
    if (trimmed.isEmpty || !_unknownExpiryByChallengeId.containsKey(trimmed)) return false;
    final currentUtc = (now ?? DateTime.now()).toUtc();
    final expUtc = _unknownExpiryByChallengeId[trimmed];
    if (expUtc != null && !currentUtc.isBefore(expUtc)) {
      _unknownExpiryByChallengeId.remove(trimmed);
      return false;
    }
    return true;
  }

  static void clearChallenge(String? challengeId) {
    final trimmed = challengeId?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      _unknownExpiryByChallengeId.remove(trimmed);
    }
  }

  static void clear() => _unknownExpiryByChallengeId.clear();
}
