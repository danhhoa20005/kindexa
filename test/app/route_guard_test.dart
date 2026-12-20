import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/utils/idempotency.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';

const _tenant = Tenant(id: 't', code: 'A', name: 'A', status: 'active');

AuthState _auth(UserRole role, {String raw = '', String position = '', Tenant tenant = _tenant}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: AuthUser(
      id: 'u',
      username: 'u',
      role: role,
      rawRole: raw.isEmpty ? role.name : raw,
      fullName: 'X',
      position: position,
    ),
    tenant: tenant,
  ),
);

void main() {
  group('UserRole & AuthUser phân quyền 7 vai trò (trừ admin)', () {
    test('fromApi ánh xạ đúng 7 vai trò và chặn tuyệt đối admin / superadmin', () {
      expect(UserRole.fromApi('parent'), UserRole.parent);
      expect(UserRole.fromApi('teacher'), UserRole.teacher);
      expect(UserRole.fromApi('principal'), UserRole.principal);
      expect(UserRole.fromApi('chef'), UserRole.chef);
      expect(UserRole.fromApi('accountant'), UserRole.accountant);
      expect(UserRole.fromApi('hr'), UserRole.hr);
      expect(UserRole.fromApi('guard'), UserRole.guard);

      expect(UserRole.fromApi('admin'), UserRole.unsupported);
      expect(UserRole.fromApi('superadmin'), UserRole.unsupported);
      expect(UserRole.fromApi(''), UserRole.unsupported);
      expect(UserRole.fromApi(null), UserRole.unsupported);
    });

    test('cờ năng lực theo vai trò khớp quy tắc backend', () {
      expect(UserRole.parent.canUseChat, isTrue);
      expect(UserRole.teacher.canUseChat, isTrue);
      for (final r in [UserRole.principal, UserRole.chef, UserRole.accountant, UserRole.hr, UserRole.guard]) {
        expect(r.canUseChat, isFalse, reason: '${r.name} không có Chat');
        expect(r.isInternalStaff, isTrue);
      }

      expect(UserRole.teacher.canReadAllClassrooms, isTrue);
      expect(UserRole.principal.canReadAllClassrooms, isTrue);
      expect(UserRole.hr.canReadAllClassrooms, isTrue);
      expect(UserRole.chef.canReadAllClassrooms, isFalse);
      expect(UserRole.accountant.canReadAllClassrooms, isFalse);
      expect(UserRole.guard.canReadAllClassrooms, isFalse);

      expect(UserRole.guard.canSubmitTimekeepingCorrection, isTrue);
      expect(UserRole.chef.canSubmitTimekeepingCorrection, isTrue);

      expect(UserRole.principal.canSubmitStaffLeave, isFalse);
      expect(UserRole.accountant.canSubmitStaffLeave, isTrue);
    });

    test('AuthUser phân tách chức danh vice_principal, kitchen_helper và nhân viên hỗ trợ', () {
      expect(_auth(UserRole.principal, position: 'vice_principal').session!.user.isVicePrincipal, isTrue);
      expect(_auth(UserRole.principal, position: 'principal').session!.user.isVicePrincipal, isFalse);
      expect(_auth(UserRole.chef, position: 'kitchen_helper').session!.user.isKitchenHelper, isTrue);
      expect(_auth(UserRole.chef, position: 'head_chef').session!.user.isKitchenHelper, isFalse);
      for (final pos in ['head_teacher', 'general_supervisor', 'youth_leader']) {
        expect(_auth(UserRole.teacher, position: pos).session!.user.isGeneralSupervisor, isTrue);
      }
      expect(_auth(UserRole.teacher, position: 'teacher').session!.user.isGeneralSupervisor, isFalse);
      for (final pos in ['nurse', 'cleaner', 'maintenance', 'driver']) {
        expect(_auth(UserRole.guard, position: pos).session!.user.isNonSecuritySupportStaff, isTrue);
      }
      expect(_auth(UserRole.guard, position: 'security').session!.user.isNonSecuritySupportStaff, isFalse);
    });

    test('generateIdempotencyKey sinh khóa UUID v4 hợp lệ (36 ký tự, không trùng lặp)', () {
      final k1 = generateIdempotencyKey();
      final k2 = generateIdempotencyKey();
      final uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
      expect(uuidV4.hasMatch(k1), isTrue);
      expect(uuidV4.hasMatch(k2), isTrue);
      expect(k1, isNot(k2));
    });
  });

  group('resolveRedirect', () {
    test('chưa biết phiên → splash', () {
      expect(resolveRedirect(const AuthState(), AppPaths.parentHome), AppPaths.splash);
      expect(resolveRedirect(const AuthState(), AppPaths.splash), isNull);
    });

    test('chưa đăng nhập → login; mất mạng khi khôi phục → ở splash', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, '/parent/tuition'), AppPaths.login);
      expect(resolveRedirect(signedOut, AppPaths.login), isNull);
      const offline = AuthState(status: AuthStatus.unauthenticated, restoreFailure: NetworkFailure());
      expect(resolveRedirect(offline, AppPaths.login), AppPaths.splash);
    });

    test('lần mở đầu chưa xem onboarding: chưa đăng nhập → /onboarding; đã đăng nhập → trang chủ vai trò', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, AppPaths.splash, needsOnboarding: true), AppPaths.onboarding);
      expect(resolveRedirect(signedOut, AppPaths.login, needsOnboarding: true), AppPaths.onboarding);
      expect(resolveRedirect(signedOut, AppPaths.onboarding, needsOnboarding: true), isNull);
      expect(resolveRedirect(_auth(UserRole.parent), AppPaths.splash, needsOnboarding: true), AppPaths.parentHome);
    });

    test('cô lập hoàn toàn prefix giữa tất cả 7 vai trò', () {
      for (final role in AppPaths.supportedRoles) {
        final state = _auth(role);
        expect(resolveRedirect(state, AppPaths.login), AppPaths.homeFor(role));
        expect(resolveRedirect(state, AppPaths.homeFor(role)), isNull);
        expect(resolveRedirect(state, AppPaths.changePassword), isNull);
        expect(resolveRedirect(state, AppPaths.personalProfile), isNull);
        for (final other in AppPaths.supportedRoles) {
          if (other == role) continue;
          expect(
            resolveRedirect(state, AppPaths.homeFor(other)),
            AppPaths.homeFor(role),
            reason: '${role.name} không được mở route của ${other.name}',
          );
        }
      }
      expect(resolveRedirect(_auth(UserRole.parent), '/parentx/evil'), AppPaths.parentHome);
    });

    test('vai trò không hỗ trợ (admin, superadmin) luôn chuyển về /unsupported', () {
      final admin = _auth(UserRole.unsupported, raw: 'admin');
      expect(resolveRedirect(admin, AppPaths.principalHome), AppPaths.unsupportedRole);
      expect(resolveRedirect(admin, AppPaths.unsupportedRole), isNull);
      final superAdmin = _auth(UserRole.unsupported, raw: 'superadmin');
      expect(resolveRedirect(superAdmin, AppPaths.login), AppPaths.unsupportedRole);
    });

    test('nhân viên hỗ trợ không trực cổng bị chặn vào các tab an ninh cổng', () {
      for (final pos in const ['nurse', 'cleaner', 'maintenance', 'driver']) {
        final staff = _auth(UserRole.guard, position: pos);
        expect(resolveRedirect(staff, AppPaths.guardGate), AppPaths.guardHome);
        expect(resolveRedirect(staff, AppPaths.guardLogs), AppPaths.guardHome);
        expect(resolveRedirect(staff, AppPaths.guardSafety), AppPaths.guardHome);
        expect(resolveRedirect(staff, AppPaths.guardHome), isNull);
        expect(resolveRedirect(staff, AppPaths.guardAccount), isNull);
      }
      final security = _auth(UserRole.guard, position: 'security');
      expect(resolveRedirect(security, AppPaths.guardGate), isNull);
      expect(resolveRedirect(security, AppPaths.guardLogs), isNull);
      expect(resolveRedirect(security, AppPaths.guardSafety), isNull);
    });

    test('/brand-kit chỉ cho phép trong chế độ debug và /account/profile/edit cho phép khi đã đăng nhập', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, AppPaths.brandKit, debugMode: true), isNull);
      expect(resolveRedirect(signedOut, AppPaths.brandKit, debugMode: false), AppPaths.login);
      final parent = _auth(UserRole.parent);
      expect(resolveRedirect(parent, AppPaths.brandKit, debugMode: true), isNull);
      expect(resolveRedirect(parent, AppPaths.brandKit, debugMode: false), AppPaths.parentHome);
      expect(resolveRedirect(parent, AppPaths.personalProfileEdit), isNull);
    });

    test('requiredModulesForPath ánh xạ chuẩn các route độc lập và bỏ qua route hệ thống/tài khoản', () {
      expect(requiredModulesForPath('/parent/attendance'), const [TenantModules.attendance]);
      expect(requiredModulesForPath('/teacher/pickups'), const [TenantModules.pickups]);
      expect(requiredModulesForPath('/parent/leave-requests/new'), const [TenantModules.attendance]);
      expect(requiredModulesForPath('/parent/feedback/new'), const [TenantModules.feedback]);
      expect(requiredModulesForPath('/parent/tuition/inv-1'), const [TenantModules.finance]);
      expect(requiredModulesForPath('/parent/profile-requests'), TenantModules.profileRequestsAnyOf);
      expect(requiredModulesForPath('/teacher/announcements/new'), TenantModules.announcementsAnyOf);
      expect(requiredModulesForPath('/guard/notifications'), const [TenantModules.notifications]);
      expect(requiredModulesForPath('/parent/menu'), const [TenantModules.nutrition]);
      expect(requiredModulesForPath('/parent/health'), const [TenantModules.students]);
      expect(requiredModulesForPath('/parent/profile'), const [TenantModules.students]);
      expect(requiredModulesForPath('/teacher/timekeeping'), const [TenantModules.timekeeping]);
      expect(requiredModulesForPath('/chef/schedule'), const [TenantModules.hr]);
      expect(requiredModulesForPath('/teacher/timesheets'), TenantModules.hrInternalAnyOf);
      expect(requiredModulesForPath('/teacher/internal-notices'), TenantModules.hrInternalAnyOf);
      expect(requiredModulesForPath('/teacher/payroll'), TenantModules.payrollAnyOf);
      expect(requiredModulesForPath('/hr/my-payroll'), const [TenantModules.hr]);
      expect(requiredModulesForPath('/accountant/staff-leave/new'), const [TenantModules.hr]);
      expect(requiredModulesForPath('/principal/tasks'), const [TenantModules.reports]);
      expect(requiredModulesForPath('/parent/contacts'), const [TenantModules.chat]);
      expect(requiredModulesForPath('/parent/messages/c1'), const [TenantModules.chat]);
      expect(requiredModulesForPath('/chat'), const [TenantModules.chat]);

      expect(requiredModulesForPath(AppPaths.personalProfile), isNull);
      expect(requiredModulesForPath(AppPaths.personalProfileEdit), isNull);
      expect(requiredModulesForPath(AppPaths.changePassword), isNull);
      expect(requiredModulesForPath(AppPaths.parentHome), isNull);
    });

    test('resolveRedirect chuyển route độc lập thuộc phân hệ tắt sang /module-unavailable và ẩn tab shell bị tắt', () {
      const restrictedTenant = Tenant(
        id: 't1',
        code: 'A',
        name: 'School A',
        status: 'active',
        enabledModules: [TenantModules.students],
        moduleGateConfigured: true,
      );
      final parent = _auth(UserRole.parent, tenant: restrictedTenant);
      expect(resolveRedirect(parent, TuitionPaths.parentList), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, TuitionPaths.parentDetail('inv-1')), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, AttendancePaths.parent), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, FeedbackPaths.parentList), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, NotificationsPaths.parent), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, ChatPaths.parentContacts), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, ChatPaths.parentThread('c1')), AppPaths.moduleUnavailable);
      expect(resolveRedirect(parent, AppPaths.moduleUnavailable), isNull);
      // Phân hệ `students` đang bật → được vào `/parent/health` & `/parent/profile`.
      expect(resolveRedirect(parent, '/parent/health'), isNull);
      expect(resolveRedirect(parent, '/parent/profile'), isNull);
      // HN-019: Deep link vào tab shell bị tắt (`pickups`) chuyển về tab hiển thị đầu tiên thay vì mở tab ẩn.
      expect(resolveRedirect(parent, AppPaths.parentPickup), AppPaths.parentHome);

      final hr = _auth(UserRole.hr, tenant: restrictedTenant);
      expect(resolveRedirect(hr, StaffPayrollPaths.payrollFor(UserRole.hr)), AppPaths.moduleUnavailable);
      expect(resolveRedirect(hr, StaffTimekeepingPaths.timekeepingFor(UserRole.hr)), AppPaths.moduleUnavailable);
    });

    test('SEC-03-T01: chuẩn hóa query string và dấu / cuối cho route pháp lý, tài khoản và deep link push', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, '/privacy?lang=en'), isNull);
      expect(resolveRedirect(signedOut, '/terms/?from=login'), isNull);
      expect(resolveRedirect(signedOut, '/login?reason=expired'), isNull);

      final parent = _auth(UserRole.parent);
      expect(resolveRedirect(parent, '/account/profile?from=push'), isNull);
      expect(resolveRedirect(parent, '/account/profile/edit/'), isNull);
      expect(resolveRedirect(parent, '/account/password?step=1'), isNull);

      final nurse = _auth(UserRole.guard, position: 'nurse');
      expect(resolveRedirect(nurse, '/guard/gate?tab=otp'), AppPaths.guardHome);
      expect(resolveRedirect(nurse, '/guard/logs/'), AppPaths.guardHome);
      expect(resolveRedirect(nurse, '/guard/safety?incident=1'), AppPaths.guardHome);
    });

    test('SEC-03-T02: ma trận route × role × position chặn chéo các đường dẫn con đặc thù giữa 7 vai trò', () {
      // 1. Các vai trò không có Chat không bao giờ mở được /<role>/contacts hoặc /<role>/messages/:id
      for (final role in [UserRole.principal, UserRole.chef, UserRole.accountant, UserRole.hr, UserRole.guard]) {
        final state = _auth(role);
        final prefix = AppPaths.prefixFor(role);
        final home = AppPaths.homeFor(role);
        expect(resolveRedirect(state, '$prefix/contacts'), home, reason: '${role.name} cấm mở contacts');
        expect(resolveRedirect(state, '$prefix/messages/conv-1'), home, reason: '${role.name} cấm mở chat thread');
      }

      // 2. Phụ huynh bị chặn tuyệt đối khỏi mọi route nhân sự nội bộ dưới prefix /parent/*
      final parent = _auth(UserRole.parent);
      for (final staffSuffix in [
        '/payroll',
        '/my-payroll',
        '/staff-leave',
        '/staff-leave/new',
        '/timekeeping',
        '/schedule',
        '/timesheets',
        '/internal-notices',
        '/tasks',
        '/announcements/new',
        '/students/stu-1',
        '/care/history',
      ]) {
        expect(resolveRedirect(parent, '/parent$staffSuffix'), AppPaths.parentHome, reason: 'parent cấm $staffSuffix');
      }

      // 3. Nhân sự nội bộ bị chặn khỏi các route đặc quyền phụ huynh dưới prefix /<staff>/*
      for (final role in AppPaths.staffRoles) {
        final state = _auth(role);
        final prefix = AppPaths.prefixFor(role);
        final home = AppPaths.homeFor(role);
        for (final parentOnlySuffix in [
          '/feedback',
          '/feedback/new',
          '/profile-requests',
          '/profile-requests/new',
          '/health',
          '/profile',
          '/leave-requests/new',
          '/pickups/new',
        ]) {
          if (role == UserRole.accountant && parentOnlySuffix == '/tuition') continue;
          expect(
            resolveRedirect(state, '$prefix$parentOnlySuffix'),
            home,
            reason: '${role.name} cấm $parentOnlySuffix',
          );
        }
        if (role != UserRole.accountant) {
          expect(resolveRedirect(state, '$prefix/tuition'), home, reason: '${role.name} cấm /tuition');
          expect(resolveRedirect(state, '$prefix/tuition/inv-1'), home, reason: '${role.name} cấm /tuition/:id');
        }
      }

      // 4. Hiệu trưởng & Phó Hiệu trưởng bị chặn /principal/staff-leave/new (canSubmitStaffLeave == false)
      expect(resolveRedirect(_auth(UserRole.principal), '/principal/staff-leave/new'), AppPaths.principalHome);
      expect(
        resolveRedirect(_auth(UserRole.principal, position: 'vice_principal'), '/principal/staff-leave/new'),
        AppPaths.principalHome,
      );
    });
  });
}
