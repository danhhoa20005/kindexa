import '../../../../core/network/api_client.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/entities/principal_report_entities.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_core_remote_source.dart';
import 'principal_modules_remote_source.dart';

/// Triển khai [PrincipalOpsRepository] kết nối hai nguồn dữ liệu từ xa chuyên biệt.
class PrincipalOpsRepositoryImpl
    with
        _PrincipalDashboardFinanceRepoMixin,
        _PrincipalHrKitchenRepoMixin,
        _PrincipalOperationsRepoMixin,
        _PrincipalReportsRepoMixin
    implements PrincipalOpsRepository {
  PrincipalOpsRepositoryImpl(ApiClient client)
    : _core = PrincipalCoreRemoteSource(client),
      _modules = PrincipalModulesRemoteSource(client);

  @override
  final PrincipalCoreRemoteSource _core;

  @override
  final PrincipalModulesRemoteSource _modules;
}

/// Ủy quyền nhóm phương thức Tổng quan và Phê duyệt Tài chính.
mixin _PrincipalDashboardFinanceRepoMixin {
  PrincipalCoreRemoteSource get _core;

  Future<Result<ExecutiveSummary>> getExecutiveSummary({String? month, Cancellation? cancellation}) =>
      _core.getExecutiveSummary(month: month, cancellation: cancellation);

  Future<Result<PrincipalWorkCounts>> getPrincipalWork({Cancellation? cancellation}) =>
      _core.getPrincipalWork(cancellation: cancellation);

  Future<Result<PrincipalAlerts>> getPrincipalAlerts({Cancellation? cancellation}) =>
      _core.getPrincipalAlerts(cancellation: cancellation);

  Future<Result<EmergencyModeInfo?>> getActiveEmergencyMode({Cancellation? cancellation}) =>
      _core.getActiveEmergencyMode(cancellation: cancellation);

  Future<Result<String>> resolveEmergencyMode({required String id, required String resolutionNote}) =>
      _core.resolveEmergencyMode(id: id, resolutionNote: resolutionNote);

  Future<Result<String>> sendInternalAnnouncement({
    required String category,
    required String priority,
    required String title,
    required String message,
    required List<String> roles,
    String location = '',
    DateTime? eventAt,
    String? requestId,
  }) => _core.sendInternalAnnouncement(
    category: category,
    priority: priority,
    title: title,
    message: message,
    roles: roles,
    location: location,
    eventAt: eventAt,
    requestId: requestId,
  );

  Future<Result<List<PayrollApprovalItem>>> getPayrolls({
    required int month,
    required int year,
    Cancellation? cancellation,
  }) => _core.getPayrolls(month: month, year: year, cancellation: cancellation);

  Future<Result<String>> confirmPayroll(String id) => _core.confirmPayroll(id);

  Future<Result<String>> reopenPayroll({required String id, required String reason}) =>
      _core.reopenPayroll(id: id, reason: reason);

  Future<Result<List<OperatingExpenseApprovalItem>>> getOperatingExpenseRequests({Cancellation? cancellation}) =>
      _core.getOperatingExpenseRequests(cancellation: cancellation);

  Future<Result<String>> reviewOperatingExpense({
    required String id,
    required String decision,
    required String reviewNote,
  }) => _core.reviewOperatingExpense(id: id, decision: decision, reviewNote: reviewNote);

  Future<Result<List<RefundApprovalItem>>> getRefundRequests({Cancellation? cancellation}) =>
      _core.getRefundRequests(cancellation: cancellation);

  Future<Result<String>> reviewRefundRequest({
    required String id,
    required String decision,
    required String reviewNote,
  }) => _core.reviewRefundRequest(id: id, decision: decision, reviewNote: reviewNote);

  Future<Result<AccountingPeriodInfo>> getAccountingPeriod(String month, {Cancellation? cancellation}) =>
      _core.getAccountingPeriod(month, cancellation: cancellation);

  Future<Result<String>> closeAccountingPeriod({required String month, required String reason}) =>
      _core.closeAccountingPeriod(month: month, reason: reason);

  Future<Result<String>> reopenAccountingPeriod({required String month, required String reason}) =>
      _core.reopenAccountingPeriod(month: month, reason: reason);
}

/// Ủy quyền nhóm phương thức Phê duyệt Nhân sự, Bếp và Mua sắm.
mixin _PrincipalHrKitchenRepoMixin {
  PrincipalCoreRemoteSource get _core;

  Future<Result<List<StaffLeaveApprovalItem>>> getStaffLeaveRequests({
    String status = 'pending',
    Cancellation? cancellation,
  }) => _core.getStaffLeaveRequests(status: status, cancellation: cancellation);

  Future<Result<String>> reviewStaffLeave({required String id, required bool approved, String rejectionReason = ''}) =>
      _core.reviewStaffLeave(id: id, approved: approved, rejectionReason: rejectionReason);

  Future<Result<List<TimekeepingCorrectionItem>>> getPendingTimekeepingCorrections({Cancellation? cancellation}) =>
      _core.getPendingTimekeepingCorrections(cancellation: cancellation);

  Future<Result<String>> approveTimekeepingCorrection({
    required String id,
    required int version,
    String reviewNote = '',
  }) => _core.approveTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote);

  Future<Result<String>> rejectTimekeepingCorrection({
    required String id,
    required int version,
    required String reviewNote,
  }) => _core.rejectTimekeepingCorrection(id: id, version: version, reviewNote: reviewNote);

  Future<Result<List<WeeklyMenuApprovalItem>>> getPendingMenus({Cancellation? cancellation}) =>
      _core.getPendingMenus(cancellation: cancellation);

  Future<Result<String>> approveMenu({required String id, String note = ''}) => _core.approveMenu(id: id, note: note);

  Future<Result<String>> returnMenu({required String id, required String reason}) =>
      _core.returnMenu(id: id, reason: reason);

  Future<Result<List<KitchenRequestApprovalItem>>> getKitchenRequests({
    String status = 'pending',
    Cancellation? cancellation,
  }) => _core.getKitchenRequests(status: status, cancellation: cancellation);

  Future<Result<String>> reviewKitchenRequest({
    required String id,
    required String status,
    String approvalNotes = '',
  }) => _core.reviewKitchenRequest(id: id, status: status, approvalNotes: approvalNotes);

  Future<Result<List<ProcurementRequestApprovalItem>>> getProcurementRequests({Cancellation? cancellation}) =>
      _core.getProcurementRequests(cancellation: cancellation);

  Future<Result<String>> reviewProcurementRequest({
    required String id,
    required String status,
    String rejectionReason = '',
    int level = 2,
  }) => _core.reviewProcurementRequest(id: id, status: status, rejectionReason: rejectionReason, level: level);
}

/// Ủy quyền nhóm phương thức Điều hành Lớp, Học sinh, Phụ huynh và An ninh.
mixin _PrincipalOperationsRepoMixin {
  PrincipalModulesRemoteSource get _modules;

  Future<Result<List<PrincipalClassroom>>> getClassrooms({Cancellation? cancellation}) =>
      _modules.getClassrooms(cancellation: cancellation);

  Future<Result<String>> createClassroom({
    required String name,
    required String ageGroup,
    required int maxSize,
    required String schoolYear,
    String fullName = '',
    String campus = '',
  }) => _modules.createClassroom(
    name: name,
    ageGroup: ageGroup,
    maxSize: maxSize,
    schoolYear: schoolYear,
    fullName: fullName,
    campus: campus,
  );

  Future<Result<List<TeacherCandidate>>> getTeacherCandidates({Cancellation? cancellation}) =>
      _modules.getTeacherCandidates(cancellation: cancellation);

  Future<Result<PrincipalTeacherContinuitySummary>> getTeacherContinuity({String? date, Cancellation? cancellation}) =>
      _modules.getTeacherContinuity(date: date, cancellation: cancellation);

  Future<Result<String>> reconcileTeacherContinuity({bool autoPromoteSupport = true}) =>
      _modules.reconcileTeacherContinuity(autoPromoteSupport: autoPromoteSupport);

  Future<Result<String>> assignHomeroomTeacher({required String classroomId, String? teacherId}) =>
      _modules.assignHomeroomTeacher(classroomId: classroomId, teacherId: teacherId);

  Future<Result<List<PrincipalStudent>>> getStudents({
    String? classroomId,
    String? search,
    Cancellation? cancellation,
  }) => _modules.getStudents(classroomId: classroomId, search: search, cancellation: cancellation);

  Future<Result<String>> changeStudentStatus({required String studentId, required String status, String reason = ''}) =>
      _modules.changeStudentStatus(studentId: studentId, status: status, reason: reason);

  Future<Result<String>> transferStudent({
    required String studentId,
    required String toClassroomId,
    required String reason,
    String? idempotencyKey,
  }) => _modules.transferStudent(
    studentId: studentId,
    toClassroomId: toClassroomId,
    reason: reason,
    idempotencyKey: idempotencyKey,
  );

  Future<Result<List<StudentLeaveItem>>> getStudentLeaveRequests({String? status, Cancellation? cancellation}) =>
      _modules.getStudentLeaveRequests(status: status, cancellation: cancellation);

  Future<Result<String>> reviewStudentLeave({required String id, required String decision, String reviewNote = ''}) =>
      _modules.reviewStudentLeave(id: id, decision: decision, reviewNote: reviewNote);

  Future<Result<List<ParentFeedbackItem>>> getParentFeedback({String? status, Cancellation? cancellation}) =>
      _modules.getParentFeedback(status: status, cancellation: cancellation);

  Future<Result<String>> respondParentFeedback({
    required String id,
    required String response,
    String status = 'responded',
  }) => _modules.respondParentFeedback(id: id, response: response, status: status);

  Future<Result<List<ProfileChangeRequestItem>>> getProfileChangeRequests({
    String? status,
    Cancellation? cancellation,
  }) => _modules.getProfileChangeRequests(status: status, cancellation: cancellation);

  Future<Result<String>> reviewProfileChangeRequest({
    required String id,
    required String decision,
    String reviewNote = '',
  }) => _modules.reviewProfileChangeRequest(id: id, decision: decision, reviewNote: reviewNote);

  Future<Result<GuardLiveDashboard>> getGuardDashboard({Cancellation? cancellation}) =>
      _modules.getGuardDashboard(cancellation: cancellation);

  Future<Result<List<SecurityIncidentItem>>> getSecurityIncidents({Cancellation? cancellation}) =>
      _modules.getSecurityIncidents(cancellation: cancellation);

  Future<Result<String>> acknowledgeIncident(String id) => _modules.acknowledgeIncident(id);

  Future<Result<String>> closeIncident({required String id, required String resolutionNote}) =>
      _modules.closeIncident(id: id, resolutionNote: resolutionNote);
}

/// Ủy quyền nhóm phương thức Báo cáo trường học.
mixin _PrincipalReportsRepoMixin {
  PrincipalModulesRemoteSource get _modules;

  Future<Result<AccountingSummaryReport>> getAccountingSummary(String month, {Cancellation? cancellation}) =>
      _modules.getAccountingSummary(month, cancellation: cancellation);

  Future<Result<FinancePeriodReport>> getFinanceReport(String period, {Cancellation? cancellation}) =>
      _modules.getFinanceReport(period, cancellation: cancellation);

  Future<Result<ClassQualityReport>> getClassQualityReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) => _modules.getClassQualityReport(startDate: startDate, endDate: endDate, cancellation: cancellation);

  Future<Result<GuardSummaryReport>> getGuardReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) => _modules.getGuardReport(startDate: startDate, endDate: endDate, cancellation: cancellation);

  Future<Result<List<HrAuditEntry>>> getHrAudit({
    required String fromDate,
    required String toDate,
    Cancellation? cancellation,
  }) => _modules.getHrAudit(fromDate: fromDate, toDate: toDate, cancellation: cancellation);

  Future<Result<AbsenceReport>> getAbsenceReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) => _modules.getAbsenceReport(startDate: startDate, endDate: endDate, cancellation: cancellation);

  Future<Result<DailyServingsReport>> getDailyServings(String date, {Cancellation? cancellation}) =>
      _modules.getDailyServings(date, cancellation: cancellation);
}
