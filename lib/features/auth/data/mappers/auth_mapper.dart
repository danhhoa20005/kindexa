import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/auth_entities.dart';

/// Mapper DTO xác thực kèm kiểm tra bất biến phiên fail-closed (HN-R05).
///
/// NOTE: `/auth/login` trả `token, tenant, user` ở top-level (không nằm trong
/// `data`), còn `/auth/me` trả `{data: user, tenant}`. Đã kiểm chứng runtime.
abstract final class AuthMapper {
  static const _blockedTenantStatuses = {'suspended', 'locked', 'inactive', 'disabled', 'terminated'};

  static AuthUser user(JsonMap json) {
    final profile = json.obj('profile') ?? const <String, Object?>{};
    final parentInfo = json.obj('parentInfo') ?? const <String, Object?>{};
    final employee = json.obj('employeeInfo') ?? const <String, Object?>{};
    final campusCtx = json.obj('campusContext') ?? const <String, Object?>{};
    final rawRole = json.strOr('role');
    final rawEmployeeId = employee.str('employeeId');
    final employeeCode = (rawEmployeeId != null && rawEmployeeId.isNotEmpty)
        ? rawEmployeeId
        : employee.strOr('employeeCode');
    final empPosition = employee.strOr('position').trim();
    final position = empPosition.isNotEmpty ? empPosition : json.strOr('position').trim();
    final empCampus = employee.strOr('campus').trim();
    final campus = empCampus.isNotEmpty ? empCampus : (campusCtx.str('campusName') ?? json.strOr('campusName')).trim();
    final campusCode = (employee.str('campusCode') ?? campusCtx.str('campusCode') ?? json.strOr('campusCode')).trim();
    final campusScope = (campusCtx.str('scope') ?? json.strOr('campusScope')).trim();
    return AuthUser(
      id: (json.id('_id') ?? json.strOr('id')).trim(),
      username: json.strOr('username'),
      role: UserRole.fromApi(rawRole),
      rawRole: rawRole,
      fullName: profile.strOr('fullName'),
      phone: profile.strOr('phone'),
      email: profile.strOr('email'),
      linkedStudentIds: _linkedStudentIds(parentInfo['studentIds']),
      campus: campus,
      campusCode: campusCode,
      campusScope: campusScope,
      employeeCode: employeeCode,
      position: position,
      departmentName: employee.strOr('departmentName'),
      mustChangePassword: json.boolOr('mustChangePassword'),
    );
  }

  // Thiếu/null/sai schema không có nghĩa phụ huynh đã mất toàn bộ liên kết.
  // Chỉ danh sách ID đầy đủ, hợp lệ mới được dùng làm giới hạn scope của phiên.
  static List<String>? _linkedStudentIds(Object? raw) {
    if (raw is! List<Object?>) return null;
    final ids = <String>{};
    for (final item in raw) {
      final value = switch (item) {
        String() => item,
        Map<String, Object?>() => item['_id'] ?? item['id'],
        _ => null,
      };
      if (value is! String || value.trim().isEmpty) return null;
      ids.add(value.trim());
    }
    return List<String>.unmodifiable(ids.toList()..sort());
  }

  static Tenant tenant(JsonMap json) {
    final rawGate = json['moduleGateConfigured'];
    if (rawGate != null && rawGate is! bool) {
      throw const AppException(MalformedResponseFailure(message: 'Invalid module permission configuration'));
    }
    final rawModules = json['enabledModules'];
    final enabledModules = <String>[];
    if (rawModules != null) {
      if (rawModules is! List<Object?>) {
        throw const AppException(MalformedResponseFailure(message: 'Invalid school modules list'));
      }
      for (final item in rawModules) {
        if (item is! String) {
          throw const AppException(MalformedResponseFailure(message: 'Invalid school module entry'));
        }
        final trimmed = item.trim();
        if (trimmed.isNotEmpty) enabledModules.add(trimmed);
      }
    }
    final rawStatus = json['status'];
    if (rawStatus != null && rawStatus is! String) {
      throw const AppException(MalformedResponseFailure(message: 'Invalid school status'));
    }
    final status = (rawStatus is String && rawStatus.trim().isNotEmpty) ? rawStatus.trim() : 'active';

    final rawCampuses = json['campuses'];
    final campuses = <String>[];
    if (rawCampuses is List<Object?>) {
      for (final item in rawCampuses) {
        if (item is String && item.trim().isNotEmpty) {
          campuses.add(item.trim());
        } else if (item is Map<String, Object?>) {
          final isActive = item.boolOr('isActive', true);
          final isLocked = item.boolOr('isLocked') || item.boolOr('platformLocked');
          final itemStatus = item.strOr('status').trim().toLowerCase();
          if (!isActive || isLocked || _blockedTenantStatuses.contains(itemStatus)) continue;
          final name = item.strOr('name').trim();
          if (name.isNotEmpty) campuses.add(name);
        }
      }
    }
    return Tenant(
      id: (json.id('_id') ?? json.strOr('id')).trim(),
      code: json.strOr('code').trim(),
      name: json.strOr('name').trim(),
      status: status,
      enabledModules: List<String>.unmodifiable(enabledModules),
      moduleGateConfigured: rawGate is bool && rawGate,
      campuses: List<String>.unmodifiable(campuses),
    );
  }

  /// Xây dựng và xác thực [AuthSession] dùng chung cho cả `/auth/login` và `/auth/me`.
  ///
  /// SECURITY (HN-R05): Không bao giờ dựng `Tenant` rỗng giả cho phụ huynh/giáo viên.
  /// Chỉ cho phép `tenant == null` khi vai trò là [UserRole.unsupported] (ví dụ
  /// `superadmin`) để đưa về `UnsupportedRolePage` an toàn.
  static AuthSession session({required JsonMap userMap, required JsonMap? tenantMap}) {
    final parsedUser = user(userMap);
    if (parsedUser.id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing user identifier'));
    }
    if (parsedUser.role == UserRole.unsupported) {
      final parsedTenant = tenantMap == null
          ? const Tenant(id: '', code: '', name: '', status: 'active')
          : tenant(tenantMap);
      return AuthSession(user: parsedUser, tenant: parsedTenant);
    }
    if (tenantMap == null) {
      throw const AppException(MalformedResponseFailure(message: 'Missing school information'));
    }
    final parsedTenant = tenant(tenantMap);
    if (parsedTenant.id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing school identifier'));
    }
    if (_blockedTenantStatuses.contains(parsedTenant.status.toLowerCase())) {
      throw const AppException(ForbiddenFailure(code: 'TENANT_SUSPENDED'));
    }
    return AuthSession(user: parsedUser, tenant: parsedTenant);
  }
}
