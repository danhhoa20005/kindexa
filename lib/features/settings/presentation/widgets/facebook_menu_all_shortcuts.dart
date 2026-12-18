import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/navigation/role_nav_registry.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../settings_routes.dart';
import 'facebook_menu_cards.dart';
import 'facebook_menu_catalog.dart';

typedef _K = HoaNangKitAssets;
typedef _TK = StaffTimekeepingPaths;
typedef _PR = StaffPayrollPaths;

/// Một nhóm công việc có tiêu đề, icon mảng nghiệp vụ và bảng màu riêng trên màn hình Menu.
class FacebookShortcutSection {
  const FacebookShortcutSection({
    required this.title,
    required this.items,
    this.icon = Icons.apps_rounded,
    this.imageAsset,
    this.accentColor = AppPalette.brandGreen,
  });

  final String title;
  final IconData icon;
  final String? imageAsset;
  final Color accentColor;
  final List<FacebookMenuShortcut> items;
}

/// Danh mục phân chia công việc chuẩn theo từng vai trò trên màn hình Menu (0 trùng lặp với thanh đáy & khối Tài khoản).
abstract final class FacebookAllShortcutsCatalog {
  static FacebookMenuShortcut _entry({
    required String title,
    required String group,
    required String subtitle,
    required IconData icon,
    required String imageAsset,
    required Color accentColor,
    required VoidCallback onTap,
    String keywords = '',
  }) => FacebookMenuShortcut(
    title: title,
    group: group,
    subtitle: subtitle,
    icon: icon,
    imageAsset: imageAsset,
    accentColor: accentColor,
    keywords: keywords,
    onTap: onTap,
  );

  /// Phân nhóm công việc chuẩn cho tất cả 7 vai trò (+ Nhân viên hỗ trợ).
  static List<FacebookShortcutSection> sectionsForRole(BuildContext c, UserRole role, {AuthUser? user}) =>
      switch (role) {
        UserRole.unsupported => const [],
        UserRole.parent => parentSections(c),
        UserRole.teacher => teacherSections(c),
        UserRole.principal => principalSections(c),
        _ => staffSections(c, role, user: user),
      };

  static List<FacebookMenuShortcut> forRole(BuildContext c, UserRole role, {AuthUser? user}) => [
    for (final s in sectionsForRole(c, role, user: user)) ...s.items,
  ];

  /// Danh sách đầy đủ khi gõ tìm kiếm trong Menu:
  /// bao gồm toàn bộ đầu việc trong Menu, các phân hệ hiển thị ở thanh đáy của đúng vai trò/người dùng
  /// và các mục tài khoản/pháp lý để tìm thấy tức thì mà vẫn tuân thủ chặt cổng module & RBAC.
  static List<FacebookMenuShortcut> searchShortcuts(BuildContext c, UserRole role, {AuthUser? user, Tenant? tenant}) {
    if (role == UserRole.unsupported) return const [];
    final session = _maybeSession(c);
    final effectiveUser = user ?? session?.user;
    final effectiveTenant = tenant ?? session?.tenant;

    final seenTitles = <String>{};
    final results = <FacebookMenuShortcut>[];

    void addUnique(Iterable<FacebookMenuShortcut> list) {
      for (final item in list) {
        if (seenTitles.add(item.title)) {
          results.add(item);
        }
      }
    }

    addUnique(forRole(c, role, user: effectiveUser));
    addUnique(_visibleShellTabShortcuts(c, role, user: effectiveUser, tenant: effectiveTenant));
    addUnique(_accountSearchShortcuts(c, role));
    return results;
  }

  static AuthSession? _maybeSession(BuildContext c) {
    try {
      return c.read<AuthBloc>().state.session;
    } on Object {
      return null;
    }
  }

  /// 4 nhóm công việc chuẩn cho Phụ huynh (sắp xếp theo tần suất theo dõi con hằng ngày, không lặp lại nhóm Tài khoản):
  /// 1. Sinh hoạt và học tập
  /// 2. Thông tin của bé
  /// 3. Tài chính
  /// 4. Trao đổi và hỗ trợ
  static List<FacebookShortcutSection> parentSections(BuildContext c) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final dailyItems = <FacebookMenuShortcut>[
      if (has(TenantModules.attendance)) ...[
        _entry(
          title: l.menuShortcutMonthlyAttendance,
          group: l.ptUpMenuParentGroupDaily,
          subtitle: l.menuSubParentAttendance,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.featherGreen,
          onTap: () => c.push(AttendancePaths.parent),
          keywords: 'diem danh chuyen can attendance',
        ),
        _entry(
          title: l.leaveRequestsTitle,
          group: l.ptUpMenuParentGroupDaily,
          subtitle: l.menuSubParentLeave,
          icon: Icons.event_busy_rounded,
          imageAsset: _K.moduleLeave,
          accentColor: AppPalette.orange,
          onTap: () => c.push(LeaveRequestsPaths.parentList),
          keywords: 'xin nghi phep leave request',
        ),
      ],
      if (has(TenantModules.nutrition))
        _entry(
          title: l.menuShortcutMenuNutrition,
          group: l.ptUpMenuParentGroupDaily,
          subtitle: l.menuSubParentNutrition,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: _K.moduleMeal,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push('/parent/menu'),
          keywords: 'thuc don bua an dinh duong menu nutrition',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.ptUpMenuParentGroupDaily,
          subtitle: l.menuSubParentClassNews,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleAnnouncements,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(AnnouncementsPaths.parentList),
          keywords: 'thong bao lop hoat dong lop announcements',
        ),
    ];

    final childItems = <FacebookMenuShortcut>[
      if (has(TenantModules.students)) ...[
        _entry(
          title: l.settingsChildProfile,
          group: l.ptUpMenuParentGroupChild,
          subtitle: l.menuSubChildProfile,
          icon: Icons.child_care_rounded,
          imageAsset: _K.moduleProfile,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push('/parent/profile'),
          keywords: 'be hoc sinh thong tin lich su lop child profile',
        ),
        _entry(
          title: l.settingsChildHealth,
          group: l.ptUpMenuParentGroupChild,
          subtitle: l.menuSubChildHealth,
          icon: Icons.health_and_safety_rounded,
          imageAsset: _K.moduleHealth,
          accentColor: AppPalette.cardinalRed,
          onTap: () => c.push('/parent/health'),
          keywords: 'suc khoe di ung tang truong can nang chieu cao health allergy',
        ),
      ],
      if (isAnyTenantModuleEnabled(c, TenantModules.profileRequestsAnyOf))
        _entry(
          title: l.settingsProfileRequests,
          group: l.ptUpMenuParentGroupChild,
          subtitle: l.menuSubProfileRequests,
          icon: Icons.edit_note_rounded,
          imageAsset: _K.moduleProfileEdit,
          accentColor: AppPalette.purple,
          onTap: () => c.push(ProfileRequestsPaths.list),
          keywords: 'cap nhat ho so chinh sua profile update',
        ),
    ];

    final financeItems = <FacebookMenuShortcut>[
      if (has(TenantModules.finance))
        _entry(
          title: l.settingsTuition,
          group: l.ptUpMenuParentGroupFinance,
          subtitle: l.menuSubTuition,
          icon: Icons.receipt_long_rounded,
          imageAsset: _K.moduleFees,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(TuitionPaths.parentList),
          keywords: 'hoc phi hoa don bien lai tuition invoice receipt',
        ),
    ];

    final commsItems = <FacebookMenuShortcut>[
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.ptUpMenuParentGroupComms,
          subtitle: l.menuSubNotifications,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.orange,
          onTap: () => c.push(NotificationsPaths.parent),
          keywords: 'thong bao notifications',
        ),
      if (has(TenantModules.feedback))
        _entry(
          title: l.settingsFeedback,
          group: l.ptUpMenuParentGroupComms,
          subtitle: l.menuSubFeedback,
          icon: Icons.rate_review_rounded,
          imageAsset: _K.moduleFeedback,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push(FeedbackPaths.parentList),
          keywords: 'gop y phan hoi ho tro feedback',
        ),
    ];

    return [
      if (dailyItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.ptUpMenuParentGroupDaily,
          icon: Icons.wb_sunny_rounded,
          imageAsset: _K.stickerSun,
          accentColor: AppPalette.brandGreen,
          items: dailyItems,
        ),
      if (childItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.ptUpMenuParentGroupChild,
          icon: Icons.child_care_rounded,
          imageAsset: _K.moduleProfile,
          accentColor: AppPalette.macawBlue,
          items: childItems,
        ),
      if (financeItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.ptUpMenuParentGroupFinance,
          icon: Icons.receipt_long_rounded,
          imageAsset: _K.moduleFees,
          accentColor: AppPalette.beeDepth,
          items: financeItems,
        ),
      if (commsItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.ptUpMenuParentGroupComms,
          icon: Icons.forum_rounded,
          imageAsset: _K.moduleMessages,
          accentColor: AppPalette.orange,
          items: commsItems,
        ),
    ];
  }

  /// 4 nhóm công việc chuẩn cho Giáo viên (tách bạch việc Lớp -> Chăm sóc -> Phối hợp trường -> Chấm công cá nhân):
  /// 1. Công việc lớp học (`rdMenuTeacherGroupClass`)
  /// 2. Chăm sóc & bữa ăn (`rdMenuTeacherGroupCare`)
  /// 3. Phối hợp nhà trường (`menuSectionSchoolCoordination`)
  /// 4. Chấm công & chế độ cá nhân (`menuSectionPersonalHr`)
  static List<FacebookShortcutSection> teacherSections(BuildContext c) {
    final l = c.l10n;
    const role = UserRole.teacher;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final classItems = <FacebookMenuShortcut>[
      if (has(TenantModules.attendance))
        _entry(
          title: l.menuShortcutClassAttendance,
          group: l.rdMenuTeacherGroupClass,
          subtitle: l.menuSubClassAttendance,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleAttendance,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(AttendancePaths.teacher),
          keywords: 'diem danh hoc sinh si so class attendance',
        ),
      if (has(TenantModules.pickups))
        _entry(
          title: l.menuShortcutStudentPickups,
          group: l.rdMenuTeacherGroupClass,
          subtitle: l.menuSubTeacherPickups,
          icon: Icons.how_to_reg_rounded,
          imageAsset: _K.modulePickup,
          accentColor: AppPalette.orange,
          onTap: () => c.push('/teacher/pickups'),
          keywords: 'don tra tre ban giao otp pickup',
        ),
      if (has(TenantModules.attendance))
        _entry(
          title: l.menuShortcutStudentLeaves,
          group: l.rdMenuTeacherGroupClass,
          subtitle: l.menuSubStudentLeaves,
          icon: Icons.mail_outline_rounded,
          imageAsset: _K.moduleLeave,
          accentColor: AppPalette.purple,
          onTap: () => c.push(LeaveRequestsPaths.teacherList),
          keywords: 'don xin nghi cua tre hoc sinh student leave',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.rdMenuTeacherGroupClass,
          subtitle: l.menuSubTeacherClassNews,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleAnnouncements,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(AnnouncementsPaths.forRole(role)),
          keywords: 'thong bao lop announcements',
        ),
    ];

    final careItems = <FacebookMenuShortcut>[
      if (has(TenantModules.nutrition))
        _entry(
          title: l.menuShortcutClassMenuAllergies,
          group: l.rdMenuTeacherGroupCare,
          subtitle: l.menuSubClassAllergies,
          icon: Icons.restaurant_menu_rounded,
          imageAsset: _K.moduleMeal,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push('/teacher/menu'),
          keywords: 'thuc don suat an di ung menu allergy',
        ),
      if (has(TenantModules.dailyCare))
        _entry(
          title: l.rdMenuShortcutCareHistory,
          group: l.rdMenuTeacherGroupCare,
          subtitle: l.rdMenuShortcutCareHistorySub,
          icon: Icons.history_rounded,
          imageAsset: _K.moduleCareHistory,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push('/teacher/care/history'),
          keywords: 'lich su cham soc nhat ky xem lai so lop care history',
        ),
    ];

    final coordinationItems = <FacebookMenuShortcut>[
      if (has(TenantModules.reports))
        _entry(
          title: l.menuShortcutPrincipalTasks,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubAssignedTasks,
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: _K.moduleTasks,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(StaffTasksPaths.forRole(role)),
          keywords: 'nhiem vu giao viec ban giam hieu tasks',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsInternalNotices,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubInternalNotices,
          icon: Icons.announcement_rounded,
          imageAsset: _K.moduleInternalNews,
          accentColor: AppPalette.purple,
          onTap: () => c.push(_TK.internalNoticesFor(role)),
          keywords: 'thong bao noi bo van ban internal notices',
        ),
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubNotifications,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.orange,
          onTap: () => c.push(NotificationsPaths.forRole(role)),
          keywords: 'thong bao canh bao notifications',
        ),
    ];

    final personalHrItems = _personalHrItems(
      c,
      role,
      groupLabel: l.menuSectionPersonalHr,
      timekeepingTitle: l.ptUpMenuTeacherStaffTimekeeping,
      leaveTitle: l.ptUpMenuTeacherStaffLeave,
    );

    return [
      if (classItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.rdMenuTeacherGroupClass,
          icon: Icons.school_rounded,
          imageAsset: _K.moduleSchool,
          accentColor: AppPalette.brandGreen,
          items: classItems,
        ),
      if (careItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.rdMenuTeacherGroupCare,
          icon: Icons.restaurant_rounded,
          imageAsset: _K.moduleMeal,
          accentColor: AppPalette.beeDepth,
          items: careItems,
        ),
      if (coordinationItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionSchoolCoordination,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleAnnouncements,
          accentColor: AppPalette.macawBlue,
          items: coordinationItems,
        ),
      if (personalHrItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionPersonalHr,
          icon: Icons.badge_rounded,
          imageAsset: _K.moduleTimekeeping,
          accentColor: AppPalette.purple,
          items: personalHrItems,
        ),
    ];
  }

  /// 2 nhóm công việc cho Hiệu trưởng / Ban Giám hiệu (không lặp lại 4 tab điều hành đã cố định dưới thanh đáy):
  /// 1. Điều hành & truyền thông trường
  /// 2. Chấm công & chế độ cá nhân (tuân thủ `NEW-004`: Hiệu trưởng không gửi đơn nghỉ cá nhân)
  static List<FacebookShortcutSection> principalSections(BuildContext c) {
    final l = c.l10n;
    const role = UserRole.principal;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final leadershipItems = <FacebookMenuShortcut>[
      if (has(TenantModules.reports))
        _entry(
          title: l.menuShortcutAssignDeptTasks,
          group: l.menuSectionPrincipalLeadership,
          subtitle: l.menuSubAssignDeptTasks,
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: _K.moduleTasks,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(StaffTasksPaths.forRole(role)),
          keywords: 'giao viec cac bo phan nhiem vu tasks',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsInternalNotices,
          group: l.menuSectionPrincipalLeadership,
          subtitle: l.menuSubInternalNotices,
          icon: Icons.announcement_rounded,
          imageAsset: _K.moduleInternalNews,
          accentColor: AppPalette.purple,
          onTap: () => c.push(_TK.internalNoticesFor(role)),
          keywords: 'thong bao noi bo internal notices',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.announcementsAnyOf))
        _entry(
          title: l.settingsClassAnnouncements,
          group: l.menuSectionPrincipalLeadership,
          subtitle: l.menuSubPrincipalClassNews,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleAnnouncements,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(AnnouncementsPaths.forRole(role)),
          keywords: 'thong bao lop khoi lop announcements',
        ),
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.menuSectionPrincipalLeadership,
          subtitle: l.menuSubNotifications,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.orange,
          onTap: () => c.push(NotificationsPaths.forRole(role)),
          keywords: 'thong bao phe duyet notifications',
        ),
    ];

    final personalHrItems = _personalHrItems(c, role, groupLabel: l.menuSectionPersonalHr);

    return [
      if (leadershipItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionPrincipalLeadership,
          icon: Icons.domain_verification_rounded,
          imageAsset: _K.moduleAnalytics,
          accentColor: AppPalette.brandGreen,
          items: leadershipItems,
        ),
      if (personalHrItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionPersonalHr,
          icon: Icons.badge_rounded,
          imageAsset: _K.moduleTimekeeping,
          accentColor: AppPalette.macawBlue,
          items: personalHrItems,
        ),
    ];
  }

  /// 2 nhóm công việc cho Kế toán, Bếp, Nhân sự, Bảo vệ và Nhân viên hỗ trợ:
  /// 1. Phối hợp nhà trường (Nhiệm vụ được giao [ẩn ở Bếp vì đã có tab đáy], Thông báo nội bộ, Thông báo)
  /// 2. Chấm công & chế độ cá nhân
  static List<FacebookShortcutSection> staffSections(BuildContext c, UserRole role, {AuthUser? user}) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);

    final coordinationItems = <FacebookMenuShortcut>[
      if (role != UserRole.chef && has(TenantModules.reports))
        _entry(
          title: l.menuShortcutPrincipalTasks,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubAssignedTasks,
          icon: Icons.assignment_turned_in_rounded,
          imageAsset: _K.moduleTasks,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(StaffTasksPaths.forRole(role)),
          keywords: 'nhiem vu giao viec ban giam hieu tasks',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsInternalNotices,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubInternalNotices,
          icon: Icons.announcement_rounded,
          imageAsset: _K.moduleInternalNews,
          accentColor: AppPalette.purple,
          onTap: () => c.push(_TK.internalNoticesFor(role)),
          keywords: 'thong bao noi bo van ban internal notices',
        ),
      if (has(TenantModules.notifications))
        _entry(
          title: l.settingsNotifications,
          group: l.menuSectionSchoolCoordination,
          subtitle: l.menuSubNotifications,
          icon: Icons.notifications_rounded,
          imageAsset: _K.moduleNotifications,
          accentColor: AppPalette.orange,
          onTap: () => c.push(NotificationsPaths.forRole(role)),
          keywords: 'thong bao canh bao notifications',
        ),
    ];

    final personalHrItems = _personalHrItems(c, role, groupLabel: l.menuSectionPersonalHr);

    return [
      if (coordinationItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionSchoolCoordination,
          icon: Icons.campaign_rounded,
          imageAsset: _K.moduleAnnouncements,
          accentColor: AppPalette.macawBlue,
          items: coordinationItems,
        ),
      if (personalHrItems.isNotEmpty)
        FacebookShortcutSection(
          title: l.menuSectionPersonalHr,
          icon: Icons.badge_rounded,
          imageAsset: _K.moduleTimekeeping,
          accentColor: AppPalette.brandGreen,
          items: personalHrItems,
        ),
    ];
  }

  static List<FacebookMenuShortcut> _personalHrItems(
    BuildContext c,
    UserRole role, {
    required String groupLabel,
    String? timekeepingTitle,
    String? leaveTitle,
  }) {
    final l = c.l10n;
    bool has(String m) => isTenantModuleEnabled(c, m);

    return [
      if (has(TenantModules.timekeeping))
        _entry(
          title: timekeepingTitle ?? l.settingsTimekeeping,
          group: groupLabel,
          subtitle: l.menuSubTimekeeping,
          icon: Icons.fingerprint_rounded,
          imageAsset: _K.moduleTimekeeping,
          accentColor: AppPalette.brandGreen,
          onTap: () => c.push(_TK.timekeepingFor(role)),
          keywords: 'cham cong bu cong giai trinh timekeeping',
        ),
      if (has(TenantModules.hr))
        _entry(
          title: l.settingsSchedule,
          group: groupLabel,
          subtitle: l.menuSubSchedule,
          icon: Icons.calendar_month_rounded,
          imageAsset: _K.moduleCalendar,
          accentColor: AppPalette.macawBlue,
          onTap: () => c.push(_TK.scheduleFor(role)),
          keywords: 'lich lam viec phan cong ca truc schedule',
        ),
      if (isAnyTenantModuleEnabled(c, TenantModules.hrInternalAnyOf))
        _entry(
          title: l.settingsTimesheets,
          group: groupLabel,
          subtitle: l.menuSubTimesheets,
          icon: Icons.fact_check_rounded,
          imageAsset: _K.moduleTimesheets,
          accentColor: AppPalette.actionStrong,
          onTap: () => c.push(_TK.timesheetsFor(role)),
          keywords: 'bang cong doi soat timesheet',
        ),
      if (has(TenantModules.hr) && role.canSubmitStaffLeave)
        _entry(
          title: leaveTitle ?? l.settingsStaffLeave,
          group: groupLabel,
          subtitle: l.menuSubStaffLeave,
          icon: Icons.event_busy_rounded,
          imageAsset: _K.moduleStaffLeave,
          accentColor: AppPalette.cardinalRed,
          onTap: () => c.push(_PR.staffLeaveFor(role)),
          keywords: 'xin nghi ca nhan don nghi phep staff leave',
        ),
      if (has(TenantModules.hr))
        _entry(
          title: l.settingsPayroll,
          group: groupLabel,
          subtitle: l.menuSubPayroll,
          icon: Icons.payments_rounded,
          imageAsset: _K.modulePayroll,
          accentColor: AppPalette.beeDepth,
          onTap: () => c.push(_PR.payrollFor(role)),
          keywords: 'phieu luong thu nhap payroll',
        ),
    ];
  }

  static List<FacebookMenuShortcut> _visibleShellTabShortcuts(
    BuildContext c,
    UserRole role, {
    AuthUser? user,
    Tenant? tenant,
  }) {
    final l = c.l10n;
    final visibleDests = RoleNavRegistry.visibleDestinations(
      role: role,
      user: user,
      tenant: tenant,
      chatEnabled: isBuildChatEnabled(),
    );
    return [
      for (final dest in visibleDests)
        if (!dest.isMenuFallback)
          FacebookMenuShortcut(
            title: dest.labelBuilder(l),
            group: l.menuGroupOverview,
            subtitle: _shellTabSubtitle(c, dest.path),
            icon: dest.selectedIcon,
            imageAsset: _shellTabImageAsset(dest.path),
            accentColor: AppPalette.macawBlue,
            onTap: () => c.go(dest.path),
            keywords: _shellTabKeywords(dest.path),
          ),
    ];
  }

  static String _shellTabImageAsset(String path) {
    if (path == AppPaths.parentCare || path == AppPaths.teacherCare) return _K.moduleCareHistory;
    if (path == AppPaths.parentPickup || path == AppPaths.guardGate) return _K.modulePickup;
    if (path == AppPaths.parentMessages || path == AppPaths.teacherMessages) return _K.moduleMessages;
    if (path == AppPaths.teacherClass || path == AppPaths.principalOperations || path == AppPaths.hrStaffing) {
      return _K.moduleSchool;
    }
    if (path == AppPaths.principalApprovals) return _K.moduleAttendance;
    if (path == AppPaths.principalReports || path == AppPaths.accountantCashbook) return _K.moduleAnalytics;
    if (path == AppPaths.accountantTuition) return _K.moduleFees;
    if (path == AppPaths.accountantExpenses || path == AppPaths.hrPayroll) return _K.modulePayroll;
    if (path == AppPaths.chefHome || path == AppPaths.chefMenus) return _K.moduleMeal;
    if (path == AppPaths.chefInventory) return _K.moduleHealth;
    if (path == AppPaths.chefTasks) return _K.moduleTasks;
    if (path == AppPaths.hrHome) return _K.moduleProfile;
    if (path == AppPaths.hrAttendance) return _K.moduleTimekeeping;
    if (path == AppPaths.guardHome || path == AppPaths.guardLogs) return _K.moduleGateSecurity;
    if (path == AppPaths.guardSafety) return _K.moduleAllergyAlert;
    return _K.moduleHome;
  }

  static String _shellTabSubtitle(BuildContext c, String path) {
    final l = c.l10n;
    if (path == AppPaths.parentCare) return l.menuSubCareBook;
    if (path == AppPaths.parentPickup) return l.menuSubParentPickup;
    if (path == AppPaths.parentMessages || path == AppPaths.teacherMessages) return l.menuSubMessages;
    return l.menuSubTabDestination;
  }

  static String _shellTabKeywords(String path) {
    if (path == AppPaths.parentCare) return 'so be nhat ky cham soc daily care book';
    if (path == AppPaths.parentPickup) return 'don tre nguoi don ho lich don otp pickup';
    if (path == AppPaths.parentMessages || path == AppPaths.teacherMessages) return 'tin nhan trao doi chat messages';
    if (path == AppPaths.teacherClass) return 'lop hoc hoc sinh danh sach lop class students';
    if (path == AppPaths.teacherCare) return 'cham soc so cham soc lop daily care';
    return 'tab chinh dieu huong';
  }

  static List<FacebookMenuShortcut> _accountSearchShortcuts(BuildContext c, UserRole role) {
    final l = c.l10n;
    return [
      _entry(
        title: l.settingsPersonalProfile,
        group: l.settingsSectionAccountSecurity,
        subtitle: l.settingsViewPersonalProfile,
        icon: Icons.account_circle_outlined,
        imageAsset: _K.moduleProfile,
        accentColor: AppPalette.macawBlue,
        onTap: () => c.push(AppPaths.personalProfile),
        keywords: 'ho so ca nhan personal profile',
      ),
      _entry(
        title: l.passwordTitle,
        group: l.settingsSectionAccountSecurity,
        subtitle: l.settingsSectionAccountSecurity,
        icon: Icons.key_outlined,
        imageAsset: _K.moduleSettings,
        accentColor: AppPalette.actionStrong,
        onTap: () => c.push(AppPaths.changePassword),
        keywords: 'mat khau doi mat khau password',
      ),
      _entry(
        title: l.settingsPrivacy,
        group: l.settingsSectionSupportLegal,
        subtitle: l.settingsSectionSupportLegal,
        icon: Icons.privacy_tip_outlined,
        imageAsset: _K.modulePrivacyLegal,
        accentColor: AppPalette.brandGreen,
        onTap: () => c.push(SettingsPaths.privacyFor(role)),
        keywords: 'quyen rieng tu bao mat phap ly privacy',
      ),
      _entry(
        title: l.settingsTerms,
        group: l.settingsSectionSupportLegal,
        subtitle: l.settingsSectionSupportLegal,
        icon: Icons.gavel_outlined,
        imageAsset: _K.stickerBook,
        accentColor: AppPalette.purple,
        onTap: () => c.push(SettingsPaths.termsFor(role)),
        keywords: 'dieu khoan su dung phap ly terms',
      ),
    ];
  }
}

/// Khối hiển thị các nhóm công việc theo vai trò (áp dụng đồng nhất cho cả 7 vai trò + chế độ tìm kiếm tức thời).
class FacebookAllShortcutsView extends StatelessWidget {
  const FacebookAllShortcutsView({
    super.key,
    required this.role,
    this.user,
    this.tenant,
    this.query = '',
    this.initialVisibleCount = 20,
    this.showAll = true,
    this.onToggleShowAll,
    this.collapseTeacherPersonalHr = false,
    this.personalHrExpanded = false,
    this.onTogglePersonalHr,
    this.extraSearchShortcuts = const [],
  });

  final UserRole role;
  final AuthUser? user;
  final Tenant? tenant;
  final String query;
  final int initialVisibleCount;
  final bool showAll;
  final VoidCallback? onToggleShowAll;
  final bool collapseTeacherPersonalHr;
  final bool personalHrExpanded;
  final VoidCallback? onTogglePersonalHr;
  final List<FacebookMenuShortcut> extraSearchShortcuts;

  static List<FacebookShortcutSection> _sliceSections(List<FacebookShortcutSection> sections, int limit) {
    final result = <FacebookShortcutSection>[];
    var remaining = limit;
    for (final section in sections) {
      if (remaining <= 0) break;
      final taken = section.items.take(remaining).toList(growable: false);
      if (taken.isNotEmpty) {
        result.add(
          FacebookShortcutSection(
            title: section.title,
            icon: section.icon,
            imageAsset: section.imageAsset,
            accentColor: section.accentColor,
            items: taken,
          ),
        );
        remaining -= taken.length;
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      final sections = FacebookAllShortcutsCatalog.sectionsForRole(context, role, user: user);
      if (sections.isEmpty) return const SizedBox.shrink();
      final totalCount = sections.fold<int>(0, (sum, s) => sum + s.items.length);
      final isExpanded = showAll || totalCount <= initialVisibleCount;
      final visibleSections = isExpanded ? sections : _sliceSections(sections, initialVisibleCount);
      final hiddenCount = isExpanded ? 0 : (totalCount - initialVisibleCount);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final section in visibleSections)
            if (collapseTeacherPersonalHr &&
                onTogglePersonalHr != null &&
                role == UserRole.teacher &&
                section.title == l10n.menuSectionPersonalHr) ...[
              const SizedBox(height: AppSpacing.md),
              FacebookExpandableSection(
                icon: section.icon,
                imageAsset: section.imageAsset,
                title: section.title,
                expanded: personalHrExpanded,
                onToggle: onTogglePersonalHr!,
                child: FacebookShortcutCardGrid(items: section.items, showAll: true),
              ),
            ] else ...[
              FacebookWorkSectionHeader(
                title: section.title,
                icon: section.icon,
                imageAsset: section.imageAsset,
                accentColor: section.accentColor,
                count: section.items.length,
              ),
              FacebookShortcutCardGrid(items: section.items, showAll: true),
            ],
          if (onToggleShowAll != null && totalCount > initialVisibleCount) ...[
            const SizedBox(height: AppSpacing.xs),
            FacebookMoreButton(expanded: isExpanded, hiddenCount: hiddenCount, onTap: onToggleShowAll!),
          ],
        ],
      );
    }

    final baseCandidates = FacebookAllShortcutsCatalog.searchShortcuts(context, role, user: user, tenant: tenant);
    final seenTitles = <String>{for (final item in baseCandidates) item.title};
    final candidates = <FacebookMenuShortcut>[
      ...baseCandidates,
      for (final item in extraSearchShortcuts)
        if (seenTitles.add(item.title)) item,
    ];
    final filtered = candidates.where((item) => item.matchesQuery(normalizedQuery)).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.settingsMenuSearchResults(filtered.length), topPadding: AppSpacing.sm),
        if (filtered.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              l10n.settingsMenuSearchEmpty(query),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          )
        else
          FacebookShortcutCardGrid(items: filtered, showAll: true),
      ],
    );
  }
}
