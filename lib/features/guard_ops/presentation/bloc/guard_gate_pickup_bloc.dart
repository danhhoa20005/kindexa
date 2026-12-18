import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/app_locale.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/storage/pending_write_marker_tracker.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../../domain/repositories/guard_ops_repository.dart';

part 'guard_gate_pickup_event.dart';
part 'guard_gate_pickup_handlers.dart';
part 'guard_gate_pickup_reconciliation.dart';
part 'guard_gate_pickup_state.dart';

/// BLoC điều phối Tab 2 — **Cổng đón trẻ, QR & OTP** (`/guard/gate`).
///
/// SECURITY:
/// - Ghi nhận qua cổng (`/guard/gate-events`) CHỈ gọi `recordStudentArrival` (`direction: 'arrival'`).
/// - Cả `confirmPickup` và `directHandover` đều kiểm tra bắt buộc `identityVerified`,
///   `photoCompared` (khi có ảnh) và `vehicleCompared` (khi có biển số) trước khi gọi API.
/// - Không bao giờ cập nhật lạc quan khi bàn giao trẻ — chờ server xác nhận rồi tải lại roster.
class GuardGatePickupBloc extends Bloc<GuardGatePickupEvent, GuardGatePickupState> {
  GuardGatePickupBloc(this._repo, {DateTime Function()? clock, ScopedPendingWriteTracker? pendingWriteTracker})
    : _clock = clock ?? DateTime.now,
      _pendingTracker = pendingWriteTracker,
      super(const GuardGatePickupState()) {
    on<GuardGateStarted>(_onStarted, transformer: restartable());
    on<GuardGateRefreshed>(_onRefreshed, transformer: droppable());
    on<GuardGateClockChecked>((event, emit) async {
      final today = SchoolTime.todayKey(_clock());
      if (state.followsToday && state.dateKey != today) {
        await _onRefreshed(const GuardGateRefreshed(), emit);
      } else if (state.todayKey != today) {
        emit(state.copyWith(todayKey: today));
      }
    }, transformer: droppable());
    on<GuardGateUiStateEvent>((e, emit) async {
      switch (e) {
        case GuardGateSegmentChanged(:final segment):
          emit(state.copyWith(segment: segment));
        case GuardGateQrCleared():
          emit(state.copyWith(clearQrResult: true));
        case GuardGateOtpReset():
          if (!state.isSubmitting) {
            emit(state.copyWith(clearOtpChallenge: true, clearVerifiedOtpPickup: true));
          }
        case GuardGateFeedbackCleared():
          emit(
            state.copyWith(
              submitStatus: state.isSubmitting ? SubmitStatus.submitting : SubmitStatus.idle,
              clearSubmitFailure: true,
              clearFeedback: true,
            ),
          );
        case GuardGatePendingWriteAcknowledged():
          if (state.isSubmitting || !state.unknownOutcome) return;
          final canAck =
              state.pendingWriteReadSucceeded ||
              state.pendingWrite == null ||
              state.pendingWrite!.kind == GuardPendingWriteKind.otp ||
              (state.pendingWrite!.classroomId.isEmpty && state.status.hasContent);
          if (!canAck) return;
          await _clearPersistedPendingWrite();
          if (emit.isDone) return;
          emit(state.copyWith(clearUnknownOutcome: true, clearSubmitFailure: true, submitStatus: SubmitStatus.idle));
      }
    }, transformer: droppable());
    on<GuardGateClassroomSelected>(_onClassroomSelected, transformer: restartable());
    on<GuardGateStudentSearchChanged>(_onSearchChanged, transformer: restartable());
    on<GuardGateArrivalRecorded>(_onArrivalRecorded, transformer: droppable());
    on<GuardGateHandoverWriteEvent>(_handleHandoverWrite, transformer: droppable());
    on<GuardGateQrResolved>(_handleQrResolved, transformer: droppable());
    on<GuardGateOtpRequested>(_handleOtpRequested, transformer: droppable());
    on<GuardGateOtpVerified>(_handleOtpVerified, transformer: droppable());
  }

  static const int _studentsPageSize = 10;

  final GuardOpsRepository _repo;
  final DateTime Function() _clock;
  final ScopedPendingWriteTracker? _pendingTracker;
  bool _hydratedMarker = false;

  int _loadEpoch = 0;
  int _rosterGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _rosterCancel;
  Cancellation? _searchCancel;

  Cancellation _resetLoadCancel() {
    _rosterGen++;
    _loadCancel?.cancel();
    _rosterCancel?.cancel();
    return _loadCancel = Cancellation();
  }

  Cancellation _resetRosterCancel() {
    _rosterCancel?.cancel();
    return _rosterCancel = Cancellation();
  }

  Cancellation _resetSearchCancel() {
    _searchCancel?.cancel();
    return _searchCancel = Cancellation();
  }

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _rosterCancel?.cancel();
    _searchCancel?.cancel();
    return super.close();
  }

  String _effectiveDateKey() => state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());

  Future<void> _onStarted(GuardGateStarted event, Emitter<GuardGatePickupState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final today = SchoolTime.todayKey(_clock());
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : today;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        dateKey: targetDate,
        todayKey: today,
        followsToday: event.dateKey?.isNotEmpty != true,
        clearRoster: targetDate != state.dateKey,
        scheduledPickups: targetDate != state.dateKey ? const [] : null,
        gateEvents: targetDate != state.dateKey ? const [] : null,
        clearQrResult: targetDate != state.dateKey,
        clearVerifiedOtpPickup: targetDate != state.dateKey,
        clearOtpChallenge: targetDate != state.dateKey,
        clearFailure: true,
      ),
    );
    await _loadInitial(emit, targetDate);
  }

  Future<void> _onRefreshed(GuardGateRefreshed event, Emitter<GuardGatePickupState> emit) async {
    await _hydratePendingMarkerOnce(emit);
    if (emit.isDone) return;
    final today = SchoolTime.todayKey(_clock());
    final targetDate = state.followsToday ? today : _effectiveDateKey();
    final dayChanged = targetDate != state.dateKey;
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        dateKey: targetDate,
        todayKey: today,
        clearRoster: dayChanged,
        scheduledPickups: dayChanged ? const [] : null,
        gateEvents: dayChanged ? const [] : null,
        clearQrResult: dayChanged,
        clearVerifiedOtpPickup: dayChanged,
        clearOtpChallenge: dayChanged,
        clearFailure: true,
      ),
    );
    await _loadInitial(emit, targetDate);
  }

  Future<void> _loadInitial(Emitter<GuardGatePickupState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    final cancellation = _resetLoadCancel();
    final (classroomsRes, gateEventsRes, studentsRes) = await (
      _repo.getPickupClassrooms(cancellation: cancellation),
      _repo.getGateEvents(dateKey: dateKey, cancellation: cancellation),
      _repo.searchGuardStudents(search: state.searchQuery, cancellation: cancellation),
    ).wait;
    if (emit.isDone || cancellation.isCancelled || epoch != _loadEpoch) return;

    final classrooms = classroomsRes.valueOrNull;
    if (classrooms == null) {
      final failure = classroomsRes.failureOrNull ?? UnknownFailure(message: PureL10n.pGuardErrLoadClassrooms());
      if (failure is CancelledFailure) return;
      emit(
        state.copyWith(
          status: state.status.hasContent ? LoadStatus.success : LoadStatus.failure,
          todayKey: SchoolTime.todayKey(_clock()),
          failure: failure,
        ),
      );
      return;
    }

    final selectedId = classrooms.any((c) => c.id == state.selectedClassroomId)
        ? state.selectedClassroomId
        : (classrooms.isNotEmpty ? classrooms.first.id : '');

    GuardPickupRoster? roster;
    List<GuardPickupRecord> pickups = const [];
    Failure? rosterFailure;
    if (selectedId.isNotEmpty) {
      final (rosterRes, pickupsRes) = await (
        _repo.getPickupRoster(classroomId: selectedId, pickupDate: dateKey, cancellation: cancellation),
        _repo.getScheduledPickups(pickupDate: dateKey, classroomId: selectedId, cancellation: cancellation),
      ).wait;
      if (emit.isDone || cancellation.isCancelled || epoch != _loadEpoch) return;
      final candidate = rosterRes.valueOrNull;
      final scopeFailure = _rosterScopeFailure(candidate, selectedId, dateKey);
      roster = scopeFailure == null ? candidate : null;
      pickups = pickupsRes.valueOrNull ?? const [];
      final rf = rosterRes.failureOrNull ?? pickupsRes.failureOrNull ?? scopeFailure;
      if (rf != null && rf is! CancelledFailure) rosterFailure = rf;
    }

    final initialStudents = studentsRes.valueOrNull;
    final sf = studentsRes.failureOrNull;
    final searchFailure = sf != null && sf is! CancelledFailure ? sf : null;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        todayKey: SchoolTime.todayKey(_clock()),
        classrooms: classrooms,
        selectedClassroomId: selectedId,
        roster:
            roster ??
            (state.roster?.classroomId == selectedId && state.roster?.pickupDate == dateKey ? state.roster : null),
        clearRoster: roster == null && (state.roster?.classroomId != selectedId || state.roster?.pickupDate != dateKey),
        rosterLoading: false,
        rosterFailure: rosterFailure,
        clearRosterFailure: rosterFailure == null,
        scheduledPickups: pickups,
        students: initialStudents ?? state.students,
        studentsPage: 1,
        studentsHasMore: initialStudents != null ? initialStudents.length >= _studentsPageSize : state.studentsHasMore,
        studentsLoadingMore: false,
        searchFailure: searchFailure,
        clearSearchFailure: searchFailure == null,
        gateEvents: gateEventsRes.valueOrNull ?? state.gateEvents,
        lastUpdated: _clock(),
        clearFailure: true,
      ),
    );
    await _reconcilePendingWrite(emit, cancellation);
  }

  Future<void> _onClassroomSelected(GuardGateClassroomSelected event, Emitter<GuardGatePickupState> emit) async {
    _loadCancel?.cancel();
    _loadEpoch++;
    final today = SchoolTime.todayKey(_clock());
    final dateKey = state.followsToday ? today : _effectiveDateKey();
    final dayChanged = dateKey != state.dateKey;
    final classroomChanged = state.selectedClassroomId != event.classroomId;
    emit(
      state.copyWith(
        selectedClassroomId: event.classroomId,
        dateKey: dateKey,
        todayKey: today,
        clearRoster: classroomChanged || dayChanged,
        scheduledPickups: classroomChanged || dayChanged ? const [] : state.scheduledPickups,
        gateEvents: dayChanged ? const [] : null,
        clearQrResult: dayChanged,
        clearVerifiedOtpPickup: dayChanged,
        clearOtpChallenge: dayChanged,
        rosterLoading: true,
        clearRosterFailure: true,
      ),
    );
    await _reloadRosterAndPickups(emit, event.classroomId, dateKey, preserveOnError: !classroomChanged && !dayChanged);
  }

  Future<void> _reloadRosterAndPickups(
    Emitter<GuardGatePickupState> emit,
    String classroomId,
    String dateKey, {
    bool preserveOnError = true,
  }) async {
    final gen = ++_rosterGen;
    final cancellation = _resetRosterCancel();
    if (classroomId.isEmpty) {
      final pickupsRes = await _repo.getScheduledPickups(pickupDate: dateKey, cancellation: cancellation);
      if (emit.isDone ||
          cancellation.isCancelled ||
          gen != _rosterGen ||
          state.selectedClassroomId.isNotEmpty ||
          state.dateKey != dateKey) {
        return;
      }
      if (pickupsRes.failureOrNull is CancelledFailure) return;
      final pickupsFailure = pickupsRes.failureOrNull;
      emit(
        state.copyWith(
          todayKey: SchoolTime.todayKey(_clock()),
          scheduledPickups: pickupsRes.valueOrNull ?? (preserveOnError ? state.scheduledPickups : const []),
          rosterLoading: false,
          rosterFailure: pickupsFailure,
          clearRosterFailure: pickupsFailure == null,
          lastUpdated: _clock(),
        ),
      );
      return;
    }
    final (rosterRes, pickupsRes) = await (
      _repo.getPickupRoster(classroomId: classroomId, pickupDate: dateKey, cancellation: cancellation),
      _repo.getScheduledPickups(pickupDate: dateKey, classroomId: classroomId, cancellation: cancellation),
    ).wait;
    if (emit.isDone ||
        cancellation.isCancelled ||
        gen != _rosterGen ||
        state.selectedClassroomId != classroomId ||
        state.dateKey != dateKey) {
      return;
    }
    if (rosterRes.failureOrNull is CancelledFailure || pickupsRes.failureOrNull is CancelledFailure) return;
    final scopeFailure = _rosterScopeFailure(rosterRes.valueOrNull, classroomId, dateKey);
    final rosterFailure = rosterRes.failureOrNull ?? pickupsRes.failureOrNull ?? scopeFailure;
    final incomingRoster = scopeFailure == null ? rosterRes.valueOrNull : null;
    final nextRoster = incomingRoster ?? (preserveOnError ? state.roster : null);
    final nextPickups = pickupsRes.valueOrNull ?? (preserveOnError ? state.scheduledPickups : const []);
    emit(
      state.copyWith(
        todayKey: SchoolTime.todayKey(_clock()),
        roster: nextRoster,
        clearRoster: nextRoster == null,
        scheduledPickups: nextPickups,
        rosterLoading: false,
        rosterFailure: rosterFailure,
        clearRosterFailure: rosterFailure == null,
        lastUpdated: _clock(),
      ),
    );
    await _reconcilePendingWrite(emit, cancellation);
  }

  Future<void> _onSearchChanged(GuardGateStudentSearchChanged event, Emitter<GuardGatePickupState> emit) async {
    if (event.loadMore) {
      await _loadMoreStudents(emit);
      return;
    }
    final cancellation = _resetSearchCancel();
    emit(
      state.copyWith(
        searchQuery: event.query,
        studentsLoading: true,
        studentsPage: 1,
        studentsLoadingMore: false,
        clearSearchFailure: true,
      ),
    );
    final res = await _repo.searchGuardStudents(search: event.query, page: 1, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(studentsLoading: false, searchFailure: f));
      },
      (items) => emit(
        state.copyWith(
          students: List.unmodifiable(items),
          studentsPage: 1,
          studentsHasMore: items.length >= _studentsPageSize,
          studentsLoading: false,
          clearSearchFailure: true,
        ),
      ),
    );
  }

  Future<void> _loadMoreStudents(Emitter<GuardGatePickupState> emit) async {
    if (!state.studentsHasMore || state.studentsLoadingMore) return;
    final nextPage = state.studentsPage + 1;
    final cancellation = _resetSearchCancel();
    emit(state.copyWith(studentsLoadingMore: true, clearSearchFailure: true));
    final res = await _repo.searchGuardStudents(search: state.searchQuery, page: nextPage, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(studentsLoadingMore: false, searchFailure: f));
      },
      (nextItems) {
        final seen = <String>{for (final s in state.students) s.id};
        final merged = [...state.students, ...nextItems.where((s) => seen.add(s.id))];
        emit(
          state.copyWith(
            students: List.unmodifiable(merged),
            studentsPage: nextPage,
            studentsHasMore: nextItems.length >= _studentsPageSize,
            studentsLoadingMore: false,
            clearSearchFailure: true,
          ),
        );
      },
    );
  }

  Future<void> _onArrivalRecorded(GuardGateArrivalRecorded event, Emitter<GuardGatePickupState> emit) async {
    if (_rejectWrite(emit, PureL10n.pGuardActionRecordArrival(event.studentName), requireRoster: false)) return;
    final dateKey = _effectiveDateKey();
    final pending = _pendingFor(GuardPendingWriteKind.arrival, studentId: event.studentId);
    await _persistPendingWrite(pending);
    if (emit.isDone) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.recordStudentArrival(studentId: event.studentId, method: event.method, note: event.note);
    if (emit.isDone) return;
    await res.fold(
      (f) async => _emitWriteFailure(emit, f, PureL10n.pGuardActionRecordArrival(event.studentName), pending: pending),
      (arrival) async {
        if (arrival.id.isEmpty || arrival.studentId != event.studentId || !arrival.isArrival) {
          await _emitWriteFailure(
            emit,
            const MalformedResponseFailure(),
            PureL10n.pGuardActionRecordArrival(event.studentName),
            pending: pending,
          );
          return;
        }
        await _clearPersistedPendingWrite();
        final gateEventsRes = await _repo.getGateEvents(dateKey: dateKey);
        if (emit.isDone) return;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.success,
            feedbackMessage: PureL10n.pGuardFeedbackArrivalRecorded(event.studentName),
            gateEvents: state.dateKey == dateKey ? gateEventsRes.valueOrNull : null,
            clearQrResult: true,
          ),
        );
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  /// Ghi nhận lỗi thao tác ghi và bật trạng thái `unknownOutcome` khi gặp timeout/mất mạng.
  Future<void> _emitWriteFailure(
    Emitter<GuardGatePickupState> emit,
    Failure failure,
    String actionLabel, {
    required GuardPendingWrite pending,
  }) async {
    final isUnknown = failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;
    if (!isUnknown && !state.unknownOutcome) {
      await _clearPersistedPendingWrite();
    }
    if (emit.isDone) return;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: failure,
        unknownOutcome: isUnknown ? true : state.unknownOutcome,
        unknownOutcomeMessage: isUnknown ? PureL10n.pGuardUnknownOutcomeMsg(actionLabel) : state.unknownOutcomeMessage,
        pendingWrite: isUnknown ? pending : null,
        pendingWriteReadSucceeded: isUnknown ? false : state.pendingWriteReadSucceeded,
      ),
    );
  }
}
