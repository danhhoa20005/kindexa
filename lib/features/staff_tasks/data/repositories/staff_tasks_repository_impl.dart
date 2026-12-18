import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/principal_task.dart';
import '../../domain/repositories/staff_tasks_repository.dart';
import '../mappers/staff_tasks_mapper.dart';

/// Triển khai API `/reports/principal-tasks` dùng chung cho Ban Giám hiệu và các bộ phận.
class StaffTasksRepositoryImpl implements StaffTasksRepository {
  const StaffTasksRepositoryImpl(this._api);

  final ApiClient _api;

  static const int _maxPages = 10;

  @override
  Future<Result<List<PrincipalTask>>> listTasks({
    String? department,
    PrincipalTaskStatus? status,
    String? priority,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final all = <PrincipalTask>[];
    final seenIds = <String>{};
    for (var page = 1; page <= _maxPages; page++) {
      final body = await _api.get(
        ApiEndpoints.principalTasks,
        query: {
          'limit': 50,
          if (page > 1) 'page': page,
          if (department != null && department.isNotEmpty) 'department': department,
          if (status != null) 'status': status.apiValue,
          if (priority != null && priority.isNotEmpty) 'priority': priority,
        },
        cancellation: cancellation,
      );
      final batch = requireDataList(body).map(StaffTasksMapper.task).toList(growable: false);
      var added = 0;
      for (final task in batch) {
        if (task.id.isEmpty || seenIds.add(task.id)) {
          all.add(task);
          added++;
        }
      }
      final hasMore = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: batch.length).hasMore;
      if (!hasMore || batch.isEmpty || added == 0) break;
    }
    return List.unmodifiable(all);
  });

  @override
  Future<Result<List<DepartmentStaffOption>>> listDepartmentStaff({String? department, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await _api.get(
          ApiEndpoints.principalTasksStaff,
          query: {if (department != null && department.isNotEmpty) 'department': department},
          cancellation: cancellation,
        );
        return requireDataList(body).map(StaffTasksMapper.staffOption).toList(growable: false);
      });

  @override
  Future<Result<PrincipalTask>> createTask({
    required String title,
    required String department,
    String description = '',
    String? assignedTo,
    DateTime? dueDate,
    PrincipalTaskPriority priority = PrincipalTaskPriority.normal,
    String? deduplicationKey,
  }) => guardResult(() async {
    final cleanKey = deduplicationKey?.trim();
    final body = await _api.post(
      ApiEndpoints.principalTasks,
      body: {
        'title': title.trim(),
        'description': description.trim(),
        'department': department,
        if (assignedTo != null && assignedTo.isNotEmpty) 'assignedTo': assignedTo,
        if (dueDate != null) 'dueDate': SchoolTime.dateKey(dueDate),
        'priority': priority.name,
        if (cleanKey != null && cleanKey.isNotEmpty) 'deduplicationKey': cleanKey,
      },
    );
    return StaffTasksMapper.task(requireDataMap(body));
  });

  @override
  Future<Result<PrincipalTask>> updateTaskStatus({
    required String taskId,
    required PrincipalTaskStatus status,
    String note = '',
    String resultNote = '',
  }) => guardResult(() async {
    final body = await _api.patch(
      ApiEndpoints.principalTaskStatus(taskId),
      body: {
        'status': status.apiValue,
        if (note.trim().isNotEmpty) 'note': note.trim(),
        if (resultNote.trim().isNotEmpty) 'resultNote': resultNote.trim(),
      },
    );
    return StaffTasksMapper.task(requireDataMap(body));
  });
}
