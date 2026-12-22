import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/pending_write_marker_tracker.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_tuition_event.dart';
part 'accountant_tuition_state.dart';

/// BLoC điều phối toàn bộ nghiệp vụ Học phí, Công nợ, Biểu phí & Hoàn học phí.
///
/// SECURITY: Không cập nhật số tiền lạc quan (optimistic update); mọi ghi nhận
/// thanh toán, điều chỉnh hay hoàn phí đều chờ server xác nhận rồi tải lại sổ.
class AccountantTuitionBloc extends Bloc<AccountantTuitionEvent, AccountantTuitionState> {
  AccountantTuitionBloc(this._repo, {AccountingMonth? initialMonth, ScopedPendingWriteTracker? pendingWriteTracker})
    : _pendingTracker = pendingWriteTracker,
      super(AccountantTuitionState(month: initialMonth)) {
    on<AccountantTuitionScopeLoadEvent>(_onScopeLoad, transformer: restartable());
    on<AccountantTuitionUiStateEvent>((e, emit) async {
      switch (e) {
        case AccountantTuitionSegmentChanged(:final segment):
          emit(state.copyWith(segment: segment));
          if (segment == TuitionSegment.refunds &&
              state.refundableInvoices.isEmpty &&
              (state.hasActiveFilters || state.hasMoreInvoices)) {
            final expectedMonth = state.month;
            final res = await _repo.getInvoices(periodKey: expectedMonth.periodKey, limit: 100);
            if (emit.isDone || state.month != expectedMonth || !res.isSuccess) return;
            final eligible = res.valueOrNull!.items
                .where((inv) => !inv.isCancelled && inv.paidAmount > 0)
                .toList(growable: false);
            if (eligible.isNotEmpty) {
              emit(state.copyWith(periodRefundableInvoices: eligible));
            }
          }
        case AccountantTuitionBulkPreviewCleared():
          _bulkPreviewGeneration++;
          emit(state.copyWith(clearBulkPreview: true, bulkPreviewLoading: false));
      }
    }, transformer: restartable());
    on<AccountantTuitionRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantTuitionClassroomChanged>(_onClassroomChanged, transformer: restartable());
    on<AccountantTuitionInvoiceFilterEvent>(_onInvoiceFilterChanged, transformer: restartable());
    on<AccountantTuitionBulkPreviewed>(_onBulkPreviewed, transformer: restartable());
    on<AccountantTuitionInvoiceWriteEvent>(_onInvoiceWrite, transformer: droppable());
    on<AccountantTuitionFeeScheduleWriteEvent>(_onFeeScheduleWrite, transformer: droppable());
    on<AccountantTuitionRefundWriteEvent>(_onRefundWrite, transformer: droppable());
    on<AccountantTuitionPaymentsLoaded>(_onPaymentsLoaded, transformer: restartable());
    on<AccountantTuitionReceiptLoaded>(_onReceiptLoaded, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  final ScopedPendingWriteTracker? _pendingTracker;
  Cancellation? _loadCancel;
  Cancellation? _invoicesCancel;
  Cancellation? _debtsCancel;
  Cancellation? _paymentsCancel;
  Cancellation? _receiptCancel;
  bool _writeInFlight = false;
  bool _hydratedMarker = false;
  int _bulkPreviewGeneration = 0;
  String? _pinnedWriteIdempotencyKey;
  ({AccountingMonth month, String? classroomId})? _pendingWriteScope;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _debtsCancel?.cancel();
    _paymentsCancel?.cancel();
    _receiptCancel?.cancel();
    return super.close();
  }

  Future<void> _onScopeLoad(AccountantTuitionScopeLoadEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionStarted(:final month) => _startMonthLoad(emit, month ?? state.month, loadClassrooms: true),
      AccountantTuitionMonthChanged(:final month) => _startMonthLoad(emit, month, clearPreview: true),
    };
  }

  Future<void> _hydratePendingMarkerOnce(Emitter<AccountantTuitionState> emit) async {
    if (_hydratedMarker) return;
    _hydratedMarker = true;
    final tracker = _pendingTracker;
    if (tracker == null ||
        state.pendingPayment != null ||
        state.pendingRefund != null ||
        state.restoredPendingMarker != null) {
      return;
    }
    final marker = await tracker.read(PendingWriteDomain.tuition);
    if (marker == null || emit.isDone) return;
    emit(
      state.copyWith(
        restoredPendingMarker: marker,
        restoredMarkerReadSucceeded: false,
        writeRecoveryFailure: state.writeRecoveryFailure ?? const TimeoutFailure(isMutation: true),
      ),
    );
  }

  Future<void> _startMonthLoad(
    Emitter<AccountantTuitionState> emit,
    AccountingMonth month, {
    bool loadClassrooms = false,
    bool clearPreview = false,
  }) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final clearMonthData = clearPreview || month != state.month;
    if (clearMonthData) {
      _bulkPreviewGeneration++;
      _invoicesCancel?.cancel();
      _debtsCancel?.cancel();
    }
    emit(
      state.copyWith(
        month: month,
        status: LoadStatus.loading,
        clearPeriodInfo: clearMonthData,
        invoices: clearMonthData ? const [] : null,
        periodRefundableInvoices: clearMonthData ? const [] : null,
        invoicePage: clearMonthData ? 1 : null,
        invoiceTotalPages: clearMonthData ? 1 : null,
        invoiceTotal: clearMonthData ? 0 : null,
        loadingMoreInvoices: clearMonthData ? false : null,
        clearDebtReport: clearMonthData,
        loadingMoreDebts: clearMonthData ? false : null,
        feeSchedules: clearMonthData ? const [] : null,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
        clearBulkPreview: clearMonthData,
      ),
    );
    await _loadAll(emit, month: month, loadClassrooms: loadClassrooms);
  }

  Future<void> _onRefreshed(AccountantTuitionRefreshed event, Emitter<AccountantTuitionState> emit) async {
    if (_writeInFlight) return;
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final pending = state.pendingPayment;
    final restored = state.restoredPendingMarker;
    final verifyInvoiceId =
        pending?.invoiceId ??
        (restored?.operationKind == 'record_payment' && restored!.targetId.isNotEmpty ? restored.targetId : null);
    if (verifyInvoiceId != null && !event.loadMoreInvoices && !event.loadMoreDebts) {
      await _onPaymentsLoaded(AccountantTuitionPaymentsLoaded(verifyInvoiceId), emit);
      if (emit.isDone) return;
    }
    if (event.loadMoreInvoices) {
      if (state.loadingMoreInvoices || !state.hasMoreInvoices) return;
      emit(state.copyWith(loadingMoreInvoices: true, clearSubmitFailure: true));
      await _loadInvoicesOnly(emit, page: state.invoicePage + 1, append: true);
      return;
    }
    if (event.loadMoreDebts) {
      final currentDebts = state.debtReport;
      if (currentDebts == null || state.loadingMoreDebts || !currentDebts.hasMore) return;
      await _loadMoreDebts(emit, currentDebts);
      return;
    }
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : state.status,
        clearClassroomFilter: event.clearFilters,
        clearStatusFilter: event.clearFilters,
        searchQuery: event.clearFilters ? '' : state.searchQuery,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onClassroomChanged(AccountantTuitionClassroomChanged e, Emitter<AccountantTuitionState> emit) async {
    final changed = e.classroomId != state.classroomFilter;
    if (changed) _debtsCancel?.cancel();
    emit(
      state.copyWith(
        classroomFilter: e.classroomId,
        clearClassroomFilter: e.classroomId == null,
        invoices: changed ? const [] : null,
        invoicePage: changed ? 1 : null,
        invoiceTotalPages: changed ? 1 : null,
        invoiceTotal: changed ? 0 : null,
        loadingMoreInvoices: changed ? false : null,
        clearDebtReport: changed,
        loadingMoreDebts: changed ? false : null,
        status: changed || !state.status.hasContent ? LoadStatus.loading : LoadStatus.refreshing,
      ),
    );
    await _loadAll(emit, month: state.month);
  }

  Future<void> _onInvoiceFilterChanged(
    AccountantTuitionInvoiceFilterEvent event,
    Emitter<AccountantTuitionState> emit,
  ) async {
    final needsFullPeriodBootstrap =
        state.periodInfo == null && (state.status == LoadStatus.initial || state.status == LoadStatus.loading);
    _invoicesCancel?.cancel();
    final nextState = switch (event) {
      AccountantTuitionStatusFilterChanged(:final statusFilter) => state.copyWith(
        statusFilter: statusFilter,
        clearStatusFilter: statusFilter == null,
        invoicePage: 1,
        loadingMoreInvoices: false,
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
      ),
      AccountantTuitionSearchChanged(:final query) => state.copyWith(
        searchQuery: query,
        invoicePage: 1,
        loadingMoreInvoices: false,
      ),
    };
    emit(nextState);
    if (needsFullPeriodBootstrap) {
      await _loadAll(emit, month: state.month);
      return;
    }
    _loadCancel?.cancel();
    await _loadInvoicesOnly(emit);
  }

  Future<void> _loadAll(
    Emitter<AccountantTuitionState> emit, {
    required AccountingMonth month,
    bool loadClassrooms = false,
  }) async {
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _debtsCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final requestedScope = (month: month, classroomId: state.classroomFilter);
    final pendingPayment = state.pendingPayment;
    final pendingRefund = state.pendingRefund;
    final recoveryAtRequest = state.writeRecoveryFailure;
    final apiStatus = state.statusFilter == 'overdue' ? null : state.statusFilter;
    final futures = await (
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      loadClassrooms || state.classrooms.isEmpty
          ? _repo.getFinanceClassrooms(cancellation: c)
          : Future.value(Result<List<FinanceClassroom>>.success(state.classrooms)),
      _repo.getInvoices(
        periodKey: month.periodKey,
        classroomId: state.classroomFilter,
        status: apiStatus,
        search: state.searchQuery,
        cancellation: c,
      ),
      _repo.getDebtReport(periodKey: month.periodKey, classroomId: state.classroomFilter, cancellation: c),
      _repo.getFeeSchedules(month.periodKey, cancellation: c),
      _repo.getRefundRequests(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled) return;
    if (state.month != month || state.classroomFilter != requestedScope.classroomId) return;

    final (periodRes, classRes, invRes, debtRes, schedRes, refundRes) = futures;
    final failures = [
      periodRes.failureOrNull,
      classRes.failureOrNull,
      invRes.failureOrNull,
      debtRes.failureOrNull,
      schedRes.failureOrNull,
      refundRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!invRes.isSuccess && !debtRes.isSuccess && !schedRes.isSuccess && !refundRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: invRes.failureOrNull ?? debtRes.failureOrNull ?? schedRes.failureOrNull ?? refundRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }

    // GET danh sách thu không chứng minh khoản thu timeout đã hoàn tất.
    // Với khoản thu, giữ payload/key và chỉ cho phép người dùng gửi lại đúng
    // yêu cầu cũ theo hợp đồng Idempotency-Key hiện có sau GET đúng hóa đơn.
    final restoredAtRequest = state.restoredPendingMarker;
    var clearRestored = false;
    bool? nextRestoredReadOk;
    if (restoredAtRequest != null && identical(restoredAtRequest, state.restoredPendingMarker)) {
      final sameMonth = restoredAtRequest.scopeKey.isEmpty || restoredAtRequest.scopeKey == month.monthKey;
      final refundVerified =
          restoredAtRequest.operationKind == 'pay_refund' &&
          restoredAtRequest.targetId.isNotEmpty &&
          (refundRes.valueOrNull?.any((r) => r.id == restoredAtRequest.targetId && r.status == 'paid') ?? false);
      if (sameMonth && refundVerified && !restoredAtRequest.storageCorrupted) {
        await _pendingTracker?.clear(PendingWriteDomain.tuition);
        if (emit.isDone || c.isCancelled) return;
        if (state.month != month || state.classroomFilter != requestedScope.classroomId) return;
        clearRestored = true;
        nextRestoredReadOk = false;
      } else if (sameMonth &&
          failures.isEmpty &&
          !restoredAtRequest.storageCorrupted &&
          restoredAtRequest.operationKind != 'record_payment') {
        nextRestoredReadOk = true;
      }
    }

    var clearPendingRefund = false;
    bool? nextPendingRefundReadOk;
    if (pendingRefund != null && identical(pendingRefund, state.pendingRefund) && refundRes.isSuccess) {
      final alreadyPaid =
          refundRes.valueOrNull?.any((r) => r.id == pendingRefund.refundId && r.status == 'paid') ?? false;
      if (alreadyPaid) {
        clearPendingRefund = true;
        nextPendingRefundReadOk = false;
      } else if (failures.isEmpty) {
        nextPendingRefundReadOk = true;
      }
    }

    final reconciled =
        clearRestored ||
        clearPendingRefund ||
        (pendingPayment == null &&
            pendingRefund == null &&
            restoredAtRequest == null &&
            recoveryAtRequest != null &&
            identical(recoveryAtRequest, state.writeRecoveryFailure) &&
            failures.isEmpty &&
            _pendingWriteScope == requestedScope);
    if (reconciled) {
      _pendingWriteScope = null;
      _pinnedWriteIdempotencyKey = null;
      await _pendingTracker?.clear(PendingWriteDomain.tuition);
      if (emit.isDone || c.isCancelled) return;
      if (state.month != month || state.classroomFilter != requestedScope.classroomId) return;
    }

    final pageData = invRes.valueOrNull;
    final rawInvoices = invRes.isSuccess ? (pageData?.items ?? const <AccountantInvoice>[]) : state.invoices;
    final filtered = state.statusFilter == 'overdue'
        ? rawInvoices.where((inv) => inv.isOverdue()).toList(growable: false)
        : rawInvoices;
    final nextPeriodRefundable = invRes.isSuccess
        ? (!state.hasActiveFilters
              ? rawInvoices.where((inv) => !inv.isCancelled && inv.paidAmount > 0).toList(growable: false)
              : <String, AccountantInvoice>{
                  for (final inv in state.periodRefundableInvoices)
                    if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
                  for (final inv in rawInvoices)
                    if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
                }.values.toList(growable: false))
        : state.periodRefundableInvoices;
    final partial = failures.firstOrNull;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        periodInfo: periodRes.valueOrNull,
        clearPeriodInfo: !periodRes.isSuccess,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        invoices: filtered,
        periodRefundableInvoices: nextPeriodRefundable,
        invoicePage: invRes.isSuccess ? (pageData?.page ?? 1) : state.invoicePage,
        invoiceTotalPages: invRes.isSuccess ? (pageData?.totalPages ?? 1) : state.invoiceTotalPages,
        invoiceTotal: invRes.isSuccess ? (pageData?.total ?? filtered.length) : state.invoiceTotal,
        loadingMoreInvoices: false,
        debtReport: debtRes.valueOrNull,
        clearDebtReport: !debtRes.isSuccess,
        loadingMoreDebts: false,
        feeSchedules: schedRes.valueOrNull ?? state.feeSchedules,
        refundRequests: refundRes.valueOrNull ?? state.refundRequests,
        lastUpdated: DateTime.now(),
        clearFailure: true,
        clearWriteRecoveryFailure: reconciled,
        clearPendingPayment: reconciled && pendingPayment == null,
        clearPendingRefund: clearPendingRefund,
        pendingRefundReadSucceeded: nextPendingRefundReadOk,
        clearRestoredPendingMarker: clearRestored,
        restoredMarkerReadSucceeded: nextRestoredReadOk,
        partialFailure: partial,
        clearPartialFailure: partial == null,
      ),
    );
    if (invRes.isSuccess && state.statusFilter == 'overdue' && state.invoices.isEmpty && state.hasMoreInvoices) {
      await _loadInvoicesOnly(emit, page: state.invoicePage + 1, append: true, maxPages: 9);
    }
  }

  Future<void> _loadInvoicesOnly(
    Emitter<AccountantTuitionState> emit, {
    int page = 1,
    bool append = false,
    int maxPages = 10,
  }) async {
    _invoicesCancel?.cancel();
    final c = _invoicesCancel = Cancellation();
    final isOverdue = state.statusFilter == 'overdue';
    final apiStatus = isOverdue ? null : state.statusFilter;
    final periodKey = state.month.periodKey;
    final classroomId = state.classroomFilter;
    final search = state.searchQuery;
    var nextPage = page;
    var scanned = 0;
    final acc = append ? <AccountantInvoice>[...state.invoices] : <AccountantInvoice>[];
    final seenIds = <String>{
      for (final inv in acc)
        if (inv.id.isNotEmpty) inv.id,
    };
    var lastPage = state.invoicePage;
    var lastTotalPages = state.invoiceTotalPages;
    var lastTotal = state.invoiceTotal;

    while (scanned < maxPages) {
      scanned++;
      final res = await _repo.getInvoices(
        periodKey: periodKey,
        classroomId: classroomId,
        status: apiStatus,
        search: search,
        page: nextPage,
        cancellation: c,
      );
      if (emit.isDone) return;
      if (c.isCancelled ||
          res.failureOrNull is CancelledFailure ||
          state.month.periodKey != periodKey ||
          state.classroomFilter != classroomId ||
          state.searchQuery != search ||
          (isOverdue ? state.statusFilter != 'overdue' : state.statusFilter != apiStatus)) {
        if (state.loadingMoreInvoices) emit(state.copyWith(loadingMoreInvoices: false));
        return;
      }
      final failure = res.failureOrNull;
      if (failure != null) {
        emit(
          state.copyWith(
            status: LoadStatus.success,
            invoices: scanned > 1 ? List.unmodifiable(acc) : null,
            invoicePage: scanned > 1 ? lastPage : null,
            invoiceTotalPages: scanned > 1 ? lastTotalPages : null,
            invoiceTotal: scanned > 1 ? lastTotal : null,
            loadingMoreInvoices: false,
            partialFailure: failure,
          ),
        );
        return;
      }
      final pageData = res.valueOrNull!;
      final incoming = isOverdue
          ? pageData.items.where((inv) => inv.isOverdue()).toList(growable: false)
          : pageData.items;
      for (final inv in incoming) {
        if (inv.id.isEmpty || seenIds.add(inv.id)) acc.add(inv);
      }
      lastPage = pageData.page;
      lastTotalPages = pageData.totalPages;
      lastTotal = pageData.total;
      final hasMore = lastPage < lastTotalPages && pageData.items.isNotEmpty;
      if (!isOverdue || acc.isNotEmpty || !hasMore) break;
      nextPage = lastPage + 1;
    }

    final mergedRefundable = <String, AccountantInvoice>{
      for (final inv in state.periodRefundableInvoices)
        if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
      for (final inv in acc)
        if (!inv.isCancelled && inv.paidAmount > 0) inv.id: inv,
    }.values.toList(growable: false);

    emit(
      state.copyWith(
        status: LoadStatus.success,
        invoices: List.unmodifiable(acc),
        periodRefundableInvoices: mergedRefundable,
        invoicePage: lastPage,
        invoiceTotalPages: lastTotalPages,
        invoiceTotal: lastTotal,
        loadingMoreInvoices: false,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadMoreDebts(Emitter<AccountantTuitionState> emit, DebtReportData currentDebts) async {
    final expectedMonth = state.month;
    final expectedClassroom = state.classroomFilter;
    emit(state.copyWith(loadingMoreDebts: true, clearSubmitFailure: true));
    _debtsCancel?.cancel();
    final c = _debtsCancel = Cancellation();
    final res = await _repo.getDebtReport(
      periodKey: expectedMonth.periodKey,
      classroomId: expectedClassroom,
      page: currentDebts.page + 1,
      cancellation: c,
    );
    if (emit.isDone || state.month != expectedMonth || state.classroomFilter != expectedClassroom) return;
    if (c.isCancelled || res.failureOrNull is CancelledFailure) {
      if (state.loadingMoreDebts) emit(state.copyWith(loadingMoreDebts: false));
      return;
    }
    final freshCurrent = state.debtReport;
    if (freshCurrent == null) {
      emit(state.copyWith(loadingMoreDebts: false));
      return;
    }
    res.fold(
      (f) => emit(state.copyWith(loadingMoreDebts: false, partialFailure: f)),
      (nextDebts) => emit(
        state.copyWith(
          debtReport: _mergeDebtReportData(freshCurrent, nextDebts),
          loadingMoreDebts: false,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _runOk<T>(
    Emitter<AccountantTuitionState> emit,
    Future<Result<T>> Function() action,
    String msg, {
    RecordPaymentInput? paymentInput,
    PayRefundInput? refundInput,
    String operationKind = 'tuition_write',
    String targetId = '',
    String idempotencyKey = '',
    bool replayPending = false,
  }) {
    return _runMutation(
      emit,
      () async => (await action()).map((_) => msg),
      paymentInput: paymentInput,
      refundInput: refundInput,
      operationKind: operationKind,
      targetId: targetId,
      idempotencyKey: idempotencyKey,
      replayPending: replayPending,
    );
  }

  Future<void> _runMutation(
    Emitter<AccountantTuitionState> emit,
    Future<Result<String>> Function() action, {
    bool clearPreview = false,
    RecordPaymentInput? paymentInput,
    PayRefundInput? refundInput,
    String operationKind = 'tuition_write',
    String targetId = '',
    String idempotencyKey = '',
    bool replayPending = false,
  }) async {
    final allowedReplay =
        (replayPending &&
            paymentInput != null &&
            identical(paymentInput, state.pendingPayment) &&
            state.pendingPaymentReadSucceeded &&
            paymentInput.idempotencyKey?.trim().isNotEmpty == true) ||
        (replayPending &&
            refundInput != null &&
            identical(refundInput, state.pendingRefund) &&
            state.pendingRefundReadSucceeded &&
            refundInput.idempotencyKey?.trim().isNotEmpty == true) ||
        (paymentInput == null &&
            refundInput == null &&
            idempotencyKey.trim().isNotEmpty &&
            idempotencyKey == _pinnedWriteIdempotencyKey &&
            state.pendingPayment == null &&
            state.pendingRefund == null &&
            state.restoredPendingMarker == null);
    if (_writeInFlight || (!state.canMutate && !allowedReplay)) return;
    _writeInFlight = true;
    final effectiveKey = paymentInput?.idempotencyKey ?? refundInput?.idempotencyKey ?? idempotencyKey;
    _pinnedWriteIdempotencyKey = effectiveKey.trim().isNotEmpty ? effectiveKey : null;
    _loadCancel?.cancel();
    _invoicesCancel?.cancel();
    _debtsCancel?.cancel();
    _pendingWriteScope = (month: state.month, classroomId: state.classroomFilter);
    await _pendingTracker?.record(
      domain: PendingWriteDomain.tuition,
      operationKind: paymentInput != null ? 'record_payment' : (refundInput != null ? 'pay_refund' : operationKind),
      targetId: paymentInput?.invoiceId ?? refundInput?.refundId ?? targetId,
      scopeKey: state.month.monthKey,
      idempotencyKey: effectiveKey,
    );
    if (emit.isDone) {
      _writeInFlight = false;
      return;
    }
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        pendingPayment: paymentInput,
        pendingPaymentReadSucceeded: false,
        clearPendingPayment: paymentInput == null,
        pendingRefund: refundInput,
        pendingRefundReadSucceeded: false,
        clearPendingRefund: refundInput == null,
        clearFeedback: true,
      ),
    );
    try {
      final res = await action();
      if (emit.isDone) return;
      await res.fold(
        (f) async {
          final isUnknown = f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure;
          final isRecovery = isUnknown || f is ConflictFailure;
          if (!isUnknown) {
            await _pendingTracker?.clear(PendingWriteDomain.tuition);
          }
          if (!isRecovery) _pendingWriteScope = null;
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              submitFailure: f,
              writeRecoveryFailure: isRecovery ? f : null,
              clearWriteRecoveryFailure: !isRecovery,
              clearPendingPayment: !isUnknown,
              clearPendingRefund: !isUnknown,
            ),
          );
        },
        (msg) async {
          _pendingWriteScope = null;
          _pinnedWriteIdempotencyKey = null;
          await _pendingTracker?.clear(PendingWriteDomain.tuition);
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.success,
              feedbackMessage: msg,
              clearBulkPreview: clearPreview,
              clearPendingPayment: true,
              clearPendingRefund: true,
              clearRestoredPendingMarker: true,
              clearWriteRecoveryFailure: true,
              pendingPaymentReadSucceeded: false,
              pendingRefundReadSucceeded: false,
              restoredMarkerReadSucceeded: false,
            ),
          );
          await _loadAll(emit, month: state.month);
          if (emit.isDone) return;
          emit(state.copyWith(submitStatus: SubmitStatus.idle));
        },
      );
    } finally {
      _writeInFlight = false;
    }
  }

  Future<void> _onBulkPreviewed(AccountantTuitionBulkPreviewed event, Emitter<AccountantTuitionState> emit) async {
    if (!state.canMutate || _writeInFlight) return;
    final requestedInput = event.input;
    final requestedPeriod = requestedInput.period;
    final generation = ++_bulkPreviewGeneration;
    emit(
      state.copyWith(
        bulkPreviewLoading: true,
        clearBulkPreview: true,
        clearSubmitFailure: true,
        clearPartialFailure: true,
      ),
    );
    final res = await _repo.previewBulkTuition(requestedInput);
    if (emit.isDone || generation != _bulkPreviewGeneration || requestedPeriod != state.month.periodKey) return;
    res.fold(
      (f) => emit(state.copyWith(bulkPreviewLoading: false, clearBulkPreview: true, partialFailure: f)),
      (preview) =>
          emit(state.copyWith(bulkPreviewLoading: false, bulkPreview: preview, bulkPreviewInput: requestedInput)),
    );
  }

  Future<void> _onInvoiceWrite(AccountantTuitionInvoiceWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionRestoredMarkerReconciled() => () async {
        if (_writeInFlight || state.restoredPendingMarker == null || !state.restoredMarkerReadSucceeded) return;
        await _pendingTracker?.clear(PendingWriteDomain.tuition);
        if (emit.isDone) return;
        emit(
          state.copyWith(
            clearRestoredPendingMarker: true,
            restoredMarkerReadSucceeded: false,
            clearWriteRecoveryFailure: state.pendingPayment == null && state.pendingRefund == null,
            clearSubmitFailure: true,
          ),
        );
      }(),
      AccountantTuitionPendingPaymentRetried() =>
        state.pendingPayment == null
            ? Future<void>.value()
            : _runOk(
                emit,
                () => _repo.recordPayment(state.pendingPayment!),
                PureL10n.pAcctPaymentRecordedSuccess(),
                paymentInput: state.pendingPayment,
                replayPending: true,
              ),
      AccountantTuitionPaymentRecorded(:final input) => _runOk(
        emit,
        () => _repo.recordPayment(input),
        PureL10n.pAcctPaymentRecordedSuccess(),
        paymentInput: input,
      ),
      AccountantTuitionAdjusted(:final input) => _runOk(
        emit,
        () => _repo.adjustInvoice(input),
        PureL10n.pAcctInvoiceAdjustedSuccess(),
      ),
      AccountantTuitionBulkCreated(:final input) => () async {
        if (!state.canMutate || _writeInFlight || state.isPeriodClosed) return;
        final preview = state.bulkPreview;
        if (preview == null ||
            !preview.hasCreatableStudents ||
            !state.isBulkPreviewValidFor(input) ||
            input.period != state.month.periodKey) {
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              submitFailure: const ValidationFailure(code: 'BULK_PREVIEW_MISMATCH'),
              clearBulkPreview: true,
            ),
          );
          return;
        }
        await _runMutation(emit, () => _repo.createBulkTuition(input), clearPreview: true);
      }(),
      AccountantTuitionDebtReminded(:final overdueOnly) => _runMutation(
        emit,
        () async => (await _repo.sendDebtReminders(
          periodKey: state.month.periodKey,
          classroomId: state.classroomFilter,
          overdueOnly: overdueOnly,
        )).map((r) => r.message),
      ),
    };
  }

  Future<void> _onFeeScheduleWrite(AccountantTuitionFeeScheduleWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionFeeScheduleSaved(:final input) => _runOk(
        emit,
        () => _repo.saveFeeSchedule(input),
        PureL10n.pAcctFeeScheduleSavedSuccess(),
      ),
      AccountantTuitionFeeScheduleDeleted(:final scheduleId) => _runOk(
        emit,
        () => _repo.deleteFeeSchedule(scheduleId),
        PureL10n.pAcctFeeScheduleDeletedSuccess(),
      ),
    };
  }

  Future<void> _onRefundWrite(AccountantTuitionRefundWriteEvent event, Emitter<AccountantTuitionState> emit) {
    return switch (event) {
      AccountantTuitionRefundCreated(:final input) => _runOk(
        emit,
        () => _repo.createRefundRequest(input),
        PureL10n.pAcctRefundCreatedSuccess(),
      ),
      AccountantTuitionRefundPaid(:final input) => _runOk(
        emit,
        () => _repo.payRefundRequest(input),
        PureL10n.pAcctRefundPaidSuccess(),
        refundInput: input,
        operationKind: 'pay_refund',
        targetId: input.refundId,
        idempotencyKey: input.idempotencyKey ?? '',
      ),
      AccountantTuitionPendingRefundRetried() =>
        state.pendingRefund == null
            ? Future<void>.value()
            : _runOk(
                emit,
                () => _repo.payRefundRequest(state.pendingRefund!),
                PureL10n.pAcctRefundPaidSuccess(),
                refundInput: state.pendingRefund,
                operationKind: 'pay_refund',
                targetId: state.pendingRefund!.refundId,
                idempotencyKey: state.pendingRefund!.idempotencyKey ?? '',
                replayPending: true,
              ),
    };
  }

  Future<void> _onPaymentsLoaded(AccountantTuitionPaymentsLoaded event, Emitter<AccountantTuitionState> emit) async {
    if (_writeInFlight) return;
    final pending = state.pendingPayment;
    final restored = state.restoredPendingMarker;
    final verifyingPending = pending != null && pending.invoiceId == event.invoiceId;
    final verifyingRestored =
        restored != null &&
        !restored.storageCorrupted &&
        restored.operationKind == 'record_payment' &&
        restored.targetId == event.invoiceId;
    emit(
      state.copyWith(
        paymentsStatus: LoadStatus.loading,
        invoicePayments: const [],
        clearReceipt: true,
        pendingPaymentReadSucceeded: verifyingPending ? false : null,
        restoredMarkerReadSucceeded: verifyingRestored ? false : null,
      ),
    );
    _paymentsCancel?.cancel();
    final c = _paymentsCancel = Cancellation();
    final res = await _repo.getInvoicePayments(event.invoiceId, cancellation: c);
    if (emit.isDone || c.isCancelled || res.failureOrNull is CancelledFailure) return;
    res.fold((f) => emit(state.copyWith(paymentsStatus: LoadStatus.failure, submitFailure: f)), (items) {
      final scopeMatches = items.every((item) => item.invoiceId == event.invoiceId && item.id.isNotEmpty);
      emit(
        state.copyWith(
          paymentsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          invoicePayments: items,
          pendingPaymentReadSucceeded: verifyingPending && identical(pending, state.pendingPayment)
              ? scopeMatches
              : null,
          restoredMarkerReadSucceeded: verifyingRestored && identical(restored, state.restoredPendingMarker)
              ? scopeMatches
              : null,
        ),
      );
    });
  }

  Future<void> _onReceiptLoaded(AccountantTuitionReceiptLoaded event, Emitter<AccountantTuitionState> emit) async {
    emit(state.copyWith(receiptStatus: LoadStatus.loading, clearReceipt: true));
    _receiptCancel?.cancel();
    final c = _receiptCancel = Cancellation();
    final res = await _repo.getPaymentReceipt(event.paymentId, cancellation: c);
    if (emit.isDone || c.isCancelled || res.failureOrNull is CancelledFailure) return;
    res.fold(
      (f) => emit(state.copyWith(receiptStatus: LoadStatus.failure, submitFailure: f)),
      (receipt) => emit(state.copyWith(receiptStatus: LoadStatus.success, selectedReceipt: receipt)),
    );
  }
}

DebtReportData _mergeDebtReportData(DebtReportData current, DebtReportData next) {
  final seenIds = <String>{
    for (final item in current.items)
      if (item.invoice.id.isNotEmpty) item.invoice.id,
  };
  final mergedItems = <DebtInvoiceItem>[
    ...current.items,
    for (final item in next.items)
      if (item.invoice.id.isEmpty || seenIds.add(item.invoice.id)) item,
  ];
  return DebtReportData(
    totalDebt: next.totalDebt,
    overdueDebt: next.overdueDebt,
    totalInvoices: next.totalInvoices,
    items: List.unmodifiable(mergedItems),
    page: next.page,
    totalPages: next.totalPages,
  );
}
