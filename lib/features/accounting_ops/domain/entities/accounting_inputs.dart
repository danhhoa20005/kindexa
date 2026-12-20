import 'package:equatable/equatable.dart';

import 'cashbook_audit_entities.dart';
import 'tuition_schedule_refund_entities.dart';

/// Đầu vào ghi nhận thanh toán học phí (`POST /finance/payment`).
class RecordPaymentInput extends Equatable {
  const RecordPaymentInput({
    required this.invoiceId,
    required this.amount,
    required this.method,
    this.txnRef = '',
    this.note = '',
    this.idempotencyKey,
  });

  final String invoiceId;
  final int amount;
  final String method;
  final String txnRef;
  final String note;

  /// Khóa `Idempotency-Key` ghim cố định cho 1 phiên mở modal ghi thu (tái sử dụng khi retry).
  final String? idempotencyKey;

  @override
  List<Object?> get props => [invoiceId, amount, method, txnRef, note, idempotencyKey];
}

/// Đầu vào điều chỉnh miễn giảm / phụ thu hóa đơn (`POST /finance/tuition/:id/adjustments`).
class InvoiceAdjustmentInput extends Equatable {
  const InvoiceAdjustmentInput({
    required this.invoiceId,
    required this.type,
    required this.amount,
    required this.reason,
  });

  final String invoiceId;
  final String type;
  final int amount;
  final String reason;

  @override
  List<Object?> get props => [invoiceId, type, amount, reason];
}

/// Đầu vào lưu biểu phí mẫu theo kỳ/lớp (`PUT /finance/fee-schedules`).
class FeeScheduleInput extends Equatable {
  const FeeScheduleInput({
    this.classroomId,
    required this.period,
    required this.tuitionBase,
    required this.mealFee,
    required this.busFee,
    required this.extraFee,
    this.additionalItems = const [],
    required this.discount,
    required this.dueDateKey,
    this.note = '',
  });

  final String? classroomId;
  final String period;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<FeeItemLine> additionalItems;
  final int discount;
  final String dueDateKey;
  final String note;

  @override
  List<Object?> get props => [
    classroomId,
    period,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
    dueDateKey,
    note,
  ];
}

/// Đầu vào xem trước / lập hóa đơn hàng loạt theo lớp (`POST /finance/tuition/bulk*`).
class BulkTuitionInput extends Equatable {
  const BulkTuitionInput({
    this.classroomId,
    this.applyToAll = false,
    required this.period,
    required this.tuitionBase,
    required this.mealFee,
    required this.busFee,
    required this.extraFee,
    required this.discount,
    required this.dueDateKey,
    this.note = '',
    this.deductPriorMeal = true,
  });

  final String? classroomId;
  final bool applyToAll;
  final String period;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final int discount;
  final String dueDateKey;
  final String note;
  final bool deductPriorMeal;

  @override
  List<Object?> get props => [
    classroomId,
    applyToAll,
    period,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    discount,
    dueDateKey,
    note,
    deductPriorMeal,
  ];
}

/// Đầu vào tạo yêu cầu hoàn học phí (`POST /finance/refund-requests`).
class CreateRefundInput extends Equatable {
  const CreateRefundInput({required this.invoiceId, required this.amount, required this.reason});

  final String invoiceId;
  final int amount;
  final String reason;

  @override
  List<Object?> get props => [invoiceId, amount, reason];
}

/// Đầu vào chi trả yêu cầu hoàn học phí đã duyệt (`POST /finance/refund-requests/:id/pay`).
class PayRefundInput extends Equatable {
  const PayRefundInput({
    required this.refundId,
    required this.paidDate,
    required this.method,
    required this.documentNumber,
    this.transactionRef = '',
    this.idempotencyKey,
  });

  final String refundId;
  final String paidDate;
  final String method;
  final String documentNumber;
  final String transactionRef;

  /// Khóa `Idempotency-Key` ghim cố định cho 1 phiên mở modal chi trả hoàn học phí.
  final String? idempotencyKey;

  @override
  List<Object?> get props => [refundId, paidDate, method, documentNumber, transactionRef, idempotencyKey];
}

/// Đầu vào ghi nhận chi mua sắm (`POST /finance/expenses`).
class RecordPurchaseExpenseInput extends Equatable {
  const RecordPurchaseExpenseInput({
    required this.orderId,
    required this.amount,
    required this.paidAt,
    required this.method,
    required this.documentNumber,
    this.transactionRef = '',
    this.note = '',
    this.idempotencyKey,
  });

  final String orderId;
  final int amount;
  final String paidAt;
  final String method;
  final String documentNumber;
  final String transactionRef;
  final String note;

  /// Khóa `Idempotency-Key` ghim cố định cho 1 phiên mở modal chi tiền (tránh tạo mới khi retry).
  final String? idempotencyKey;

  @override
  List<Object?> get props => [orderId, amount, paidAt, method, documentNumber, transactionRef, note, idempotencyKey];
}

/// Đầu vào tạo đề xuất chi vận hành (`POST /finance/operating-expense-requests`).
class CreateOperatingRequestInput extends Equatable {
  const CreateOperatingRequestInput({
    required this.category,
    required this.payee,
    required this.description,
    required this.amount,
    this.idempotencyKey,
  });

  final String category;
  final String payee;
  final String description;
  final int amount;

  /// Khóa `Idempotency-Key` ghim cố định cho 1 phiên mở modal đề xuất chi vận hành.
  final String? idempotencyKey;

  @override
  List<Object?> get props => [category, payee, description, amount, idempotencyKey];
}

/// Đầu vào ghi nhận chi vận hành đã duyệt (`POST /finance/operating-expenses`).
class RecordOperatingExpenseInput extends Equatable {
  const RecordOperatingExpenseInput({
    required this.requestId,
    required this.paidAt,
    required this.method,
    required this.documentNumber,
    this.transactionRef = '',
    this.note = '',
    this.idempotencyKey,
  });

  final String requestId;
  final String paidAt;
  final String method;
  final String documentNumber;
  final String transactionRef;
  final String note;

  /// Khóa `Idempotency-Key` ghim cố định cho 1 phiên mở modal giải ngân vận hành.
  final String? idempotencyKey;

  @override
  List<Object?> get props => [requestId, paidAt, method, documentNumber, transactionRef, note, idempotencyKey];
}

/// Đầu vào điều chỉnh thưởng/khấu trừ & xác nhận BHXH phiếu lương (`PATCH /hr/payroll/:id/adjustments`).
class PayrollAdjustmentInput extends Equatable {
  const PayrollAdjustmentInput({
    required this.payrollId,
    required this.otherAllowance,
    required this.insuranceDeduction,
    required this.advancePayment,
    required this.otherDeduction,
    required this.insuranceConfirmed,
    required this.insuranceBasisNote,
    this.note = '',
  });

  final String payrollId;
  final int otherAllowance;
  final int insuranceDeduction;
  final int advancePayment;
  final int otherDeduction;
  final bool insuranceConfirmed;
  final String insuranceBasisNote;
  final String note;

  @override
  List<Object?> get props => [
    payrollId,
    otherAllowance,
    insuranceDeduction,
    advancePayment,
    otherDeduction,
    insuranceConfirmed,
    insuranceBasisNote,
    note,
  ];
}

/// Đầu vào chi trả bảng lương đã xác nhận (`PATCH /hr/payroll/:id/status` -> `paid`).
class PayrollPayInput extends Equatable {
  const PayrollPayInput({
    required this.payrollId,
    required this.paidDate,
    required this.paymentMethod,
    required this.paymentReference,
  });

  final String payrollId;
  final String paidDate;
  final String paymentMethod;
  final String paymentReference;

  @override
  List<Object?> get props => [payrollId, paidDate, paymentMethod, paymentReference];
}

/// Đầu vào lưu đối soát quỹ cuối ngày (`PUT /finance/cashbook/reconciliation`).
class DailyReconciliationInput extends Equatable {
  const DailyReconciliationInput({
    required this.workDate,
    required this.actual,
    required this.evidenceReference,
    this.note = '',
    this.expectedRevision = 0,
    this.changeReason = '',
  });

  final String workDate;
  final CashMethodTotals actual;
  final String evidenceReference;
  final String note;
  final int expectedRevision;
  final String changeReason;

  @override
  List<Object?> get props => [workDate, actual, evidenceReference, note, expectedRevision, changeReason];
}

/// Đầu vào cập nhật định mức lương hợp đồng nhân sự bởi Kế toán (`PATCH /timekeeping/payroll-salary-configs/:employeeId`).
class UpdateSalaryConfigInput extends Equatable {
  const UpdateSalaryConfigInput({
    required this.employeeId,
    required this.baseSalary,
    required this.positionAllowance,
    required this.lunchAllowance,
    this.standardWorkDays = 26,
  });

  final String employeeId;
  final int baseSalary;
  final int positionAllowance;
  final int lunchAllowance;
  final int standardWorkDays;

  @override
  List<Object?> get props => [employeeId, baseSalary, positionAllowance, lunchAllowance, standardWorkDays];
}
