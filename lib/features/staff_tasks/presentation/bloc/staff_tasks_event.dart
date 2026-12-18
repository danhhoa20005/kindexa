part of 'staff_tasks_bloc.dart';

sealed class StaffTasksEvent extends Equatable {
  const StaffTasksEvent();

  @override
  List<Object?> get props => const [];
}

/// Nhóm event tải/làm mới danh sách dùng chung `restartable()`.
sealed class StaffTasksFetchEvent extends StaffTasksEvent {
  const StaffTasksFetchEvent();
}

final class StaffTasksLoaded extends StaffTasksFetchEvent {
  const StaffTasksLoaded({this.statusFilter, this.departmentFilter, this.priorityFilter});

  final PrincipalTaskStatus? statusFilter;
  final String? departmentFilter;
  final String? priorityFilter;

  @override
  List<Object?> get props => [statusFilter, departmentFilter, priorityFilter];
}

final class StaffTasksRefreshed extends StaffTasksFetchEvent {
  const StaffTasksRefreshed();
}

final class StaffTasksDepartmentStaffLoaded extends StaffTasksEvent {
  const StaffTasksDepartmentStaffLoaded({this.department});

  final String? department;

  @override
  List<Object?> get props => [department];
}

final class StaffTaskCreated extends StaffTasksEvent {
  const StaffTaskCreated({
    required this.title,
    required this.department,
    this.description = '',
    this.assignedTo,
    this.dueDate,
    this.priority = PrincipalTaskPriority.normal,
    this.deduplicationKey,
  });

  final String title;
  final String department;
  final String description;
  final String? assignedTo;
  final DateTime? dueDate;
  final PrincipalTaskPriority priority;
  final String? deduplicationKey;

  @override
  List<Object?> get props => [title, department, description, assignedTo, dueDate, priority, deduplicationKey];
}

final class StaffTaskStatusUpdated extends StaffTasksEvent {
  const StaffTaskStatusUpdated({required this.taskId, required this.status, this.note = '', this.resultNote = ''});

  final String taskId;
  final PrincipalTaskStatus status;
  final String note;
  final String resultNote;

  @override
  List<Object?> get props => [taskId, status, note, resultNote];
}
