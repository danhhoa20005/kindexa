import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_staffing_event.dart';
import 'hr_staffing_state.dart';

export 'hr_staffing_event.dart';
export 'hr_staffing_state.dart';

/// BLoC điều phối phân công giáo viên, ca trực, dạy thay & chuyển lớp học sinh (Tab 2 HR).
class HrStaffingBloc extends Bloc<HrStaffingEvent, HrStaffingState> {
  HrStaffingBloc(this._repo, {DateTime? initialDate}) : super(HrStaffingState(date: initialDate ?? SchoolTime.now())) {
    on<HrStaffingLoadEvent>(_onLoadScope, transformer: restartable());
    on<HrStaffingUiStateEvent>(
      (e, emit) => emit(switch (e) {
        HrStaffingSegmentChanged(:final segment) => state.copyWith(segment: segment),
        HrStaffingFeedbackCleared() => state.copyWith(
          submitStatus: SubmitStatus.idle,
          clearActionFailure: true,
          clearActionMessage: true,
        ),
      }),
    );
    on<HrStaffingClassroomMutationEvent>(
      (e, emit) => switch (e) {
        HrHomeroomAssigned() => _onHomeroomAssigned(e, emit),
        HrClassroomStaffAssigned() => _onClassroomStaffAssigned(e, emit),
      },
      transformer: sequential(),
    );
    on<HrStaffingScheduleMutationEvent>(
      (e, emit) => switch (e) {
        HrShiftCreated() => _onShiftCreated(e, emit),
        HrShiftCancelled() => _onShiftCancelled(e, emit),
        HrReplacementCreated() => _onReplacementCreated(e, emit),
        HrReplacementCancelled() => _onReplacementCancelled(e, emit),
      },
      transformer: sequential(),
    );
    on<HrStudentSearchChanged>(_onStudentSearch, transformer: restartable());
    on<HrStudentTransferHistoryRequested>(_onTransferHistory, transformer: restartable());
    on<HrStudentTransferred>(_onStudentTransferred, transformer: droppable());
    on<HrTeacherContinuityRequested>(_onTeacherContinuityRequested, transformer: restartable());
    on<HrTeacherContinuityReconciled>(_onTeacherContinuityReconciled, transformer: droppable());
    on<HrStudentRfidCardUpdated>(_onStudentRfidUpdated, transformer: droppable());
  }

  final HrOpsRepository _repo;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _searchCancel;
  Cancellation? _historyCancel;
  Cancellation? _continuityCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _searchCancel?.cancel();
    _historyCancel?.cancel();
    _continuityCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoadScope(HrStaffingLoadEvent event, Emitter<HrStaffingState> emit) {
    return switch (event) {
      HrStaffingStarted(:final date) => _loadAll(emit, date: date ?? state.date, refreshing: false),
      HrStaffingRefreshed() => _loadAll(emit, date: state.date, refreshing: true),
      HrStaffingDateChanged(:final date) => _loadAll(emit, date: date, refreshing: true),
    };
  }

  Future<void> _loadAll(Emitter<HrStaffingState> emit, {required DateTime date, required bool refreshing}) async {
    final gen = ++_loadGen;
    final dateKey = SchoolTime.dateKey(date);
    final dateChanged = SchoolTime.dateKey(state.date) != dateKey;
    _loadCancel?.cancel();
    final c = _loadCancel = Cancellation();

    emit(
      state.copyWith(
        date: date,
        status: refreshing ? LoadStatus.refreshing : LoadStatus.loading,
        clearOverview: dateChanged,
        clearPartialFailure: true,
        clearFailure: true,
      ),
    );
    final (staffingRes, classRes, candRes, empRes, stuRes) = await (
      _repo.getStaffing(date: dateKey, cancellation: c),
      _repo.getClassrooms(cancellation: c),
      _repo.getTeacherCandidates(cancellation: c),
      _repo.getEmployees(status: 'active', cancellation: c),
      _repo.searchStudents(search: state.studentSearch.isEmpty ? null : state.studentSearch, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    if (staffingRes is Err<StaffingOverview> && classRes is Err<List<ClassroomOption>>) {
      if (staffingRes.failure is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: staffingRes.failure));
      return;
    }

    final partial = [
      staffingRes.failureOrNull,
      classRes.failureOrNull,
      candRes.failureOrNull,
      empRes.failureOrNull,
      stuRes.failureOrNull,
    ].where((f) => f != null && f is! CancelledFailure).firstOrNull;

    emit(
      state.copyWith(
        status: LoadStatus.success,
        overview: staffingRes.valueOrNull ?? (dateChanged ? null : state.overview),
        clearOverview: staffingRes.valueOrNull == null && dateChanged,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        teacherCandidates: candRes.valueOrNull ?? state.teacherCandidates,
        activeEmployees: empRes.valueOrNull ?? state.activeEmployees,
        students: stuRes.valueOrNull ?? state.students,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _runMutation(
    Emitter<HrStaffingState> emit,
    Future<Result<void>> Function() call,
    String successMessage,
  ) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await call();
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: successMessage));
      await _loadAll(emit, date: state.date, refreshing: true);
    });
  }

  Future<void> _onHomeroomAssigned(HrHomeroomAssigned e, Emitter<HrStaffingState> emit) => _runMutation(
    emit,
    () => _repo.assignHomeroomTeacher(e.classroomId, teacherId: e.teacherId),
    e.teacherId == null ? PureL10n.pHrHomeroomUnassigned() : PureL10n.pHrHomeroomAssigned(),
  );

  Future<void> _onClassroomStaffAssigned(HrClassroomStaffAssigned e, Emitter<HrStaffingState> emit) => _runMutation(
    emit,
    () => _repo.assignClassroomStaff(
      e.classroomId,
      homeroomTeacherId: e.homeroomTeacherId,
      supportTeacherIds: e.supportTeacherIds,
      requiredTeachers: e.requiredTeachers,
      teachingWeekdays: e.teachingWeekdays,
    ),
    PureL10n.pHrClassroomStaffSaved(),
  );

  Future<void> _onShiftCreated(HrShiftCreated e, Emitter<HrStaffingState> emit) => _runMutation(
    emit,
    () => _repo.createShift(
      employeeId: e.employeeId,
      name: e.name,
      startTime: e.startTime,
      endTime: e.endTime,
      weekdays: e.weekdays,
      validFrom: e.validFrom,
      validUntil: e.validUntil,
    ),
    PureL10n.pHrShiftCreated(),
  );

  Future<void> _onShiftCancelled(HrShiftCancelled e, Emitter<HrStaffingState> emit) {
    return _runMutation(emit, () => _repo.cancelShift(e.shiftId), PureL10n.pHrShiftCancelled());
  }

  Future<void> _onReplacementCreated(HrReplacementCreated e, Emitter<HrStaffingState> emit) {
    return _runMutation(
      emit,
      () => _repo.createReplacement(
        date: e.date,
        kind: e.kind,
        absentEmployeeId: e.absentEmployeeId,
        replacementEmployeeId: e.replacementEmployeeId,
        classroomId: e.classroomId,
        shiftId: e.shiftId,
        note: e.note,
      ),
      PureL10n.pHrReplacementAssigned(),
    );
  }

  Future<void> _onReplacementCancelled(HrReplacementCancelled e, Emitter<HrStaffingState> emit) {
    return _runMutation(emit, () => _repo.cancelReplacement(e.replacementId), PureL10n.pHrReplacementCancelled());
  }

  Future<void> _onStudentSearch(HrStudentSearchChanged e, Emitter<HrStaffingState> emit) async {
    _searchCancel?.cancel();
    final c = _searchCancel = Cancellation();
    emit(state.copyWith(studentSearch: e.query, studentsLoading: true));
    final res = await _repo.searchStudents(search: e.query.trim().isEmpty ? null : e.query.trim(), cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold((f) {
      if (f is CancelledFailure) return;
      emit(state.copyWith(studentsLoading: false, actionFailure: f));
    }, (items) => emit(state.copyWith(studentsLoading: false, students: items)));
  }

  Future<void> _onTransferHistory(HrStudentTransferHistoryRequested e, Emitter<HrStaffingState> emit) async {
    _historyCancel?.cancel();
    final c = _historyCancel = Cancellation();
    emit(state.copyWith(transferHistoryStatus: LoadStatus.loading, transferHistory: const []));
    final res = await _repo.getStudentTransferHistory(e.studentId, cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(transferHistoryStatus: LoadStatus.failure, actionFailure: f));
      },
      (items) => emit(
        state.copyWith(
          transferHistoryStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
          transferHistory: items,
        ),
      ),
    );
  }

  Future<void> _onStudentTransferred(HrStudentTransferred e, Emitter<HrStaffingState> emit) => _runMutation(
    emit,
    () => _repo.transferStudent(
      e.studentId,
      toClassroomId: e.toClassroomId,
      reason: e.reason,
      effectiveDate: e.effectiveDate,
      idempotencyKey: e.idempotencyKey,
    ),
    PureL10n.pHrStudentTransferred(),
  );

  Future<void> _onTeacherContinuityRequested(HrTeacherContinuityRequested e, Emitter<HrStaffingState> emit) async {
    _continuityCancel?.cancel();
    final c = _continuityCancel = Cancellation();
    final dateKey = SchoolTime.dateKey(e.date ?? state.date);
    final res = await _repo.getTeacherContinuity(date: dateKey, cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold((_) {}, (report) => emit(state.copyWith(continuityReport: report)));
  }

  Future<void> _onTeacherContinuityReconciled(HrTeacherContinuityReconciled e, Emitter<HrStaffingState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.reconcileTeacherContinuity(
      classroomId: e.classroomId,
      autoPromoteSupport: e.autoPromoteSupport,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg));
      await _loadAll(emit, date: state.date, refreshing: true);
      final cRes = await _repo.getTeacherContinuity(date: SchoolTime.dateKey(state.date));
      if (!emit.isDone) {
        cRes.fold((_) {}, (report) => emit(state.copyWith(continuityReport: report)));
      }
    });
  }

  Future<void> _onStudentRfidUpdated(HrStudentRfidCardUpdated e, Emitter<HrStaffingState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.updateStudentAttendanceCard(e.studentId, attendanceCardId: e.attendanceCardId);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (
      msg,
    ) async {
      final nextStudents = [
        for (final s in state.students)
          if (s.id == e.studentId)
            HrStudentItem(
              id: s.id,
              studentCode: s.studentCode,
              fullName: s.fullName,
              status: s.status,
              classroomId: s.classroomId,
              className: s.className,
              schoolYear: s.schoolYear,
              gender: s.gender,
              attendanceCardId: e.attendanceCardId.trim(),
            )
          else
            s,
      ];
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: msg, students: nextStudents));
    });
  }
}
