import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_task.dart';
import '../../domain/repositories/staff_tasks_repository.dart';

part 'staff_tasks_event.dart';
part 'staff_tasks_state.dart';

/// BLoC quản lý danh sách & cập nhật nhiệm vụ Ban Giám hiệu giao cho các bộ phận.
class StaffTasksBloc extends Bloc<StaffTasksEvent, StaffTasksState> {
  StaffTasksBloc(this._repo) : super(const StaffTasksState()) {
    on<StaffTasksFetchEvent>(_onFetchEvent, transformer: restartable());
    on<StaffTasksDepartmentStaffLoaded>(_onStaffLoaded, transformer: restartable());
    on<StaffTaskCreated>(_onCreated, transformer: droppable());
    on<StaffTaskStatusUpdated>(_onStatusUpdated, transformer: droppable());
  }

  final StaffTasksRepository _repo;
  Cancellation? _loadCancel;
  Cancellation? _staffCancel;
  int _loadGen = 0;
  int _staffGen = 0;
  String? _staffDepartment;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _staffCancel?.cancel();
    return super.close();
  }

  Future<void> _onFetchEvent(StaffTasksFetchEvent event, Emitter<StaffTasksState> emit) async {
    _loadCancel?.cancel();
    final cancellation = _loadCancel = Cancellation();
    final loadGen = ++_loadGen;

    switch (event) {
      case StaffTasksLoaded(:final statusFilter, :final departmentFilter, :final priorityFilter):
        final filterChanged =
            statusFilter != state.statusFilter ||
            departmentFilter != state.departmentFilter ||
            priorityFilter != state.priorityFilter;
        emit(
          state.copyWith(
            status: LoadStatus.loading,
            tasks: filterChanged ? const [] : null,
            statusFilter: statusFilter,
            clearStatusFilter: statusFilter == null,
            departmentFilter: departmentFilter,
            clearDepartmentFilter: departmentFilter == null,
            priorityFilter: priorityFilter,
            clearPriorityFilter: priorityFilter == null,
            clearFailure: true,
          ),
        );
        await _fetch(
          emit,
          loadGen: loadGen,
          statusFilter: statusFilter,
          departmentFilter: departmentFilter,
          priorityFilter: priorityFilter,
          c: cancellation,
        );
      case StaffTasksRefreshed():
        emit(
          state.copyWith(
            status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
            clearFailure: true,
          ),
        );
        await _fetch(
          emit,
          loadGen: loadGen,
          statusFilter: state.statusFilter,
          departmentFilter: state.departmentFilter,
          priorityFilter: state.priorityFilter,
          c: cancellation,
        );
    }
  }

  Future<void> _fetch(
    Emitter<StaffTasksState> emit, {
    required int loadGen,
    PrincipalTaskStatus? statusFilter,
    String? departmentFilter,
    String? priorityFilter,
    Cancellation? c,
  }) async {
    final res = priorityFilter == null
        ? await _repo.listTasks(status: statusFilter, department: departmentFilter, cancellation: c)
        : await _repo.listTasks(
            status: statusFilter,
            department: departmentFilter,
            priority: priorityFilter,
            cancellation: c,
          );
    if (emit.isDone ||
        (c?.isCancelled ?? false) ||
        loadGen != _loadGen ||
        state.statusFilter != statusFilter ||
        state.departmentFilter != departmentFilter ||
        state.priorityFilter != priorityFilter) {
      return;
    }
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(status: state.tasks.isEmpty ? LoadStatus.failure : LoadStatus.success, failure: f));
      },
      (items) {
        final clearSubmit = state.submitStatus == SubmitStatus.failure;
        emit(
          state.copyWith(
            status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            tasks: items,
            lastUpdated: DateTime.now(),
            clearFailure: true,
            submitStatus: clearSubmit ? SubmitStatus.idle : null,
            clearSubmitFailure: state.submitFailure != null,
          ),
        );
      },
    );
  }

  Future<void> _onStaffLoaded(StaffTasksDepartmentStaffLoaded event, Emitter<StaffTasksState> emit) async {
    _staffCancel?.cancel();
    final cancellation = _staffCancel = Cancellation();
    final staffGen = ++_staffGen;
    final requestedDept = _staffDepartment = event.department;
    emit(state.copyWith(staffOptions: const [], clearStaffFailure: true));
    final res = await _repo.listDepartmentStaff(department: requestedDept, cancellation: cancellation);
    if (emit.isDone || cancellation.isCancelled || staffGen != _staffGen || _staffDepartment != requestedDept) return;
    res.fold((f) {
      if (f is CancelledFailure) return;
      emit(state.copyWith(staffOptions: const [], staffFailure: f));
    }, (staff) => emit(state.copyWith(staffOptions: staff, clearStaffFailure: true)));
  }

  Future<void> _onCreated(StaffTaskCreated event, Emitter<StaffTasksState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = event.deduplicationKey == null
        ? await _repo.createTask(
            title: event.title,
            department: event.department,
            description: event.description,
            assignedTo: event.assignedTo,
            dueDate: event.dueDate,
            priority: event.priority,
          )
        : await _repo.createTask(
            title: event.title,
            department: event.department,
            description: event.description,
            assignedTo: event.assignedTo,
            dueDate: event.dueDate,
            priority: event.priority,
            deduplicationKey: event.deduplicationKey,
          );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: PureL10n.pTaskCreatedFeedback()));
      _loadCancel?.cancel();
      final reloadCancel = _loadCancel = Cancellation();
      final reloadGen = ++_loadGen;
      await _fetch(
        emit,
        loadGen: reloadGen,
        statusFilter: state.statusFilter,
        departmentFilter: state.departmentFilter,
        priorityFilter: state.priorityFilter,
        c: reloadCancel,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onStatusUpdated(StaffTaskStatusUpdated event, Emitter<StaffTasksState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.updateTaskStatus(
      taskId: event.taskId,
      status: event.status,
      note: event.note,
      resultNote: event.resultNote,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: PureL10n.pTaskUpdatedFeedback()));
      _loadCancel?.cancel();
      final reloadCancel = _loadCancel = Cancellation();
      final reloadGen = ++_loadGen;
      await _fetch(
        emit,
        loadGen: reloadGen,
        statusFilter: state.statusFilter,
        departmentFilter: state.departmentFilter,
        priorityFilter: state.priorityFilter,
        c: reloadCancel,
      );
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}
