import 'package:equatable/equatable.dart';

export 'hr_account_entities.dart';

/// Tổ / bộ phận nội bộ của nhà trường (`GET /hr/departments`).
class HrDepartment extends Equatable {
  const HrDepartment({required this.id, required this.code, required this.name, this.description = ''});

  final String id;
  final String code;
  final String name;
  final String description;

  @override
  List<Object?> get props => [id, code, name, description];
}

/// Hồ sơ nhân sự (`GET /hr/employees`, `POST /hr/employees`, `PUT /hr/employees/:id`).
class HrEmployee extends Equatable {
  const HrEmployee({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.position,
    required this.payrollRole,
    required this.status,
    this.phone = '',
    this.email = '',
    this.idCard = '',
    this.gender = '',
    this.campus = '',
    this.departmentId,
    this.departmentName = '',
    this.contractType = '',
    this.contractNumber = '',
    this.startDate,
    this.endDate,
    this.baseSalary = 0,
    this.positionAllowance = 0,
    this.lunchAllowance = 0,
    this.standardWorkDays = 26,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankAccountHolder = '',
    this.linkedUserId,
    this.linkedUsername = '',
    this.linkedRole,
    this.linkedUserStatus = '',
    this.notes = '',
  });

  final String id;
  final String employeeCode;
  final String fullName;
  final String position;
  final String payrollRole;
  final String status;
  final String phone;
  final String email;
  final String idCard;
  final String gender;
  final String campus;
  final String? departmentId;
  final String departmentName;
  final String contractType;
  final String contractNumber;
  final DateTime? startDate;
  final DateTime? endDate;
  final int baseSalary;
  final int positionAllowance;
  final int lunchAllowance;
  final int standardWorkDays;
  final String bankName;
  final String bankAccountNumber;
  final String bankAccountHolder;
  final String? linkedUserId;
  final String linkedUsername;
  final String? linkedRole;
  final String linkedUserStatus;
  final String notes;

  bool get isResigned => status == 'resigned';
  bool get hasLinkedAccount => linkedUserId != null && linkedUserId!.isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    fullName,
    position,
    payrollRole,
    status,
    phone,
    email,
    idCard,
    gender,
    campus,
    departmentId,
    departmentName,
    contractType,
    contractNumber,
    startDate,
    endDate,
    baseSalary,
    positionAllowance,
    lunchAllowance,
    standardWorkDays,
    bankName,
    bankAccountNumber,
    bankAccountHolder,
    linkedUserId,
    linkedUsername,
    linkedRole,
    linkedUserStatus,
    notes,
  ];
}

/// Dữ liệu gửi lên khi tạo mới hoặc cập nhật hồ sơ nhân sự.
class EmployeeDraftInput extends Equatable {
  const EmployeeDraftInput({
    required this.fullName,
    required this.position,
    this.employeeCode = '',
    this.phone = '',
    this.email = '',
    this.idCard = '',
    this.campus = '',
    this.departmentId,
    this.contractType = '',
    this.contractNumber = '',
    this.status = 'active',
    this.baseSalary = 0,
    this.positionAllowance = 0,
    this.lunchAllowance = 0,
    this.standardWorkDays = 26,
    this.lowMonthlySalaryConfirmed = false,
    this.releaseClassroomAssignments = false,
    this.bankName = '',
    this.bankAccountNumber = '',
    this.bankAccountHolder = '',
    this.notes = '',
  });

  final String fullName;
  final String position;
  final String employeeCode;
  final String phone;
  final String email;
  final String idCard;
  final String campus;
  final String? departmentId;
  final String contractType;
  final String contractNumber;
  final String status;
  final int baseSalary;
  final int positionAllowance;
  final int lunchAllowance;
  final int standardWorkDays;
  final bool lowMonthlySalaryConfirmed;
  final bool releaseClassroomAssignments;
  final String bankName;
  final String bankAccountNumber;
  final String bankAccountHolder;
  final String notes;

  @override
  List<Object?> get props => [
    fullName,
    position,
    employeeCode,
    phone,
    email,
    idCard,
    campus,
    departmentId,
    contractType,
    contractNumber,
    status,
    baseSalary,
    positionAllowance,
    lunchAllowance,
    standardWorkDays,
    lowMonthlySalaryConfirmed,
    releaseClassroomAssignments,
    bankName,
    bankAccountNumber,
    bankAccountHolder,
    notes,
  ];
}

/// Một mục lịch sử biến động hồ sơ nhân sự (`GET /hr/employees/:id/history`).
class EmployeeHistoryEntry extends Equatable {
  const EmployeeHistoryEntry({
    required this.id,
    required this.action,
    required this.actorUsername,
    this.reason = '',
    this.occurredAt,
    this.changedFields = const [],
  });

  final String id;
  final String action;
  final String actorUsername;
  final String reason;
  final DateTime? occurredAt;
  final List<String> changedFields;

  @override
  List<Object?> get props => [id, action, actorUsername, reason, occurredAt, changedFields];
}
