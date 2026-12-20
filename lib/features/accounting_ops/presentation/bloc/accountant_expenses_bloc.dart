import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/pending_write_marker_tracker.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_expenses_event.dart';
part 'accountant_expenses_reconciliation.dart';
part 'accountant_expenses_state.dart';

/// BLoC quản lý Bảng lương (che lương mặc định), Chi mua sắm & Chi vận hành (`KX-01`, `KX-03`).
///
/// SECURITY:
/// - Không có thao tác chuyển trạng thái `confirmed` (chỉ dành cho Hiệu trưởng).
/// - Không cập nhật tiền lạc quan; giữ nguyên intent + `Idempotency-Key` khi kết quả chưa xác định.
/// - Chặn mọi thao tác ghi xung đột cho tới khi truy vấn đúng chứng từ xác minh hậu điều kiện.
class AccountantExpensesBloc extends Bloc<AccountantExpensesEvent, AccountantExpensesState> {
  AccountantExpensesBloc(
    this._repo, {
    AccountingMonth? initialMonth,
    ScopedPendingWriteTracker? pendingWriteTracker,
    String Function()? idempotencyKeyGenerator,
  }) : _pendingTracker = pendingWriteTracker,
       _nextIdempotencyKey = idempotencyKeyGenerator ?? generateIdempotencyKey,
       super(AccountantExpensesState(month: initialMonth)) {
    on<AccountantExpensesScopeLoadEvent>(_onScopeLoad, transformer: restartable());
    on<AccountantExpensesUiEvent>(_onUiEvent);
    on<AccountantExpensesRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantPayrollWriteEvent>(_onPayrollWrite, transformer: droppable());
    on<AccountantExpenseDisburseWriteEvent>(_onExpenseWrite, transformer: droppable());
    on<AccountantSalaryConfigsRequested>(_onSalaryConfigsRequested, transformer: restartable());
  }

  final AccountingOpsRepository _repo;
  final ScopedPendingWriteTracker? _pendingTracker;
  final String Function() _nextIdempotencyKey;
  Cancellation? _loadCancel;
  Cancellation? _salaryConfigsCancel;
  bool _writeInFlight = false;
  bool _hydratedMarker = false;
  AccountingMonth? _conflictRecoveryMonth;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _salaryConfigsCancel?.cancel();
    return super.close();
  }

  Future<void> _onScopeLoad(AccountantExpensesScopeLoadEvent event, Emitter<AccountantExpensesState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final target = switch (event) {
      AccountantExpensesStarted(:final month) => month ?? state.month,
      AccountantExpensesMonthChanged(:final month) => month,
    };
    final clearMonthData = event is AccountantExpensesMonthChanged || target != state.month;
    emit(
      state.copyWith(
        month: target,
        status: LoadStatus.loading,
        clearPeriodInfo: clearMonthData,
        clearPayrollSummary: clearMonthData,
        clearPurchaseExpenses: clearMonthData,
        clearOperatingExpenses: clearMonthData,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _load(target, emit);
  }

  void _onUiEvent(AccountantExpensesUiEvent event, Emitter<AccountantExpensesState> emit) {
    switch (event) {
      case AccountantExpensesSegmentChanged(:final segment):
        emit(state.copyWith(segment: segment));
      case AccountantSalaryRevealToggled():
        emit(state.copyWith(salaryRevealed: !state.salaryRevealed));
      case AccountantSalaryHidden():
        if (state.salaryRevealed) emit(state.copyWith(salaryRevealed: false));
    }
  }

  Future<void> _onRefreshed(AccountantExpensesRefreshed event, Emitter<AccountantExpensesState> emit) async {
    if (_writeInFlight) return;
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : state.status,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _load(state.month, emit);
  }

  Future<void> _onPayrollWrite(AccountantPayrollWriteEvent event, Emitter<AccountantExpensesState> emit) {
    final month = state.month;
    return switch (event) {
      AccountantPayrollAdjusted(:final input) => _runMutation(
        emit,
        pending: PendingPayrollAdjustedWrite(month: month, input: input),
        action: () async =>
            (await _repo.updatePayrollAdjustments(input)).map((_) => PureL10n.pAcctPayrollAdjustedSuccess()),
      ),
      AccountantPayrollMarkedReviewed(:final payrollId) => _runMutation(
        emit,
        pending: PendingPayrollReviewedWrite(month: month, payrollId: payrollId),
        action: () async =>
            (await _repo.markPayrollReviewed(payrollId)).map((_) => PureL10n.pAcctPayrollReviewedSuccess()),
      ),
      AccountantPayrollMarkedPaid(:final input) => _runMutation(
        emit,
        pending: PendingPayrollPaidWrite(month: month, input: input),
        action: () async => (await _repo.markPayrollPaid(input)).map((_) => PureL10n.pAcctPayrollPaidSuccess()),
      ),
      AccountantPayrollGenerated() => _runMutation(
        emit,
        pending: PendingPayrollGeneratedWrite(month: month),
        action: () => _repo.generateMonthlyPayroll(month: month.month, year: month.year),
      ),
      AccountantSalaryConfigUpdated(:final input) => _runMutation(
        emit,
        pending: PendingSalaryConfigWrite(month: month, input: input),
        action: () async {
          final res = await _repo.updateSalaryConfig(input);
          if (res.isSuccess) {
            final reloaded = await _repo.getSalaryConfigs();
            reloaded.fold((_) {}, (list) => emit(state.copyWith(salaryConfigs: list)));
          }
          return res.map((_) => PureL10n.pAcctSalaryConfigUpdatedSuccess());
        },
      ),
    };
  }

  Future<void> _onSalaryConfigsRequested(
    AccountantSalaryConfigsRequested event,
    Emitter<AccountantExpensesState> emit,
  ) async {
    _salaryConfigsCancel?.cancel();
    final c = _salaryConfigsCancel = Cancellation();
    emit(state.copyWith(salaryConfigsLoading: true));
    final res = await _repo.getSalaryConfigs(cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold((f) {
      if (f is CancelledFailure) return;
      emit(state.copyWith(salaryConfigsLoading: false, submitFailure: f));
    }, (items) => emit(state.copyWith(salaryConfigsLoading: false, salaryConfigs: items)));
  }

  Future<void> _onExpenseWrite(AccountantExpenseDisburseWriteEvent event, Emitter<AccountantExpensesState> emit) {
    final month = state.month;
    return switch (event) {
      AccountantPurchaseExpenseRecorded(:final input) => () {
        final pinned = _withPinnedPurchaseKey(input);
        return _runMutation(
          emit,
          pending: PendingPurchaseExpenseWrite(month: month, input: pinned),
          action: () async =>
              (await _repo.recordPurchaseExpense(pinned)).map((_) => PureL10n.pAcctPurchaseRecordedSuccess()),
        );
      }(),
      AccountantOperatingRequestCreated(:final input) => () {
        final pinned = _withPinnedOperatingRequestKey(input);
        return _runMutation(
          emit,
          pending: PendingOperatingRequestWrite(month: month, input: pinned),
          action: () async =>
              (await _repo.createOperatingExpenseRequest(pinned))
                  .map((_) => PureL10n.pAcctOperatingRequestCreatedSuccess()),
        );
      }(),
      AccountantOperatingExpenseRecorded(:final input) => () {
        final pinned = _withPinnedOperatingExpenseKey(input);
        return _runMutation(
          emit,
          pending: PendingOperatingExpenseWrite(month: month, input: pinned),
          action: () async =>
              (await _repo.recordOperatingExpense(pinned)).map((_) => PureL10n.pAcctOperatingExpenseRecordedSuccess()),
        );
      }(),
      AccountantExpensesPendingWriteRetried() => _retryPinnedPendingWrite(emit),
      AccountantExpensesRestoredMarkerReconciled() => _acknowledgeRestoredMarker(emit),
    };
  }

  RecordPurchaseExpenseInput _withPinnedPurchaseKey(RecordPurchaseExpenseInput input) {
    if (input.idempotencyKey?.trim().isNotEmpty == true) return input;
    return RecordPurchaseExpenseInput(
      orderId: input.orderId,
      amount: input.amount,
      paidAt: input.paidAt,
      method: input.method,
      documentNumber: input.documentNumber,
      transactionRef: input.transactionRef,
      note: input.note,
      idempotencyKey: _nextIdempotencyKey(),
    );
  }

  CreateOperatingRequestInput _withPinnedOperatingRequestKey(CreateOperatingRequestInput input) {
    if (input.idempotencyKey?.trim().isNotEmpty == true) return input;
    return CreateOperatingRequestInput(
      category: input.category,
      payee: input.payee,
      description: input.description,
      amount: input.amount,
      idempotencyKey: _nextIdempotencyKey(),
    );
  }

  RecordOperatingExpenseInput _withPinnedOperatingExpenseKey(RecordOperatingExpenseInput input) {
    if (input.idempotencyKey?.trim().isNotEmpty == true) return input;
    return RecordOperatingExpenseInput(
      requestId: input.requestId,
      paidAt: input.paidAt,
      method: input.method,
      documentNumber: input.documentNumber,
      transactionRef: input.transactionRef,
      note: input.note,
      idempotencyKey: _nextIdempotencyKey(),
    );
  }
}
