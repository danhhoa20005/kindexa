import '../../domain/entities/pickup_entities.dart';
import 'pickup_otp_reconciliation_memory.dart';

/// Bộ nhớ tạm trong RAM theo phiên đăng nhập giữ yêu cầu OTP đón hộ còn hiệu lực 10 phút (`S-19`).
///
/// SECURITY: Phân vùng chặt theo `(tenantId, userId)` của phiên hiện tại; chỉ lưu `challengeId`,
/// 4 số cuối SĐT đã che và `expiresAt` trong RAM; không lưu mã OTP hay dữ liệu nhạy cảm xuống đĩa
/// và tự xóa sạch khi xác minh xong, hết hạn, đặt lại hoặc đăng xuất (`SessionEvents`).
final class TeacherPickupOtpSessionMemory {
  TeacherPickupOtpSessionMemory._();

  static final Map<String, Map<String, ({PickupStudentSearchItem student, PickupOtpChallenge challenge})>> _byScope =
      {};

  /// Gắn hàm phân giải `(tenantId, userId)` dùng chung với [PickupOtpReconciliationMemory].
  static void configureAccountResolver(PickupOtpAccountScope? Function()? resolver) {
    PickupOtpReconciliationMemory.configureAccountResolver(resolver);
  }

  static bool _isValidUnexpired(PickupOtpChallenge challenge, DateTime current) {
    final expiresAt = challenge.expiresAt;
    if (expiresAt == null) return false;
    return current.toUtc().isBefore(expiresAt.toUtc());
  }

  static ({PickupStudentSearchItem student, PickupOtpChallenge challenge})? readUnexpired(
    String studentId, {
    DateTime? now,
    String? tenantId,
    String? userId,
  }) {
    final scopeKey = PickupOtpReconciliationMemory.resolveScopeKey(tenantId: tenantId, userId: userId);
    final scopedMap = _byScope[scopeKey];
    if (scopedMap == null) return null;
    final entry = scopedMap[studentId];
    if (entry == null) return null;
    final current = now ?? DateTime.now();
    if (!_isValidUnexpired(entry.challenge, current)) {
      scopedMap.remove(studentId);
      if (scopedMap.isEmpty) _byScope.remove(scopeKey);
      PickupOtpReconciliationMemory.clearChallenge(entry.challenge.challengeId, tenantId: tenantId, userId: userId);
      return null;
    }
    return entry;
  }

  static ({PickupStudentSearchItem student, PickupOtpChallenge challenge})? latestUnexpired({
    DateTime? now,
    String? tenantId,
    String? userId,
  }) {
    final scopeKey = PickupOtpReconciliationMemory.resolveScopeKey(tenantId: tenantId, userId: userId);
    final scopedMap = _byScope[scopeKey];
    if (scopedMap == null) return null;
    final current = now ?? DateTime.now();
    scopedMap.removeWhere((_, e) {
      final valid = _isValidUnexpired(e.challenge, current);
      if (!valid) {
        PickupOtpReconciliationMemory.clearChallenge(e.challenge.challengeId, tenantId: tenantId, userId: userId);
      }
      return !valid;
    });
    if (scopedMap.isEmpty) {
      _byScope.remove(scopeKey);
      return null;
    }
    return scopedMap.values.last;
  }

  static void save(
    PickupStudentSearchItem student,
    PickupOtpChallenge challenge, {
    DateTime? now,
    String? tenantId,
    String? userId,
  }) {
    final scopeKey = PickupOtpReconciliationMemory.resolveScopeKey(tenantId: tenantId, userId: userId);
    if (!_isValidUnexpired(challenge, now ?? DateTime.now())) {
      final scopedMap = _byScope[scopeKey];
      scopedMap?.remove(student.id);
      if (scopedMap != null && scopedMap.isEmpty) _byScope.remove(scopeKey);
      return;
    }
    final scopedMap = _byScope.putIfAbsent(scopeKey, () => {});
    scopedMap[student.id] = (student: student, challenge: challenge);
  }

  static void remove(String? studentId, {String? tenantId, String? userId}) {
    if (studentId == null) return;
    final scopeKey = PickupOtpReconciliationMemory.resolveScopeKey(tenantId: tenantId, userId: userId);
    final scopedMap = _byScope[scopeKey];
    if (scopedMap == null) return;
    final removed = scopedMap.remove(studentId);
    if (scopedMap.isEmpty) _byScope.remove(scopeKey);
    if (removed != null) {
      PickupOtpReconciliationMemory.clearChallenge(removed.challenge.challengeId, tenantId: tenantId, userId: userId);
    }
  }

  static void clearScope({required String tenantId, required String userId}) {
    _byScope.remove(PickupOtpReconciliationMemory.resolveScopeKey(tenantId: tenantId, userId: userId));
    PickupOtpReconciliationMemory.clearScope(tenantId: tenantId, userId: userId);
  }

  static void clear() {
    _byScope.clear();
    PickupOtpReconciliationMemory.clear();
  }
}
