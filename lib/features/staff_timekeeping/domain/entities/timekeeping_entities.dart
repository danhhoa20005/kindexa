import 'package:equatable/equatable.dart';

/// Ca làm việc đính kèm bản ghi chấm công.
class TimekeepingShiftInfo extends Equatable {
  const TimekeepingShiftInfo({required this.name, required this.startTime, required this.endTime});

  final String name;
  final String startTime;
  final String endTime;

  @override
  List<Object?> get props => [name, startTime, endTime];
}

/// Một bản ghi chấm công cá nhân của nhân sự (`GET /timekeeping/me`).
class TimekeepingRecord extends Equatable {
  const TimekeepingRecord({
    required this.id,
    this.workDate,
    this.checkInTime,
    this.checkOutTime,
    this.workday = 1,
    this.status = 'present',
    this.source = '',
    this.note = '',
    this.finalized = false,
    this.lateMinutes,
    this.earlyLeaveMinutes,
    this.overtimeMinutes,
    this.shift,
  });

  final String id;
  final DateTime? workDate;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final double workday;
  final String status;
  final String source;
  final String note;
  final bool finalized;
  final int? lateMinutes;
  final int? earlyLeaveMinutes;
  final int? overtimeMinutes;
  final TimekeepingShiftInfo? shift;

  @override
  List<Object?> get props => [
    id,
    workDate,
    checkInTime,
    checkOutTime,
    workday,
    status,
    source,
    note,
    finalized,
    lateMinutes,
    earlyLeaveMinutes,
    overtimeMinutes,
    shift,
  ];
}

/// Phiếu yêu cầu điều chỉnh chấm công (`MISSING_CHECK_IN | MISSING_CHECK_OUT`).
class TimekeepingCorrection extends Equatable {
  const TimekeepingCorrection({
    required this.id,
    this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    required this.reason,
    required this.status,
    this.reviewNote = '',
    this.createdAt,
    this.version = 1,
  });

  final String id;
  final DateTime? workDate;
  final String adjustmentType;
  final String requestedTime;
  final String reason;

  /// Trạng thái chữ thường chuẩn hóa từ enum backend (`pending`, `approved`, `rejected`, `cancelled`, `draft`...).
  final String status;
  final String reviewNote;
  final DateTime? createdAt;
  final int version;

  @override
  List<Object?> get props => [
    id,
    workDate,
    adjustmentType,
    requestedTime,
    reason,
    status,
    reviewNote,
    createdAt,
    version,
  ];
}

/// Đơn điều chỉnh / bù công theo máy trạng thái `/timekeeping/adjustments*` (STT 78).
class AttendanceAdjustmentItem extends Equatable {
  const AttendanceAdjustmentItem({
    required this.id,
    this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    this.requestedDayOffset = 0,
    required this.reason,
    required this.status,
    this.version = 1,
    this.reviewNote = '',
    this.cancelReason = '',
    this.submittedAt,
  });

  factory AttendanceAdjustmentItem.fromCorrection(TimekeepingCorrection item) {
    return AttendanceAdjustmentItem(
      id: item.id,
      workDate: item.workDate,
      adjustmentType: item.adjustmentType,
      requestedTime: item.requestedTime,
      reason: item.reason,
      status: item.status.trim().toUpperCase(),
      version: item.version,
      reviewNote: item.reviewNote,
      submittedAt: item.createdAt,
    );
  }

  final String id;
  final DateTime? workDate;
  final String adjustmentType;
  final String requestedTime;
  final int requestedDayOffset;
  final String reason;
  final String status;
  final int version;
  final String reviewNote;
  final String cancelReason;
  final DateTime? submittedAt;

  String get normalizedStatus => status.trim().toUpperCase();

  bool get isDraft => normalizedStatus == 'DRAFT';

  bool get isPending => normalizedStatus == 'PENDING';

  bool get canEdit => isDraft || isPending;

  bool get canSubmit => isDraft;

  bool get canCancel => isDraft || isPending;

  bool get isTerminal => const {'APPROVED', 'REJECTED', 'CANCELLED', 'EXPIRED', 'REVOKED'}.contains(normalizedStatus);

  @override
  List<Object?> get props => [
    id,
    workDate,
    adjustmentType,
    requestedTime,
    requestedDayOffset,
    reason,
    status,
    version,
    reviewNote,
    cancelReason,
    submittedAt,
  ];
}

/// Dữ liệu tổng hợp của `/timekeeping/me`.
class MyTimekeepingData extends Equatable {
  const MyTimekeepingData({this.records = const [], this.corrections = const []});

  final List<TimekeepingRecord> records;
  final List<TimekeepingCorrection> corrections;

  bool get isEmpty => records.isEmpty && corrections.isEmpty;

  @override
  List<Object?> get props => [records, corrections];
}

/// Đầu vào gửi phiếu điều chỉnh chấm công (`POST /timekeeping/corrections`).
class CorrectionRequestInput extends Equatable {
  const CorrectionRequestInput({
    required this.workDate,
    required this.adjustmentType,
    required this.requestedTime,
    required this.reason,
  });

  /// Ngày công dạng `YYYY-MM-DD`.
  final String workDate;

  /// `MISSING_CHECK_IN` hoặc `MISSING_CHECK_OUT`.
  final String adjustmentType;

  /// Giờ đề nghị dạng `HH:mm`.
  final String requestedTime;
  final String reason;

  @override
  List<Object?> get props => [workDate, adjustmentType, requestedTime, reason];
}

/// Chi tiết từng ngày công trong bảng công tháng.
class TimesheetDay extends Equatable {
  const TimesheetDay({
    required this.workDate,
    this.checkInTime,
    this.checkOutTime,
    this.workday = 1,
    this.status = 'present',
  });

  final String workDate;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final double workday;
  final String status;

  @override
  List<Object?> get props => [workDate, checkInTime, checkOutTime, workday, status];
}

/// Bảng công tháng gửi giáo viên xác nhận (`GET /hr/internal/my-timesheets`).
class MonthlyTimesheet extends Equatable {
  const MonthlyTimesheet({
    required this.id,
    required this.period,
    required this.totalWorkdays,
    required this.status,
    required this.version,
    this.days = const [],
    this.employeeNote = '',
    this.publishedAt,
    this.respondedAt,
    this.revision = 1,
  });

  final String id;
  final String period;
  final double totalWorkdays;
  final String status;

  /// Phiên bản lạc quan (`__v` từ MongoDB) — BẮT BUỘC gửi kèm khi phản hồi bảng công.
  final int version;
  final List<TimesheetDay> days;
  final String employeeNote;
  final DateTime? publishedAt;
  final DateTime? respondedAt;
  final int revision;

  @override
  List<Object?> get props => [
    id,
    period,
    totalWorkdays,
    status,
    version,
    days,
    employeeNote,
    publishedAt,
    respondedAt,
    revision,
  ];
}

/// Trang danh sách bảng công tháng.
class TimesheetPage extends Equatable {
  const TimesheetPage({required this.items, required this.page, required this.hasMore, required this.total});

  final List<MonthlyTimesheet> items;
  final int page;
  final bool hasMore;
  final int total;

  @override
  List<Object?> get props => [items, page, hasMore, total];
}

/// Bảng tổng hợp chấm công tháng cá nhân trực tiếp (`GET /timekeeping/timesheet/me`).
class PersonalMonthlyTimesheetSummary extends Equatable {
  const PersonalMonthlyTimesheetSummary({
    required this.month,
    required this.year,
    this.standardWorkDays = 26,
    this.actualPresentDays = 0,
    this.totalCong = 0,
    this.normalHours = 0,
    this.paidLeaveDays = 0,
    this.unpaidLeaveDays = 0,
    this.lateCount = 0,
    this.missingCheckoutCount = 0,
    this.days = const [],
  });

  final int month;
  final int year;
  final int standardWorkDays;
  final int actualPresentDays;
  final double totalCong;
  final double normalHours;
  final double paidLeaveDays;
  final double unpaidLeaveDays;
  final int lateCount;
  final int missingCheckoutCount;
  final List<TimesheetDay> days;

  @override
  List<Object?> get props => [
    month,
    year,
    standardWorkDays,
    actualPresentDays,
    totalCong,
    normalHours,
    paidLeaveDays,
    unpaidLeaveDays,
    lateCount,
    missingCheckoutCount,
    days,
  ];
}
