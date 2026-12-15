import '../../../../core/network/api_response.dart';
import '../../domain/entities/principal_task.dart';

/// Ánh xạ DTO `/reports/principal-tasks` sang entity thuần Dart.
abstract final class StaffTasksMapper {
  static PrincipalTask task(JsonMap json) => PrincipalTask(
    id: (json.id('_id') ?? json.strOr('id')).trim(),
    title: json.strOr('title'),
    description: json.strOr('description'),
    department: json.strOr('department'),
    status: PrincipalTaskStatus.fromApi(json.str('status')),
    priority: PrincipalTaskPriority.fromApi(json.str('priority')),
    sourceType: json.strOr('sourceType', 'general'),
    assignedTo: json.id('assignedTo') ?? '',
    assignedToName: json.strOr('assignedToName'),
    assignedByName: json.strOr('assignedByName'),
    resultNote: json.strOr('resultNote'),
    dueDate: json.dateTime('dueDate'),
    createdAt: json.dateTime('createdAt'),
    isOverdue: json.boolOr('isOverdue'),
    history: json.objList('history').map(historyItem).toList(growable: false),
  );

  static PrincipalTaskHistoryItem historyItem(JsonMap json) => PrincipalTaskHistoryItem(
    action: json.strOr('action'),
    actorName: json.strOr('actorName'),
    actorRole: json.strOr('actorRole'),
    note: json.strOr('note'),
    at: json.dateTime('at'),
  );

  static DepartmentStaffOption staffOption(JsonMap json) => DepartmentStaffOption(
    id: (json.id('_id') ?? json.strOr('id')).trim(),
    name: json.strOr('name'),
    role: json.strOr('role'),
    employeeCode: json.strOr('employeeCode'),
    username: json.strOr('username'),
    position: json.strOr('position'),
  );
}
