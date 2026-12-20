import 'package:equatable/equatable.dart';

import '../../../../core/formatting/formatters.dart';

/// Khoản thu linh hoạt đính kèm hóa đơn (ngoại khóa, hội phí, bảo hiểm...).
class AdditionalFeeItem extends Equatable {
  const AdditionalFeeItem({required this.name, required this.amount});

  final String name;
  final int amount;

  @override
  List<Object?> get props => [name, amount];
}

/// Một hóa đơn học phí của học sinh (chỉ đọc trên app phụ huynh).
class TuitionInvoice extends Equatable {
  const TuitionInvoice({
    required this.id,
    required this.studentId,
    required this.period,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    this.studentCode = '',
    this.studentName = '',
    this.className = '',
    this.tuitionBase = 0,
    this.mealFee = 0,
    this.busFee = 0,
    this.extraFee = 0,
    this.additionalItems = const [],
    this.discount = 0,
    this.dueDate,
    this.note = '',
    this.cancelReason = '',
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentCode;
  final String studentName;
  final String className;

  /// Kỳ học phí dạng `MM-YYYY`, ví dụ `11-2026`.
  final String period;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<AdditionalFeeItem> additionalItems;
  final int discount;
  final int totalAmount;
  final int paidAmount;

  /// unpaid | partial | paid | cancelled.
  final String status;
  final DateTime? dueDate;
  final String note;
  final String cancelReason;
  final DateTime? createdAt;

  /// Số tiền còn lại cần đóng (bằng 0 với hóa đơn đã hủy hoặc đã đóng đủ).
  int get remainingAmount {
    if (status == 'cancelled' || status == 'paid') return 0;
    final diff = totalAmount - paidAmount;
    return diff > 0 ? diff : 0;
  }

  bool get isCancelled => status == 'cancelled';

  bool get isOutstanding => status != 'paid' && !isCancelled && remainingAmount > 0;

  /// Nội dung chuyển khoản gợi ý chuẩn hóa `{studentCode} {studentName} HP {period}` (`c729b285`).
  String get transferMemo {
    final parts = <String>[
      if (studentCode.trim().isNotEmpty) studentCode.trim(),
      if (studentName.trim().isNotEmpty) studentName.trim(),
      'HP ${Formatters.period(period)}',
    ];
    return parts.join(' ').trim();
  }

  /// Hóa đơn quá hạn khi còn số tiền phải đóng và hạn đóng nhỏ hơn hôm nay theo giờ trường.
  bool isOverdue([DateTime? now]) {
    if (remainingAmount <= 0 || dueDate == null) return false;
    return SchoolTime.dateKey(dueDate!).compareTo(SchoolTime.todayKey(now)) < 0;
  }

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentCode,
    studentName,
    className,
    period,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
    totalAmount,
    paidAmount,
    status,
    dueDate,
    note,
    cancelReason,
    createdAt,
  ];
}

/// Một giao dịch thanh toán thuộc hóa đơn học phí.
class TuitionPayment extends Equatable {
  const TuitionPayment({
    required this.id,
    required this.invoiceId,
    required this.receiptNumber,
    required this.amount,
    required this.method,
    this.paidAt,
    this.txnRef = '',
    this.note = '',
  });

  final String id;
  final String invoiceId;
  final String receiptNumber;
  final int amount;

  /// cash | bank_transfer | ewallet.
  final String method;
  final DateTime? paidAt;
  final String txnRef;
  final String note;

  @override
  List<Object?> get props => [id, invoiceId, receiptNumber, amount, method, paidAt, txnRef, note];
}

/// Bản ghi điều chỉnh học phí (giảm trừ, phụ thu, hoàn tiền).
class TuitionAdjustment extends Equatable {
  const TuitionAdjustment({
    required this.id,
    required this.invoiceId,
    required this.type,
    required this.amount,
    required this.reason,
    this.recordedByName = '',
    this.documentNumber = '',
    this.createdAt,
  });

  final String id;
  final String invoiceId;

  /// discount | surcharge | refund.
  final String type;
  final int amount;
  final String reason;
  final String recordedByName;
  final String documentNumber;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, invoiceId, type, amount, reason, recordedByName, documentNumber, createdAt];
}

/// Biên lai chi tiết của một lần thanh toán (`GET /finance/receipt/:paymentId`).
class TuitionReceipt extends Equatable {
  const TuitionReceipt({
    required this.receiptNumber,
    required this.amount,
    required this.method,
    this.paidAt,
    this.txnRef = '',
    this.note = '',
    this.studentName = '',
    this.className = '',
    this.period = '',
    this.invoiceId = '',
    this.totalAmount,
    this.paidAmount,
    this.tuitionBase = 0,
    this.mealFee = 0,
    this.busFee = 0,
    this.extraFee = 0,
    this.additionalItems = const [],
    this.discount = 0,
  });

  final String receiptNumber;
  final DateTime? paidAt;
  final int amount;
  final String method;
  final String txnRef;
  final String note;
  final String studentName;
  final String className;
  final String period;
  final String invoiceId;
  final int? totalAmount;
  final int? paidAmount;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<AdditionalFeeItem> additionalItems;
  final int discount;

  @override
  List<Object?> get props => [
    receiptNumber,
    paidAt,
    amount,
    method,
    txnRef,
    note,
    studentName,
    className,
    period,
    invoiceId,
    totalAmount,
    paidAmount,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
  ];
}
