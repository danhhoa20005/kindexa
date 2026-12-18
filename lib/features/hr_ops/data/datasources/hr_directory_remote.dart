import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../mappers/hr_directory_mapper.dart';
import '../repositories/hr_ops_base.dart';

/// Nguồn dữ liệu API cho hồ sơ nhân sự và tài khoản nội bộ.
mixin HrDirectoryRemote on HrOpsBaseRepository {
  Future<Result<List<HrDepartment>>> getDepartments({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.hrDepartments, cancellation: cancellation);
    return requireDataList(body).map(HrDirectoryMapper.departmentFromJson).toList(growable: false);
  });

  Future<Result<List<HrEmployee>>> getEmployees({
    String? status,
    String? departmentId,
    String? search,
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await client.get(
      ApiEndpoints.hrEmployees,
      query: {'status': status, 'departmentId': departmentId, 'search': search},
      cancellation: cancellation,
    );
    return requireDataList(body).map(HrDirectoryMapper.employeeFromJson).toList(growable: false);
  });

  Future<Result<HrEmployee>> createEmployee(EmployeeDraftInput input) async {
    if (!HrHierarchyGuard.canHrAssignEmployeePosition(input.position)) {
      return Result.failure(ForbiddenFailure(message: PureL10n.pHrGuardRemotePositionForbidden()));
    }
    return guardResult(() async {
      final body = await client.post(ApiEndpoints.hrEmployees, body: HrDirectoryMapper.employeeDraftToJson(input));
      return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
    });
  }

  Future<Result<HrEmployee>> updateEmployee(String employeeId, EmployeeDraftInput input) async {
    if (!HrHierarchyGuard.canHrAssignEmployeePosition(input.position)) {
      return Result.failure(ForbiddenFailure(message: PureL10n.pHrGuardRemotePositionForbidden()));
    }
    return guardResult(() async {
      final body = await client.put(
        ApiEndpoints.hrEmployee(employeeId),
        body: HrDirectoryMapper.employeeDraftToJson(input, isUpdate: true),
      );
      return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
    });
  }

  Future<Result<HrEmployee>> resignEmployee(String employeeId, {String reason = ''}) => guardResult(() async {
    // SECURITY/CONTRACT: DELETE /hr/employees/:id luôn trả 409; bắt buộc dùng PUT status='resigned'.
    final body = await client.put(
      ApiEndpoints.hrEmployee(employeeId),
      body: <String, Object?>{'status': 'resigned', if (reason.trim().isNotEmpty) 'notes': reason.trim()},
    );
    return HrDirectoryMapper.employeeFromJson(requireDataMap(body));
  });

  Future<Result<List<EmployeeHistoryEntry>>> getEmployeeHistory(String employeeId, {Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(ApiEndpoints.hrEmployeeHistory(employeeId), cancellation: cancellation);
        return requireDataList(body).map(HrDirectoryMapper.historyFromJson).toList(growable: false);
      });

  Future<Result<List<InternalAccount>>> getInternalAccounts({
    String? search,
    String? role,
    String? status,
    Cancellation? cancellation,
  }) => guardResult(() async {
    const maxPages = 10;
    final all = <InternalAccount>[];
    final seenIds = <String>{};
    for (var page = 1; page <= maxPages; page++) {
      final body = await client.get(
        ApiEndpoints.systemAccounts,
        query: {'limit': 50, if (page > 1) 'page': page, 'search': search, 'role': role, 'status': status},
        cancellation: cancellation,
      );
      final batch = requireDataList(body).map(HrDirectoryMapper.internalAccountFromJson).toList(growable: false);
      var added = 0;
      for (final account in batch) {
        if (account.id.isEmpty || seenIds.add(account.id)) {
          all.add(account);
          added++;
        }
      }
      final hasMore = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: batch.length).hasMore;
      if (!hasMore || batch.isEmpty || added == 0) break;
    }
    return List.unmodifiable(all);
  });

  Future<Result<StaffAccountSyncResult>> syncStaffAccounts() => guardResult(() async {
    final body = await client.post(ApiEndpoints.hrStaffAccountsSync);
    return HrDirectoryMapper.syncResultFromJson(requireMap(body));
  });

  Future<Result<InternalAccount>> createInternalAccount(InternalAccountCreateInput input) async {
    if (!HrHierarchyGuard.canHrAssignRole(input.role, position: input.position)) {
      return Result.failure(ForbiddenFailure(message: PureL10n.pHrGuardRemoteCreateAccountForbidden()));
    }
    return guardResult(() async {
      final body = await client.post(
        ApiEndpoints.systemAccounts,
        body: <String, Object?>{
          'username': input.username.trim(),
          'password': input.password,
          'role': input.role,
          'position': input.position,
          if (input.campus.trim().isNotEmpty) 'campus': input.campus.trim(),
          'profile': <String, Object?>{
            'fullName': input.fullName.trim(),
            'phone': input.phone.trim(),
            'email': input.email.trim().toLowerCase(),
          },
        },
      );
      return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
    });
  }

  Future<Result<InternalAccount>> updateInternalAccount(String accountId, InternalAccountUpdateInput input) =>
      guardResult(() async {
        final body = await client.patch(
          ApiEndpoints.systemAccount(accountId),
          body: <String, Object?>{
            'profile': <String, Object?>{
              'fullName': input.fullName.trim(),
              'phone': input.phone.trim(),
              'email': input.email.trim().toLowerCase(),
            },
            if (input.status != null && input.status!.isNotEmpty) 'status': input.status,
            if (input.password != null && input.password!.isNotEmpty) 'password': input.password,
          },
        );
        return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
      });

  Future<Result<InternalAccount>> updateInternalAccountRole(
    String accountId, {
    required String role,
    required String position,
    bool releaseClassroomAssignments = false,
  }) async {
    if (!HrHierarchyGuard.canHrAssignRole(role, position: position)) {
      return Result.failure(ForbiddenFailure(message: PureL10n.pHrGuardRemoteAssignRoleForbidden()));
    }
    return guardResult(() async {
      final body = await client.patch(
        ApiEndpoints.systemAccountRole(accountId),
        body: <String, Object?>{
          'role': role,
          'position': position,
          if (releaseClassroomAssignments) 'releaseClassroomAssignments': true,
        },
      );
      return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
    });
  }

  Future<Result<InternalAccount>> deactivateInternalAccount(String accountId) => guardResult(() async {
    final body = await client.delete(ApiEndpoints.systemAccount(accountId));
    return HrDirectoryMapper.internalAccountFromJson(requireDataMap(body));
  });
}
