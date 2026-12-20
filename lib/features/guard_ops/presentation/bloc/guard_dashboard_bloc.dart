import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_dashboard_event.dart';
part 'guard_dashboard_state.dart';

/// BLoC điều phối Tab 1 — **Trực cổng hôm nay** (`/guard/home`, G01 + G11).
///
/// Tự thích ứng 2 chế độ:
/// - `supportStaffOnly == true` (`nurse`/`cleaner`/`maintenance`/`driver`): chỉ đọc trạng thái
///   khẩn cấp (`GET /guard/emergency-mode`), không gọi các API an ninh cổng không cần thiết.
/// - Bảo vệ trực cổng (`security`): tải song song chế độ khẩn cấp, tổng quan trực cổng rút gọn,
///   khách đang trong trường, sự cố mở, giao hàng, sự kiện quét mặt, lịch đón và bàn giao ca.
class GuardDashboardBloc extends Bloc<GuardDashboardEvent, GuardDashboardState> {
  GuardDashboardBloc(this._repo, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const GuardDashboardState()) {
    on<GuardDashboardLoaded>(_onLoaded, transformer: restartable());
    on<GuardDashboardRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardDashboardVisitorCheckedOut>(_onCheckoutVisitor, transformer: droppable());
    on<GuardDashboardIncidentCreated>(_onCreateIncident, transformer: droppable());
    on<GuardDashboardIncidentStatusUpdated>(_onUpdateIncident, transformer: droppable());
    on<GuardDashboardFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  String _effectiveDateKey() => state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());

  Future<void> _onLoaded(GuardDashboardLoaded event, Emitter<GuardDashboardState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        dateKey: targetDate,
        supportStaffOnly: event.supportStaffOnly,
        guardModuleEnabled: event.guardModuleEnabled,
        clearFailure: true,
        clearEmergencyFailure: true,
      ),
    );
    await _fetchAll(
      emit,
      targetDate,
      supportStaffOnly: event.supportStaffOnly,
      guardModuleEnabled: event.guardModuleEnabled,
    );
  }

  Future<void> _onRefreshed(GuardDashboardRefreshed event, Emitter<GuardDashboardState> emit) async {
    final targetDate = _effectiveDateKey();
    if (state.status.hasContent) {
      emit(state.copyWith(status: LoadStatus.refreshing, clearFailure: true));
    }
    await _fetchAll(
      emit,
      targetDate,
      supportStaffOnly: state.supportStaffOnly,
      guardModuleEnabled: state.guardModuleEnabled,
    );
  }

  Future<void> _fetchAll(
    Emitter<GuardDashboardState> emit,
    String dateKey, {
    required bool supportStaffOnly,
    required bool guardModuleEnabled,
  }) async {
    final epoch = ++_loadEpoch;
    if (supportStaffOnly) {
      await _fetchSupportStaff(emit, dateKey, epoch, guardModuleEnabled: guardModuleEnabled);
      return;
    }
    await _fetchSecurityDashboard(emit, dateKey, epoch);
  }

  Future<void> _fetchSupportStaff(
    Emitter<GuardDashboardState> emit,
    String dateKey,
    int epoch, {
    required bool guardModuleEnabled,
  }) async {
    _loadCancel?.cancel();
    if (!guardModuleEnabled) {
      emit(
        state.copyWith(
          status: LoadStatus.success,
          dateKey: dateKey,
          supportStaffOnly: true,
          guardModuleEnabled: false,
          clearEmergency: true,
          clearEmergencyFailure: true,
          lastUpdated: _clock(),
          clearFailure: true,
        ),
      );
      return;
    }
    final cancellation = _loadCancel = Cancellation();
    final emergencyRes = await _repo.getEmergencyMode(cancellation: cancellation);
    if (emit.isDone ||
        cancellation.isCancelled ||
        epoch != _loadEpoch ||
        emergencyRes.failureOrNull is CancelledFailure) {
      return;
    }
    final active = emergencyRes.valueOrNull;
    final emergencyFailure = emergencyRes.failureOrNull;
    final ignoredRbacIsolation = emergencyFailure is ForbiddenFailure || emergencyFailure is UnauthorizedFailure;
    final emergencyOk = emergencyRes.isSuccess || ignoredRbacIsolation;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        supportStaffOnly: true,
        guardModuleEnabled: true,
        activeEmergency: emergencyRes.isSuccess && active != null && active.isActive ? active : null,
        clearEmergency: emergencyOk && (!emergencyRes.isSuccess || active == null || !active.isActive),
        emergencyFailure: emergencyOk ? null : emergencyFailure,
        clearEmergencyFailure: emergencyOk,
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _fetchSecurityDashboard(Emitter<GuardDashboardState> emit, String dateKey, int epoch) async {
    _loadCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();
    final coreFuture = (
      _repo.getEmergencyMode(cancellation: cancellation),
      _repo.getDashboard(dateKey: dateKey, cancellation: cancellation),
      _repo.getVisitors(dateKey: dateKey, cancellation: cancellation),
      _repo.getIncidents(cancellation: cancellation),
    ).wait;
    final auxFuture = (
      _repo.getDeliveries(dateKey: dateKey, cancellation: cancellation),
      _repo.getLiveScanEvents(limit: 10, cancellation: cancellation),
      _repo.getScheduledPickups(pickupDate: dateKey, cancellation: cancellation),
      _repo.getHandovers(dateKey: dateKey, cancellation: cancellation),
    ).wait;

    final (emergencyRes, dashboardRes, visitorsRes, incidentsRes) = await coreFuture;
    final (deliveriesRes, liveEventsRes, pickupsRes, handoversRes) = await auxFuture;
    if (emit.isDone || cancellation.isCancelled || epoch != _loadEpoch) return;

    final summary = dashboardRes.valueOrNull;
    if (summary == null) {
      final failure = dashboardRes.failureOrNull ?? UnknownFailure(message: PureL10n.pGuardErrLoadDashboard());
      if (failure is CancelledFailure) return;
      emit(state.copyWith(status: state.summary == null ? LoadStatus.failure : LoadStatus.success, failure: failure));
      return;
    }

    final sameDate = state.dateKey == dateKey && state.summary != null;
    Failure? partialWarning = emergencyRes.failureOrNull;
    partialWarning ??= _nonIgnoredAuxFailure(pickupsRes.failureOrNull);
    partialWarning ??= _nonIgnoredAuxFailure(deliveriesRes.failureOrNull);

    _emitSecurityLoaded(
      emit,
      dateKey: dateKey,
      summary: summary,
      emergencyOk: emergencyRes.isSuccess,
      emergencyFailure: partialWarning,
      activeEmergency: emergencyRes.valueOrNull,
      visitors: visitorsRes.valueOrNull ?? (sameDate ? state.visitorsInside : summary.visitorsInside),
      incidents: incidentsRes.valueOrNull ?? (sameDate ? state.openIncidents : summary.incidents),
      deliveries: deliveriesRes.valueOrNull ?? (sameDate ? state.todayDeliveries : const <GuardSupplierDelivery>[]),
      liveEvents: liveEventsRes.valueOrNull ?? (sameDate ? state.liveEvents : const <GuardLiveScanEvent>[]),
      scheduledPickups: pickupsRes.valueOrNull ?? (sameDate ? state.scheduledPickups : const <GuardPickupRecord>[]),
      handovers: handoversRes.valueOrNull ?? (sameDate ? state.handovers : summary.handovers),
    );
  }

  static Failure? _nonIgnoredAuxFailure(Failure? f) {
    if (f == null || f is CancelledFailure) return null;
    if (f is ForbiddenFailure && f.isModuleDisabled) return null;
    return f;
  }

  void _emitSecurityLoaded(
    Emitter<GuardDashboardState> emit, {
    required String dateKey,
    required GuardDashboardSummary summary,
    required bool emergencyOk,
    required Failure? emergencyFailure,
    required GuardEmergencyMode? activeEmergency,
    required List<GuardVisitor> visitors,
    required List<GuardIncident> incidents,
    required List<GuardSupplierDelivery> deliveries,
    required List<GuardLiveScanEvent> liveEvents,
    required List<GuardPickupRecord> scheduledPickups,
    required List<GuardShiftHandover> handovers,
  }) => emit(
    state.copyWith(
      status: LoadStatus.success,
      dateKey: dateKey,
      supportStaffOnly: false,
      activeEmergency: emergencyOk && activeEmergency != null && activeEmergency.isActive ? activeEmergency : null,
      clearEmergency: emergencyOk && (activeEmergency == null || !activeEmergency.isActive),
      emergencyFailure: emergencyFailure,
      clearEmergencyFailure: emergencyFailure == null,
      summary: summary,
      visitorsInside: List.unmodifiable(visitors.where((v) => v.isInside)),
      openIncidents: List.unmodifiable(incidents.where((inc) => !inc.isClosed)),
      todayDeliveries: List.unmodifiable(deliveries),
      liveEvents: List.unmodifiable(liveEvents),
      scheduledPickups: List.unmodifiable(scheduledPickups),
      handovers: List.unmodifiable(handovers),
      lastUpdated: _clock(),
      clearFailure: true,
    ),
  );

  Future<void> _onCheckoutVisitor(GuardDashboardVisitorCheckedOut event, Emitter<GuardDashboardState> emit) async {
    final targetDate = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.checkoutVisitor(event.visitorId);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (
      visitor,
    ) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackVisitorCheckedOutShort(visitor.fullName),
        ),
      );
      await _fetchAll(
        emit,
        targetDate,
        supportStaffOnly: state.supportStaffOnly,
        guardModuleEnabled: state.guardModuleEnabled,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCreateIncident(GuardDashboardIncidentCreated event, Emitter<GuardDashboardState> emit) async {
    final targetDate = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.createIncident(event.params);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: PureL10n.pGuardFeedbackIncidentCreated()),
      );
      await _fetchAll(
        emit,
        targetDate,
        supportStaffOnly: state.supportStaffOnly,
        guardModuleEnabled: state.guardModuleEnabled,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onUpdateIncident(GuardDashboardIncidentStatusUpdated event, Emitter<GuardDashboardState> emit) async {
    if (event.currentStatus == 'handed_over' || event.currentStatus == 'closed') {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.failure,
          submitFailure: ConflictFailure(message: PureL10n.pGuardErrIncidentLocked()),
        ),
      );
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
      return;
    }
    final targetDate = _effectiveDateKey();
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.updateIncidentStatus(
      incidentId: event.incidentId,
      status: event.nextStatus,
      resolutionNote: event.resolutionNote,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pGuardFeedbackIncidentUpdated(event.nextStatus.label),
        ),
      );
      await _fetchAll(
        emit,
        targetDate,
        supportStaffOnly: state.supportStaffOnly,
        guardModuleEnabled: state.guardModuleEnabled,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
