import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_attendance_event.dart';
import 'hr_attendance_state.dart';

export 'hr_attendance_event.dart';
export 'hr_attendance_state.dart';

/// BLoC chấm công toàn trường, nghỉ phép (chỉ xem) và sinh trắc học (Tab 3 HR).
class HrAttendanceBloc extends Bloc<HrAttendanceEvent, HrAttendanceState> {
  HrAttendanceBloc(this._repo, {DateTime? initialDate})
    : super(HrAttendanceState(date: initialDate ?? SchoolTime.now())) {
    on<HrAttendanceStarted>(_onStarted, transformer: restartable());
    on<HrAttendanceRefreshed>(_onRefreshed, transformer: restartable());
    on<HrAttendanceDateChanged>(_onDateChanged, transformer: restartable());
    on<HrAttendanceSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<HrDeviceMappingsRequested>(_onMappingsRequested, transformer: restartable());
    on<HrDeviceMappingSaved>(_onMappingSaved, transformer: sequential());
    on<HrDeviceMappingDeleted>(_onMappingDeleted, transformer: sequential());
    on<HrAttendanceFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _repo;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _mappingsCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _mappingsCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(HrAttendanceStarted e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: e.date ?? state.date, refreshing: false);

  Future<void> _onRefreshed(HrAttendanceRefreshed e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: state.date, refreshing: true);

  Future<void> _onDateChanged(HrAttendanceDateChanged e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: e.date, refreshing: true);

  Future<void> _loadAll(Emitter<HrAttendanceState> emit, {required DateTime date, required bool refreshing}) async {
    final gen = ++_loadGen;
    final dateKey = SchoolTime.dateKey(date);
    final dateChanged = SchoolTime.dateKey(state.date) != dateKey;
    final yearChanged = state.date.year != date.year;
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();

    emit(
      state.copyWith(
        date: date,
        status: refreshing ? LoadStatus.refreshing : LoadStatus.loading,
        clearDailyReport: dateChanged,
        clearLeaveOverview: dateChanged,
        leaveRequests: yearChanged ? const [] : null,
        clearPartialFailure: true,
        clearFailure: true,
      ),
    );
    final (dailyRes, corrRes, liveRes, leaveOvRes, leaveReqRes, bioRes, devRes, unmappedRes) = await (
      _repo.getDailyTimekeeping(dateKey, cancellation: c),
      _repo.getPendingCorrections(cancellation: c),
      _repo.getLiveScanEvents(cancellation: c),
      _repo.getLeaveOverview(year: date.year, date: dateKey, cancellation: c),
      _repo.getLeaveRequests(year: date.year, cancellation: c),
      _repo.getBiometricOverview(cancellation: c),
      _repo.getBiometricDevices(cancellation: c),
      _repo.getUnmappedEvents(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    if (dailyRes is Err<DailyTimekeepingReport> &&
        leaveOvRes is Err<LeaveOverviewReport> &&
        devRes is Err<List<BiometricDevice>>) {
      if (dailyRes.failure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: dailyRes.failure));
      return;
    }

    final partial = [
      dailyRes.failureOrNull,
      corrRes.failureOrNull,
      liveRes.failureOrNull,
      leaveOvRes.failureOrNull,
      leaveReqRes.failureOrNull,
      bioRes.failureOrNull,
      devRes.failureOrNull,
      unmappedRes.failureOrNull,
    ].where((f) => f != null && f is! CancelledFailure).firstOrNull;

    final devices = devRes.valueOrNull ?? bioRes.valueOrNull?.devices ?? state.devices;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dailyReport: dailyRes.valueOrNull ?? (dateChanged ? null : state.dailyReport),
        clearDailyReport: dailyRes.valueOrNull == null && dateChanged,
        pendingCorrections: corrRes.valueOrNull ?? state.pendingCorrections,
        liveEvents: liveRes.valueOrNull ?? state.liveEvents,
        leaveOverview: leaveOvRes.valueOrNull ?? (dateChanged ? null : state.leaveOverview),
        clearLeaveOverview: leaveOvRes.valueOrNull == null && dateChanged,
        leaveRequests: leaveReqRes.valueOrNull ?? (yearChanged ? const [] : state.leaveRequests),
        biometricOverview: bioRes.valueOrNull ?? state.biometricOverview,
        devices: devices,
        unmappedEvents: unmappedRes.valueOrNull ?? state.unmappedEvents,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onMappingsRequested(HrDeviceMappingsRequested event, Emitter<HrAttendanceState> emit) async {
    _mappingsCancel?.cancel();
    final c = _mappingsCancel = Cancellation();
    final deviceChanged = state.selectedDeviceId != event.deviceId;
    emit(
      state.copyWith(
        selectedDeviceId: event.deviceId,
        mappingsStatus: LoadStatus.loading,
        deviceMappings: deviceChanged ? const [] : null,
        clearMappingsFailure: true,
        clearFailure: deviceChanged,
        clearActionFailure: deviceChanged,
      ),
    );
    final res = await _repo.getDevicePersonMappings(event.deviceId, cancellation: c);
    if (emit.isDone || c.isCancelled || state.selectedDeviceId != event.deviceId) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(
          state.copyWith(
            mappingsStatus: LoadStatus.failure,
            deviceMappings: const [],
            mappingsFailure: f,
            actionFailure: f,
          ),
        );
      },
      (items) => emit(
        state.copyWith(
          mappingsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          deviceMappings: items,
          clearMappingsFailure: true,
        ),
      ),
    );
  }

  Future<void> _onMappingSaved(HrDeviceMappingSaved event, Emitter<HrAttendanceState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.upsertDevicePersonMapping(
      event.deviceId,
      externalPersonId: event.externalPersonId,
      subjectType: event.subjectType,
      subjectId: event.subjectId,
      displayName: event.displayName,
      note: event.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrMappingSaved()));
      await _onMappingsRequested(HrDeviceMappingsRequested(event.deviceId), emit);
      if (emit.isDone) return;
      await _loadAll(emit, date: state.date, refreshing: true);
    });
  }

  Future<void> _onMappingDeleted(HrDeviceMappingDeleted event, Emitter<HrAttendanceState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.deleteDevicePersonMapping(event.deviceId, event.mappingId);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrMappingDeleted()));
      await _onMappingsRequested(HrDeviceMappingsRequested(event.deviceId), emit);
      if (emit.isDone) return;
      await _loadAll(emit, date: state.date, refreshing: true);
    });
  }
}
