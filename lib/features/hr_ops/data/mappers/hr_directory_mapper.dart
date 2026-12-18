import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';

/// Chuyển đổi JSON từ `hrController.js` & `systemUserController.js` sang entity thuần Dart.
abstract final class HrDirectoryMapper {
  static HrDepartment departmentFromJson(JsonMap json) => HrDepartment(
    id: json.strOr('_id'),
    code: json.strOr('code'),
    name: json.strOr('name'),
    description: json.strOr('description'),
  );

  static HrEmployee employeeFromJson(JsonMap json) {
    final dept = json.obj('departmentId');
    final user = json.obj('userId');
    final salary = json.obj('salaryConfig');
    final bank = salary?.obj('bankAccount');
    final position = json.strOr('position', 'teacher');
    final payrollRole = json.strOr('payrollRole', HrHierarchyGuard.payrollRoleFromPosition(position));

    return HrEmployee(
      id: json.strOr('_id'),
      employeeCode: json.strOr('employeeCode'),
      fullName: json.strOr('fullName'),
      position: position,
      payrollRole: payrollRole,
      status: json.strOr('status', 'active'),
      phone: json.strOr('phone'),
      email: json.strOr('email'),
      idCard: json.strOr('idCard'),
      gender: json.strOr('gender'),
      campus: json.strOr('campus'),
      departmentId: json.id('departmentId'),
      departmentName: json.str('departmentName') ?? dept?.strOr('name') ?? '',
      contractType: json.strOr('contractType'),
      contractNumber: json.strOr('contractNumber'),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      baseSalary: salary?.optionalMoney('baseSalary', 0) ?? 0,
      positionAllowance: salary?.optionalMoney('positionAllowance', 0) ?? 0,
      lunchAllowance: salary?.optionalMoney('lunchAllowance', 0) ?? 0,
      standardWorkDays: salary?.intOr('standardWorkDays', 26) ?? 26,
      bankName: bank?.strOr('bankName') ?? '',
      bankAccountNumber: bank?.strOr('accountNumber') ?? '',
      bankAccountHolder: bank?.strOr('accountHolder') ?? '',
      linkedUserId: json.id('userId'),
      linkedUsername: user?.strOr('username') ?? '',
      linkedRole: user?.str('role'),
      linkedUserStatus: user?.strOr('status') ?? '',
      notes: json.strOr('notes'),
    );
  }

  static JsonMap employeeDraftToJson(EmployeeDraftInput input, {bool isUpdate = false}) {
    final payrollRole = HrHierarchyGuard.payrollRoleFromPosition(input.position);
    final hasDept = input.departmentId != null && input.departmentId!.isNotEmpty;
    return <String, Object?>{
      if (input.employeeCode.trim().isNotEmpty) 'employeeCode': input.employeeCode.trim().toUpperCase(),
      'fullName': input.fullName.trim(),
      'position': input.position,
      'payrollRole': payrollRole,
      'status': input.status,
      'phone': input.phone.trim(),
      'email': input.email.trim().toLowerCase(),
      'idCard': input.idCard.trim(),
      if (input.campus.trim().isNotEmpty) 'campus': input.campus.trim(),
      if (hasDept) 'departmentId': input.departmentId else if (isUpdate) 'departmentId': null,
      if (input.contractType.isNotEmpty || isUpdate) 'contractType': input.contractType,
      if (input.contractNumber.trim().isNotEmpty) 'contractNumber': input.contractNumber.trim(),
      if (input.releaseClassroomAssignments) 'releaseClassroomAssignments': true,
      'notes': input.notes.trim(),
      'salaryConfig': <String, Object?>{
        'baseSalary': input.baseSalary,
        'positionAllowance': input.positionAllowance,
        'lunchAllowance': input.lunchAllowance,
        'standardWorkDays': input.standardWorkDays,
        'lowMonthlySalaryConfirmed': input.lowMonthlySalaryConfirmed,
        if (input.bankName.isNotEmpty || input.bankAccountNumber.trim().isNotEmpty)
          'bankAccount': <String, Object?>{
            'bankName': input.bankName,
            'accountNumber': input.bankAccountNumber.trim(),
            'accountHolder': input.bankAccountHolder.trim(),
          },
      },
    };
  }

  static EmployeeHistoryEntry historyFromJson(JsonMap json) {
    final after = json.obj('after');
    final before = json.obj('before');
    final keys = <String>{...?after?.keys, ...?before?.keys}.toList(growable: false);
    return EmployeeHistoryEntry(
      id: json.strOr('_id'),
      action: json.strOr('action'),
      actorUsername: json.strOr('actorUsername', 'system'),
      reason: json.strOr('reason'),
      occurredAt: json.dateTime('occurredAt'),
      changedFields: keys,
    );
  }

  static InternalAccount internalAccountFromJson(JsonMap json) {
    final profile = json.obj('profile');
    return InternalAccount(
      id: json.strOr('_id'),
      username: json.strOr('username'),
      role: json.strOr('role'),
      position: json.strOr('position'),
      fullName: profile?.str('fullName') ?? json.strOr('username'),
      status: json.strOr('status', 'active'),
      phone: profile?.strOr('phone') ?? '',
      email: profile?.strOr('email') ?? '',
      campus: json.strOr('campus'),
      departmentCode: json.strOr('departmentCode'),
      departmentName: json.strOr('departmentName'),
      employeeCode: json.strOr('employeeId'),
      createdAt: json.dateTime('createdAt'),
      lastLogin: json.dateTime('lastLogin'),
    );
  }

  static StaffAccountSyncResult syncResultFromJson(JsonMap envelope) {
    final data = envelope.obj('data') ?? const <String, Object?>{};
    final created = data.objList('created');
    return StaffAccountSyncResult(
      createdCount: created.length,
      existingCount: data.intOr('existing', 0),
      message: AppLocale.serverMessageOr(envelope.str('message'), PureL10n.pHrAccountsSyncedFallback()),
    );
  }
}
