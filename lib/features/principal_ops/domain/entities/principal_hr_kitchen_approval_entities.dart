import 'package:equatable/equatable.dart';

/// Đơn nghỉ phép của giáo viên / nhân sự (`GET /hr/leave-requests`).
class StaffLeaveApprovalItem extends Equatable {
  const StaffLeaveApprovalItem({
    required this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.departmentName,
    required this.leaveType,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.requestedById = '',
    this.startDate,
    this.endDate,
  });

  final String id;
  final String employeeCode;
  final String employeeName;
  final String departmentName;
  final String leaveType;
  final double totalDays;
  final String reason;
  final String status;
  final String requestedById;
  final DateTime? startDate;
  final DateTime? endDate;

  bool isSelfRequested(String currentUserId) => currentUserId.isNotEmpty && requestedById == currentUserId;

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    employeeName,
    departmentName,
    leaveType,
    totalDays,
    reason,
    status,
    requestedById,
    startDate,
    endDate,
  ];
}

/// Đơn bổ sung chấm công chờ duyệt (`GET /timekeeping/corrections/pending`).
class TimekeepingCorrectionItem extends Equatable {
  const TimekeepingCorrectionItem({
    required this.id,
    required this.userId,
    required this.employeeName,
    required this.adjustmentType,
    required this.requestedTime,
    required this.reason,
    required this.status,
    required this.version,
    this.workDate,
  });

  final String id;
  final String userId;
  final String employeeName;
  final String adjustmentType;
  final String requestedTime;
  final String reason;
  final String status;
  final int version;
  final DateTime? workDate;

  bool isSelfRequested(String currentUserId) =>
      userId.isNotEmpty && currentUserId.isNotEmpty && userId == currentUserId;

  @override
  List<Object?> get props => [
    id,
    userId,
    employeeName,
    adjustmentType,
    requestedTime,
    reason,
    status,
    version,
    workDate,
  ];
}

/// Thực đơn tuần chờ Ban Giám hiệu duyệt (`GET /nutrition/menus?status=pending_approval`).
class WeeklyMenuApprovalItem extends Equatable {
  const WeeklyMenuApprovalItem({
    required this.id,
    required this.className,
    required this.schoolYear,
    required this.weekNumber,
    required this.status,
    required this.createdById,
    required this.createdByName,
    this.allergyWarningCount = 0,
    this.startDate,
    this.endDate,
  });

  final String id;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final String status;
  final String createdById;
  final String createdByName;
  final int allergyWarningCount;
  final DateTime? startDate;
  final DateTime? endDate;

  bool isSelfCreated(String currentUserId) =>
      createdById.isNotEmpty && currentUserId.isNotEmpty && createdById == currentUserId;

  @override
  List<Object?> get props => [
    id,
    className,
    schoolYear,
    weekNumber,
    status,
    createdById,
    createdByName,
    allergyWarningCount,
    startDate,
    endDate,
  ];
}

/// Một dòng hạng mục trong đề xuất bếp hoặc đề xuất mua sắm.
class ApprovalLineItem extends Equatable {
  const ApprovalLineItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.estimatedCost,
    this.notes = '',
  });

  final String name;
  final double quantity;
  final String unit;
  final int estimatedCost;
  final String notes;

  @override
  List<Object?> get props => [name, quantity, unit, estimatedCost, notes];
}

/// Đề xuất nhà bếp (`GET /nutrition/requests`).
class KitchenRequestApprovalItem extends Equatable {
  const KitchenRequestApprovalItem({
    required this.id,
    required this.requestCode,
    required this.requestType,
    required this.title,
    required this.requestedByName,
    required this.totalEstimatedCost,
    required this.priority,
    required this.status,
    this.itemCount = 0,
    this.items = const [],
    this.neededByDate,
    this.createdAt,
  });

  final String id;
  final String requestCode;
  final String requestType;
  final String title;
  final String requestedByName;
  final int totalEstimatedCost;
  final String priority;
  final String status;
  final int itemCount;
  final List<ApprovalLineItem> items;
  final DateTime? neededByDate;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    requestCode,
    requestType,
    title,
    requestedByName,
    totalEstimatedCost,
    priority,
    status,
    itemCount,
    items,
    neededByDate,
    createdAt,
  ];
}

/// Đề xuất mua sắm chung (`GET /procurement/requests`).
class ProcurementRequestApprovalItem extends Equatable {
  const ProcurementRequestApprovalItem({
    required this.id,
    required this.requesterName,
    required this.requesterDepartment,
    required this.category,
    required this.reason,
    required this.totalEstimatedCost,
    required this.urgency,
    required this.status,
    this.itemCount = 0,
    this.items = const [],
    this.neededByDate,
    this.createdAt,
  });

  final String id;
  final String requesterName;
  final String requesterDepartment;
  final String category;
  final String reason;
  final int totalEstimatedCost;
  final String urgency;
  final String status;
  final int itemCount;
  final List<ApprovalLineItem> items;
  final DateTime? neededByDate;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    requesterName,
    requesterDepartment,
    category,
    reason,
    totalEstimatedCost,
    urgency,
    status,
    itemCount,
    items,
    neededByDate,
    createdAt,
  ];
}
