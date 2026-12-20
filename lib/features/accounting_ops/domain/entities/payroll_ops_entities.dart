import 'package:equatable/equatable.dart';

/// Bản ghi bảng lương nhân sự cho Kế toán đối soát và chi trả (`GET /hr/payroll`).
class PayrollRecord extends Equatable {
  const PayrollRecord({
    required this.id,
    required this.employeeId,
    required this.employeeCode,
    required this.employeeName,
    this.departmentName = '',
    this.position = '',
    this.payrollRole = '',
    required this.month,
    required this.year,
    required this.baseSalary,
    required this.standardWorkDays,
    required this.actualWorkDays,
    required this.paidLeaveDays,
    required this.unpaidLeaveDays,
    required this.overtimeMinutes,
    required this.overtimePay,
    required this.positionAllowance,
    required this.lunchAllowance,
    required this.otherAllowance,
    required this.insuranceDeduction,
    required this.advancePayment,
    required this.otherDeduction,
    required this.insuranceConfirmed,
    this.insuranceBasisNote = '',
    required this.deductionShortfall,
    required this.grossSalary,
    required this.netSalary,
    required this.status,
    this.paidAt,
    this.paymentMethod = '',
    this.paymentReference = '',
    this.note = '',
  });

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
  final int overtimeMinutes;
  final int overtimePay;
  final int positionAllowance;
  final int lunchAllowance;
  final int otherAllowance;
  final int insuranceDeduction;
  final int advancePayment;
  final int otherDeduction;
  final bool insuranceConfirmed;
  final String insuranceBasisNote;
  final int deductionShortfall;
  final int grossSalary;
  final int netSalary;
  final String status;
  final DateTime? paidAt;
  final String paymentMethod;
  final String paymentReference;
  final String note;

  /// Theo `hrController.js`: chỉ bảng lương `draft` được điều chỉnh phụ cấp/khấu trừ và chuyển `reviewed`.
  bool get canEditAdjustments => status == 'draft';

  /// Chuyển `draft → reviewed` (chờ Hiệu trưởng xác nhận).
  bool get canMarkReviewed => status == 'draft';

  /// Chi trả `confirmed → paid` sau khi Hiệu trưởng đã xác nhận.
  bool get canMarkPaid => status == 'confirmed';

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
    overtimeMinutes,
    overtimePay,
    positionAllowance,
    lunchAllowance,
    otherAllowance,
    insuranceDeduction,
    advancePayment,
    otherDeduction,
    insuranceConfirmed,
    insuranceBasisNote,
    deductionShortfall,
    grossSalary,
    netSalary,
    status,
    paidAt,
    paymentMethod,
    paymentReference,
    note,
  ];
}

/// Tổng hợp bảng lương theo tháng (`GET /hr/payroll?month=&year=`).
class PayrollMonthSummary extends Equatable {
  const PayrollMonthSummary({
    required this.payrolls,
    required this.totalEmployees,
    required this.totalNet,
    this.salaryReviewCount = 0,
  });

  final List<PayrollRecord> payrolls;
  final int totalEmployees;
  final int totalNet;
  final int salaryReviewCount;

  @override
  List<Object?> get props => [payrolls, totalEmployees, totalNet, salaryReviewCount];
}

/// Định mức lương hợp đồng của một nhân sự dành riêng cho Kế toán (`GET /timekeeping/payroll-salary-configs`).
class AccountantSalaryConfigEntry extends Equatable {
  const AccountantSalaryConfigEntry({
    required this.employeeId,
    required this.employeeCode,
    required this.fullName,
    this.position = '',
    this.departmentName = '',
    this.campus = '',
    this.baseSalary = 0,
    this.positionAllowance = 0,
    this.lunchAllowance = 0,
    this.standardWorkDays = 26,
  });

  final String employeeId;
  final String employeeCode;
  final String fullName;
  final String position;
  final String departmentName;
  final String campus;
  final int baseSalary;
  final int positionAllowance;
  final int lunchAllowance;
  final int standardWorkDays;

  @override
  List<Object?> get props => [
    employeeId,
    employeeCode,
    fullName,
    position,
    departmentName,
    campus,
    baseSalary,
    positionAllowance,
    lunchAllowance,
    standardWorkDays,
  ];
}
