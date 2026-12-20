import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/accounting_inputs.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../../domain/repositories/accounting_ops_repository.dart';

part 'accountant_cashbook_event.dart';
part 'accountant_cashbook_state.dart';

/// BLoC quản lý Sổ quỹ, Đối soát cuối ngày và Nhật ký kiểm toán lương (`category=payroll`).
class AccountantCashbookBloc extends Bloc<AccountantCashbookEvent, AccountantCashbookState> {
  AccountantCashbookBloc(this._repo, {AccountingMonth? initialMonth})
    : super(AccountantCashbookState(month: initialMonth)) {
    on<AccountantCashbookStarted>(_onStarted, transformer: restartable());
    on<AccountantCashbookMonthChanged>(_onMonthChanged, transformer: restartable());
    on<AccountantCashbookSegmentChanged>(_onSegmentChanged);
    on<AccountantCashbookRefreshed>(_onRefreshed, transformer: droppable());
    on<AccountantCashbookMoreEntriesLoaded>(_onMoreEntriesLoaded, transformer: droppable());
    on<AccountantAuditMoreLoaded>(_onMoreAuditLoaded, transformer: droppable());
    on<AccountantReconciliationSaved>(_onReconciliationSaved, transformer: droppable());
  }

  final AccountingOpsRepository _repo;
  Cancellation? _loadCancel;
  Cancellation? _entriesMoreCancel;
  Cancellation? _auditMoreCancel;
  int _loadGen = 0;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _entriesMoreCancel?.cancel();
    _auditMoreCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(AccountantCashbookStarted event, Emitter<AccountantCashbookState> emit) async {
    final target = event.month ?? state.month;
    final monthChanged = target != state.month;
    emit(
      state.copyWith(
        month: target,
        status: LoadStatus.loading,
        payrollAuditAvailable: event.includePayrollAudit,
        auditLogs: event.includePayrollAudit ? null : const [],
        auditTotal: event.includePayrollAudit ? null : 0,
        auditPage: event.includePayrollAudit ? null : 1,
        auditTotalPages: event.includePayrollAudit ? null : 1,
        clearPeriodInfo: monthChanged,
        clearCashbook: monthChanged,
        clearSummary: monthChanged,
        cashbookPage: monthChanged ? 1 : null,
        cashbookTotalPages: monthChanged ? 1 : null,
        loadingMoreEntries: monthChanged ? false : null,
        loadingMoreAudit: monthChanged ? false : null,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _load(target, emit);
  }

  Future<void> _onMonthChanged(AccountantCashbookMonthChanged event, Emitter<AccountantCashbookState> emit) async {
    if (state.writeRecoveryFailure != null) return;
    emit(
      state.copyWith(
        month: event.month,
        status: LoadStatus.loading,
        clearPeriodInfo: true,
        clearCashbook: true,
        clearSummary: true,
        cashbookPage: 1,
        cashbookTotalPages: 1,
        loadingMoreEntries: false,
        loadingMoreAudit: false,
        clearFailure: true,
        clearPartialFailure: true,
        clearSubmitFailure: true,
      ),
    );
    await _load(event.month, emit);
  }

  void _onSegmentChanged(AccountantCashbookSegmentChanged event, Emitter<AccountantCashbookState> emit) {
    emit(state.copyWith(segment: event.segment));
  }

  Future<void> _onRefreshed(AccountantCashbookRefreshed event, Emitter<AccountantCashbookState> emit) async {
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

  Future<void> _load(AccountingMonth month, Emitter<AccountantCashbookState> emit) async {
    final gen = ++_loadGen;
    final shouldFetchAudit = state.payrollAuditAvailable;
    _loadCancel?.cancel();
    _entriesMoreCancel?.cancel();
    _auditMoreCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final (cashRes, summaryRes, periodRes, auditRes) = await (
      _repo.getCashbook(fromDateKey: month.fromDateKey, toDateKey: month.toDateKey, cancellation: c),
      _repo.getAccountingSummary(month.monthKey, cancellation: c),
      _repo.getAccountingPeriod(month.monthKey, cancellation: c),
      shouldFetchAudit
          ? _repo.getPayrollAuditLogs(cancellation: c)
          : Future<Result<PayrollAuditPageData>>.value(
              const Result.success(PayrollAuditPageData(items: [], page: 1, pageSize: 10, total: 0)),
            ),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    final auditForbidden = shouldFetchAudit && auditRes.failureOrNull is ForbiddenFailure;
    final failures = [
      cashRes.failureOrNull,
      summaryRes.failureOrNull,
      periodRes.failureOrNull,
      if (!auditForbidden) auditRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!cashRes.isSuccess && !summaryRes.isSuccess && (!shouldFetchAudit || auditForbidden || !auditRes.isSuccess)) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure:
              cashRes.failureOrNull ?? summaryRes.failureOrNull ?? periodRes.failureOrNull ?? auditRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }

    final cashbook = cashRes.valueOrNull;
    final auditPage = auditRes.valueOrNull;
    final nextAuditAvailable = shouldFetchAudit && !auditForbidden;
    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        cashbook: cashbook,
        clearCashbook: !cashRes.isSuccess,
        cashbookPage: cashbook?.page ?? 1,
        cashbookTotalPages: cashbook?.totalPages ?? 1,
        loadingMoreEntries: false,
        summary: summaryRes.valueOrNull,
        clearSummary: !summaryRes.isSuccess,
        periodInfo: periodRes.valueOrNull,
        clearPeriodInfo: !periodRes.isSuccess,
        payrollAuditAvailable: nextAuditAvailable,
        auditLogs: nextAuditAvailable ? (auditPage?.items ?? state.auditLogs) : const [],
        auditPage: nextAuditAvailable ? (auditPage?.page ?? 1) : 1,
        auditTotalPages: nextAuditAvailable ? (auditPage?.totalPages ?? 1) : 1,
        auditTotal: nextAuditAvailable ? (auditPage?.total ?? state.auditTotal) : 0,
        loadingMoreAudit: false,
        lastUpdated: DateTime.now(),
        clearFailure: true,
        clearWriteRecoveryFailure: cashRes.isSuccess,
        partialFailure: partial,
        clearPartialFailure: partial == null,
      ),
    );
  }

  Future<void> _onMoreEntriesLoaded(
    AccountantCashbookMoreEntriesLoaded event,
    Emitter<AccountantCashbookState> emit,
  ) async {
    if (state.cashbook == null || state.loadingMoreEntries || !state.hasMoreEntries) return;
    final expectedGen = _loadGen;
    final expectedMonth = state.month;
    emit(state.copyWith(loadingMoreEntries: true, clearSubmitFailure: true));
    _entriesMoreCancel?.cancel();
    final c = _entriesMoreCancel = Cancellation();
    final res = await _repo.getCashbook(
      fromDateKey: expectedMonth.fromDateKey,
      toDateKey: expectedMonth.toDateKey,
      page: state.cashbookPage + 1,
      cancellation: c,
    );
    if (emit.isDone || expectedGen != _loadGen || state.month != expectedMonth) return;
    if (c.isCancelled || res.failureOrNull is CancelledFailure) {
      if (state.loadingMoreEntries) emit(state.copyWith(loadingMoreEntries: false));
      return;
    }
    final freshCurrent = state.cashbook;
    if (freshCurrent == null) return;
    res.fold(
      (f) => emit(state.copyWith(loadingMoreEntries: false, submitStatus: SubmitStatus.failure, submitFailure: f)),
      (nextSnap) => _emitMergedCashbook(emit, freshCurrent, nextSnap),
    );
  }

  void _emitMergedCashbook(Emitter<AccountantCashbookState> emit, CashbookSnapshot current, CashbookSnapshot nextSnap) {
    final merged = [
      ...current.entries,
      ...nextSnap.entries.where((e) => !current.entries.any((old) => old.id == e.id && old.source == e.source)),
    ];
    emit(
      state.copyWith(
        cashbook: CashbookSnapshot(
          entries: List.unmodifiable(merged),
          daily: nextSnap.daily,
          overall: nextSnap.overall,
          totalEntries: nextSnap.totalEntries,
          page: nextSnap.page,
          totalPages: nextSnap.totalPages,
        ),
        cashbookPage: nextSnap.page,
        cashbookTotalPages: nextSnap.totalPages,
        loadingMoreEntries: false,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _onMoreAuditLoaded(AccountantAuditMoreLoaded event, Emitter<AccountantCashbookState> emit) async {
    if (state.loadingMoreAudit || !state.hasMoreAudit) return;
    emit(state.copyWith(loadingMoreAudit: true, clearSubmitFailure: true));
    _auditMoreCancel?.cancel();
    final c = _auditMoreCancel = Cancellation();
    final res = await _repo.getPayrollAuditLogs(page: state.auditPage + 1, cancellation: c);
    if (emit.isDone) return;
    if (c.isCancelled || res.failureOrNull is CancelledFailure) {
      if (state.loadingMoreAudit) emit(state.copyWith(loadingMoreAudit: false));
      return;
    }
    res.fold(
      (f) => emit(state.copyWith(loadingMoreAudit: false, submitStatus: SubmitStatus.failure, submitFailure: f)),
      (pageData) {
        final merged = [
          ...state.auditLogs,
          ...pageData.items.where((e) => !state.auditLogs.any((old) => old.id == e.id && old.source == e.source)),
        ];
        emit(
          state.copyWith(
            auditLogs: List.unmodifiable(merged),
            auditPage: pageData.page,
            auditTotalPages: pageData.totalPages,
            auditTotal: pageData.total,
            loadingMoreAudit: false,
          ),
        );
      },
    );
  }

  /// Lưu đối soát cuối ngày — chờ xác nhận từ server rồi tải lại toàn bộ số liệu đối chiếu.
  Future<void> _onReconciliationSaved(
    AccountantReconciliationSaved event,
    Emitter<AccountantCashbookState> emit,
  ) async {
    if (state.submitStatus == SubmitStatus.submitting || state.writeRecoveryFailure != null) return;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.saveDailyReconciliation(event.input);
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        final isRecovery =
            f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure || f is ConflictFailure;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: f,
            writeRecoveryFailure: isRecovery ? f : null,
            clearWriteRecoveryFailure: !isRecovery,
          ),
        );
      },
      (msg) async {
        emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: msg));
        await _load(state.month, emit);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }
}
