part of 'accountant_cashbook_bloc.dart';

/// Trạng thái màn hình Sổ quỹ, Đối soát & Nhật ký kiểm toán lương (`AC09`, `AC11`).
class AccountantCashbookState extends Equatable {
  AccountantCashbookState({
    AccountingMonth? month,
    this.segment = CashbookSegment.ledger,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.cashbook,
    this.summary,
    this.auditLogs = const [],
    this.payrollAuditAvailable = true,
    this.cashbookPage = 1,
    this.cashbookTotalPages = 1,
    this.loadingMoreEntries = false,
    this.auditPage = 1,
    this.auditTotalPages = 1,
    this.auditTotal = 0,
    this.loadingMoreAudit = false,
    this.failure,
    this.partialFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final CashbookSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final CashbookSnapshot? cashbook;
  final AccountingSummaryReport? summary;
  final List<PayrollAuditLogEntry> auditLogs;
  final bool payrollAuditAvailable;
  final int cashbookPage;
  final int cashbookTotalPages;
  final bool loadingMoreEntries;
  final int auditPage;
  final int auditTotalPages;
  final int auditTotal;
  final bool loadingMoreAudit;
  final Failure? failure;
  final Failure? partialFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  /// SECURITY (`NEW-R22-02`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);
  bool get hasMoreEntries => cashbookPage < cashbookTotalPages;
  bool get hasMoreAudit => payrollAuditAvailable && auditPage < auditTotalPages;

  AccountantCashbookState copyWith({
    AccountingMonth? month,
    CashbookSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    CashbookSnapshot? cashbook,
    bool clearCashbook = false,
    AccountingSummaryReport? summary,
    bool clearSummary = false,
    List<PayrollAuditLogEntry>? auditLogs,
    bool? payrollAuditAvailable,
    int? cashbookPage,
    int? cashbookTotalPages,
    bool? loadingMoreEntries,
    int? auditPage,
    int? auditTotalPages,
    int? auditTotal,
    bool? loadingMoreAudit,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) {
    return AccountantCashbookState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      cashbook: clearCashbook ? null : (cashbook ?? this.cashbook),
      summary: clearSummary ? null : (summary ?? this.summary),
      auditLogs: auditLogs ?? this.auditLogs,
      payrollAuditAvailable: payrollAuditAvailable ?? this.payrollAuditAvailable,
      cashbookPage: cashbookPage ?? this.cashbookPage,
      cashbookTotalPages: cashbookTotalPages ?? this.cashbookTotalPages,
      loadingMoreEntries: loadingMoreEntries ?? this.loadingMoreEntries,
      auditPage: auditPage ?? this.auditPage,
      auditTotalPages: auditTotalPages ?? this.auditTotalPages,
      auditTotal: auditTotal ?? this.auditTotal,
      loadingMoreAudit: loadingMoreAudit ?? this.loadingMoreAudit,
      failure: clearFailure ? null : (failure ?? this.failure),
      partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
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
    cashbook,
    summary,
    auditLogs,
    payrollAuditAvailable,
    cashbookPage,
    cashbookTotalPages,
    loadingMoreEntries,
    auditPage,
    auditTotalPages,
    auditTotal,
    loadingMoreAudit,
    failure,
    partialFailure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
