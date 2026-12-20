part of 'accountant_expenses_bloc.dart';

/// Ý định ghi chi phí/bảng lương bất biến đang chờ đối soát sau lỗi chưa xác định kết quả (`KX-01`).
sealed class PendingExpenseWrite extends Equatable {
  const PendingExpenseWrite({required this.month});

  final AccountingMonth month;

  String get operationKind;
  String get targetId;
  String get idempotencyKey => '';
  bool get supportsSafeReplay => idempotencyKey.trim().isNotEmpty;
}

final class PendingPayrollAdjustedWrite extends PendingExpenseWrite {
  const PendingPayrollAdjustedWrite({required super.month, required this.input});

  final PayrollAdjustmentInput input;

  @override
  String get operationKind => 'payroll_adjusted';

  @override
  String get targetId => input.payrollId;

  @override
  List<Object?> get props => [month, input];
}

final class PendingPayrollReviewedWrite extends PendingExpenseWrite {
  const PendingPayrollReviewedWrite({required super.month, required this.payrollId});

  final String payrollId;

  @override
  String get operationKind => 'payroll_reviewed';

  @override
  String get targetId => payrollId;

  @override
  List<Object?> get props => [month, payrollId];
}

final class PendingPayrollPaidWrite extends PendingExpenseWrite {
  const PendingPayrollPaidWrite({required super.month, required this.input});

  final PayrollPayInput input;

  @override
  String get operationKind => 'payroll_paid';

  @override
  String get targetId => input.payrollId;

  @override
  List<Object?> get props => [month, input];
}

final class PendingPayrollGeneratedWrite extends PendingExpenseWrite {
  const PendingPayrollGeneratedWrite({required super.month});

  @override
  String get operationKind => 'payroll_generated';

  @override
  String get targetId => month.monthKey;

  @override
  List<Object?> get props => [month];
}

final class PendingSalaryConfigWrite extends PendingExpenseWrite {
  const PendingSalaryConfigWrite({required super.month, required this.input});

  final UpdateSalaryConfigInput input;

  @override
  String get operationKind => 'salary_config_updated';

  @override
  String get targetId => input.employeeId;

  @override
  List<Object?> get props => [month, input];
}

final class PendingPurchaseExpenseWrite extends PendingExpenseWrite {
  const PendingPurchaseExpenseWrite({required super.month, required this.input});

  final RecordPurchaseExpenseInput input;

  @override
  String get operationKind => 'purchase_expense';

  @override
  String get targetId => input.orderId;

  @override
  String get idempotencyKey => input.idempotencyKey?.trim() ?? '';

  @override
  List<Object?> get props => [month, input];
}

final class PendingOperatingRequestWrite extends PendingExpenseWrite {
  const PendingOperatingRequestWrite({required super.month, required this.input});

  final CreateOperatingRequestInput input;

  @override
  String get operationKind => 'operating_request';

  @override
  String get targetId => input.category;

  @override
  String get idempotencyKey => input.idempotencyKey?.trim() ?? '';

  @override
  List<Object?> get props => [month, input];
}

final class PendingOperatingExpenseWrite extends PendingExpenseWrite {
  const PendingOperatingExpenseWrite({required super.month, required this.input});

  final RecordOperatingExpenseInput input;

  @override
  String get operationKind => 'operating_expense';

  @override
  String get targetId => input.requestId;

  @override
  String get idempotencyKey => input.idempotencyKey?.trim() ?? '';

  @override
  List<Object?> get props => [month, input];
}

/// Trạng thái màn hình Chi phí & Bảng lương của Kế toán (`KX-01`, `KX-03`).
class AccountantExpensesState extends Equatable {
  AccountantExpensesState({
    AccountingMonth? month,
    this.segment = ExpensesSegment.payroll,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.salaryRevealed = false,
    this.payrollSummary,
    this.salaryConfigs = const [],
    this.salaryConfigsLoading = false,
    this.expenseOrders = const [],
    this.purchaseExpenses,
    this.operatingRequests = const [],
    this.operatingExpenses,
    this.failure,
    this.partialFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.pendingWrite,
    this.pendingWriteReadSucceeded = false,
    this.restoredPendingMarker,
    this.restoredMarkerReadSucceeded = false,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final ExpensesSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final bool salaryRevealed;
  final PayrollMonthSummary? payrollSummary;
  final List<AccountantSalaryConfigEntry> salaryConfigs;
  final bool salaryConfigsLoading;
  final List<ExpenseOrderItem> expenseOrders;
  final PurchaseExpensePageData? purchaseExpenses;
  final List<OperatingExpenseRequestItem> operatingRequests;
  final OperatingExpensePageData? operatingExpenses;
  final Failure? failure;
  final Failure? partialFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;

  /// Ý định ghi bất biến đang chờ đối soát trong phiên RAM hiện tại (`KX-01`).
  final PendingExpenseWrite? pendingWrite;

  /// Đã tải thành công nguồn dữ liệu mục tiêu để kiểm tra chứng từ/trạng thái của [pendingWrite].
  final bool pendingWriteReadSucceeded;

  /// Dấu vết không chứa PII được khôi phục từ Keychain/Keystore sau khi đóng tiến trình (`KX-03`).
  final PendingWriteMarker? restoredPendingMarker;

  /// Đã tải đầy đủ sổ của kỳ mục tiêu để kế toán kiểm tra trước khi xác nhận mở khóa [restoredPendingMarker].
  final bool restoredMarkerReadSucceeded;

  final String? feedbackMessage;
  final DateTime? lastUpdated;

  /// SECURITY (`NEW-R22-02`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);

  /// Chặn mọi thao tác ghi mới khi đang gửi hoặc còn giao dịch chưa xác minh kết quả (`KX-01`, `KX-03`).
  bool get canMutate =>
      (submitStatus == SubmitStatus.idle || submitStatus == SubmitStatus.failure) &&
      writeRecoveryFailure == null &&
      pendingWrite == null &&
      restoredPendingMarker == null;

  bool get canReplayPendingWrite =>
      submitStatus != SubmitStatus.submitting &&
      pendingWrite != null &&
      pendingWrite!.supportsSafeReplay &&
      pendingWriteReadSucceeded;

  AccountantExpensesState copyWith({
    AccountingMonth? month,
    ExpensesSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    bool? salaryRevealed,
    PayrollMonthSummary? payrollSummary,
    bool clearPayrollSummary = false,
    List<AccountantSalaryConfigEntry>? salaryConfigs,
    bool? salaryConfigsLoading,
    List<ExpenseOrderItem>? expenseOrders,
    PurchaseExpensePageData? purchaseExpenses,
    bool clearPurchaseExpenses = false,
    List<OperatingExpenseRequestItem>? operatingRequests,
    OperatingExpensePageData? operatingExpenses,
    bool clearOperatingExpenses = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    PendingExpenseWrite? pendingWrite,
    bool clearPendingWrite = false,
    bool? pendingWriteReadSucceeded,
    PendingWriteMarker? restoredPendingMarker,
    bool clearRestoredPendingMarker = false,
    bool? restoredMarkerReadSucceeded,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) {
    return AccountantExpensesState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      salaryRevealed: salaryRevealed ?? this.salaryRevealed,
      payrollSummary: clearPayrollSummary ? null : (payrollSummary ?? this.payrollSummary),
      salaryConfigs: salaryConfigs ?? this.salaryConfigs,
      salaryConfigsLoading: salaryConfigsLoading ?? this.salaryConfigsLoading,
      expenseOrders: expenseOrders ?? this.expenseOrders,
      purchaseExpenses: clearPurchaseExpenses ? null : (purchaseExpenses ?? this.purchaseExpenses),
      operatingRequests: operatingRequests ?? this.operatingRequests,
      operatingExpenses: clearOperatingExpenses ? null : (operatingExpenses ?? this.operatingExpenses),
      failure: clearFailure ? null : (failure ?? this.failure),
      partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
      pendingWrite: clearPendingWrite ? null : (pendingWrite ?? this.pendingWrite),
      pendingWriteReadSucceeded: pendingWriteReadSucceeded ?? this.pendingWriteReadSucceeded,
      restoredPendingMarker: clearRestoredPendingMarker ? null : (restoredPendingMarker ?? this.restoredPendingMarker),
      restoredMarkerReadSucceeded: restoredMarkerReadSucceeded ?? this.restoredMarkerReadSucceeded,
      feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    month,
    segment,
    status,
    periodInfo,
    salaryRevealed,
    payrollSummary,
    salaryConfigs,
    salaryConfigsLoading,
    expenseOrders,
    purchaseExpenses,
    operatingRequests,
    operatingExpenses,
    failure,
    partialFailure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    pendingWrite,
    pendingWriteReadSucceeded,
    restoredPendingMarker,
    restoredMarkerReadSucceeded,
    feedbackMessage,
    lastUpdated,
  ];
}
