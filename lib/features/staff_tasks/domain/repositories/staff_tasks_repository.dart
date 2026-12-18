import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/principal_task.dart';

/// Hợp đồng kho dữ liệu công việc giao từ Ban Giám hiệu (`/reports/principal-tasks`).
abstract interface class StaffTasksRepository {
  Future<Result<List<PrincipalTask>>> listTasks({
    String? department,
    PrincipalTaskStatus? status,
    String? priority,
    Cancellation? cancellation,
  });

  Future<Result<List<DepartmentStaffOption>>> listDepartmentStaff({String? department, Cancellation? cancellation});

  Future<Result<PrincipalTask>> createTask({
    required String title,
    required String department,
    String description = '',
    String? assignedTo,
    DateTime? dueDate,
    PrincipalTaskPriority priority = PrincipalTaskPriority.normal,
    String? deduplicationKey,
  });

  Future<Result<PrincipalTask>> updateTaskStatus({
    required String taskId,
    required PrincipalTaskStatus status,
    String note = '',
    String resultNote = '',
  });
}

extension StaffTasksRepositoryX on StaffTasksRepository {
  Future<Result<List<PrincipalTask>>> getMyTasks({
    String? department,
    PrincipalTaskStatus? status,
    String? priority,
    Cancellation? cancellation,
  }) => listTasks(department: department, status: status, priority: priority, cancellation: cancellation);
}
