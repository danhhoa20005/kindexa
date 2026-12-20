import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/guard_dashboard_entities.dart';
import '../entities/guard_gate_entities.dart';
import '../entities/guard_logs_entities.dart';
import '../entities/guard_params.dart';

/// Hợp đồng truy cập dữ liệu phân hệ Bảo vệ cổng & An ninh (`guard_ops`).
///
/// SECURITY:
/// - Không bao giờ cung cấp hàm ghi nhận `departure` qua `/guard/gate-events`.
/// - Không bao giờ cung cấp hàm đóng sự cố (`closed`) hoặc kết thúc chế độ khẩn cấp
///   (`resolve` -> 403 đối với `guard`).
/// - Không bao giờ gọi `GET /classrooms` hay `GET /students` (403 đối với `guard`).
abstract interface class GuardOpsRepository {
  // ── Dashboard, Emergency Mode & Live Biometric Scans ────────────────────────
  Future<Result<GuardEmergencyMode?>> getEmergencyMode({Cancellation? cancellation});

  Future<Result<GuardEmergencyMode>> activateEmergencyMode(ActivateGuardEmergencyParams params);

  Future<Result<GuardEmergencyMode?>> resolveEmergencyMode({
    required String emergencyId,
    required String resolutionNote,
  });

  Future<Result<GuardDashboardSummary>> getDashboard({required String dateKey, Cancellation? cancellation});

  Future<Result<List<GuardLiveScanEvent>>> getLiveScanEvents({int limit = 12, Cancellation? cancellation});

  // ── Gate Arrivals, Pickup Roster, QR & OTP ──────────────────────────────────
  Future<Result<List<GuardClassroom>>> getPickupClassrooms({Cancellation? cancellation});

  Future<Result<GuardPickupRoster>> getPickupRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  });

  Future<Result<List<GuardPickupRecord>>> getScheduledPickups({
    required String pickupDate,
    String? classroomId,
    Cancellation? cancellation,
  });

  Future<Result<GuardPickupRecord>> confirmPickup(ConfirmGuardPickupParams params);

  Future<Result<GuardPickupRecord>> directHandover(GuardDirectHandoverParams params);

  Future<Result<GuardPickupRecord>> undoHandover({required String pickupId, required String reason});

  Future<Result<List<GuardStudentSummary>>> searchGuardStudents({
    String search = '',
    int page = 1,
    Cancellation? cancellation,
  });

  Future<Result<List<GuardGateEvent>>> getGateEvents({required String dateKey, Cancellation? cancellation});

  /// Ghi nhận bé đến cổng — CỐ ĐỊNH `direction: 'arrival'` (guard không được gửi `departure`).
  Future<Result<GuardGateEvent>> recordStudentArrival({
    required String studentId,
    String method = 'manual',
    String note = '',
  });

  Future<Result<GuardQrResolveResult>> resolveQrCode(String code);

  Future<Result<GuardPickupOtpChallenge>> requestPickupOtp(GuardRequestOtpParams params);

  Future<Result<GuardPickupRecord>> verifyPickupOtp({required String challengeId, required String otp});

  // ── Visitors & Supplier Deliveries ──────────────────────────────────────────
  Future<Result<List<GuardVisitor>>> getVisitors({required String dateKey, Cancellation? cancellation});

  Future<Result<GuardVisitor>> createVisitor(CreateGuardVisitorParams params);

  Future<Result<GuardVisitor>> checkoutVisitor(String visitorId);

  Future<Result<List<GuardExpectedOrder>>> getExpectedOrders({Cancellation? cancellation});

  Future<Result<List<GuardSupplierDelivery>>> getDeliveries({required String dateKey, Cancellation? cancellation});

  Future<Result<GuardSupplierDelivery>> createDelivery(CreateGuardDeliveryParams params);

  Future<Result<GuardSupplierDelivery>> checkoutDelivery(String deliveryId);

  // ── Security Incidents & Shift Handovers ────────────────────────────────────
  Future<Result<List<GuardIncident>>> getIncidents({String? status, Cancellation? cancellation});

  Future<Result<GuardIncident>> createIncident(CreateGuardIncidentParams params);

  /// Bảo vệ chỉ được cập nhật trạng thái sự cố sang [GuardIncidentUpdateStatus.inProgress]
  /// hoặc [GuardIncidentUpdateStatus.handedOver] (tuyệt đối không có `'closed'`).
  Future<Result<GuardIncident>> updateIncidentStatus({
    required String incidentId,
    required GuardIncidentUpdateStatus status,
    String resolutionNote = '',
  });

  Future<Result<List<GuardShiftHandover>>> getHandovers({required String dateKey, Cancellation? cancellation});

  Future<Result<List<GuardReceiver>>> getReceivers({Cancellation? cancellation});

  Future<Result<GuardShiftHandover>> createHandover(CreateGuardHandoverParams params);

  Future<Result<GuardShiftHandover>> acceptHandover({required String handoverId, String acceptanceNote = ''});
}
