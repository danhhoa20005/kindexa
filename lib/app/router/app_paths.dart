import '../../features/auth/domain/entities/auth_entities.dart';

/// Đường dẫn điều hướng cấp ứng dụng và mọi feature (tập trung một nguồn sự thật
/// để tránh chu trình import `*_routes.dart ↔ *_page.dart` và chuỗi đường dẫn rải rác).
abstract final class AppPaths {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const brandKit = '/brand-kit';
  static const login = '/login';
  static const privacy = '/privacy';
  static const terms = '/terms';
  static const support = '/support';
  static const unsupportedRole = '/unsupported';
  static const moduleUnavailable = '/module-unavailable';
  static const changePassword = '/account/password';
  static const personalProfile = '/account/profile';
  static const personalProfileEdit = '/account/profile/edit';

  static const parentPrefix = '/parent';
  static const teacherPrefix = '/teacher';
  static const principalPrefix = '/principal';
  static const chefPrefix = '/chef';
  static const accountantPrefix = '/accountant';
  static const hrPrefix = '/hr';
  static const guardPrefix = '/guard';

  static const List<UserRole> staffRoles = [
    UserRole.teacher,
    UserRole.principal,
    UserRole.chef,
    UserRole.accountant,
    UserRole.hr,
    UserRole.guard,
  ];

  static const List<UserRole> supportedRoles = [UserRole.parent, ...staffRoles];

  // ── Parent shell ────────────────────────────────────────────────────────────
  static const parentHome = '/parent/home';
  static const parentCare = '/parent/care';
  static const parentPickup = '/parent/pickup';
  static const parentMessages = '/parent/messages';
  static const parentAccount = '/parent/account';

  // ── Teacher shell ───────────────────────────────────────────────────────────
  static const teacherHome = '/teacher/home';
  static const teacherClass = '/teacher/class';
  static const teacherCare = '/teacher/care';
  static const teacherMessages = '/teacher/messages';
  static const teacherAccount = '/teacher/account';

  // ── Principal shell (Hiệu trưởng / Phó Hiệu trưởng) ─────────────────────────
  static const principalHome = '/principal/home';
  static const principalApprovals = '/principal/approvals';
  static const principalOperations = '/principal/operations';
  static const principalReports = '/principal/reports';
  static const principalAccount = '/principal/account';

  // ── Chef shell (Đầu bếp / Dinh dưỡng) ───────────────────────────────────────
  static const chefHome = '/chef/home';
  static const chefMenus = '/chef/menus';
  static const chefInventory = '/chef/inventory';
  static const chefTasks = '/chef/tasks';
  static const chefAccount = '/chef/account';

  // ── Accountant shell (Kế toán học phí) ──────────────────────────────────────
  static const accountantHome = '/accountant/home';
  static const accountantTuition = '/accountant/tuition';
  static const accountantExpenses = '/accountant/expenses';
  static const accountantCashbook = '/accountant/cashbook';
  static const accountantAccount = '/accountant/account';

  // ── HR shell (Nhân sự & Lương) ──────────────────────────────────────────────
  static const hrHome = '/hr/home';
  static const hrStaffing = '/hr/staffing';
  static const hrAttendance = '/hr/attendance';
  static const hrPayroll = '/hr/payroll';
  static const hrAccount = '/hr/account';

  // ── Guard shell (Bảo vệ cổng / Hỗ trợ) ─────────────────────────────────────
  static const guardHome = '/guard/home';
  static const guardGate = '/guard/gate';
  static const guardLogs = '/guard/logs';
  static const guardSafety = '/guard/safety';
  static const guardAccount = '/guard/account';

  static String prefixFor(UserRole role) => switch (role) {
    UserRole.parent => parentPrefix,
    UserRole.teacher => teacherPrefix,
    UserRole.principal => principalPrefix,
    UserRole.chef => chefPrefix,
    UserRole.accountant => accountantPrefix,
    UserRole.hr => hrPrefix,
    UserRole.guard => guardPrefix,
    UserRole.unsupported => unsupportedRole,
  };

  static String homeFor(UserRole role) => switch (role) {
    UserRole.parent => parentHome,
    UserRole.teacher => teacherHome,
    UserRole.principal => principalHome,
    UserRole.chef => chefHome,
    UserRole.accountant => accountantHome,
    UserRole.hr => hrHome,
    UserRole.guard => guardHome,
    UserRole.unsupported => unsupportedRole,
  };

  /// Ghép đường dẫn theo vai trò: `forRole(chef, '/notifications')` → `/chef/notifications`.
  static String forRole(UserRole role, String suffix) => '${prefixFor(role)}$suffix';
}

/// Đường dẫn của feature trò chuyện (chỉ Phụ huynh & Giáo viên).
abstract final class ChatPaths {
  static const parentContacts = '/parent/contacts';
  static const teacherContacts = '/teacher/contacts';
  static const parentThreadPattern = '/parent/messages/:conversationId';
  static const teacherThreadPattern = '/teacher/messages/:conversationId';

  static String contactsFor(UserRole role) => role == UserRole.teacher ? teacherContacts : parentContacts;
  static String parentThread(String conversationId) => '/parent/messages/$conversationId';
  static String teacherThread(String conversationId) => '/teacher/messages/$conversationId';
  static String threadFor(UserRole role, String conversationId) =>
      role == UserRole.teacher ? teacherThread(conversationId) : parentThread(conversationId);
}

/// Đường dẫn của feature thông báo lớp.
abstract final class AnnouncementsPaths {
  static const parentList = '/parent/announcements';
  static const teacherList = '/teacher/announcements';
  static const teacherNew = '/teacher/announcements/new';
  static const principalList = '/principal/announcements';
  static const principalNew = '/principal/announcements/new';

  static String forRole(UserRole role) => switch (role) {
    UserRole.teacher => teacherList,
    UserRole.principal => principalList,
    _ => parentList,
  };

  static String newForRole(UserRole role) => role == UserRole.principal ? principalNew : teacherNew;
}

/// Đường dẫn của feature `classrooms`.
abstract final class ClassroomsPaths {
  static const studentDetailPattern = '/teacher/students/:studentId';
  static String studentDetail(String studentId) => '/teacher/students/$studentId';
  static const teacherContacts = '/teacher/contacts';
  static const teacherAttendance = '/teacher/attendance';
  static const teacherPickups = '/teacher/pickups';
}

/// Đường dẫn của feature `attendance`.
abstract final class AttendancePaths {
  static const parent = '/parent/attendance';
  static const teacher = '/teacher/attendance';
  static const parentLeaveRequestNew = '/parent/leave-requests/new';
}

/// Đường dẫn của feature góp ý.
abstract final class FeedbackPaths {
  static const parentList = '/parent/feedback';
  static const parentNew = '/parent/feedback/new';
}

/// Đường dẫn của feature `profile_requests`.
abstract final class ProfileRequestsPaths {
  static const list = '/parent/profile-requests';
  static const create = '/parent/profile-requests/new';
}

/// Đường dẫn của feature đơn xin nghỉ học sinh.
abstract final class LeaveRequestsPaths {
  static const parentList = '/parent/leave-requests';
  static const parentNew = '/parent/leave-requests/new';
  static const teacherList = '/teacher/leave-requests';
}

/// Đường dẫn của feature `staff_payroll` (dùng chung cho mọi vai trò nhân sự).
///
/// NOTE: Với vai trò `hr`, `/hr/payroll` đã là tab shell "Lương & Nội bộ", nên
/// phiếu lương cá nhân của HR đặt tại `/hr/my-payroll` để tránh trùng route.
abstract final class StaffPayrollPaths {
  static const payroll = '/teacher/payroll';
  static const staffLeave = '/teacher/staff-leave';
  static const staffLeaveNew = '/teacher/staff-leave/new';

  static String payrollFor(UserRole role) =>
      role == UserRole.hr ? '/hr/my-payroll' : AppPaths.forRole(role, '/payroll');
  static String staffLeaveFor(UserRole role) => AppPaths.forRole(role, '/staff-leave');
  static String staffLeaveNewFor(UserRole role) => AppPaths.forRole(role, '/staff-leave/new');
}

/// Đường dẫn của feature `staff_timekeeping` (dùng chung cho mọi vai trò nhân sự).
abstract final class StaffTimekeepingPaths {
  static const timekeeping = '/teacher/timekeeping';
  static const schedule = '/teacher/schedule';
  static const timesheets = '/teacher/timesheets';
  static const internalNotices = '/teacher/internal-notices';

  static String timekeepingFor(UserRole role) => AppPaths.forRole(role, '/timekeeping');
  static String scheduleFor(UserRole role) => AppPaths.forRole(role, '/schedule');
  static String timesheetsFor(UserRole role) => AppPaths.forRole(role, '/timesheets');
  static String internalNoticesFor(UserRole role) => AppPaths.forRole(role, '/internal-notices');
}

/// Đường dẫn của feature nhiệm vụ giao việc từ Ban Giám hiệu (`staff_tasks`).
abstract final class StaffTasksPaths {
  static String forRole(UserRole role) => AppPaths.forRole(role, '/tasks');
}

/// Đường dẫn của feature học phí phụ huynh.
abstract final class TuitionPaths {
  static const parentList = '/parent/tuition';
  static const parentDetailPattern = '/parent/tuition/:invoiceId';
  static String parentDetail(String invoiceId) => '/parent/tuition/$invoiceId';
}

/// Đường dẫn của feature thông báo (dùng chung cho tất cả 7 vai trò).
abstract final class NotificationsPaths {
  static const parent = '/parent/notifications';
  static const teacher = '/teacher/notifications';

  static String forRole(UserRole role) => AppPaths.forRole(role, '/notifications');
}
