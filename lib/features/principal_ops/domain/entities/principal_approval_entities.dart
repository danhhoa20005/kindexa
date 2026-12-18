import 'package:equatable/equatable.dart';

export 'principal_hr_kitchen_approval_entities.dart';

/// Phiếu lương chờ Hiệu trưởng xác nhận hoặc đã xác nhận có thể mở lại (`GET /hr/payroll`).
class PayrollApprovalItem extends Equatable {
  const PayrollApprovalItem({
    required this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.departmentName,
    required this.payrollRole,
    required this.month,
    required this.year,
    required this.grossSalary,
    required this.netSalary,
    required this.status,
    this.employeeUserId = '',
    this.actualWorkDays = 0,
    this.standardWorkDays = 26,
  });

  final String id;
  final String employeeCode;
  final String employeeName;
  final String departmentName;
  final String payrollRole;
  final int month;
  final int year;
  final int grossSalary;
  final int netSalary;
  final String status;
  final String employeeUserId;
  final num actualWorkDays;
  final int standardWorkDays;

  String get formattedActualWorkDays {
    final asDouble = actualWorkDays.toDouble();
    if (asDouble == asDouble.roundToDouble()) return '${asDouble.round()}';
    return asDouble.toStringAsFixed(1);
  }

  /// Chặn tự duyệt phiếu lương của chính mình (khớp ràng buộc 403 trên server).
  bool isOwnPayroll({required String currentUserId, String currentEmployeeCode = ''}) {
    if (employeeUserId.isNotEmpty && currentUserId.isNotEmpty && employeeUserId == currentUserId) {
      return true;
    }
    if (employeeCode.isNotEmpty &&
        currentEmployeeCode.isNotEmpty &&
        employeeCode.toUpperCase() == currentEmployeeCode.toUpperCase()) {
      return true;
    }
    return false;
  }

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    employeeName,
    departmentName,
    payrollRole,
    month,
    year,
    grossSalary,
    netSalary,
    status,
    employeeUserId,
    actualWorkDays,
    standardWorkDays,
  ];
}

/// Đề nghị chi vận hành (`GET /finance/operating-expense-requests`).
class OperatingExpenseApprovalItem extends Equatable {
  const OperatingExpenseApprovalItem({
    required this.id,
    required this.category,
    required this.payee,
    required this.description,
    required this.amount,
    required this.status,
    required this.requestedById,
    required this.requestedByName,
    this.createdAt,
  });

  final String id;
  final String category;
  final String payee;
  final String description;
  final int amount;
  final String status;
  final String requestedById;
  final String requestedByName;
  final DateTime? createdAt;

  bool isSelfRequested(String currentUserId) =>
      requestedById.isNotEmpty && currentUserId.isNotEmpty && requestedById == currentUserId;

  @override
  List<Object?> get props => [
    id,
    category,
    payee,
    description,
    amount,
    status,
    requestedById,
    requestedByName,
    createdAt,
  ];
}

/// Yêu cầu hoàn học phí / tiền ăn (`GET /finance/refund-requests`).
class RefundApprovalItem extends Equatable {
  const RefundApprovalItem({
    required this.id,
    required this.invoiceId,
    required this.studentName,
    required this.className,
    required this.period,
    required this.amount,
    required this.reason,
    required this.status,
    required this.requestedById,
    required this.requestedByName,
    this.createdAt,
  });

  final String id;
  final String invoiceId;
  final String studentName;
  final String className;
  final String period;
  final int amount;
  final String reason;
  final String status;
  final String requestedById;
  final String requestedByName;
  final DateTime? createdAt;

  bool isSelfRequested(String currentUserId) =>
      requestedById.isNotEmpty && currentUserId.isNotEmpty && requestedById == currentUserId;

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    studentName,
    className,
    period,
    amount,
    reason,
    status,
    requestedById,
    requestedByName,
    createdAt,
  ];
}

/// Trạng thái khóa/mở kỳ kế toán tháng (`GET /finance/accounting-period/:month`).
class AccountingPeriodInfo extends Equatable {
  const AccountingPeriodInfo({
    required this.month,
    required this.status,
    this.revision = 0,
    this.sourceChanged = false,
    this.lastActionReason = '',
    this.lastActorName = '',
  });

  final String month;
  final String status;
  final int revision;
  final bool sourceChanged;
  final String lastActionReason;
  final String lastActorName;

  bool get isOpen => status == 'open';
  bool get isClosed => status == 'closed';
  bool get isUnknown => !isOpen && !isClosed;

  @override
  List<Object?> get props => [month, status, revision, sourceChanged, lastActionReason, lastActorName];
}
