import 'package:equatable/equatable.dart';

import 'hr_attendance_entities.dart';
import 'hr_payroll_comms_entities.dart';
import 'hr_staffing_entities.dart';

/// Một ngày trong lịch làm việc nhiều ngày (`GET /hr/staffing/timetable`).
class HrTimetableDay extends Equatable {
  const HrTimetableDay({
    required this.date,
    required this.weekday,
    this.classrooms = const [],
    this.duties = const [],
    this.shortages = 0,
  });

  final String date;
  final int weekday;
  final List<ClassroomStaffingItem> classrooms;
  final List<StaffShiftItem> duties;
  final int shortages;

  bool get hasShortage => shortages > 0;

  @override
  List<Object?> get props => [date, weekday, classrooms, duties, shortages];
}

/// Báo cáo lịch làm việc nhiều ngày (`GET /hr/staffing/timetable?startDate=&days=7`).
class HrTimetableReport extends Equatable {
  const HrTimetableReport({
    required this.startDate,
    required this.daysCount,
    this.dates = const [],
    this.days = const [],
  });

  final String startDate;
  final int daysCount;
  final List<String> dates;
  final List<HrTimetableDay> days;

  int get totalShortages => days.fold<int>(0, (sum, d) => sum + d.shortages);

  @override
  List<Object?> get props => [startDate, daysCount, dates, days];
}

/// Một trường dữ liệu thay đổi trong chi tiết kiểm toán HR (`before` -> `after`).
class HrAuditChangeField extends Equatable {
  const HrAuditChangeField({required this.field, required this.beforeValue, required this.afterValue});

  final String field;
  final String beforeValue;
  final String afterValue;

  @override
  List<Object?> get props => [field, beforeValue, afterValue];
}

/// Chi tiết một bản ghi nhật ký kiểm toán HR (`GET /hr/audit/:source/:id`).
class HrAuditDetail extends Equatable {
  const HrAuditDetail({
    required this.id,
    required this.source,
    required this.category,
    required this.operation,
    required this.action,
    required this.actorName,
    required this.actorRole,
    this.targetType = '',
    this.targetLabel = '',
    this.reason = '',
    this.result = '',
    this.occurredAt,
    this.changes = const [],
    this.beforeEntries = const {},
    this.afterEntries = const {},
  });

  final String id;
  final String source;
  final String category;
  final String operation;
  final String action;
  final String actorName;
  final String actorRole;
  final String targetType;
  final String targetLabel;
  final String reason;
  final String result;
  final DateTime? occurredAt;
  final List<HrAuditChangeField> changes;
  final Map<String, String> beforeEntries;
  final Map<String, String> afterEntries;

  @override
  List<Object?> get props => [
    id,
    source,
    category,
    operation,
    action,
    actorName,
    actorRole,
    targetType,
    targetLabel,
    reason,
    result,
    occurredAt,
    changes,
    beforeEntries,
    afterEntries,
  ];
}

/// Ảnh chụp vận hành trong ngày của phòng Nhân sự (`HR01`).
///
/// NOTE: Tách rõ "Đã chấm công", "Nghỉ phép" và "Chưa có dữ liệu công" —
/// tuyệt đối KHÔNG gán nhãn "Vắng mặt" khi chưa có dữ liệu chấm công.
class HrTodayOpsSnapshot extends Equatable {
  const HrTodayOpsSnapshot({
    required this.dateKey,
    required this.payrollMonth,
    this.attendanceLoaded = false,
    this.checkedInCount = 0,
    this.totalAttendanceRows = 0,
    this.missingPunchCount = 0,
    this.lateCount = 0,
    this.staffingLoaded = false,
    this.staffingOverview,
    this.leaveLoaded = false,
    this.leaveOverview,
    this.approvedLeaveTodayCount = 0,
    this.pendingLeaveCount = 0,
    this.correctionsLoaded = false,
    this.pendingCorrectionsCount = 0,
    this.timesheetLoaded = false,
    this.monthlyTimesheetReport,
    this.payrollLoaded = false,
    this.payrollReport,
    this.partialFailureLabels = const [],
  });

  final String dateKey;
  final HrPayrollMonth payrollMonth;
  final bool attendanceLoaded;
  final int checkedInCount;
  final int totalAttendanceRows;
  final int missingPunchCount;
  final int lateCount;
  final bool staffingLoaded;
  final StaffingOverview? staffingOverview;
  final bool leaveLoaded;
  final LeaveOverviewReport? leaveOverview;
  final int approvedLeaveTodayCount;
  final int pendingLeaveCount;
  final bool correctionsLoaded;
  final int pendingCorrectionsCount;
  final bool timesheetLoaded;
  final HrMonthlyTimesheetSummaryReport? monthlyTimesheetReport;
  final bool payrollLoaded;
  final HrPayrollReport? payrollReport;
  final List<String> partialFailureLabels;

  int get shortageClassroomsCount => staffingOverview?.classrooms.where((c) => c.hasShortage).length ?? 0;

  int get missingTeacherTotal => staffingOverview?.missingTeacherTotal ?? 0;

  int get uncoveredShiftsCount => staffingOverview?.uncoveredShifts ?? 0;

  int get totalShortageAlerts => missingTeacherTotal + uncoveredShiftsCount;

  int get totalPendingPrincipalCount => pendingLeaveCount + pendingCorrectionsCount;

  List<HrPayrollEntry> get payrollExceptionEntries => payrollReport?.exceptionEntries ?? const [];

  int get payrollExceptionCount {
    final ts = monthlyTimesheetReport;
    if (ts != null) return ts.totalAlerts;
    final report = payrollReport;
    if (report == null) return 0;
    final flagged = report.exceptionEntries.length;
    return flagged > report.salaryReviewCount ? flagged : report.salaryReviewCount;
  }

  bool get hasPartialFailures => partialFailureLabels.isNotEmpty;

  @override
  List<Object?> get props => [
    dateKey,
    payrollMonth,
    attendanceLoaded,
    checkedInCount,
    totalAttendanceRows,
    missingPunchCount,
    lateCount,
    staffingLoaded,
    staffingOverview,
    leaveLoaded,
    leaveOverview,
    approvedLeaveTodayCount,
    pendingLeaveCount,
    correctionsLoaded,
    pendingCorrectionsCount,
    timesheetLoaded,
    monthlyTimesheetReport,
    payrollLoaded,
    payrollReport,
    partialFailureLabels,
  ];
}
