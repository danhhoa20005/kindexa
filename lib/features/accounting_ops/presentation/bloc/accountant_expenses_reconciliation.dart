part of 'accountant_expenses_bloc.dart';

/// Đối soát hậu điều kiện chứng từ/phiếu lương và khôi phục dấu vết xuyên tiến trình (`KX-01`, `KX-03`).
extension _AccountantExpensesReconciliation on AccountantExpensesBloc {
  Future<void> _hydratePendingMarkerOnce(Emitter<AccountantExpensesState> emit) async {
    if (_hydratedMarker) return;
    _hydratedMarker = true;
    final tracker = _pendingTracker;
    if (tracker == null || state.pendingWrite != null || state.restoredPendingMarker != null) return;
    final marker = await tracker.read(PendingWriteDomain.expenses);
    if (marker == null || emit.isDone) return;
    emit(
      state.copyWith(
        restoredPendingMarker: marker,
        restoredMarkerReadSucceeded: false,
        writeRecoveryFailure: state.writeRecoveryFailure ?? const TimeoutFailure(isMutation: true),
      ),
    );
  }

  Future<void> _load(AccountingMonth month, Emitter<AccountantExpensesState> emit) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final pendingAtStart = state.pendingWrite;
    final markerAtStart = state.restoredPendingMarker;
    final recoveryAtStart = state.writeRecoveryFailure;

    var results = await (
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      _repo.getPayrollByMonth(month: month.month, year: month.year, cancellation: c),
      _repo.getExpenseOrders(cancellation: c),
      _repo.getPurchaseExpenses(month.periodKey, cancellation: c),
      _repo.getOperatingExpenseRequests(status: 'all', cancellation: c),
      _repo.getOperatingExpenses(month.monthKey, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled) return;

    var (periodRes, payrollRes, ordersRes, purchaseRes, opReqRes, opExpRes) = results;
    var failures = [
      periodRes.failureOrNull,
      payrollRes.failureOrNull,
      ordersRes.failureOrNull,
      purchaseRes.failureOrNull,
      opReqRes.failureOrNull,
      opExpRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    var anyOk =
        payrollRes.isSuccess ||
        ordersRes.isSuccess ||
        purchaseRes.isSuccess ||
        opReqRes.isSuccess ||
        opExpRes.isSuccess;

    // S-01: Chịu tải cold-start khi 6 truy vấn GET song song gặp lỗi máy chủ/timeout tạm thời lần mở đầu tiên.
    if (!anyOk && failures.isNotEmpty && failures.every((f) => f is ServerFailure || f is TimeoutFailure)) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (emit.isDone || c.isCancelled) return;
      results = await (
        _repo.getAccountingPeriod(month.monthKey, cancellation: c),
        _repo.getPayrollByMonth(month: month.month, year: month.year, cancellation: c),
        _repo.getExpenseOrders(cancellation: c),
        _repo.getPurchaseExpenses(month.periodKey, cancellation: c),
        _repo.getOperatingExpenseRequests(status: 'all', cancellation: c),
        _repo.getOperatingExpenses(month.monthKey, cancellation: c),
      ).wait;
      if (emit.isDone || c.isCancelled) return;
      (periodRes, payrollRes, ordersRes, purchaseRes, opReqRes, opExpRes) = results;
      failures = [
        periodRes.failureOrNull,
        payrollRes.failureOrNull,
        ordersRes.failureOrNull,
        purchaseRes.failureOrNull,
        opReqRes.failureOrNull,
        opExpRes.failureOrNull,
      ].whereType<Failure>().toList(growable: false);
      if (failures.any((f) => f is CancelledFailure)) return;
      anyOk =
          payrollRes.isSuccess ||
          ordersRes.isSuccess ||
          purchaseRes.isSuccess ||
          opReqRes.isSuccess ||
          opExpRes.isSuccess;
    }
    if (!anyOk) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: payrollRes.failureOrNull ?? purchaseRes.failureOrNull ?? failures.firstOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }

    var clearPending = false;
    var clearRestored = false;
    var clearRecovery = false;
    bool? nextPendingReadOk;
    bool? nextRestoredReadOk;

    final currentPending = state.pendingWrite;
    if (currentPending != null && identical(currentPending, pendingAtStart)) {
      if (currentPending.month == month) {
        final verified = _isPendingExpenseVerified(currentPending, payrollRes, purchaseRes, opReqRes, opExpRes);
        if (verified) {
          await _pendingTracker?.clear(PendingWriteDomain.expenses);
          if (emit.isDone || c.isCancelled) return;
          clearPending = true;
          clearRecovery = true;
          nextPendingReadOk = false;
        } else {
          nextPendingReadOk = _didPendingTargetReadSucceed(currentPending, payrollRes, purchaseRes, opReqRes, opExpRes);
        }
      }
    } else if (state.restoredPendingMarker != null && identical(state.restoredPendingMarker, markerAtStart)) {
      final marker = state.restoredPendingMarker!;
      final sameMonth = marker.scopeKey.isEmpty || marker.scopeKey == month.monthKey;
      if (sameMonth && _isRestoredMarkerVerified(marker, payrollRes, opReqRes, opExpRes)) {
        await _pendingTracker?.clear(PendingWriteDomain.expenses);
        if (emit.isDone || c.isCancelled) return;
        clearRestored = true;
        clearRecovery = true;
        nextRestoredReadOk = false;
      } else if (sameMonth && failures.isEmpty && !marker.storageCorrupted) {
        nextRestoredReadOk = true;
      }
    } else if (recoveryAtStart != null &&
        identical(recoveryAtStart, state.writeRecoveryFailure) &&
        failures.isEmpty &&
        (_conflictRecoveryMonth == null || _conflictRecoveryMonth == month)) {
      _conflictRecoveryMonth = null;
      clearRecovery = true;
    }

    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        periodInfo: periodRes.valueOrNull,
        clearPeriodInfo: !periodRes.isSuccess,
        payrollSummary: payrollRes.valueOrNull,
        clearPayrollSummary: !payrollRes.isSuccess,
        expenseOrders: ordersRes.valueOrNull ?? state.expenseOrders,
        purchaseExpenses: purchaseRes.valueOrNull,
        clearPurchaseExpenses: !purchaseRes.isSuccess,
        operatingRequests: opReqRes.valueOrNull ?? state.operatingRequests,
        operatingExpenses: opExpRes.valueOrNull,
        clearOperatingExpenses: !opExpRes.isSuccess,
        lastUpdated: DateTime.now(),
        clearFailure: true,
        clearPendingWrite: clearPending,
        pendingWriteReadSucceeded: nextPendingReadOk,
        clearRestoredPendingMarker: clearRestored,
        restoredMarkerReadSucceeded: nextRestoredReadOk,
        clearWriteRecoveryFailure: clearRecovery,
        partialFailure: partial,
        clearPartialFailure: partial == null,
      ),
    );
  }

  Future<void> _runMutation(
    Emitter<AccountantExpensesState> emit, {
    required PendingExpenseWrite pending,
    required Future<Result<String>> Function() action,
    bool replayPending = false,
  }) async {
    if (_writeInFlight) return;
    final allowedReplay =
        replayPending &&
        identical(pending, state.pendingWrite) &&
        pending.supportsSafeReplay &&
        state.pendingWriteReadSucceeded;
    if (!state.canMutate && !allowedReplay) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: const ConflictFailure(code: 'EXPENSE_WRITE_RECOVERY_LOCKED'),
          clearFeedback: true,
        ),
      );
      return;
    }

    _writeInFlight = true;
    _loadCancel?.cancel();
    await _pendingTracker?.record(
      domain: PendingWriteDomain.expenses,
      operationKind: pending.operationKind,
      targetId: pending.targetId,
      scopeKey: pending.month.monthKey,
      idempotencyKey: pending.idempotencyKey,
    );
    if (emit.isDone) {
      _writeInFlight = false;
      return;
    }

    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearFeedback: true,
        pendingWrite: pending,
        pendingWriteReadSucceeded: false,
      ),
    );
    try {
      final res = await action();
      if (emit.isDone) return;
      await res.fold(
        (f) async {
          final isUnknown = f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure;
          final isConflict = f is ConflictFailure;
          if (!isUnknown) {
            await _pendingTracker?.clear(PendingWriteDomain.expenses);
          }
          if (isConflict) {
            _conflictRecoveryMonth = pending.month;
          }
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.failure,
              submitFailure: f,
              writeRecoveryFailure: (isUnknown || isConflict) ? f : null,
              clearWriteRecoveryFailure: !(isUnknown || isConflict),
              pendingWrite: isUnknown ? pending : null,
              clearPendingWrite: !isUnknown,
              pendingWriteReadSucceeded: false,
            ),
          );
        },
        (msg) async {
          _conflictRecoveryMonth = null;
          await _pendingTracker?.clear(PendingWriteDomain.expenses);
          if (emit.isDone) return;
          emit(
            state.copyWith(
              submitStatus: SubmitStatus.success,
              feedbackMessage: msg,
              clearPendingWrite: true,
              clearRestoredPendingMarker: true,
              clearWriteRecoveryFailure: true,
              pendingWriteReadSucceeded: false,
              restoredMarkerReadSucceeded: false,
            ),
          );
          await _load(state.month, emit);
          if (emit.isDone) return;
          emit(state.copyWith(submitStatus: SubmitStatus.idle));
        },
      );
    } finally {
      _writeInFlight = false;
    }
  }

  Future<void> _retryPinnedPendingWrite(Emitter<AccountantExpensesState> emit) {
    final pending = state.pendingWrite;
    if (pending == null) return Future<void>.value();
    return switch (pending) {
      PendingPurchaseExpenseWrite(:final input) => _runMutation(
        emit,
        pending: pending,
        replayPending: true,
        action: () async =>
            (await _repo.recordPurchaseExpense(input)).map((_) => PureL10n.pAcctPurchaseRecordedSuccess()),
      ),
      PendingOperatingRequestWrite(:final input) => _runMutation(
        emit,
        pending: pending,
        replayPending: true,
        action: () async =>
            (await _repo.createOperatingExpenseRequest(input))
                .map((_) => PureL10n.pAcctOperatingRequestCreatedSuccess()),
      ),
      PendingOperatingExpenseWrite(:final input) => _runMutation(
        emit,
        pending: pending,
        replayPending: true,
        action: () async =>
            (await _repo.recordOperatingExpense(input)).map((_) => PureL10n.pAcctOperatingExpenseRecordedSuccess()),
      ),
      PendingPayrollAdjustedWrite() ||
      PendingPayrollReviewedWrite() ||
      PendingPayrollPaidWrite() ||
      PendingPayrollGeneratedWrite() ||
      PendingSalaryConfigWrite() => () async {
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: const ConflictFailure(code: 'EXPENSE_WRITE_RECOVERY_LOCKED'),
          ),
        );
      }(),
    };
  }

  Future<void> _acknowledgeRestoredMarker(Emitter<AccountantExpensesState> emit) async {
    if (_writeInFlight) return;
    final pending = state.pendingWrite;
    if (pending != null && !pending.supportsSafeReplay && state.pendingWriteReadSucceeded) {
      await _pendingTracker?.clear(PendingWriteDomain.expenses);
      if (emit.isDone) return;
      emit(
        state.copyWith(
          clearPendingWrite: true,
          pendingWriteReadSucceeded: false,
          clearWriteRecoveryFailure: state.restoredPendingMarker == null,
          clearSubmitFailure: true,
        ),
      );
      return;
    }
    if (state.restoredPendingMarker == null || !state.restoredMarkerReadSucceeded) return;
    await _pendingTracker?.clear(PendingWriteDomain.expenses);
    if (emit.isDone) return;
    emit(
      state.copyWith(
        clearRestoredPendingMarker: true,
        restoredMarkerReadSucceeded: false,
        clearWriteRecoveryFailure: state.pendingWrite == null,
        clearSubmitFailure: true,
      ),
    );
  }

  bool _didPendingTargetReadSucceed(
    PendingExpenseWrite pending,
    Result<PayrollMonthSummary> payrollRes,
    Result<PurchaseExpensePageData> purchaseRes,
    Result<List<OperatingExpenseRequestItem>> opReqRes,
    Result<OperatingExpensePageData> opExpRes,
  ) => switch (pending) {
    PendingPayrollAdjustedWrite() ||
    PendingPayrollReviewedWrite() ||
    PendingPayrollPaidWrite() ||
    PendingPayrollGeneratedWrite() ||
    PendingSalaryConfigWrite() => payrollRes.isSuccess,
    PendingPurchaseExpenseWrite() => purchaseRes.isSuccess,
    PendingOperatingRequestWrite() => opReqRes.isSuccess,
    PendingOperatingExpenseWrite() => opReqRes.isSuccess && opExpRes.isSuccess,
  };

  bool _isPendingExpenseVerified(
    PendingExpenseWrite pending,
    Result<PayrollMonthSummary> payrollRes,
    Result<PurchaseExpensePageData> purchaseRes,
    Result<List<OperatingExpenseRequestItem>> opReqRes,
    Result<OperatingExpensePageData> opExpRes,
  ) {
    switch (pending) {
      case PendingPayrollAdjustedWrite(:final input):
        final payrolls = payrollRes.valueOrNull?.payrolls;
        if (payrolls == null) return false;
        return payrolls.any(
          (p) =>
              p.id == input.payrollId &&
              p.otherAllowance == input.otherAllowance &&
              p.insuranceDeduction == input.insuranceDeduction &&
              p.advancePayment == input.advancePayment &&
              p.otherDeduction == input.otherDeduction &&
              p.insuranceConfirmed == input.insuranceConfirmed &&
              p.insuranceBasisNote.trim() == input.insuranceBasisNote.trim(),
        );
      case PendingPayrollReviewedWrite(:final payrollId):
        final payrolls = payrollRes.valueOrNull?.payrolls;
        if (payrolls == null) return false;
        return payrolls.any(
          (p) => p.id == payrollId && (p.status == 'reviewed' || p.status == 'confirmed' || p.status == 'paid'),
        );
      case PendingPayrollPaidWrite(:final input):
        final payrolls = payrollRes.valueOrNull?.payrolls;
        if (payrolls == null) return false;
        return payrolls.any((p) => p.id == input.payrollId && p.status == 'paid');
      case PendingPayrollGeneratedWrite():
        final payrolls = payrollRes.valueOrNull?.payrolls;
        return payrolls != null && payrolls.isNotEmpty;
      case PendingSalaryConfigWrite():
        return false;
      case PendingPurchaseExpenseWrite(:final input):
        final items = purchaseRes.valueOrNull?.items;
        if (items == null) return false;
        final doc = input.documentNumber.trim();
        final ref = input.method == 'cash' ? '' : input.transactionRef.trim();
        return items.any(
          (e) =>
              e.orderId == input.orderId &&
              e.amount == input.amount &&
              e.method == input.method &&
              e.documentNumber.trim() == doc &&
              (ref.isEmpty || e.transactionRef.trim() == ref),
        );
      case PendingOperatingRequestWrite(:final input):
        final requests = opReqRes.valueOrNull;
        if (requests == null) return false;
        return requests.any(
          (r) =>
              r.category == input.category &&
              r.payee.trim() == input.payee.trim() &&
              r.description.trim() == input.description.trim() &&
              r.amount == input.amount,
        );
      case PendingOperatingExpenseWrite(:final input):
        final reqPaid = opReqRes.valueOrNull?.any((r) => r.id == input.requestId && r.status == 'paid') ?? false;
        if (reqPaid) return true;
        final doc = input.documentNumber.trim();
        return opExpRes.valueOrNull?.items.any(
              (e) => e.approvalReference == 'DX-${input.requestId}' && (doc.isEmpty || e.documentNumber.trim() == doc),
            ) ??
            false;
    }
  }

  bool _isRestoredMarkerVerified(
    PendingWriteMarker marker,
    Result<PayrollMonthSummary> payrollRes,
    Result<List<OperatingExpenseRequestItem>> opReqRes,
    Result<OperatingExpensePageData> opExpRes,
  ) {
    if (marker.storageCorrupted || marker.targetId.isEmpty) return false;
    return switch (marker.operationKind) {
      'payroll_reviewed' =>
        payrollRes.valueOrNull?.payrolls.any(
              (p) =>
                  p.id == marker.targetId && (p.status == 'reviewed' || p.status == 'confirmed' || p.status == 'paid'),
            ) ??
            false,
      'payroll_paid' =>
        payrollRes.valueOrNull?.payrolls.any((p) => p.id == marker.targetId && p.status == 'paid') ?? false,
      'operating_expense' =>
        (opReqRes.valueOrNull?.any((r) => r.id == marker.targetId && r.status == 'paid') ?? false) ||
            (opExpRes.valueOrNull?.items.any((e) => e.approvalReference == 'DX-${marker.targetId}') ?? false),
      _ => false,
    };
  }
}
