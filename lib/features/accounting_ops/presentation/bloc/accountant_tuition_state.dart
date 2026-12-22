part of 'accountant_tuition_bloc.dart';

/// Trạng thái màn hình Quản lý Học phí & Thu tiền của Kế toán (`AC02`).
class AccountantTuitionState extends Equatable {
  AccountantTuitionState({
    AccountingMonth? month,
    this.segment = TuitionSegment.invoices,
    this.status = LoadStatus.initial,
    this.periodInfo,
    this.classrooms = const [],
    this.classroomFilter,
    this.statusFilter,
    this.searchQuery = '',
    this.invoices = const [],
    this.periodRefundableInvoices = const [],
    this.invoicePage = 1,
    this.invoiceTotalPages = 1,
    this.invoiceTotal = 0,
    this.loadingMoreInvoices = false,
    this.debtReport,
    this.loadingMoreDebts = false,
    this.feeSchedules = const [],
    this.refundRequests = const [],
    this.bulkPreview,
    this.bulkPreviewInput,
    this.bulkPreviewLoading = false,
    this.paymentsStatus = LoadStatus.initial,
    this.invoicePayments = const [],
    this.receiptStatus = LoadStatus.initial,
    this.selectedReceipt,
    this.failure,
    this.partialFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.pendingPayment,
    this.pendingPaymentReadSucceeded = false,
    this.pendingRefund,
    this.pendingRefundReadSucceeded = false,
    this.restoredPendingMarker,
    this.restoredMarkerReadSucceeded = false,
    this.feedbackMessage,
    this.lastUpdated,
  }) : month = month ?? AccountingMonth.current();

  final AccountingMonth month;
  final TuitionSegment segment;
  final LoadStatus status;
  final AccountingPeriodInfo? periodInfo;
  final List<FinanceClassroom> classrooms;
  final String? classroomFilter;
  final String? statusFilter;
  final String searchQuery;
  final List<AccountantInvoice> invoices;
  final List<AccountantInvoice> periodRefundableInvoices;
  final int invoicePage;
  final int invoiceTotalPages;
  final int invoiceTotal;
  final bool loadingMoreInvoices;
  final DebtReportData? debtReport;
  final bool loadingMoreDebts;
  final List<FeeScheduleEntry> feeSchedules;
  final List<TuitionRefundEntry> refundRequests;
  final BulkTuitionPreview? bulkPreview;

  /// Bản chụp đầu vào đã dùng cho [bulkPreview] gần nhất; chỉ cho lập khi khớp 100% (`R1`).
  final BulkTuitionInput? bulkPreviewInput;
  final bool bulkPreviewLoading;
  final LoadStatus paymentsStatus;
  final List<InvoicePaymentRecord> invoicePayments;
  final LoadStatus receiptStatus;
  final InvoiceReceiptDetail? selectedReceipt;
  final Failure? failure;
  final Failure? partialFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;

  /// Yêu cầu thu tiền bất biến đang chờ đối soát; chỉ lưu trong bộ nhớ phiên.
  final RecordPaymentInput? pendingPayment;

  /// GET đúng hóa đơn đã thành công; chưa có nghĩa khoản thu đã ghi nhận.
  final bool pendingPaymentReadSucceeded;

  /// Yêu cầu chi trả hoàn học phí bất biến đang chờ đối soát (`Idempotency-Key` ghim phiên).
  final PayRefundInput? pendingRefund;

  /// GET danh sách hoàn phí đã thành công và xác nhận yêu cầu vẫn ở trạng thái `approved` (chưa `paid`).
  final bool pendingRefundReadSucceeded;

  /// Dấu vết không chứa PII khôi phục từ Keychain/Keystore sau khi tiến trình bị đóng (`KX-03`).
  final PendingWriteMarker? restoredPendingMarker;
  final bool restoredMarkerReadSucceeded;

  bool get canMutate =>
      (submitStatus == SubmitStatus.idle || submitStatus == SubmitStatus.failure) &&
      writeRecoveryFailure == null &&
      pendingPayment == null &&
      pendingRefund == null &&
      restoredPendingMarker == null;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  /// SECURITY (`NEW-R22-02`): Fail-closed — chỉ mở thao tác ghi sổ khi kỳ kế toán xác nhận rõ `open`.
  bool get isPeriodClosed => !(periodInfo?.isOpen ?? false);
  bool get hasActiveFilters => classroomFilter != null || statusFilter != null || searchQuery.trim().isNotEmpty;
  bool get hasMoreInvoices => invoicePage < invoiceTotalPages;
  bool get hasMoreDebts => debtReport?.hasMore ?? false;

  /// Kiểm tra kết quả xem trước hiện tại có khớp chính xác với bản chụp đầu vào [candidate] hay không (`R1`).
  bool isBulkPreviewValidFor(BulkTuitionInput? candidate) =>
      bulkPreview != null && bulkPreviewInput != null && candidate != null && bulkPreviewInput == candidate;

  /// Danh sách hóa đơn đã thu ít nhất 1 phần để lập đề nghị hoàn phí (bảo toàn ngay cả khi Tab 1 đang lọc `unpaid`).
  List<AccountantInvoice> get refundableInvoices {
    final byId = <String, AccountantInvoice>{
      for (final inv in periodRefundableInvoices)
        if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
      for (final inv in invoices)
        if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
    };
    return byId.values.toList(growable: false);
  }

  AccountantTuitionState copyWith({
    AccountingMonth? month,
    TuitionSegment? segment,
    LoadStatus? status,
    AccountingPeriodInfo? periodInfo,
    bool clearPeriodInfo = false,
    List<FinanceClassroom>? classrooms,
    String? classroomFilter,
    bool clearClassroomFilter = false,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? searchQuery,
    List<AccountantInvoice>? invoices,
    List<AccountantInvoice>? periodRefundableInvoices,
    int? invoicePage,
    int? invoiceTotalPages,
    int? invoiceTotal,
    bool? loadingMoreInvoices,
    DebtReportData? debtReport,
    bool clearDebtReport = false,
    bool? loadingMoreDebts,
    List<FeeScheduleEntry>? feeSchedules,
    List<TuitionRefundEntry>? refundRequests,
    BulkTuitionPreview? bulkPreview,
    BulkTuitionInput? bulkPreviewInput,
    bool clearBulkPreview = false,
    bool? bulkPreviewLoading,
    LoadStatus? paymentsStatus,
    List<InvoicePaymentRecord>? invoicePayments,
    LoadStatus? receiptStatus,
    InvoiceReceiptDetail? selectedReceipt,
    bool clearReceipt = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    RecordPaymentInput? pendingPayment,
    bool? pendingPaymentReadSucceeded,
    PayRefundInput? pendingRefund,
    bool? pendingRefundReadSucceeded,
    PendingWriteMarker? restoredPendingMarker,
    bool? restoredMarkerReadSucceeded,
    bool clearPendingPayment = false,
    bool clearPendingRefund = false,
    bool clearRestoredPendingMarker = false,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) {
    return AccountantTuitionState(
      month: month ?? this.month,
      segment: segment ?? this.segment,
      status: status ?? this.status,
      periodInfo: clearPeriodInfo ? null : (periodInfo ?? this.periodInfo),
      classrooms: classrooms ?? this.classrooms,
      classroomFilter: clearClassroomFilter ? null : (classroomFilter ?? this.classroomFilter),
      statusFilter: clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      invoices: invoices ?? this.invoices,
      periodRefundableInvoices: periodRefundableInvoices ?? this.periodRefundableInvoices,
      invoicePage: invoicePage ?? this.invoicePage,
      invoiceTotalPages: invoiceTotalPages ?? this.invoiceTotalPages,
      invoiceTotal: invoiceTotal ?? this.invoiceTotal,
      loadingMoreInvoices: loadingMoreInvoices ?? this.loadingMoreInvoices,
      debtReport: clearDebtReport ? null : (debtReport ?? this.debtReport),
      loadingMoreDebts: loadingMoreDebts ?? this.loadingMoreDebts,
      feeSchedules: feeSchedules ?? this.feeSchedules,
      refundRequests: refundRequests ?? this.refundRequests,
      bulkPreview: clearBulkPreview ? null : (bulkPreview ?? this.bulkPreview),
      bulkPreviewInput: clearBulkPreview ? null : (bulkPreviewInput ?? this.bulkPreviewInput),
      bulkPreviewLoading: bulkPreviewLoading ?? this.bulkPreviewLoading,
      paymentsStatus: paymentsStatus ?? this.paymentsStatus,
      invoicePayments: invoicePayments ?? this.invoicePayments,
      receiptStatus: receiptStatus ?? this.receiptStatus,
      selectedReceipt: clearReceipt ? null : (selectedReceipt ?? this.selectedReceipt),
      failure: clearFailure ? null : (failure ?? this.failure),
      partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
      pendingPayment: clearPendingPayment ? null : (pendingPayment ?? this.pendingPayment),
      pendingPaymentReadSucceeded: pendingPaymentReadSucceeded ?? this.pendingPaymentReadSucceeded,
      pendingRefund: clearPendingRefund ? null : (pendingRefund ?? this.pendingRefund),
      pendingRefundReadSucceeded: pendingRefundReadSucceeded ?? this.pendingRefundReadSucceeded,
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
    classrooms,
    classroomFilter,
    statusFilter,
    searchQuery,
    invoices,
    periodRefundableInvoices,
    invoicePage,
    invoiceTotalPages,
    invoiceTotal,
    loadingMoreInvoices,
    debtReport,
    loadingMoreDebts,
    feeSchedules,
    refundRequests,
    bulkPreview,
    bulkPreviewInput,
    bulkPreviewLoading,
    paymentsStatus,
    invoicePayments,
    receiptStatus,
    selectedReceipt,
    failure,
    partialFailure,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    pendingPayment,
    pendingPaymentReadSucceeded,
    pendingRefund,
    pendingRefundReadSucceeded,
    restoredPendingMarker,
    restoredMarkerReadSucceeded,
    feedbackMessage,
    lastUpdated,
  ];
}
