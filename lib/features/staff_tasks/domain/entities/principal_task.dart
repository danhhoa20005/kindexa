import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Trạng thái công việc giao từ Ban Giám hiệu (`/reports/principal-tasks`).
enum PrincipalTaskStatus {
  pendingAcceptance,
  inProgress,
  completed,
  needsReview,
  unknown;

  /// Các trạng thái hợp lệ cho bộ lọc và chuyển đổi (không gồm `unknown`).
  static const List<PrincipalTaskStatus> filterableValues = [pendingAcceptance, inProgress, completed, needsReview];

  static PrincipalTaskStatus fromApi(String? value) => switch (value) {
    'pending_acceptance' => PrincipalTaskStatus.pendingAcceptance,
    'in_progress' => PrincipalTaskStatus.inProgress,
    'completed' => PrincipalTaskStatus.completed,
    'needs_review' => PrincipalTaskStatus.needsReview,
    _ => PrincipalTaskStatus.unknown,
  };

  String get apiValue => switch (this) {
    PrincipalTaskStatus.pendingAcceptance => 'pending_acceptance',
    PrincipalTaskStatus.inProgress => 'in_progress',
    PrincipalTaskStatus.completed => 'completed',
    PrincipalTaskStatus.needsReview => 'needs_review',
    PrincipalTaskStatus.unknown => 'unknown',
  };

  String get label => switch (this) {
    PrincipalTaskStatus.pendingAcceptance => PureL10n.pTaskStatusPendingAcceptance(),
    PrincipalTaskStatus.inProgress => PureL10n.pTaskStatusInProgress(),
    PrincipalTaskStatus.completed => PureL10n.pTaskStatusCompleted(),
    PrincipalTaskStatus.needsReview => PureL10n.pTaskStatusNeedsReview(),
    PrincipalTaskStatus.unknown => PureL10n.pPrinStatusUnknown(),
  };
}

/// Mức độ ưu tiên công việc.
enum PrincipalTaskPriority {
  normal,
  high,
  urgent;

  static PrincipalTaskPriority fromApi(String? value) => switch (value) {
    'high' => PrincipalTaskPriority.high,
    'urgent' => PrincipalTaskPriority.urgent,
    _ => PrincipalTaskPriority.normal,
  };

  String get label => switch (this) {
    PrincipalTaskPriority.normal => PureL10n.pTaskPriorityNormal(),
    PrincipalTaskPriority.high => PureL10n.pTaskPriorityHigh(),
    PrincipalTaskPriority.urgent => PureL10n.pTaskPriorityUrgent(),
  };
}

/// Nhân sự nhận việc trong bộ phận (`GET /reports/principal-tasks/staff`).
class DepartmentStaffOption extends Equatable {
  const DepartmentStaffOption({
    required this.id,
    required this.name,
    required this.role,
    this.employeeCode = '',
    this.username = '',
    this.position = '',
  });

  final String id;
  final String name;
  final String role;
  final String employeeCode;
  final String username;
  final String position;

  /// Nhãn hiển thị kèm mã nhân sự / tài khoản để phân biệt nhân viên trùng họ tên (`S-03`).
  String get displayLabel {
    final code = employeeCode.trim().isNotEmpty ? employeeCode.trim() : username.trim();
    if (code.isEmpty || code == name.trim()) return name;
    return '$name ($code)';
  }

  @override
  List<Object?> get props => [id, name, role, employeeCode, username, position];
}

/// Một mốc lịch sử chuyển trạng thái nhiệm vụ trong `PrincipalTask.history[]`.
class PrincipalTaskHistoryItem extends Equatable {
  const PrincipalTaskHistoryItem({
    required this.action,
    required this.actorName,
    this.actorRole = '',
    this.note = '',
    this.at,
  });

  final String action;
  final String actorName;
  final String actorRole;
  final String note;
  final DateTime? at;

  String get actionLabel => switch (action) {
    'created' => PureL10n.pTaskActionCreated(),
    'assigned' => PureL10n.pTaskActionAssigned(),
    'accepted' => PureL10n.pTaskActionAccepted(),
    'progress_updated' => PureL10n.pTaskActionProgressUpdated(),
    'completed' => PureL10n.pTaskActionCompleted(),
    'reviewed' => PureL10n.pTaskActionReviewed(),
    'reopened' => PureL10n.pTaskActionReopened(),
    _ => action,
  };

  @override
  List<Object?> get props => [action, actorName, actorRole, note, at];
}

/// Công việc do Hiệu trưởng / Ban Giám hiệu giao xuống các bộ phận.
class PrincipalTask extends Equatable {
  const PrincipalTask({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.status,
    required this.priority,
    this.sourceType = 'general',
    this.assignedTo = '',
    this.assignedToName = '',
    this.assignedByName = '',
    this.resultNote = '',
    this.dueDate,
    this.createdAt,
    this.isOverdue = false,
    this.history = const [],
  });

  final String id;
  final String title;
  final String description;
  final String department;
  final PrincipalTaskStatus status;
  final PrincipalTaskPriority priority;
  final String sourceType;
  final String assignedTo;
  final String assignedToName;
  final String assignedByName;
  final String resultNote;
  final DateTime? dueDate;
  final DateTime? createdAt;
  final bool isOverdue;
  final List<PrincipalTaskHistoryItem> history;

  static String departmentLabel(String code, [String? locale]) => switch (code) {
    'hr' => PureL10n.pTaskDeptHr(locale),
    'accountant' => PureL10n.pTaskDeptAccountant(locale),
    'chef' => PureL10n.pTaskDeptChef(locale),
    'guard' => PureL10n.pTaskDeptGuard(locale),
    'teacher' => PureL10n.pTaskDeptTeacher(locale),
    _ => code,
  };

  static String sourceTypeLabel(String code, [String? locale]) => switch (code) {
    'refund' => PureL10n.pTaskSourceRefund(locale),
    'operating_expense' => PureL10n.pTaskSourceOperatingExpense(locale),
    'leave' => PureL10n.pTaskSourceLeave(locale),
    'payroll' => PureL10n.pTaskSourcePayroll(locale),
    'recruitment' => PureL10n.pTaskSourceRecruitment(locale),
    'profile_change' => PureL10n.pTaskSourceProfileChange(locale),
    'incident' => PureL10n.pTaskSourceIncident(locale),
    'general' => PureL10n.pTaskSourceGeneral(locale),
    _ => code,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    department,
    status,
    priority,
    sourceType,
    assignedTo,
    assignedToName,
    assignedByName,
    resultNote,
    dueDate,
    createdAt,
    isOverdue,
    history,
  ];
}
