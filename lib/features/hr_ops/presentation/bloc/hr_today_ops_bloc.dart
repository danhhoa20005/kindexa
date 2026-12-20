import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/entities/hr_drilldown_entities.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_today_ops_event.dart';
import 'hr_today_ops_state.dart';

export 'hr_today_ops_event.dart';
export 'hr_today_ops_state.dart';

typedef _TodayOpsBatch = (
  Result<DailyTimekeepingReport>,
  Result<StaffingOverview>,
  Result<LeaveOverviewReport>,
  Result<List<HrLeaveRequestItem>>,
  Result<List<PendingCorrectionItem>>,
  Result<HrMonthlyTimesheetSummaryReport>,
);

/// BLoC tải ảnh chụp vận hành trong ngày cho Trung tâm HR (`HR01`).
class HrTodayOpsBloc extends Bloc<HrTodayOpsEvent, HrTodayOpsState> {
  HrTodayOpsBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? SchoolTime.now,
      super(const HrTodayOpsState()) {
    on<HrTodayOpsStarted>(_onStarted, transformer: restartable());
    on<HrTodayOpsRefreshed>(_onRefreshed, transformer: restartable());
    on<HrTodayOpsReplacementCreated>(_onReplacementCreated, transformer: sequential());
    on<HrTodayOpsFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadGen = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HrTodayOpsStarted event, Emitter<HrTodayOpsState> emit) => _load(emit, refreshing: false);

  Future<void> _onRefreshed(HrTodayOpsRefreshed event, Emitter<HrTodayOpsState> emit) => _load(emit, refreshing: true);

  Future<void> _load(Emitter<HrTodayOpsState> emit, {required bool refreshing}) async {
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    emit(state.copyWith(status: refreshing ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true));
    final today = _clock();
    final todayKey = SchoolTime.dateKey(today);
    final month = HrPayrollMonth.fromDate(today);

    final batch = await (
      _repo.getDailyTimekeeping(todayKey, cancellation: c),
      _repo.getStaffing(date: todayKey, cancellation: c),
      _repo.getLeaveOverview(year: today.year, date: todayKey, cancellation: c),
      _repo.getLeaveRequests(year: today.year, cancellation: c),
      _repo.getPendingCorrections(cancellation: c),
      _repo.getMonthlyTimesheetReport(month: month.month, year: month.year, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    final failures = [
      batch.$1.failureOrNull,
      batch.$2.failureOrNull,
      batch.$3.failureOrNull,
      batch.$4.failureOrNull,
      batch.$5.failureOrNull,
      batch.$6.failureOrNull,
    ];
    if (failures.every((f) => f != null)) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failures.first));
      return;
    }

    emit(
      state.copyWith(
        status: LoadStatus.success,
        snapshot: _buildSnapshot(todayKey, month, batch),
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  HrTodayOpsSnapshot _buildSnapshot(String todayKey, HrPayrollMonth month, _TodayOpsBatch batch) {
    final (dailyRes, staffingRes, leaveOvRes, leaveReqRes, corrRes, timesheetRes) = batch;
    final daily = dailyRes.valueOrNull;
    final leaves = leaveReqRes.valueOrNull ?? const <HrLeaveRequestItem>[];
    return HrTodayOpsSnapshot(
      dateKey: todayKey,
      payrollMonth: month,
      attendanceLoaded: daily != null,
      checkedInCount: daily?.checkedInCount ?? 0,
      totalAttendanceRows: daily?.rows.length ?? 0,
      missingPunchCount: daily?.missingCount ?? 0,
      lateCount: daily?.lateCount ?? 0,
      staffingLoaded: staffingRes.isSuccess,
      staffingOverview: staffingRes.valueOrNull,
      leaveLoaded: leaveOvRes.isSuccess || leaveReqRes.isSuccess,
      leaveOverview: leaveOvRes.valueOrNull,
      approvedLeaveTodayCount: leaves.where((r) => _isApprovedOnDate(r, todayKey)).length,
      pendingLeaveCount: leaves.where((r) => r.status == 'pending').length,
      correctionsLoaded: corrRes.isSuccess,
      pendingCorrectionsCount: corrRes.valueOrNull?.length ?? 0,
      timesheetLoaded: timesheetRes.isSuccess,
      monthlyTimesheetReport: timesheetRes.valueOrNull,
      partialFailureLabels: _collectPartialFailures(batch),
    );
  }

  static List<String> _collectPartialFailures(_TodayOpsBatch batch) => [
    if (batch.$1 is Err<DailyTimekeepingReport>) PureL10n.pHrSourceDailyAttendance(),
    if (batch.$2 is Err<StaffingOverview>) PureL10n.pHrSourceClassroomStaffing(),
    if (batch.$3 is Err<LeaveOverviewReport> && batch.$4 is Err<List<HrLeaveRequestItem>>) PureL10n.pHrSourceLeave(),
    if (batch.$5 is Err<List<PendingCorrectionItem>>) PureL10n.pHrSourceCorrections(),
    if (batch.$6 is Err<HrMonthlyTimesheetSummaryReport>) PureL10n.pHrSourceMonthlyPayroll(),
  ];

  static bool _isApprovedOnDate(HrLeaveRequestItem req, String dateKey) {
    if (req.status != 'approved') return false;
    if (req.workDates.isNotEmpty) return req.workDates.contains(dateKey);
    if (req.startDate == null || req.endDate == null) return false;
    final start = SchoolTime.dateKey(req.startDate!);
    final end = SchoolTime.dateKey(req.endDate!);
    return dateKey.compareTo(start) >= 0 && dateKey.compareTo(end) <= 0;
  }

  Future<void> _onReplacementCreated(HrTodayOpsReplacementCreated e, Emitter<HrTodayOpsState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.createReplacement(
      date: e.date,
      kind: e.kind,
      absentEmployeeId: e.absentEmployeeId,
      replacementEmployeeId: e.replacementEmployeeId,
      classroomId: e.classroomId,
      shiftId: e.shiftId,
      note: e.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrReplacementAssigned()));
      await _load(emit, refreshing: true);
    });
  }
}
