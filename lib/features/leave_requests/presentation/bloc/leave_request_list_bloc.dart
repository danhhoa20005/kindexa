import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/repositories/leave_request_repository.dart';
import '../../domain/usecases/leave_request_usecases.dart';

part 'leave_request_list_event.dart';
part 'leave_request_list_state.dart';

/// Quản lý danh sách đơn xin nghỉ cho cả phụ huynh (lọc theo bé/tháng, hủy đơn)
/// và giáo viên (lọc theo lớp, đối chiếu điểm danh trong ngày).
class LeaveRequestListBloc extends Bloc<LeaveRequestListEvent, LeaveRequestListState> {
  LeaveRequestListBloc(
    this._getLeaveRequests, {
    CancelLeaveRequest? cancelLeaveRequest,
    LeaveRequestRepository? repository,
    bool canCancelPendingLeave = false,
    DateTime Function()? clock,
  }) : _cancelLeaveRequest = cancelLeaveRequest,
       _repository = repository,
       _canCancelPendingLeave = canCancelPendingLeave,
       _clock = clock ?? DateTime.now,
       super(LeaveRequestListState(canCancelPendingLeave: canCancelPendingLeave)) {
    on<LeaveRequestLoadEvent>(_onLoad, transformer: restartable());
    on<LeaveRequestStatusFilterChanged>(_onFilterChanged);
    on<LeaveRequestMonthFilterChanged>(_onMonthFilterChanged);
    on<LeaveRequestCancelRequested>(_onCancelRequested, transformer: droppable());
  }

  final GetLeaveRequests _getLeaveRequests;
  final CancelLeaveRequest? _cancelLeaveRequest;
  final LeaveRequestRepository? _repository;
  final bool _canCancelPendingLeave;
  final DateTime Function() _clock;
  Cancellation? _cancellation;
  int _generation = 0;

  Future<void> _onLoad(LeaveRequestLoadEvent event, Emitter<LeaveRequestListState> emit) async {
    final (studentId, classroomId, isRefresh) = switch (event) {
      LeaveRequestListStarted(:final studentId, :final classroomId) => (studentId, classroomId, false),
      LeaveRequestListRefreshed() => (state.studentId, state.classroomId, true),
    };
    if ((studentId == null || studentId.isEmpty) && (classroomId == null || classroomId.isEmpty)) return;

    _cancellation?.cancel();
    final cancellation = _cancellation = Cancellation();
    final generation = ++_generation;
    final sameScope = studentId == state.studentId && classroomId == state.classroomId;
    final hasLoadedData = state.status.hasContent || state.allItems.isNotEmpty || state.lastUpdated != null;
    final keepContent = isRefresh && sameScope && hasLoadedData;
    final initialStatusFilter = sameScope ? state.statusFilter : null;
    final initialMonthFilter = sameScope ? state.monthFilter : null;

    emit(
      keepContent
          ? state.copyWith(status: LoadStatus.refreshing, clearFailure: true)
          : LeaveRequestListState(
              status: LoadStatus.loading,
              studentId: studentId,
              classroomId: classroomId,
              statusFilter: initialStatusFilter,
              monthFilter: initialMonthFilter,
              canCancelPendingLeave: _canCancelPendingLeave,
              cancelTick: state.cancelTick,
              cancelSuccessTick: state.cancelSuccessTick,
            ),
    );

    final todayKey = (_repository != null && classroomId != null && classroomId.isNotEmpty)
        ? SchoolTime.todayKey(_clock())
        : '';
    final listFuture = _getLeaveRequests(studentId: studentId, classroomId: classroomId, cancellation: cancellation);
    final attFuture = todayKey.isNotEmpty
        ? _fetchAttendanceStatuses(classroomId: classroomId!, dateKey: todayKey, cancellation: cancellation)
        : Future.value((byStudent: const <String, String>{}, failure: null));

    final result = await listFuture;
    final attOutcome = await attFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    // NOTE: Đọc bộ lọc SAU `await` để không ghi đè lựa chọn mà người dùng vừa chạm trong lúc tải.
    final currentStatusFilter = state.statusFilter;
    final currentMonthFilter = state.monthFilter;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final fallbackStatus = keepContent
            ? (state.visibleItems.isEmpty ? LoadStatus.empty : LoadStatus.success)
            : LoadStatus.failure;
        emit(state.copyWith(status: fallbackStatus, failure: failure));
      },
      (items) {
        final clearUnknownCancel =
            isRefresh &&
            (state.cancelFailure is TimeoutFailure ||
                state.cancelFailure is NetworkFailure ||
                state.cancelFailure is MalformedResponseFailure);
        final nextState = LeaveRequestListState(
          status: LoadStatus.success,
          studentId: studentId,
          classroomId: classroomId,
          allItems: items,
          statusFilter: currentStatusFilter,
          monthFilter: currentMonthFilter,
          lastUpdated: _clock(),
          canCancelPendingLeave: _canCancelPendingLeave,
          cancellingId: state.cancellingId,
          cancelFailure: clearUnknownCancel ? null : state.cancelFailure,
          cancelTick: state.cancelTick,
          cancelSuccessTick: state.cancelSuccessTick,
          attendanceByStudent: attOutcome.byStudent,
          attendanceFailure: attOutcome.failure,
          attendanceDateKey: todayKey,
        );
        emit(nextState.copyWith(status: nextState.visibleItems.isEmpty ? LoadStatus.empty : LoadStatus.success));
      },
    );
  }

  Future<({Map<String, String> byStudent, Failure? failure})> _fetchAttendanceStatuses({
    required String classroomId,
    required String dateKey,
    required Cancellation cancellation,
  }) async {
    final repo = _repository;
    if (repo == null) return (byStudent: const <String, String>{}, failure: null);
    final res = await repo.getClassAttendanceStatuses(
      classroomId: classroomId,
      dateKey: dateKey,
      cancellation: cancellation,
    );
    return res.fold(
      (failure) => (byStudent: const <String, String>{}, failure: failure is CancelledFailure ? null : failure),
      (map) => (byStudent: map, failure: null),
    );
  }

  void _onFilterChanged(LeaveRequestStatusFilterChanged event, Emitter<LeaveRequestListState> emit) {
    final draft = state.copyWith(statusFilter: event.statusFilter, clearStatusFilter: event.statusFilter == null);
    emit(_recomputeStatus(draft));
  }

  void _onMonthFilterChanged(LeaveRequestMonthFilterChanged event, Emitter<LeaveRequestListState> emit) {
    final draft = state.copyWith(monthFilter: event.monthFilter, clearMonthFilter: event.monthFilter == null);
    emit(_recomputeStatus(draft));
  }

  LeaveRequestListState _recomputeStatus(LeaveRequestListState next) {
    if (next.status != LoadStatus.success && next.status != LoadStatus.empty) return next;
    return next.copyWith(status: next.visibleItems.isEmpty ? LoadStatus.empty : LoadStatus.success);
  }

  Future<void> _onCancelRequested(LeaveRequestCancelRequested event, Emitter<LeaveRequestListState> emit) async {
    final cancelUseCase = _cancelLeaveRequest;
    if (!state.canCancelPendingLeave || cancelUseCase == null || state.cancellingId != null) return;

    final expectedGen = _generation;
    final expectedStudentId = state.studentId;
    final expectedClassroomId = state.classroomId;
    emit(state.copyWith(cancellingId: event.id, clearCancelFailure: true));
    final result = await cancelUseCase(event.id);
    if (emit.isDone ||
        isClosed ||
        expectedGen != _generation ||
        state.studentId != expectedStudentId ||
        state.classroomId != expectedClassroomId) {
      return;
    }

    result.fold(
      (failure) {
        emit(state.copyWith(clearCancellingId: true, cancelFailure: failure, cancelTick: state.cancelTick + 1));
        if (failure is ConflictFailure && !isClosed) {
          add(const LeaveRequestListRefreshed());
        }
      },
      (_) {
        emit(
          state.copyWith(
            clearCancellingId: true,
            clearCancelFailure: true,
            cancelSuccessTick: state.cancelSuccessTick + 1,
          ),
        );
        if (!isClosed) add(const LeaveRequestListRefreshed());
      },
    );
  }

  @override
  Future<void> close() {
    _cancellation?.cancel();
    return super.close();
  }
}
