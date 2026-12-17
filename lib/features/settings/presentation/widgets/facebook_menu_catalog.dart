import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/navigation/role_nav_registry.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/auth_entities.dart';

typedef _K = HoaNangKitAssets;

/// Một lối tắt nghiệp vụ trên màn hình Menu (có tiêu đề, mô tả tác vụ ngắn gọn, nhóm công việc và từ khóa tìm kiếm).
class FacebookMenuShortcut {
  const FacebookMenuShortcut({
    required this.title,
    required this.group,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.subtitle,
    this.imageAsset,
    this.keywords = '',
  });

  final String title;
  final String group;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;
  final String? imageAsset;
  final String keywords;

  String get effectiveSubtitle {
    final sub = subtitle?.trim();
    return (sub != null && sub.isNotEmpty) ? sub : group;
  }

  /// Kiểm tra khớp từ khóa tìm kiếm trực tiếp trên thanh tìm kiếm Menu (hỗ trợ cả tiếng Việt có dấu và không dấu).
  bool matchesQuery(String normalizedQuery) {
    final q = normalizedQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    final haystack = '$title ${subtitle ?? ''} $group $keywords'.toLowerCase();
    if (haystack.contains(q)) return true;
    return foldVietnameseSearchText(haystack).contains(foldVietnameseSearchText(q));
  }
}

/// Chuẩn hóa chuỗi tiếng Việt về dạng chữ thường không dấu để tìm kiếm Menu nhanh và chính xác.
String foldVietnameseSearchText(String input) {
  if (input.isEmpty) return '';
  const groups = <(String, String)>[
    ('\u00e0\u00e1\u1ea1\u1ea3\u00e3\u00e2\u1ea7\u1ea5\u1ead\u1ea9\u1eab\u0103\u1eb1\u1eaf\u1eb7\u1eb3\u1eb5', 'a'),
    ('\u00e8\u00e9\u1eb9\u1ebb\u1ebd\u00ea\u1ec1\u1ebf\u1ec7\u1ec3\u1ec5', 'e'),
    ('\u00ec\u00ed\u1ecb\u1ec9\u0129', 'i'),
    ('\u00f2\u00f3\u1ecd\u1ecf\u00f5\u00f4\u1ed3\u1ed1\u1ed9\u1ed5\u1ed7\u01a1\u1edd\u1edb\u1ee3\u1edf\u1ee1', 'o'),
    ('\u00f9\u00fa\u1ee5\u1ee7\u0169\u01b0\u1eeb\u1ee9\u1ef1\u1eed\u1eef', 'u'),
    ('\u1ef3\u00fd\u1ef5\u1ef7\u1ef9', 'y'),
    ('\u0111', 'd'),
  ];
  var out = input.toLowerCase();
  for (final (chars, ascii) in groups) {
    for (var i = 0; i < chars.length; i++) {
      out = out.replaceAll(chars[i], ascii);
    }
  }
  return out.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Dải lối tắt 1 chạm hàng ngang "Lối tắt của bạn" chuẩn Facebook Menu cho toàn bộ 7 vai trò.
///
/// Đồng bộ tuyệt đối cổng phân hệ với [RoleNavRegistry] và ẩn hoàn toàn các lối tắt an ninh cổng
/// đối với nhân viên hỗ trợ (`isNonSecuritySupportStaff`).
abstract final class FacebookQuickRailCatalog {
  static String _assetForPath(String path) {
    if (path == AttendancePaths.parent || path == AttendancePaths.teacher || path == AppPaths.principalApprovals) {
      return _K.moduleAttendance;
    }
    if (path == '/parent/menu' || path == '/teacher/menu' || path == AppPaths.chefHome || path == AppPaths.chefMenus) {
      return _K.moduleMeal;
    }
    if (path == TuitionPaths.parentList || path == AppPaths.accountantTuition) return _K.moduleFees;
    if (path == LeaveRequestsPaths.parentList) return _K.moduleLeave;
    if (path == '/parent/health' || path == AppPaths.chefInventory) return _K.moduleHealth;
    if (path == AppPaths.teacherClass || path == AppPaths.principalOperations || path == AppPaths.hrStaffing) {
      return _K.moduleSchool;
    }
    if (path == AppPaths.teacherCare) return _K.moduleCareHistory;
    if (path == AppPaths.principalReports || path == AppPaths.accountantCashbook) return _K.moduleAnalytics;
    if (path == AppPaths.accountantExpenses || path == AppPaths.hrPayroll) return _K.modulePayroll;
    if (path == AppPaths.chefTasks) return _K.moduleTasks;
    if (path == AppPaths.hrHome) return _K.moduleProfile;
    if (path == AppPaths.hrAttendance || path.contains('/timekeeping')) return _K.moduleTimekeeping;
    if (path.contains('/schedule')) return _K.moduleCalendar;
    if (path.contains('/notifications')) return _K.moduleNotifications;
    if (path == AppPaths.guardGate || path == ClassroomsPaths.teacherPickups) return _K.modulePickup;
    if (path == AppPaths.guardSafety) return _K.moduleAllergyAlert;
    if (path == AppPaths.guardHome || path == AppPaths.guardLogs) return _K.moduleGateSecurity;
    return _K.moduleHome;
  }

  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role, {AuthUser? user}) {
    final l = c.l10n;
    FacebookMenuShortcut goTab(String t, String g, IconData i, Color col, String path) => FacebookMenuShortcut(
      title: t,
      group: g,
      icon: i,
      imageAsset: _assetForPath(path),
      accentColor: col,
      onTap: () => c.go(path),
    );
    FacebookMenuShortcut push(String t, String g, IconData i, Color col, String path) => FacebookMenuShortcut(
      title: t,
      group: g,
      icon: i,
      imageAsset: _assetForPath(path),
      accentColor: col,
      onTap: () => c.push(path),
    );
    bool has(String m) => isTenantModuleEnabled(c, m);
    bool hasAny(List<String> ms) => isAnyTenantModuleEnabled(c, ms);

    return switch (role) {
      UserRole.parent => [
        if (has(TenantModules.attendance))
          push(
            l.parentHomeQuickAttendance,
            l.menuGroupAttendance,
            Icons.fact_check_rounded,
            AppPalette.brandGreen,
            AttendancePaths.parent,
          ),
        if (has(TenantModules.nutrition))
          push(l.navMenus, l.menuGroupNutrition, Icons.restaurant_menu_rounded, AppPalette.beeDepth, '/parent/menu'),
        if (has(TenantModules.finance))
          push(
            l.settingsTuition,
            l.menuGroupFinance,
            Icons.receipt_long_rounded,
            AppPalette.macawBlue,
            TuitionPaths.parentList,
          ),
        if (has(TenantModules.attendance))
          push(
            l.leaveRequestsTitle,
            l.menuGroupAttendance,
            Icons.event_busy_rounded,
            AppPalette.orange,
            LeaveRequestsPaths.parentList,
          ),
        if (has(TenantModules.students))
          push(
            l.settingsChildHealth,
            l.menuGroupHealthTracking,
            Icons.health_and_safety_rounded,
            AppPalette.cardinalRed,
            '/parent/health',
          ),
      ],
      UserRole.teacher => [
        if (has(TenantModules.students))
          goTab(
            l.menuShortcutStudents,
            l.menuGroupMyClass,
            Icons.groups_rounded,
            AppPalette.macawBlue,
            AppPaths.teacherClass,
          ),
        if (has(TenantModules.attendance))
          push(
            l.teacherHomeQuickAttendance,
            l.menuGroupClassroom,
            Icons.fact_check_rounded,
            AppPalette.brandGreen,
            AttendancePaths.teacher,
          ),
        if (has(TenantModules.pickups))
          push(
            l.pickupsTeacherTitle,
            l.menuGroupClassroom,
            Icons.directions_walk_rounded,
            AppPalette.orange,
            ClassroomsPaths.teacherPickups,
          ),
        if (has(TenantModules.dailyCare))
          goTab(
            l.teacherHomeQuickCare,
            l.menuGroupClassroom,
            Icons.favorite_rounded,
            AppPalette.cardinalRed,
            AppPaths.teacherCare,
          ),
        if (has(TenantModules.nutrition))
          push(l.navMenus, l.menuGroupClassAllergies, Icons.restaurant_rounded, AppPalette.orange, '/teacher/menu'),
      ],
      UserRole.principal => [
        goTab(
          l.navOverview,
          l.menuGroupOperations,
          Icons.dashboard_rounded,
          AppPalette.brandGreen,
          AppPaths.principalHome,
        ),
        if (hasAny(RoleNavRegistry.principalApprovalsModules))
          goTab(
            l.navApprovals,
            l.menuGroupQuickAction,
            Icons.fact_check_rounded,
            AppPalette.orange,
            AppPaths.principalApprovals,
          ),
        if (hasAny(RoleNavRegistry.principalOperationsModules))
          goTab(
            l.navOperations,
            l.menuGroupSchool,
            Icons.domain_rounded,
            AppPalette.macawBlue,
            AppPaths.principalOperations,
          ),
        if (hasAny(RoleNavRegistry.principalReportsModules))
          goTab(
            l.navReports,
            l.menuGroupAnalytics,
            Icons.assessment_rounded,
            AppPalette.purple,
            AppPaths.principalReports,
          ),
      ],
      UserRole.accountant => [
        if (has(TenantModules.finance)) ...[
          goTab(
            l.navOverview,
            l.menuGroupAccounting,
            Icons.dashboard_rounded,
            AppPalette.brandGreen,
            AppPaths.accountantHome,
          ),
          goTab(
            l.navTuition,
            l.menuGroupTuition,
            Icons.receipt_long_rounded,
            AppPalette.macawBlue,
            AppPaths.accountantTuition,
          ),
        ],
        if (hasAny(RoleNavRegistry.accountantExpensesModules))
          goTab(
            l.menuShortcutExpensesPayroll,
            l.menuGroupExpenses,
            Icons.payments_rounded,
            AppPalette.orange,
            AppPaths.accountantExpenses,
          ),
        if (has(TenantModules.finance))
          goTab(
            l.navCashbook,
            l.menuGroupReconciliation,
            Icons.account_balance_wallet_rounded,
            AppPalette.purple,
            AppPaths.accountantCashbook,
          ),
      ],
      UserRole.chef => [
        if (has(TenantModules.nutrition)) ...[
          goTab(
            l.menuShortcutKitchenToday,
            l.menuGroupServings,
            Icons.soup_kitchen_rounded,
            AppPalette.orange,
            AppPaths.chefHome,
          ),
          goTab(
            l.navMenus,
            l.menuGroupNutrition,
            Icons.restaurant_menu_rounded,
            AppPalette.brandGreen,
            AppPaths.chefMenus,
          ),
        ],
        if (hasAny(RoleNavRegistry.chefInventoryModules))
          goTab(
            l.menuShortcutKitchenSafety,
            l.menuGroupFoodSamples,
            Icons.verified_user_rounded,
            AppPalette.macawBlue,
            AppPaths.chefInventory,
          ),
        if (has(TenantModules.reports))
          goTab(
            l.navTasks,
            l.menuGroupTasks,
            Icons.assignment_turned_in_rounded,
            AppPalette.purple,
            AppPaths.chefTasks,
          ),
      ],
      UserRole.hr => [
        if (hasAny(RoleNavRegistry.hrHomeModules))
          goTab(l.navHr, l.menuGroupRecords, Icons.badge_rounded, AppPalette.brandGreen, AppPaths.hrHome),
        if (hasAny(RoleNavRegistry.hrStaffingModules))
          goTab(l.navStaffing, l.menuGroupClassShifts, Icons.groups_rounded, AppPalette.macawBlue, AppPaths.hrStaffing),
        if (hasAny(RoleNavRegistry.hrAttendanceModules))
          goTab(
            l.navTimekeeping,
            l.menuGroupSchoolWide,
            Icons.fingerprint_rounded,
            AppPalette.orange,
            AppPaths.hrAttendance,
          ),
        if (hasAny(RoleNavRegistry.hrPayrollModules))
          goTab(
            l.menuShortcutPayrollNotices,
            l.menuGroupInternal,
            Icons.payments_rounded,
            AppPalette.purple,
            AppPaths.hrPayroll,
          ),
      ],
      UserRole.guard when user?.isNonSecuritySupportStaff ?? false => [
        goTab(l.navWorkspace, l.menuGroupOverview, Icons.home_work_rounded, AppPalette.brandGreen, AppPaths.guardHome),
        if (has(TenantModules.timekeeping))
          push(
            l.settingsTimekeeping,
            l.menuGroupTimekeeping,
            Icons.fingerprint_rounded,
            AppPalette.macawBlue,
            StaffTimekeepingPaths.timekeepingFor(role),
          ),
        if (has(TenantModules.hr))
          push(
            l.settingsSchedule,
            l.menuGroupSchedule,
            Icons.calendar_month_rounded,
            AppPalette.orange,
            StaffTimekeepingPaths.scheduleFor(role),
          ),
        if (has(TenantModules.notifications))
          push(
            l.settingsNotifications,
            l.menuGroupInbox,
            Icons.notifications_rounded,
            AppPalette.purple,
            NotificationsPaths.forRole(role),
          ),
      ],
      UserRole.guard => [
        if (has(TenantModules.guard))
          goTab(l.navGateDuty, l.menuGroupOverview, Icons.security_rounded, AppPalette.brandGreen, AppPaths.guardHome),
        if (hasAny(RoleNavRegistry.guardGateModules))
          goTab(
            l.navGatePickup,
            l.menuGroupVerification,
            Icons.how_to_reg_rounded,
            AppPalette.macawBlue,
            AppPaths.guardGate,
          ),
        if (has(TenantModules.guard)) ...[
          goTab(
            l.menuShortcutVisitorsGoods,
            l.menuGroupGateLog,
            Icons.local_shipping_rounded,
            AppPalette.orange,
            AppPaths.guardLogs,
          ),
          goTab(
            l.menuShortcutIncidentsShifts,
            l.menuGroupSecurity,
            Icons.report_problem_rounded,
            AppPalette.cardinalRed,
            AppPaths.guardSafety,
          ),
        ],
      ],
      UserRole.unsupported => const [],
    };
  }
}
