import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_payroll_comms_event.dart';
import 'hr_payroll_comms_state.dart';

export 'hr_payroll_comms_event.dart';
export 'hr_payroll_comms_state.dart';

/// BLoC điều phối bảng lương nháp, bảng công, thông báo nội bộ & kiểm toán HR (Tab 4 HR).
class HrPayrollCommsBloc extends Bloc<HrPayrollCommsEvent, HrPayrollCommsState> {
  HrPayrollCommsBloc(this._repo, {HrPayrollMonth? initialMonth})
    : super(HrPayrollCommsState(month: initialMonth ?? HrPayrollMonth.fromDate(SchoolTime.now()))) {
    on<HrPayrollCommsStarted>(_onStarted, transformer: restartable());
    on<HrPayrollCommsRefreshed>(_onRefreshed, transformer: restartable());
    on<HrPayrollCommsSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<HrPayrollMonthChanged>(_onMonthChanged, transformer: restartable());
    on<HrPayrollSalaryRevealToggled>((_, emit) => emit(state.copyWith(salaryRevealed: !state.salaryRevealed)));
    on<HrPayrollSalaryRevealHidden>((_, emit) => emit(state.copyWith(salaryRevealed: false)));
    on<HrDraftPayrollGenerated>(_onGeneratePayroll, transformer: droppable());
    on<HrMonthlyTimesheetPublished>(_onPublishTimesheet, transformer: sequential());
    on<HrInternalAnnouncementSent>(_onSendAnnouncement, transformer: droppable());
    on<HrAuditCategoryChanged>(_onAuditCategoryChanged, transformer: restartable());
    on<HrAuditLoadMoreRequested>(_onAuditLoadMore, transformer: droppable());
    on<HrPayrollCommsFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _repo;
  bool _hrModuleEnabled = true;
  bool _timekeepingModuleEnabled = true;
  int _loadGen = 0;
  int _auditGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _auditCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _auditCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HrPayrollCommsStarted e, Emitter<HrPayrollCommsState> emit) {
    if (e.hrEnabled != null) _hrModuleEnabled = e.hrEnabled!;
    if (e.timekeepingEnabled != null) _timekeepingModuleEnabled = e.timekeepingEnabled!;
    return _loadAll(emit, month: e.month ?? state.month, refreshing: false);
  }

  Future<void> _onRefreshed(HrPayrollCommsRefreshed e, Emitter<HrPayrollCommsState> emit) =>
      _loadAll(emit, month: state.month, refreshing: true);

  Future<void> _onMonthChanged(HrPayrollMonthChanged e, Emitter<HrPayrollCommsState> emit) async {
    final gen = ++_loadGen;
    final monthChanged = state.month != e.month;
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    emit(
      state.copyWith(
        month: e.month,
        status: LoadStatus.refreshing,
        clearMonthlyTimesheetReport: monthChanged,
        clearPayrollReport: monthChanged,
        clearPartialFailure: true,
        clearFailure: true,
      ),
    );
    final timesheetRes = await _repo.getMonthlyTimesheetReport(
      month: e.month.month,
      year: e.month.year,
      cancellation: c,
    );
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;
    timesheetRes.fold(
      (f) {
        if (f is CancelledFailure) return;
        if (state.monthlyTimesheetReport == null) {
          emit(state.copyWith(status: LoadStatus.failure, failure: f, partialFailure: f, actionFailure: f));
          return;
        }
        emit(state.copyWith(status: LoadStatus.success, partialFailure: f, actionFailure: f));
      },
      (report) => emit(
        state.copyWith(
          status: LoadStatus.success,
          monthlyTimesheetReport: report,
          clearPartialFailure: true,
          clearFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _loadAll(
    Emitter<HrPayrollCommsState> emit, {
    required HrPayrollMonth month,
    required bool refreshing,
  }) async {
    final gen = ++_loadGen;
    final monthChanged = state.month != month;
    _loadCancel?.cancel();
    _auditCancel?.cancel();
    final c = _loadCancel = Cancellation();
    emit(
      state.copyWith(
        month: month,
        status: refreshing ? LoadStatus.refreshing : LoadStatus.loading,
        clearMonthlyTimesheetReport: monthChanged,
        clearPayrollReport: monthChanged,
        clearPartialFailure: true,
        clearFailure: true,
      ),
    );
    final (timesheetRes, internalRes, optionsRes, auditRes) = await (
      _timekeepingModuleEnabled
          ? _repo.getMonthlyTimesheetReport(month: month.month, year: month.year, cancellation: c)
          : Future<Result<HrMonthlyTimesheetSummaryReport>?>.value(null),
      _hrModuleEnabled ? _repo.getInternalOverview(cancellation: c) : Future<Result<HrInternalOverview>?>.value(null),
      _hrModuleEnabled
          ? _repo.getAuditOptions(cancellation: c)
          : Future<Result<List<HrAuditCategoryOption>>?>.value(null),
      _hrModuleEnabled
          ? _repo.getAuditLogs(category: state.selectedAuditCategory, page: 1, cancellation: c)
          : Future<Result<HrAuditPage>?>.value(null),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    final ranResults = [timesheetRes, internalRes, auditRes].whereType<Result<Object?>>().toList(growable: false);
    if (ranResults.isNotEmpty && ranResults.every((r) => !r.isSuccess)) {
      final firstFailure = ranResults.first.failureOrNull!;
      if (firstFailure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: firstFailure));
      return;
    }

    final partial = [
      timesheetRes?.failureOrNull,
      internalRes?.failureOrNull,
      optionsRes?.failureOrNull,
      auditRes?.failureOrNull,
    ].where((f) => f != null && f is! CancelledFailure).firstOrNull;

    final page = auditRes?.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        monthlyTimesheetReport: timesheetRes?.valueOrNull ?? (monthChanged ? null : state.monthlyTimesheetReport),
        clearMonthlyTimesheetReport: timesheetRes?.valueOrNull == null && monthChanged,
        internalOverview: internalRes?.valueOrNull ?? state.internalOverview,
        auditOptions: optionsRes?.valueOrNull ?? state.auditOptions,
        auditPage: page ?? state.auditPage,
        auditRows: page?.rows ?? state.auditRows,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onGeneratePayroll(HrDraftPayrollGenerated e, Emitter<HrPayrollCommsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    final targetMonth = state.month;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.generateDraftPayroll(month: targetMonth.month, year: targetMonth.year);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      gen,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: gen.message));
      final reloaded = await _repo.getPayroll(month: targetMonth.month, year: targetMonth.year);
      if (emit.isDone || state.month != targetMonth) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (report) => emit(state.copyWith(payrollReport: report, clearPartialFailure: true, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onPublishTimesheet(HrMonthlyTimesheetPublished e, Emitter<HrPayrollCommsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.publishMonthlyTimesheet(employeeId: e.employeeId, period: e.period);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg));
      final reloaded = await _repo.getInternalOverview();
      if (emit.isDone) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (ov) => emit(state.copyWith(internalOverview: ov, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onSendAnnouncement(HrInternalAnnouncementSent e, Emitter<HrPayrollCommsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (!HrAnnouncementGuard.isAllowedForHr(category: e.input.category, priority: e.input.priority)) {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          actionFailure: ForbiddenFailure(message: PureL10n.pHrGuardBlocAnnouncementForbidden()),
        ),
      );
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.sendInternalAnnouncement(e.input);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg));
      final reloaded = await _repo.getInternalOverview();
      if (emit.isDone) return;
      reloaded.fold(
        (f) => emit(state.copyWith(actionFailure: f)),
        (ov) => emit(state.copyWith(internalOverview: ov, lastUpdated: DateTime.now())),
      );
    });
  }

  Future<void> _onAuditCategoryChanged(HrAuditCategoryChanged e, Emitter<HrPayrollCommsState> emit) async {
    final gen = ++_auditGen;
    _auditCancel?.cancel();
    final c = _auditCancel = Cancellation();
    final clear = e.category == null || e.category!.isEmpty;
    final targetCategory = clear ? null : e.category;
    emit(
      state.copyWith(
        selectedAuditCategory: targetCategory,
        clearAuditCategory: clear,
        clearAuditPage: true,
        auditRows: const [],
        loadingMoreAudit: true,
      ),
    );
    final res = await _repo.getAuditLogs(category: targetCategory, page: 1, cancellation: c);
    if (emit.isDone || c.isCancelled || gen != _auditGen || state.selectedAuditCategory != targetCategory) return;
    res.fold((f) {
      if (f is CancelledFailure) return;
      emit(state.copyWith(loadingMoreAudit: false, actionFailure: f));
    }, (page) => emit(state.copyWith(loadingMoreAudit: false, auditPage: page, auditRows: page.rows)));
  }

  Future<void> _onAuditLoadMore(HrAuditLoadMoreRequested e, Emitter<HrPayrollCommsState> emit) async {
    if (!state.hasMoreAudit || state.loadingMoreAudit) return;
    final gen = _auditGen;
    final category = state.selectedAuditCategory;
    final nextPage = (state.auditPage?.page ?? 1) + 1;
    _auditCancel?.cancel();
    final c = _auditCancel = Cancellation();
    emit(state.copyWith(loadingMoreAudit: true));
    final res = await _repo.getAuditLogs(category: category, page: nextPage, cancellation: c);
    if (emit.isDone || c.isCancelled || gen != _auditGen || state.selectedAuditCategory != category) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(loadingMoreAudit: false, actionFailure: f));
      },
      (page) {
        final seen = <(String, String)>{for (final r in state.auditRows) (r.source, r.id)};
        final merged = [
          ...state.auditRows,
          for (final r in page.rows)
            if (seen.add((r.source, r.id))) r,
        ];
        emit(state.copyWith(loadingMoreAudit: false, auditPage: page, auditRows: List.unmodifiable(merged)));
      },
    );
  }
}
