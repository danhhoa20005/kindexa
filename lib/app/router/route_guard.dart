import 'package:flutter/foundation.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../navigation/role_nav_registry.dart';
import 'app_paths.dart';

const _rolePrefixes = <String>[
  AppPaths.parentPrefix,
  AppPaths.teacherPrefix,
  AppPaths.principalPrefix,
  AppPaths.chefPrefix,
  AppPaths.accountantPrefix,
  AppPaths.hrPrefix,
  AppPaths.guardPrefix,
];

String _normalizeLocationPath(String location) {
  final trimmed = location.trim();
  if (trimmed.isEmpty) return '';
  final rawPath = Uri.tryParse(trimmed)?.path ?? trimmed;
  if (rawPath.isEmpty) return '';
  return rawPath.length > 1 && rawPath.endsWith('/') ? rawPath.substring(0, rawPath.length - 1) : rawPath;
}

/// Trả về danh sách khóa `TenantModules` (quy tắc `anyOf`) bắt buộc phải bật cho [path],
/// hoặc `null` nếu đường dẫn không phụ thuộc phân hệ cụ thể.
///
/// Khớp 100% với cấu hình module trong `RoleNavRegistry` và Facebook Menu để chặn deep link /
/// push thẳng vào màn hình thuộc phân hệ đang tắt (tránh gọi API 403 thừa).
List<String>? requiredModulesForPath(String path) {
  final clean = _normalizeLocationPath(path).toLowerCase();
  if (clean.isEmpty) return null;

  if (clean.startsWith('/account/') || clean == AppPaths.privacy || clean == AppPaths.terms) return null;
  if (clean == AppPaths.hrAttendance) return RoleNavRegistry.hrAttendanceModules;
  // HN-027-M3: `/hr/payroll` & `/hr/internal/*` yêu cầu module `hr` (không cho qua khi chỉ bật `notifications`).
  if (clean == AppPaths.hrPayroll) return RoleNavRegistry.hrPayrollModules;

  final suffix = _stripRolePrefix(clean);
  if (_matches(suffix, '/privacy') || _matches(suffix, '/terms')) return null;
  if (_matches(suffix, '/attendance') || _matches(suffix, '/leave-requests')) return const [TenantModules.attendance];
  if (_matches(suffix, '/pickups') || suffix == '/pickup') return const [TenantModules.pickups];
  if (_matches(suffix, '/feedback')) return const [TenantModules.feedback];
  if (_matches(suffix, '/tuition')) return const [TenantModules.finance];
  if (_matches(suffix, '/profile-requests')) return TenantModules.profileRequestsAnyOf;
  if (_matches(suffix, '/announcements')) return TenantModules.announcementsAnyOf;
  if (_matches(suffix, '/notifications')) return const [TenantModules.notifications];
  if (_matches(suffix, '/menu')) return const [TenantModules.nutrition];
  if (_matches(suffix, '/health') || _matches(suffix, '/profile') || _matches(suffix, '/students')) {
    return const [TenantModules.students];
  }
  if (_matches(suffix, '/care/history')) return const [TenantModules.dailyCare];
  if (_matches(suffix, '/timekeeping')) return const [TenantModules.timekeeping];
  if (_matches(suffix, '/timesheets') || _matches(suffix, '/internal-notices')) {
    return TenantModules.hrInternalAnyOf;
  }
  if (_matches(suffix, '/payroll')) {
    return TenantModules.payrollAnyOf;
  }
  if (_matches(suffix, '/schedule') || _matches(suffix, '/my-payroll') || _matches(suffix, '/staff-leave')) {
    return const [TenantModules.hr];
  }
  if (_matches(suffix, '/tasks')) return const [TenantModules.reports];
  if (_matches(suffix, '/chat') || _matches(suffix, '/contacts') || suffix.startsWith('/messages/')) {
    return const [TenantModules.chat];
  }
  return null;
}

String _stripRolePrefix(String clean) {
  for (final prefix in _rolePrefixes) {
    if (clean.startsWith('$prefix/')) return clean.substring(prefix.length);
  }
  return clean;
}

bool _matches(String path, String segment) => path == segment || path.startsWith('$segment/');

bool _isRoleAllowedForSubpath(UserRole role, AuthUser? user, String suffix) {
  if (_matches(suffix, '/chat') || _matches(suffix, '/contacts') || _matches(suffix, '/messages')) {
    return role.canUseChat;
  }
  if (_matches(suffix, '/staff-leave/new')) {
    return role.canSubmitStaffLeave;
  }
  if (_matches(suffix, '/payroll') ||
      _matches(suffix, '/my-payroll') ||
      _matches(suffix, '/staff-leave') ||
      _matches(suffix, '/timekeeping') ||
      _matches(suffix, '/schedule') ||
      _matches(suffix, '/timesheets') ||
      _matches(suffix, '/internal-notices') ||
      _matches(suffix, '/tasks')) {
    return role.isInternalStaff;
  }
  if (_matches(suffix, '/announcements/new')) {
    return role == UserRole.teacher || role == UserRole.principal;
  }
  if (_matches(suffix, '/students') || _matches(suffix, '/care/history')) {
    return role == UserRole.teacher;
  }
  if (_matches(suffix, '/tuition')) {
    return role == UserRole.parent || role == UserRole.accountant;
  }
  if (_matches(suffix, '/feedback') ||
      _matches(suffix, '/profile-requests') ||
      _matches(suffix, '/health') ||
      _matches(suffix, '/profile') ||
      _matches(suffix, '/leave-requests/new') ||
      _matches(suffix, '/pickups/new')) {
    return role == UserRole.parent;
  }
  if ((user?.isNonSecuritySupportStaff ?? false) &&
      (_matches(suffix, '/gate') || _matches(suffix, '/logs') || _matches(suffix, '/safety'))) {
    return false;
  }
  return true;
}

/// Quyết định chuyển hướng dựa trên phiên — hàm thuần để kiểm thử.
///
/// SECURITY: Chặn điều hướng trái vai trò (kể cả deep link có query string), cho phép `/privacy` & `/terms`
/// ở cả trạng thái trước và sau đăng nhập (HN-007/HN-008), chuyển hướng tab shell đang ẩn về
/// tab khả dụng đầu tiên (cuối cùng là `/<role>/account` Menu — HN-019) và chặn route độc lập
/// thuộc phân hệ tắt sang `/module-unavailable`. Đây chỉ là lớp UI; backend vẫn kiểm quyền từng request.
String? resolveRedirect(
  AuthState auth,
  String location, {
  bool needsOnboarding = false,
  bool debugMode = kDebugMode,
  bool chatEnabled = true,
}) {
  final cleanPath = _normalizeLocationPath(location);
  final atSplash = cleanPath == AppPaths.splash;
  final atLogin = cleanPath == AppPaths.login;
  final atOnboarding = cleanPath == AppPaths.onboarding;
  final atPublicLegal = cleanPath == AppPaths.privacy || cleanPath == AppPaths.terms || cleanPath == AppPaths.support;
  final atBrandKit = debugMode && cleanPath == AppPaths.brandKit;

  switch (auth.status) {
    case AuthStatus.unknown:
      return (atSplash || atPublicLegal) ? null : AppPaths.splash;
    case AuthStatus.unauthenticated:
      if (atPublicLegal) return null;
      // Lỗi mạng khi khôi phục phiên: ở lại splash để thử lại, không đá về login.
      if (auth.restoreFailure != null) return atSplash ? null : AppPaths.splash;
      if (needsOnboarding && !atBrandKit) return atOnboarding ? null : AppPaths.onboarding;
      return (atLogin || atOnboarding || atBrandKit) ? null : AppPaths.login;
    case AuthStatus.authenticated:
      final role = auth.role ?? UserRole.unsupported;
      if (role == UserRole.unsupported) {
        return (cleanPath == AppPaths.unsupportedRole || atPublicLegal) ? null : AppPaths.unsupportedRole;
      }
      final user = auth.session?.user;
      final tenant = auth.session?.tenant;
      final firstVisible = RoleNavRegistry.firstVisiblePath(
        role: role,
        user: user,
        tenant: tenant,
        chatEnabled: chatEnabled,
      );
      if (atSplash || atLogin || cleanPath == AppPaths.unsupportedRole) return firstVisible;
      if (atOnboarding ||
          atBrandKit ||
          atPublicLegal ||
          cleanPath == AppPaths.changePassword ||
          cleanPath == AppPaths.personalProfile ||
          cleanPath == AppPaths.personalProfileEdit ||
          cleanPath == AppPaths.moduleUnavailable) {
        return null;
      }
      final ownPrefix = AppPaths.prefixFor(role);
      final isOwn = cleanPath == ownPrefix || cleanPath.startsWith('$ownPrefix/');
      if (!isOwn) return firstVisible;

      // HN-019 / HN9-013: Tab shell ẩn theo `enabledModules`, `chatEnabled` hoặc chức danh phụ → chuyển về tab đầu tiên.
      final shellDest = RoleNavRegistry.destinationForPath(role, cleanPath, user: user);
      if (shellDest != null) {
        return shellDest.isVisible(user: user, tenant: tenant, chatEnabled: chatEnabled) ? null : firstVisible;
      }

      // SEC-03: Chặn chéo các đường dẫn con đặc thù không thuộc quyền vai trò/chức danh hiện tại.
      final suffix = _stripRolePrefix(cleanPath.toLowerCase());
      if (!_isRoleAllowedForSubpath(role, user, suffix)) {
        return firstVisible;
      }

      // HN9-013: Khóa cứng các route con `/chat*`, `/contacts`, `/messages/*` khi bản dựng đặt `CHAT_ENABLED=false`.
      if (!chatEnabled &&
          (_matches(suffix, '/chat') || _matches(suffix, '/contacts') || suffix.startsWith('/messages'))) {
        return AppPaths.moduleUnavailable;
      }

      final requiredModules = requiredModulesForPath(cleanPath);
      if (requiredModules != null && tenant != null && !tenant.isAnyModuleEnabled(requiredModules)) {
        return AppPaths.moduleUnavailable;
      }
      return null;
  }
}
