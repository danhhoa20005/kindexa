import 'package:flutter/material.dart';

import '../../core/session/tenant_modules.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../l10n/gen/app_localizations.dart';
import '../router/app_paths.dart';
import '../shell/role_shell_scaffold.dart';

typedef NavLabelBuilder = String Function(AppLocalizations l10n);
typedef _Icons = (IconData, IconData);
typedef _TM = TenantModules;
typedef _P = AppPaths;

/// Định nghĩa chuẩn cho một tab điều hướng gốc thuộc 1 trong 7 vai trò (HN-019).
///
/// Là nguồn sự thật duy nhất dùng chung giữa 7 `StatefulShellRoute`, `route_guard.dart`
/// và `FacebookQuickRailCatalog` để tránh lệch cổng phân hệ giữa thanh đáy, menu và deep link.
class RoleNavDestination {
  const RoleNavDestination({
    required this.branchIndex,
    required this.path,
    required this.labelBuilder,
    required this.icon,
    required this.selectedIcon,
    this.requiredModules,
    this.requiredModulesForUser,
    this.isVisibleForUser,
    this.isMenuFallback = false,
    this.isChatTab = false,
  });

  final int branchIndex;
  final String path;
  final NavLabelBuilder labelBuilder;
  final IconData icon;
  final IconData selectedIcon;
  final List<String>? requiredModules;
  final List<String> Function(AuthUser? user)? requiredModulesForUser;
  final bool Function(AuthUser user)? isVisibleForUser;
  final bool isMenuFallback;
  final bool isChatTab;

  bool isVisible({AuthUser? user, Tenant? tenant, bool chatEnabled = true}) {
    if (isMenuFallback) return true;
    if (isChatTab && !chatEnabled) return false;
    if (user != null && isVisibleForUser != null && !isVisibleForUser!(user)) return false;
    final modules = requiredModulesForUser != null ? requiredModulesForUser!(user) : requiredModules;
    if (modules != null && modules.isNotEmpty && tenant != null) return tenant.isAnyModuleEnabled(modules);
    return true;
  }
}

/// Sổ đăng ký điều hướng trung tâm cho cả 7 vai trò + phân nhánh nhân viên hỗ trợ (HN-019).
abstract final class RoleNavRegistry {
  /// Hợp toàn bộ module phê duyệt Ban Giám hiệu (dùng cho cổng `TenantModuleGate` bao ngoài shell).
  static const List<String> principalApprovalsModules = [
    _TM.finance,
    _TM.hr,
    _TM.timekeeping,
    _TM.nutrition,
    _TM.procurement,
    _TM.attendance,
    _TM.feedback,
    _TM.pickups,
  ];

  /// Các phân hệ mở phân mục Phê duyệt của Hiệu trưởng (`finance`, `hr`, `kitchen` — `HN9-010`).
  static const List<String> principalExecutiveApprovalsModules = [
    _TM.finance,
    _TM.hr,
    _TM.timekeeping,
    _TM.nutrition,
    _TM.procurement,
  ];

  /// Các phân hệ mở phân mục Phê duyệt của Phó Hiệu trưởng (`menus`, `procurement_l1`, `leaves`, `parents` — `HN9-010`).
  static const List<String> vicePrincipalApprovalsModules = [
    _TM.nutrition,
    _TM.procurement,
    _TM.hr,
    _TM.attendance,
    _TM.feedback,
    _TM.pickups,
  ];

  /// Trả danh sách module yêu cầu cho tab Phê duyệt theo đúng chức danh Hiệu trưởng / Phó Hiệu trưởng.
  static List<String> approvalsModulesFor({AuthUser? user}) {
    if (user == null) return principalApprovalsModules;
    return user.isVicePrincipal ? vicePrincipalApprovalsModules : principalExecutiveApprovalsModules;
  }

  static const List<String> principalOperationsModules = [
    _TM.classrooms,
    _TM.students,
    _TM.attendance,
    _TM.feedback,
    _TM.pickups,
    _TM.guard,
  ];
  static const List<String> principalReportsModules = [
    _TM.reports,
    _TM.finance,
    _TM.attendance,
    _TM.nutrition,
    _TM.guard,
  ];
  static const List<String> hrHomeModules = [_TM.hr, _TM.accounts];
  static const List<String> hrStaffingModules = [_TM.hr, _TM.classrooms, _TM.students];
  static const List<String> hrAttendanceModules = [_TM.timekeeping, _TM.hr];

  /// HN-027-M3: Tab Bảng công & Nội bộ của HR mở khi trường bật `hr` hoặc `timekeeping` (không mở khi chỉ bật `notifications`).
  static const List<String> hrPayrollModules = [_TM.hr, _TM.timekeeping];
  static const List<String> accountantExpensesModules = [_TM.finance, _TM.hr];
  static const List<String> chefInventoryModules = [_TM.nutrition, _TM.procurement];
  static const List<String> guardGateModules = [_TM.guard, _TM.pickups];

  static bool _isSecurity(AuthUser user) => !user.isNonSecuritySupportStaff;

  /// Toàn bộ cấu hình tab theo đúng thứ tự `branches` của `StatefulShellRoute` tương ứng.
  static List<RoleNavDestination> destinationsFor(UserRole role, {AuthUser? user}) => switch (role) {
    UserRole.parent => _parent,
    UserRole.teacher => _teacher,
    UserRole.principal => _principal,
    UserRole.accountant => _accountant,
    UserRole.chef => _chef,
    UserRole.hr => _hr,
    UserRole.guard => (user?.isNonSecuritySupportStaff ?? false) ? _guardSupport : _guardSecurity,
    UserRole.unsupported => const [],
  };

  /// Danh sách tab đang hiển thị cho [user] và [tenant] (luôn giữ ít nhất tab Menu).
  static List<RoleNavDestination> visibleDestinations({
    required UserRole role,
    AuthUser? user,
    Tenant? tenant,
    bool chatEnabled = true,
  }) {
    final all = destinationsFor(role, user: user);
    final visible = all
        .where((d) => d.isVisible(user: user, tenant: tenant, chatEnabled: chatEnabled))
        .toList(growable: false);
    if (visible.isNotEmpty) return visible;
    final fallback = all.where((d) => d.isMenuFallback).toList(growable: false);
    return fallback.isNotEmpty ? fallback : all.take(1).toList(growable: false);
  }

  /// Tìm định nghĩa tab shell khớp [path] của [role] (bỏ query/fragment);
  /// trả `null` nếu là route độc lập ngoài shell hoặc khi [onlyVisible] bật mà tab đang bị ẩn.
  static RoleNavDestination? destinationForPath(
    UserRole role,
    String path, {
    AuthUser? user,
    Tenant? tenant,
    bool onlyVisible = false,
    bool chatEnabled = true,
  }) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return null;
    final rawPath = Uri.tryParse(trimmed)?.path ?? trimmed;
    final normalized = rawPath.length > 1 && rawPath.endsWith('/') ? rawPath.substring(0, rawPath.length - 1) : rawPath;
    for (final dest in destinationsFor(role, user: user)) {
      if (dest.path == normalized) {
        if (onlyVisible && !dest.isVisible(user: user, tenant: tenant, chatEnabled: chatEnabled)) return null;
        return dest;
      }
    }
    return null;
  }

  /// Đường dẫn tab hiển thị đầu tiên (điểm rơi cuối cùng luôn là `/<role>/account` Menu).
  static String firstVisiblePath({required UserRole role, AuthUser? user, Tenant? tenant, bool chatEnabled = true}) {
    final visible = visibleDestinations(role: role, user: user, tenant: tenant, chatEnabled: chatEnabled);
    return visible.isNotEmpty ? visible.first.path : _P.homeFor(role);
  }

  /// Ánh xạ danh sách tab hiển thị thành `ShellDestination` kèm badge chưa đọc cho `RoleShellScaffold`.
  static List<ShellDestination> shellDestinations(
    AppLocalizations l10n,
    List<RoleNavDestination> visible, {
    int chatUnreadCount = 0,
  }) => [
    for (final d in visible)
      ShellDestination(
        label: d.labelBuilder(l10n),
        icon: d.icon,
        selectedIcon: d.selectedIcon,
        badgeCount: d.isChatTab ? chatUnreadCount : 0,
      ),
  ];

  static RoleNavDestination _d(
    int i,
    String p,
    NavLabelBuilder l, {
    required _Icons ic,
    List<String>? m,
    List<String> Function(AuthUser?)? mu,
    bool Function(AuthUser)? v,
    bool menu = false,
    bool chat = false,
  }) => RoleNavDestination(
    branchIndex: i,
    path: p,
    labelBuilder: l,
    icon: ic.$1,
    selectedIcon: ic.$2,
    requiredModules: m,
    requiredModulesForUser: mu,
    isVisibleForUser: v,
    isMenuFallback: menu,
    isChatTab: chat,
  );

  static RoleNavDestination _menu(int i, String p) =>
      _d(i, p, (l) => l.navMenu, ic: (Icons.menu_rounded, Icons.menu_open_rounded), menu: true);

  static const _icDash = (Icons.dashboard_outlined, Icons.dashboard_rounded);
  static const _icChat = (Icons.chat_bubble_outline_rounded, Icons.chat_bubble_rounded);
  static const _icGroups = (Icons.groups_outlined, Icons.groups_rounded);
  static const _icPay = (Icons.payments_outlined, Icons.payments_rounded);

  static final List<RoleNavDestination> _parent = [
    _d(0, _P.parentHome, (l) => l.navHome, ic: (Icons.home_outlined, Icons.home_rounded)),
    _d(
      1,
      _P.parentCare,
      (l) => l.navCareBook,
      ic: (Icons.menu_book_outlined, Icons.menu_book_rounded),
      m: const [_TM.dailyCare],
    ),
    _d(
      2,
      _P.parentPickup,
      (l) => l.navPickup,
      ic: (Icons.directions_walk_outlined, Icons.directions_walk_rounded),
      m: const [_TM.pickups],
    ),
    _d(3, _P.parentMessages, (l) => l.navMessages, ic: _icChat, m: const [_TM.chat], chat: true),
    _menu(4, _P.parentAccount),
  ];

  static final List<RoleNavDestination> _teacher = [
    _d(0, _P.teacherHome, (l) => l.navToday, ic: (Icons.today_outlined, Icons.today_rounded)),
    _d(1, _P.teacherClass, (l) => l.navClass, ic: _icGroups, m: const [_TM.students]),
    _d(
      2,
      _P.teacherCare,
      (l) => l.navCare,
      ic: (Icons.favorite_border_rounded, Icons.favorite_rounded),
      m: const [_TM.dailyCare],
    ),
    _d(3, _P.teacherMessages, (l) => l.navMessages, ic: _icChat, m: const [_TM.chat], chat: true),
    _menu(4, _P.teacherAccount),
  ];

  static final List<RoleNavDestination> _principal = [
    _d(0, _P.principalHome, (l) => l.navOverview, ic: _icDash),
    _d(
      1,
      _P.principalApprovals,
      (l) => l.navApprovals,
      ic: (Icons.fact_check_outlined, Icons.fact_check_rounded),
      m: principalApprovalsModules,
      mu: (user) => approvalsModulesFor(user: user),
    ),
    _d(
      2,
      _P.principalOperations,
      (l) => l.navOperations,
      ic: (Icons.domain_outlined, Icons.domain_rounded),
      m: principalOperationsModules,
    ),
    _d(
      3,
      _P.principalReports,
      (l) => l.navReports,
      ic: (Icons.assessment_outlined, Icons.assessment_rounded),
      m: principalReportsModules,
    ),
    _menu(4, _P.principalAccount),
  ];

  static final List<RoleNavDestination> _accountant = [
    _d(0, _P.accountantHome, (l) => l.navOverview, ic: _icDash, m: const [_TM.finance]),
    _d(
      1,
      _P.accountantTuition,
      (l) => l.navTuition,
      ic: (Icons.receipt_long_outlined, Icons.receipt_long_rounded),
      m: const [_TM.finance],
    ),
    _d(2, _P.accountantExpenses, (l) => l.navExpenses, ic: _icPay, m: accountantExpensesModules),
    _d(
      3,
      _P.accountantCashbook,
      (l) => l.navCashbook,
      ic: (Icons.account_balance_wallet_outlined, Icons.account_balance_wallet_rounded),
      m: const [_TM.finance],
    ),
    _menu(4, _P.accountantAccount),
  ];

  static final List<RoleNavDestination> _chef = [
    _d(
      0,
      _P.chefHome,
      (l) => l.navToday,
      ic: (Icons.soup_kitchen_outlined, Icons.soup_kitchen_rounded),
      m: const [_TM.nutrition],
    ),
    _d(
      1,
      _P.chefMenus,
      (l) => l.navMenus,
      ic: (Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded),
      m: const [_TM.nutrition],
    ),
    _d(
      2,
      _P.chefInventory,
      (l) => l.navKitchenInventory,
      ic: (Icons.verified_user_outlined, Icons.verified_user_rounded),
      m: chefInventoryModules,
    ),
    _d(
      3,
      _P.chefTasks,
      (l) => l.navTasks,
      ic: (Icons.assignment_turned_in_outlined, Icons.assignment_turned_in_rounded),
      m: const [_TM.reports],
    ),
    _menu(4, _P.chefAccount),
  ];

  static final List<RoleNavDestination> _hr = [
    _d(0, _P.hrHome, (l) => l.navHr, ic: (Icons.badge_outlined, Icons.badge_rounded), m: hrHomeModules),
    _d(1, _P.hrStaffing, (l) => l.navStaffing, ic: _icGroups, m: hrStaffingModules),
    _d(
      2,
      _P.hrAttendance,
      (l) => l.navTimekeeping,
      ic: (Icons.fingerprint_outlined, Icons.fingerprint_rounded),
      m: hrAttendanceModules,
    ),
    _d(
      3,
      _P.hrPayroll,
      (l) => l.navTimesheet,
      ic: (Icons.calendar_month_outlined, Icons.calendar_month_rounded),
      m: hrPayrollModules,
    ),
    _menu(4, _P.hrAccount),
  ];

  static final List<RoleNavDestination> _guardSecurity = [
    _d(
      0,
      _P.guardHome,
      (l) => l.navGateDuty,
      ic: (Icons.security_outlined, Icons.security_rounded),
      m: const [_TM.guard],
    ),
    _d(
      1,
      _P.guardGate,
      (l) => l.navGatePickup,
      ic: (Icons.how_to_reg_outlined, Icons.how_to_reg_rounded),
      m: guardGateModules,
      v: _isSecurity,
    ),
    _d(
      2,
      _P.guardLogs,
      (l) => l.navVisitors,
      ic: (Icons.local_shipping_outlined, Icons.local_shipping_rounded),
      m: const [_TM.guard],
      v: _isSecurity,
    ),
    _d(
      3,
      _P.guardSafety,
      (l) => l.navSecurity,
      ic: (Icons.report_problem_outlined, Icons.report_problem_rounded),
      m: const [_TM.guard],
      v: _isSecurity,
    ),
    _menu(4, _P.guardAccount),
  ];

  static final List<RoleNavDestination> _guardSupport = [
    _d(0, _P.guardHome, (l) => l.navWorkspace, ic: (Icons.home_work_outlined, Icons.home_work_rounded)),
    _guardSecurity[1],
    _guardSecurity[2],
    _guardSecurity[3],
    _guardSecurity[4],
  ];
}
