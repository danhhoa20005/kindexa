import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../attendance/domain/entities/attendance_entities.dart';
import '../../../attendance/domain/usecases/attendance_usecases.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/domain/usecases/student_usecases.dart';
import '../../domain/entities/classroom.dart';
import '../../domain/repositories/classroom_repository.dart';

part 'class_students_event.dart';
part 'class_students_state.dart';

/// Danh sách học sinh của lớp đang chọn kèm trạng thái điểm danh hôm nay và cờ dị ứng/y tế.
class ClassStudentsBloc extends Bloc<ClassStudentsEvent, ClassStudentsState> {
  ClassStudentsBloc({
    required GetClassStudents getClassStudents,
    required GetClassAttendance getClassAttendance,
    GetClassroomDietaryAlertMap? getDietaryAlerts,
    DateTime Function()? clock,
    Duration debounceDuration = const Duration(milliseconds: 300),
  }) : _getStudents = getClassStudents,
       _getAttendance = getClassAttendance,
       _getDietaryAlerts = getDietaryAlerts,
       _clock = clock ?? DateTime.now,
       _debounceDuration = debounceDuration,
       super(const ClassStudentsState()) {
    on<ClassStudentsFetchEvent>(_onFetch, transformer: restartable());
    on<ClassStudentsNextPageRequested>(_onLoadMore, transformer: droppable());
    on<ClassStudentsFilterChanged>((event, emit) => emit(state.copyWith(filter: event.filter)));
    on<ClassStudentsCreateForbiddenMarked>((_, emit) => emit(state.copyWith(createForbidden: true)));
  }

  final GetClassStudents _getStudents;
  final GetClassAttendance _getAttendance;
  final GetClassroomDietaryAlertMap? _getDietaryAlerts;
  final DateTime Function() _clock;
  final Duration _debounceDuration;
  Cancellation? _cancellation;
  Cancellation? _loadMoreCancellation;
  bool _attendanceEnabled = true;
  bool _nutritionEnabled = true;
  int _generation = 0;
  bool _pendingInitialExtraLoad = false;

  Future<void> _onFetch(ClassStudentsFetchEvent event, Emitter<ClassStudentsState> emit) async {
    if (event is ClassStudentsScopeCleared) {
      _cancellation?.cancel();
      _loadMoreCancellation?.cancel();
      _attendanceEnabled = true;
      _nutritionEnabled = true;
      _pendingInitialExtraLoad = false;
      _generation++;
      emit(const ClassStudentsState());
      return;
    }
    if (event is ClassStudentsSearchChanged) {
      final trimmed = event.query.trim();
      if (state.classroomId == null || (trimmed == state.search && !state.status.isBusy)) return;
      _cancellation?.cancel();
      _loadMoreCancellation?.cancel();
      _generation++;
      if (_debounceDuration > Duration.zero) {
        await Future<void>.delayed(_debounceDuration);
        if (emit.isDone) return;
      }
      if (state.classroomId == null || (trimmed == state.search && !state.status.isBusy)) return;
    }

    switch (event) {
      case ClassStudentsScopeChanged(:final attendanceEnabled, :final nutritionEnabled):
        _attendanceEnabled = attendanceEnabled;
        _nutritionEnabled = nutritionEnabled;
      case ClassStudentsRefreshed(:final attendanceEnabled, :final nutritionEnabled):
        if (attendanceEnabled != null) _attendanceEnabled = attendanceEnabled;
        if (nutritionEnabled != null) _nutritionEnabled = nutritionEnabled;
      case ClassStudentsSearchChanged() || ClassStudentsScopeCleared():
        break;
    }

    final (rawClassroomId, search, resetScope, fetchExtra) = switch (event) {
      ClassStudentsScopeChanged(:final classroomId) => (classroomId, '', true, true),
      ClassStudentsSearchChanged(:final query) => (state.classroomId, query.trim(), false, false),
      ClassStudentsRefreshed() => (state.classroomId, state.search, false, true),
      ClassStudentsScopeCleared() => (null, '', true, false),
    };
    final classroomId = rawClassroomId?.trim();
    if (classroomId == null || classroomId.isEmpty) return;
    if (resetScope) {
      _pendingInitialExtraLoad = true;
    }

    final isRefresh = event is ClassStudentsRefreshed && state.status.hasContent;
    emit(
      resetScope
          ? ClassStudentsState(classroomId: classroomId, status: LoadStatus.loading)
          : state.copyWith(
              status: isRefresh ? LoadStatus.refreshing : LoadStatus.loading,
              search: search,
              clearFailure: true,
              clearLoadMoreFailure: true,
              isLoadingMore: false,
            ),
    );

    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final todayKey = SchoolTime.todayKey(_clock());
    final getDietary = _getDietaryAlerts;
    final effectiveFetchExtra = fetchExtra || _pendingInitialExtraLoad;
    final fetchAttendance = effectiveFetchExtra && _attendanceEnabled;
    final fetchDietary = effectiveFetchExtra && _nutritionEnabled && getDietary != null;
    final (studentsResult, attendanceResult, dietaryResult) = await (
      _getStudents(classroomId: classroomId, search: search, page: 1, cancellation: cancellation),
      fetchAttendance
          ? _getAttendance(classroomId, dateKey: todayKey, cancellation: cancellation)
          : Future<Result<List<AttendanceRecord>>?>.value(null),
      fetchDietary
          ? getDietary(classroomId, cancellation: cancellation)
          : Future<Result<Map<String, ClassroomStudentDietFlag>>?>.value(null),
    ).wait;
    if (cancellation.isCancelled || generation != _generation || emit.isDone || state.classroomId != classroomId) {
      return;
    }

    final (attendanceMap, attendanceFailure) = !_attendanceEnabled
        ? (const <String, AttendanceRecord>{}, null)
        : _resolveAttendance(attendanceResult, resetScope);
    final (dietaryMap, dietaryFailure) = (!_nutritionEnabled || getDietary == null)
        ? (const <String, ClassroomStudentDietFlag>{}, null)
        : _resolveDietary(dietaryResult, resetScope);
    studentsResult.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.status.hasContent
              ? state.copyWith(status: LoadStatus.success, failure: failure)
              : state.copyWith(status: LoadStatus.failure, failure: failure),
        );
      },
      (page) {
        final allHealthy = attendanceFailure == null && dietaryFailure == null;
        if (allHealthy && effectiveFetchExtra) {
          _pendingInitialExtraLoad = false;
        }
        emit(
          state.copyWith(
            status: page.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            students: page.items,
            attendanceByStudent: attendanceMap,
            dietaryFlagsByStudent: dietaryMap,
            filter: _attendanceEnabled ? state.filter : AttendanceStatusFilter.all,
            page: page.page,
            hasMore: page.hasMore,
            total: page.total,
            attendanceFailure: attendanceFailure,
            clearAttendanceFailure: attendanceFailure == null,
            dietaryFailure: dietaryFailure,
            clearDietaryFailure: dietaryFailure == null,
            clearFailure: true,
            clearLoadMoreFailure: true,
            lastUpdated: allHealthy ? _clock() : state.lastUpdated,
          ),
        );
      },
    );
  }

  (Map<String, AttendanceRecord>, Failure?) _resolveAttendance(
    Result<List<AttendanceRecord>>? result,
    bool resetScope,
  ) {
    if (result == null) return (state.attendanceByStudent, state.attendanceFailure);
    return result.fold((f) {
      if (f is CancelledFailure) return (state.attendanceByStudent, state.attendanceFailure);
      if (f is ForbiddenFailure && f.isModuleDisabled) {
        return (const <String, AttendanceRecord>{}, null);
      }
      return (resetScope ? const <String, AttendanceRecord>{} : state.attendanceByStudent, f);
    }, (records) => ({for (final r in records) r.studentId: r}, null));
  }

  (Map<String, ClassroomStudentDietFlag>, Failure?) _resolveDietary(
    Result<Map<String, ClassroomStudentDietFlag>>? result,
    bool resetScope,
  ) {
    if (result == null) return (state.dietaryFlagsByStudent, state.dietaryFailure);
    return result.fold((f) {
      if (f is CancelledFailure) return (state.dietaryFlagsByStudent, state.dietaryFailure);
      if (f is ForbiddenFailure && f.isModuleDisabled) {
        return (const <String, ClassroomStudentDietFlag>{}, null);
      }
      return (resetScope ? const <String, ClassroomStudentDietFlag>{} : state.dietaryFlagsByStudent, f);
    }, (map) => (map, null));
  }

  Future<void> _onLoadMore(ClassStudentsNextPageRequested event, Emitter<ClassStudentsState> emit) async {
    final classroomId = state.classroomId;
    if (classroomId == null || !state.hasMore || state.isLoadingMore || state.status != LoadStatus.success) return;
    final search = state.search;
    final nextPage = state.page + 1;
    final generation = _generation;
    _loadMoreCancellation?.cancel();
    final cancellation = _loadMoreCancellation = Cancellation();
    emit(state.copyWith(isLoadingMore: true, clearLoadMoreFailure: true));
    final result = await _getStudents(
      classroomId: classroomId,
      search: search,
      page: nextPage,
      cancellation: cancellation,
    );
    if (cancellation.isCancelled || generation != _generation || emit.isDone) return;
    if (state.classroomId != classroomId || state.search != search) return;
    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(isLoadingMore: false, loadMoreFailure: failure));
      },
      (page) {
        final seen = {for (final s in state.students) s.id};
        final merged = [...state.students, ...page.items.where((s) => seen.add(s.id))];
        emit(
          state.copyWith(
            students: merged,
            page: page.page,
            hasMore: page.hasMore,
            total: page.total,
            isLoadingMore: false,
            clearLoadMoreFailure: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    _loadMoreCancellation?.cancel();
    return super.close();
  }
}
