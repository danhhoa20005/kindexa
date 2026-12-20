import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Một khoản thu bổ sung có tên trên hóa đơn hoặc biểu phí.
class FeeItemLine extends Equatable {
  const FeeItemLine({required this.name, required this.amount});

  final String name;
  final int amount;

  @override
  List<Object?> get props => [name, amount];
}

/// Mức thu biểu phí mẫu theo kỳ/lớp (`GET /finance/fee-schedules`).
class FeeScheduleEntry extends Equatable {
  const FeeScheduleEntry({
    required this.id,
    required this.period,
    this.classroomId,
    this.classroomName = '',
    this.campusCode = '',
    this.campus = '',
    this.isActive = true,
    required this.tuitionBase,
    required this.mealFee,
    required this.busFee,
    required this.extraFee,
    this.additionalItems = const [],
    required this.discount,
    this.dueDate,
    this.note = '',
  });

  final String id;
  final String period;
  final String? classroomId;
  final String classroomName;
  final String campusCode;
  final String campus;
  final bool isActive;
  final int tuitionBase;
  final int mealFee;
  final int busFee;
  final int extraFee;
  final List<FeeItemLine> additionalItems;
  final int discount;
  final DateTime? dueDate;
  final String note;

  int get totalAmount {
    final addSum = additionalItems.fold<int>(0, (s, item) => s + item.amount);
    return (tuitionBase + mealFee + busFee + extraFee + addSum - discount).clamp(0, 1 << 60);
  }

  String get scopeLabel => classroomName.isEmpty ? PureL10n.pAcctScopeSchoolDefault() : classroomName;

  @override
  List<Object?> get props => [
    id,
    period,
    classroomId,
    classroomName,
    campusCode,
    campus,
    isActive,
    tuitionBase,
    mealFee,
    busFee,
    extraFee,
    additionalItems,
    discount,
    dueDate,
    note,
  ];
}

/// Thống kê theo lớp khi xem trước lập hóa đơn hàng loạt.
class BulkPreviewClassStat extends Equatable {
  const BulkPreviewClassStat({
    required this.classroomId,
    required this.name,
    required this.studentCount,
    required this.existingCount,
  });

  final String classroomId;
  final String name;
  final int studentCount;
  final int existingCount;

  @override
  List<Object?> get props => [classroomId, name, studentCount, existingCount];
}

/// Kết quả xem trước lập hóa đơn hàng loạt (`POST /finance/tuition/bulk/preview`).
class BulkTuitionPreview extends Equatable {
  const BulkTuitionPreview({
    required this.period,
    required this.perStudent,
    required this.studentCount,
    required this.existingCount,
    required this.totalAmount,
    required this.mealCreditPeriod,
    required this.mealCreditStudents,
    required this.totalMealCreditDeduction,
    required this.canCreate,
    this.byClass = const [],
  });

  final String period;
  final int perStudent;
  final int studentCount;
  final int existingCount;
  final int totalAmount;
  final String mealCreditPeriod;
  final int mealCreditStudents;
  final int totalMealCreditDeduction;
  final bool canCreate;
  final List<BulkPreviewClassStat> byClass;

  /// Số học sinh chưa có hóa đơn trong kỳ và có thể lập bổ sung (`S-21`).
  int get creatableCount => (studentCount - existingCount).clamp(0, studentCount);

  /// Cho phép lập chỉ khi máy chủ xác nhận được phép lập (`canCreate == true`) và còn học sinh chưa có hóa đơn (`R3`).
  bool get hasCreatableStudents => canCreate && creatableCount > 0;

  @override
  List<Object?> get props => [
    period,
    perStudent,
    studentCount,
    existingCount,
    totalAmount,
    mealCreditPeriod,
    mealCreditStudents,
    totalMealCreditDeduction,
    canCreate,
    byClass,
  ];
}

/// Yêu cầu hoàn học phí (`GET /finance/refund-requests`).
class TuitionRefundEntry extends Equatable {
  const TuitionRefundEntry({
    required this.id,
    required this.invoiceId,
    required this.studentName,
    required this.className,
    required this.period,
    required this.invoicePaidAmount,
    required this.amount,
    required this.reason,
    required this.status,
    required this.requestedByName,
    this.reviewedByName = '',
    this.reviewedAt,
    this.reviewNote = '',
    this.paidByName = '',
    this.paidAt,
    this.createdAt,
  });

  final String id;
  final String invoiceId;
  final String studentName;
  final String className;
  final String period;
  final int invoicePaidAmount;
  final int amount;
  final String reason;
  final String status;
  final String requestedByName;
  final String reviewedByName;
  final DateTime? reviewedAt;
  final String reviewNote;
  final String paidByName;
  final DateTime? paidAt;
  final DateTime? createdAt;

  /// Kế toán chỉ được chi trả khi yêu cầu đã được Ban giám hiệu phê duyệt (`approved`).
  bool get canPay => status == 'approved';

  @override
  List<Object?> get props => [
    id,
    invoiceId,
    studentName,
    className,
    period,
    invoicePaidAmount,
    amount,
    reason,
    status,
    requestedByName,
    reviewedByName,
    reviewedAt,
    reviewNote,
    paidByName,
    paidAt,
    createdAt,
  ];
}
