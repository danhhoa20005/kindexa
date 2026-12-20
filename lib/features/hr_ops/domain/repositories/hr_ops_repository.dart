import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/hr_attendance_entities.dart';
import '../entities/hr_directory_entities.dart';
import '../entities/hr_payroll_comms_entities.dart';
import '../entities/hr_staffing_entities.dart';

/// Hợp đồng kho dữ liệu nghiệp vụ Nhân sự, Phân công, Chấm công, Sinh trắc học & Lương.
///
/// SECURITY:
/// - Không bao giờ gọi `DELETE /hr/employees/:id` (backend khóa 409); cho nghỉ việc
///   luôn dùng `PUT /hr/employees/:id` với `{status: 'resigned'}`.
/// - Chuyển lớp học sinh (`POST /students/:id/transfer`) bắt buộc gửi header `Idempotency-Key`.
/// - Tuân thủ phân tách quyền HR (không chỉnh sửa `admin`/`principal`, không gửi
///   `directive` hay `high`/`urgent`, không duyệt nghỉ phép/bổ sung công/lương).
abstract interface class HrOpsRepository {
  // ── 1. Hồ sơ nhân sự & Tài khoản nội bộ ────────────────────────────────────
  Future<Result<List<HrDepartment>>> getDepartments({Cancellation? cancellation});
  Future<Result<List<HrEmployee>>> getEmployees({
    String? status,
    String? departmentId,
    String? search,
    Cancellation? cancellation,
  });
  Future<Result<HrEmployee>> createEmployee(EmployeeDraftInput input);
  Future<Result<HrEmployee>> updateEmployee(String employeeId, EmployeeDraftInput input);
  Future<Result<HrEmployee>> resignEmployee(String employeeId, {String reason = ''});
  Future<Result<List<EmployeeHistoryEntry>>> getEmployeeHistory(String employeeId, {Cancellation? cancellation});

  Future<Result<List<InternalAccount>>> getInternalAccounts({
    String? search,
    String? role,
    String? status,
    Cancellation? cancellation,
  });
  Future<Result<StaffAccountSyncResult>> syncStaffAccounts();
  Future<Result<InternalAccount>> createInternalAccount(InternalAccountCreateInput input);
  Future<Result<InternalAccount>> updateInternalAccount(String accountId, InternalAccountUpdateInput input);
  Future<Result<InternalAccount>> updateInternalAccountRole(
    String accountId, {
    required String role,
    required String position,
    bool releaseClassroomAssignments = false,
  });
  Future<Result<InternalAccount>> deactivateInternalAccount(String accountId);

  // ── 2. Phân công nhân sự & Chuyển lớp học sinh ─────────────────────────────
  Future<Result<StaffingOverview>> getStaffing({required String date, Cancellation? cancellation});
  Future<Result<List<ClassroomOption>>> getClassrooms({Cancellation? cancellation});
  Future<Result<List<TeacherCandidate>>> getTeacherCandidates({Cancellation? cancellation});
  Future<Result<void>> assignHomeroomTeacher(String classroomId, {String? teacherId});
  Future<Result<void>> assignClassroomStaff(
    String classroomId, {
    String? homeroomTeacherId,
    List<String> supportTeacherIds = const [],
    int requiredTeachers = 1,
    List<int> teachingWeekdays = const [1, 2, 3, 4, 5],
  });
  Future<Result<void>> createShift({
    required String employeeId,
    required String name,
    required String startTime,
    required String endTime,
    required List<int> weekdays,
    required String validFrom,
    required String validUntil,
  });
  Future<Result<void>> cancelShift(String shiftId);
  Future<Result<void>> createReplacement({
    required String date,
    required String kind,
    required String absentEmployeeId,
    required String replacementEmployeeId,
    String? classroomId,
    String? shiftId,
    String note = '',
  });
  Future<Result<void>> cancelReplacement(String replacementId);
  Future<Result<List<HrStudentItem>>> searchStudents({String? search, String? classroomId, Cancellation? cancellation});
  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(String studentId, {Cancellation? cancellation});
  Future<Result<void>> transferStudent(
    String studentId, {
    required String toClassroomId,
    required String reason,
    String? effectiveDate,
    String? idempotencyKey,
  });
  Future<Result<HrTeacherContinuityReport>> getTeacherContinuity({required String date, Cancellation? cancellation});
  Future<Result<String>> reconcileTeacherContinuity({String? classroomId, bool autoPromoteSupport = false});
  Future<Result<String>> updateStudentAttendanceCard(String studentId, {required String attendanceCardId});

  // ── 3. Chấm công, Nghỉ phép (chỉ xem) & Sinh trắc học ──────────────────────
  Future<Result<DailyTimekeepingReport>> getDailyTimekeeping(String date, {Cancellation? cancellation});
  Future<Result<List<PendingCorrectionItem>>> getPendingCorrections({Cancellation? cancellation});
  Future<Result<List<LiveScanEvent>>> getLiveScanEvents({int limit = 15, Cancellation? cancellation});
  Future<Result<LeaveOverviewReport>> getLeaveOverview({
    required int year,
    required String date,
    Cancellation? cancellation,
  });
  Future<Result<List<HrLeaveRequestItem>>> getLeaveRequests({int? year, Cancellation? cancellation});
  Future<Result<BiometricOverview>> getBiometricOverview({Cancellation? cancellation});
  Future<Result<List<BiometricDevice>>> getBiometricDevices({Cancellation? cancellation});
  Future<Result<List<UnmappedScanEvent>>> getUnmappedEvents({Cancellation? cancellation});
  Future<Result<List<DevicePersonMapping>>> getDevicePersonMappings(String deviceId, {Cancellation? cancellation});
  Future<Result<DevicePersonMapping>> upsertDevicePersonMapping(
    String deviceId, {
    required String externalPersonId,
    required String subjectType,
    required String subjectId,
    String displayName = '',
    String note = '',
  });
  Future<Result<void>> deleteDevicePersonMapping(String deviceId, String mappingId);

  // ── 4. Bảng công tháng, Thông báo nội bộ & Kiểm toán HR ─────────────────────
  Future<Result<HrMonthlyTimesheetSummaryReport>> getMonthlyTimesheetReport({
    required int month,
    required int year,
    Cancellation? cancellation,
  });
  Future<Result<HrPayrollReport>> getPayroll({required int month, required int year, Cancellation? cancellation});
  Future<Result<HrPayrollGenerateResult>> generateDraftPayroll({required int month, required int year});
  Future<Result<HrInternalOverview>> getInternalOverview({Cancellation? cancellation});
  Future<Result<String>> sendInternalAnnouncement(InternalAnnouncementInput input);
  Future<Result<String>> publishMonthlyTimesheet({required String employeeId, required String period});
  Future<Result<List<HrAuditCategoryOption>>> getAuditOptions({Cancellation? cancellation});
  Future<Result<HrAuditPage>> getAuditLogs({String? category, int page = 1, Cancellation? cancellation});
}
