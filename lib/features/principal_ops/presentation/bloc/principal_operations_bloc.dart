import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_operations_event_state.dart';

export 'principal_operations_event_state.dart';

/// BLoC Điều hành trường: Lớp & Học sinh, Phụ huynh & Hồ sơ, An ninh cổng.
class PrincipalOperationsBloc extends Bloc<PrincipalOperationsEvent, PrincipalOperationsState> {
  PrincipalOperationsBloc(this._repository) : super(const PrincipalOperationsState()) {
    on<OperationsLoadScopeEvent>(_onLoadScope, transformer: restartable());
    on<OperationsStudentFilterChanged>(_onFilterChanged, transformer: restartable());
    on<OpsClassStudentWriteEvent>(_onClassStudentWrite, transformer: sequential());
    on<OpsReviewAndSecurityWriteEvent>(_onReviewAndSecurityWrite, transformer: sequential());
    on<OpsTeacherContinuityLoaded>(_onContinuityLoaded, transformer: restartable());
  }

  final PrincipalOpsRepository _repository;
  int _loadGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _filterCancel;
  Cancellation? _continuityCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _filterCancel?.cancel();
    _continuityCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoadScope(OperationsLoadScopeEvent event, Emitter<PrincipalOperationsState> emit) async {
    final nextState = switch (event) {
      OperationsStarted() => state.copyWith(status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true),
      OperationsRefreshed() => state.copyWith(
        status: LoadStatus.refreshing,
        clearFailure: true,
        clearPartialFailure: true,
      ),
      OperationsSegmentChanged(:final segment) => state.copyWith(
        segment: segment,
        status: LoadStatus.loading,
        clearFailure: true,
        clearPartialFailure: true,
      ),
    };
    emit(nextState);
    await _loadActive(emit);
  }

  Future<void> _onClassStudentWrite(OpsClassStudentWriteEvent event, Emitter<PrincipalOperationsState> emit) {
    return _runMutation(
      () => switch (event) {
        ClassroomCreated() => _repository.createClassroom(
          name: event.name,
          ageGroup: event.ageGroup,
          maxSize: event.maxSize,
          schoolYear: event.schoolYear,
          fullName: event.fullName,
          campus: event.campus,
        ),
        HomeroomTeacherAssigned(:final classroomId, :final teacherId) => _repository.assignHomeroomTeacher(
          classroomId: classroomId,
          teacherId: teacherId,
        ),
        StudentStatusChanged(:final studentId, :final status, :final reason) => _repository.changeStudentStatus(
          studentId: studentId,
          status: status,
          reason: reason,
        ),
        StudentTransferred(:final studentId, :final toClassroomId, :final reason, :final idempotencyKey) =>
          _repository.transferStudent(
            studentId: studentId,
            toClassroomId: toClassroomId,
            reason: reason,
            idempotencyKey: idempotencyKey,
          ),
      },
      emit,
    );
  }

  Future<void> _onReviewAndSecurityWrite(OpsReviewAndSecurityWriteEvent event, Emitter<PrincipalOperationsState> emit) {
    return _runMutation(
      () => switch (event) {
        OpsStudentLeaveReviewed(:final id, :final decision, :final reviewNote) => _repository.reviewStudentLeave(
          id: id,
          decision: decision,
          reviewNote: reviewNote,
        ),
        OpsFeedbackResponded(:final id, :final response, :final status) => _repository.respondParentFeedback(
          id: id,
          response: response,
          status: status,
        ),
        OpsProfileChangeReviewed(:final id, :final decision, :final reviewNote) =>
          _repository.reviewProfileChangeRequest(id: id, decision: decision, reviewNote: reviewNote),
        SecurityIncidentAcknowledged(:final id) => _repository.acknowledgeIncident(id),
        SecurityIncidentClosed(:final id, :final resolutionNote) => _repository.closeIncident(
          id: id,
          resolutionNote: resolutionNote,
        ),
        OpsEmergencyResolved(:final id, :final resolutionNote) => _repository.resolveEmergencyMode(
          id: id,
          resolutionNote: resolutionNote,
        ),
        OpsTeacherContinuityReconciled(:final autoPromoteSupport) => () async {
          final res = await _repository.reconcileTeacherContinuity(autoPromoteSupport: autoPromoteSupport);
          if (res.isSuccess) {
            final reloaded = await _repository.getTeacherContinuity();
            reloaded.fold((_) {}, (summary) => emit(state.copyWith(continuitySummary: summary)));
          }
          return res;
        }(),
      },
      emit,
    );
  }

  Future<void> _onContinuityLoaded(OpsTeacherContinuityLoaded event, Emitter<PrincipalOperationsState> emit) async {
    _continuityCancel?.cancel();
    final c = _continuityCancel = Cancellation();
    final res = await _repository.getTeacherContinuity(cancellation: c);
    if (emit.isDone || c.isCancelled) return;
    res.fold((_) {}, (summary) => emit(state.copyWith(continuitySummary: summary)));
  }

  Future<void> _onFilterChanged(OperationsStudentFilterChanged event, Emitter<PrincipalOperationsState> emit) async {
    final nextClass = event.clearClassroom ? null : (event.classroomId ?? state.selectedClassroomId);
    final classroomChanged = nextClass != state.selectedClassroomId;
    final initialClassesPending =
        state.segment == PrincipalOpsSegment.classes &&
        state.classrooms.isEmpty &&
        (state.status == LoadStatus.initial || state.status == LoadStatus.loading);
    emit(
      state.copyWith(
        selectedClassroomId: event.classroomId,
        clearSelectedClassroom: event.clearClassroom,
        searchQuery: event.search ?? state.searchQuery,
        students: classroomChanged ? const [] : state.students,
      ),
    );
    if (initialClassesPending) {
      await _loadActive(emit);
      return;
    }
    if (state.segment != PrincipalOpsSegment.classes) return;
    _filterCancel?.cancel();
    final c = _filterCancel = Cancellation();
    final expectedClass = state.selectedClassroomId;
    final expectedSearch = state.searchQuery;
    final res = await _repository.getStudents(
      classroomId: expectedClass,
      search: expectedSearch.trim().isEmpty ? null : expectedSearch.trim(),
      cancellation: c,
    );
    if (emit.isDone ||
        c.isCancelled ||
        state.segment != PrincipalOpsSegment.classes ||
        state.selectedClassroomId != expectedClass ||
        state.searchQuery != expectedSearch) {
      return;
    }
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(status: LoadStatus.success, students: value, clearFailure: true, lastUpdated: DateTime.now()),
        );
      case Err(:final failure):
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }

  Future<void> _loadActive(Emitter<PrincipalOperationsState> emit) async {
    _loadCancel?.cancel();
    _filterCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final gen = ++_loadGen;
    switch (state.segment) {
      case PrincipalOpsSegment.classes:
        await _loadClassesAndStudents(emit, c: c, gen: gen);
      case PrincipalOpsSegment.parents:
        await _loadParentsAndProfiles(emit, c: c, gen: gen);
      case PrincipalOpsSegment.security:
        await _loadSecurity(emit, c: c, gen: gen);
    }
  }

  Future<void> _loadClassesAndStudents(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (classRes, studentRes, candidateRes) = await (
      _repository.getClassrooms(cancellation: c),
      _repository.getStudents(
        classroomId: state.selectedClassroomId,
        search: state.searchQuery.trim().isEmpty ? null : state.searchQuery.trim(),
        cancellation: c,
      ),
      _repository.getTeacherCandidates(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.classes) return;
    final failures = [
      classRes.failureOrNull,
      studentRes.failureOrNull,
      candidateRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!classRes.isSuccess && !studentRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: classRes.failureOrNull ?? studentRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        classrooms: classRes.valueOrNull ?? state.classrooms,
        students: studentRes.valueOrNull ?? state.students,
        teacherCandidates: candidateRes.valueOrNull ?? state.teacherCandidates,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadParentsAndProfiles(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (leaveRes, fbRes, profRes) = await (
      _repository.getStudentLeaveRequests(cancellation: c),
      _repository.getParentFeedback(cancellation: c),
      _repository.getProfileChangeRequests(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.parents) return;
    final failures = [
      leaveRes.failureOrNull,
      fbRes.failureOrNull,
      profRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!leaveRes.isSuccess && !fbRes.isSuccess && !profRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failures.firstOrNull, clearPartialFailure: true));
      return;
    }
    final partial = failures.firstOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        studentLeaves: leaveRes.valueOrNull ?? state.studentLeaves,
        parentFeedbacks: fbRes.valueOrNull ?? state.parentFeedbacks,
        profileChanges: profRes.valueOrNull ?? state.profileChanges,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _loadSecurity(
    Emitter<PrincipalOperationsState> emit, {
    required Cancellation c,
    required int gen,
  }) async {
    final (dashRes, incRes, emerRes) = await (
      _repository.getGuardDashboard(cancellation: c),
      _repository.getSecurityIncidents(cancellation: c),
      _repository.getActiveEmergencyMode(cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen || state.segment != PrincipalOpsSegment.security) return;
    final failures = [
      dashRes.failureOrNull,
      incRes.failureOrNull,
      emerRes.failureOrNull,
    ].whereType<Failure>().toList(growable: false);
    if (failures.any((f) => f is CancelledFailure)) return;

    if (!dashRes.isSuccess && !incRes.isSuccess) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: dashRes.failureOrNull ?? incRes.failureOrNull,
          clearPartialFailure: true,
        ),
      );
      return;
    }
    final partial = failures.firstOrNull;
    final emergency = emerRes.valueOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        guardDashboard: dashRes.valueOrNull ?? state.guardDashboard,
        incidents: incRes.valueOrNull ?? state.incidents,
        activeEmergency: emergency,
        clearEmergency: emerRes.isSuccess && emergency == null,
        clearFailure: true,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _runMutation(Future<Result<String>> Function() action, Emitter<PrincipalOperationsState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));
    final res = await action();
    if (emit.isDone) return;
    switch (res) {
      case Success(:final value):
        emit(
          state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: value, actionTick: state.actionTick + 1),
        );
        await _loadActive(emit);
      case Err(:final failure):
        emit(
          state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure, actionTick: state.actionTick + 1),
        );
    }
  }
}
