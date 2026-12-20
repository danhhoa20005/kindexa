import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

export 'hr_internal_audit_entities.dart';

/// Kỳ tháng/năm của bảng lương & bảng công HR.
class HrPayrollMonth extends Equatable {
  const HrPayrollMonth({required this.year, required this.month});

  factory HrPayrollMonth.fromDate(DateTime date) => HrPayrollMonth(year: date.year, month: date.month);

  final int year;
  final int month;

  String get periodKey => '$year-${month.toString().padLeft(2, '0')}';
  String get displayLabel => PureL10n.pHrPayrollMonthLabel(month.toString().padLeft(2, '0'), year);

  HrPayrollMonth previous() =>
      month == 1 ? HrPayrollMonth(year: year - 1, month: 12) : HrPayrollMonth(year: year, month: month - 1);

  HrPayrollMonth next() =>
      month == 12 ? HrPayrollMonth(year: year + 1, month: 1) : HrPayrollMonth(year: year, month: month + 1);

  @override
  List<Object?> get props => [year, month];
}

/// Một phiếu lương tháng trong chế độ theo dõi của HR (`GET /hr/payroll`).
class HrPayrollEntry extends Equatable {
  const HrPayrollEntry({
    required this.id,
    required this.employeeId,
    required this.employeeCode,
    required this.employeeName,
    required this.position,
    required this.payrollRole,
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.standardWorkDays,
    required this.actualWorkDays,
    required this.paidLeaveDays,
    required this.unpaidLeaveDays,
    required this.grossSalary,
    required this.netSalary,
    required this.insuranceDeduction,
    required this.status,
    this.departmentName = '',
    this.positionAllowance = 0,
    this.lunchAllowance = 0,
    this.otherAllowance = 0,
    this.overtimeMinutes = 0,
    this.overtimePay = 0,
    this.advancePayment = 0,
    this.otherDeduction = 0,
    this.insuranceConfirmed = false,
    this.insuranceBasisNote = '',
    this.deductionShortfall = 0,
    this.reviewedAt,
    this.confirmedAt,
    this.paidAt,
    this.note = '',
  });

  /// Ngưỡng cảnh báo lương tháng thấp bất thường khớp `REVIEW_MONTHLY_SALARY_BELOW` ở backend.
  static const int lowBaseSalaryThreshold = 1000000;

  final String id;
  final String employeeId;
  final String employeeCode;
  final String employeeName;
  final String departmentName;
  final String position;
  final String payrollRole;
  final int month;
  final int year;
  final int baseSalary;
  final int standardWorkDays;
  final double actualWorkDays;
  final double paidLeaveDays;
  final double unpaidLeaveDays;
  final int positionAllowance;
  final int lunchAllowance;
  final int otherAllowance;
  final int overtimeMinutes;
  final int overtimePay;
  final int grossSalary;
  final int netSalary;
  final int insuranceDeduction;
  final int advancePayment;
  final int otherDeduction;
  final bool insuranceConfirmed;
  final String insuranceBasisNote;
  final int deductionShortfall;
  final DateTime? reviewedAt;
  final DateTime? confirmedAt;
  final DateTime? paidAt;
  final String status;
  final String note;

  bool get hasLowBaseSalary => baseSalary > 0 && baseSalary < lowBaseSalaryThreshold;
  bool get hasDeductionShortfall => deductionShortfall > 0;
  bool get needsInsuranceConfirmation => !insuranceConfirmed || insuranceBasisNote.trim().isEmpty;
  bool get hasAnyException => hasLowBaseSalary || hasDeductionShortfall || needsInsuranceConfirmation;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeCode,
    employeeName,
    departmentName,
    position,
    payrollRole,
    month,
    year,
    baseSalary,
    standardWorkDays,
    actualWorkDays,
    paidLeaveDays,
    unpaidLeaveDays,
    positionAllowance,
    lunchAllowance,
    otherAllowance,
    overtimeMinutes,
    overtimePay,
    grossSalary,
    netSalary,
    insuranceDeduction,
    advancePayment,
    otherDeduction,
    insuranceConfirmed,
    insuranceBasisNote,
    deductionShortfall,
    reviewedAt,
    confirmedAt,
    paidAt,
    status,
    note,
  ];
}

/// Tổng hợp bảng lương tháng (`GET /hr/payroll?month=&year=`).
class HrPayrollReport extends Equatable {
  const HrPayrollReport({
    required this.totalEmployees,
    required this.totalNet,
    this.salaryReviewCount = 0,
    this.payrolls = const [],
  });

  final int totalEmployees;
  final int totalNet;
  final int salaryReviewCount;
  final List<HrPayrollEntry> payrolls;

  List<HrPayrollEntry> get exceptionEntries => payrolls.where((e) => e.hasAnyException).toList(growable: false);
  int get shortfallCount => payrolls.where((e) => e.hasDeductionShortfall).length;
  int get unconfirmedInsuranceCount => payrolls.where((e) => e.needsInsuranceConfirmation).length;

  @override
  List<Object?> get props => [totalEmployees, totalNet, salaryReviewCount, payrolls];
}

/// Kết quả tạo bảng lương nháp (`POST /hr/payroll/generate`).
class HrPayrollGenerateResult extends Equatable {
  const HrPayrollGenerateResult({
    required this.processedCount,
    required this.skippedCount,
    required this.unlinkedCount,
    required this.message,
  });

  final int processedCount;
  final int skippedCount;
  final int unlinkedCount;
  final String message;

  @override
  List<Object?> get props => [processedCount, skippedCount, unlinkedCount, message];
}

/// Một dòng chấm công tháng của nhân sự (`GET /timekeeping/timesheet/monthly`).
///
/// SECURITY: Bảng chấm công tháng tuyệt đối KHÔNG chứa dữ liệu tiền lương (tách quyền HR ↔ Kế toán).
class HrMonthlyTimesheetRow extends Equatable {
  const HrMonthlyTimesheetRow({
    required this.employeeId,
    required this.employeeCode,
    required this.fullName,
    required this.position,
    this.departmentName = '',
    this.campus = '',
    this.actualPresentDays = 0,
    this.normalHours = 0,
    this.overtimeHours = 0,
    this.workCong = 0,
    this.paidLeaveDays = 0,
    this.unpaidLeaveDays = 0,
    this.totalCong = 0,
    this.lateCount = 0,
    this.totalLateMinutes = 0,
    this.missingCheckoutCount = 0,
  });

  final String employeeId;
  final String employeeCode;
  final String fullName;
  final String position;
  final String departmentName;
  final String campus;
  final int actualPresentDays;
  final double normalHours;
  final double overtimeHours;
  final double workCong;
  final double paidLeaveDays;
  final double unpaidLeaveDays;
  final double totalCong;
  final int lateCount;
  final int totalLateMinutes;
  final int missingCheckoutCount;

  bool get hasAlerts => lateCount > 0 || missingCheckoutCount > 0;

  @override
  List<Object?> get props => [
    employeeId,
    employeeCode,
    fullName,
    position,
    departmentName,
    campus,
    actualPresentDays,
    normalHours,
    overtimeHours,
    workCong,
    paidLeaveDays,
    unpaidLeaveDays,
    totalCong,
    lateCount,
    totalLateMinutes,
    missingCheckoutCount,
  ];
}

/// Báo cáo tổng hợp Bảng chấm công tháng toàn trường cho HR (`GET /timekeeping/timesheet/monthly`).
class HrMonthlyTimesheetSummaryReport extends Equatable {
  const HrMonthlyTimesheetSummaryReport({
    required this.month,
    required this.year,
    this.standardWorkDays = 26,
    this.totalEmployees = 0,
    this.activeWorkers = 0,
    this.totalPresentDays = 0,
    this.totalNormalHours = 0,
    this.totalCong = 0,
    this.totalAlerts = 0,
    this.rows = const [],
  });

  final int month;
  final int year;
  final int standardWorkDays;
  final int totalEmployees;
  final int activeWorkers;
  final int totalPresentDays;
  final double totalNormalHours;
  final double totalCong;
  final int totalAlerts;
  final List<HrMonthlyTimesheetRow> rows;

  @override
  List<Object?> get props => [
    month,
    year,
    standardWorkDays,
    totalEmployees,
    activeWorkers,
    totalPresentDays,
    totalNormalHours,
    totalCong,
    totalAlerts,
    rows,
  ];
}
