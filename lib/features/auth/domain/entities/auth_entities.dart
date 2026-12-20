import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Vai trò được ứng dụng mobile hỗ trợ.
///
/// SECURITY: Vai trò luôn lấy từ server (`/auth/login`, `/auth/me`), không bao
/// giờ từ lựa chọn trên UI. Vai trò `admin` (Admin riêng của trường) và
/// `superadmin` luôn bị ánh xạ sang [UserRole.unsupported] theo chính sách.
enum UserRole {
  parent,
  teacher,
  principal,
  chef,
  accountant,
  hr,
  guard,
  unsupported;

  static UserRole fromApi(String? value) => switch (value) {
    'parent' => UserRole.parent,
    'teacher' => UserRole.teacher,
    'principal' => UserRole.principal,
    'chef' => UserRole.chef,
    'accountant' => UserRole.accountant,
    'hr' => UserRole.hr,
    'guard' => UserRole.guard,
    _ => UserRole.unsupported,
  };

  /// Mọi nhân sự nội bộ trường được hỗ trợ trên mobile (trừ phụ huynh & không hỗ trợ).
  bool get isInternalStaff => this != UserRole.parent && this != UserRole.unsupported;

  /// Backend `schoolChatRoutes.js` chỉ cho phép `parent` và `teacher` truy cập `/chat/*`.
  bool get canUseChat => this == UserRole.parent || this == UserRole.teacher;

  /// Các vai trò được gọi `GET /classrooms` mà không bị 403 (`chef`/`accountant`/`guard` có endpoint riêng).
  bool get canReadAllClassrooms => this == UserRole.teacher || this == UserRole.principal || this == UserRole.hr;

  /// Backend `schoolTimekeepingRoutes.js` cho phép toàn bộ nhân sự nội bộ (kể cả `guard`) gửi đơn bổ sung công.
  bool get canSubmitTimekeepingCorrection => isInternalStaff;

  /// Backend `hrController.js` chặn `principal` tự tạo đơn xin nghỉ nhân sự (`POST /hr/leave-requests`).
  bool get canSubmitStaffLeave => isInternalStaff && this != UserRole.principal;

  /// Nhãn mặc định theo ngôn ngữ hiện tại khi hồ sơ nhân sự chưa có chức danh cụ thể.
  String get defaultRoleLabel => switch (this) {
    UserRole.parent => PureL10n.pAuthRoleParent(),
    UserRole.teacher => PureL10n.pAuthRoleTeacher(),
    UserRole.principal => PureL10n.pAuthRolePrincipal(),
    UserRole.chef => PureL10n.pAuthRoleChef(),
    UserRole.accountant => PureL10n.pAuthRoleAccountant(),
    UserRole.hr => PureL10n.pAuthRoleHr(),
    UserRole.guard => PureL10n.pAuthRoleGuard(),
    UserRole.unsupported => PureL10n.pAuthRoleUnsupported(),
  };
}

/// Người dùng đã xác thực.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.username,
    required this.role,
    required this.rawRole,
    required this.fullName,
    this.phone = '',
    this.email = '',
    List<String>? linkedStudentIds,
    this.campus = '',
    this.campusCode = '',
    this.campusScope = '',
    this.employeeCode = '',
    this.position = '',
    this.departmentName = '',
    this.mustChangePassword = false,
  }) : linkedStudentIds = linkedStudentIds ?? const [],
       linkedStudentIdsProvided = linkedStudentIds != null;

  final String id;
  final String username;
  final UserRole role;

  /// Vai trò gốc từ server (để thông báo vai trò không được hỗ trợ).
  final String rawRole;
  final String fullName;
  final String phone;
  final String email;

  /// Danh sách ID con do phiên xác thực cung cấp; backend vẫn kiểm quyền từng request.
  final List<String> linkedStudentIds;

  /// Phân biệt danh sách rỗng được server xác nhận với metadata bị thiếu/không hợp lệ.
  /// Khi chưa có metadata hợp lệ, phải xác minh scope qua danh sách học sinh.
  final bool linkedStudentIdsProvided;
  final String campus;
  final String campusCode;
  final String campusScope;
  final String employeeCode;
  final String position;
  final String departmentName;
  final bool mustChangePassword;

  String get displayName => fullName.isNotEmpty ? fullName : username;

  static const Set<String> _nonSecuritySupportPositions = {'nurse', 'cleaner', 'maintenance', 'driver'};
  static const Set<String> _generalSupervisorPositions = {'head_teacher', 'general_supervisor', 'youth_leader'};

  /// Phó Hiệu trưởng: backend giới hạn chế độ `vice_principal` (không duyệt tài chính/lương/chi vận hành, duyệt mua sắm cấp 1).
  bool get isVicePrincipal => role == UserRole.principal && position == 'vice_principal';

  /// Tổ trưởng chuyên môn / Tổng phụ trách (`isGeneralSupervisor` trên nhánh Khoa).
  bool get isGeneralSupervisor => role == UserRole.teacher && _generalSupervisorPositions.contains(position);

  /// Phụ bếp: tập trung suất ăn và theo dõi thực đơn/dị ứng trong ngày.
  bool get isKitchenHelper => role == UserRole.chef && position == 'kitchen_helper';

  /// Nhân viên hỗ trợ không trực cổng (`nurse`, `cleaner`, `maintenance`, `driver`) dùng role `guard`.
  bool get isNonSecuritySupportStaff => role == UserRole.guard && _nonSecuritySupportPositions.contains(position);

  AuthUser copyWith({String? fullName, String? phone, String? email, bool? mustChangePassword}) => AuthUser(
    id: id,
    username: username,
    role: role,
    rawRole: rawRole,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    linkedStudentIds: linkedStudentIdsProvided ? linkedStudentIds : null,
    campus: campus,
    campusCode: campusCode,
    campusScope: campusScope,
    employeeCode: employeeCode,
    position: position,
    departmentName: departmentName,
    mustChangePassword: mustChangePassword ?? this.mustChangePassword,
  );

  @override
  List<Object?> get props => [
    id,
    username,
    role,
    rawRole,
    fullName,
    phone,
    email,
    linkedStudentIds,
    linkedStudentIdsProvided,
    campus,
    campusCode,
    campusScope,
    employeeCode,
    position,
    departmentName,
    mustChangePassword,
  ];
}

/// Trường (tenant) của phiên đăng nhập.
class Tenant extends Equatable {
  const Tenant({
    required this.id,
    required this.code,
    required this.name,
    required this.status,
    this.enabledModules = const [],
    this.moduleGateConfigured = false,
    this.campuses = const [],
  });

  final String id;
  final String code;
  final String name;
  final String status;
  final List<String> enabledModules;
  final bool moduleGateConfigured;
  final List<String> campuses;

  /// Module có được bật cho trường không. Khi trường chưa cấu hình gate thì
  /// backend cho phép mọi module (đối chiếu `schoolAuthMiddleware.js:229`).
  bool isModuleEnabled(String key) => !moduleGateConfigured || enabledModules.contains(key);

  /// Khớp quy tắc `{ anyOf: [...] }` của `schoolAuthMiddleware.js:50-58`.
  bool isAnyModuleEnabled(Iterable<String> keys) => !moduleGateConfigured || keys.any(enabledModules.contains);

  @override
  List<Object?> get props => [id, code, name, status, enabledModules, moduleGateConfigured, campuses];
}

/// Phiên đăng nhập trong bộ nhớ (không chứa token).
class AuthSession extends Equatable {
  const AuthSession({required this.user, required this.tenant});

  final AuthUser user;
  final Tenant tenant;

  @override
  List<Object?> get props => [user, tenant];
}

/// Thông tin đăng nhập do người dùng nhập. Không bao giờ được lưu trữ.
class LoginCredentials extends Equatable {
  const LoginCredentials({required this.username, required this.password, this.schoolCode});

  final String username;
  final String password;
  final String? schoolCode;

  @override
  List<Object?> get props => [username, schoolCode];
}

/// Trạng thái thu hồi phiên trên máy chủ khi đăng xuất (HN-R02).
enum RemoteRevocationStatus {
  /// Không cần gọi máy chủ (ví dụ phiên đã bị thu hồi hoặc xóa cục bộ thuần).
  notRequested,

  /// Máy chủ xác nhận đã thu hồi phiên (hoặc toàn bộ thiết bị nếu `allDevices`).
  confirmed,

  /// Chưa xác định được kết quả phía máy chủ (mất mạng hoặc quá thời gian chờ).
  unconfirmed,

  /// Máy chủ báo lỗi khi xử lý thu hồi phiên.
  failed,
}

/// Kết quả trung thực của thao tác đăng xuất cục bộ và thu hồi phiên từ xa.
final class LogoutOutcome extends Equatable {
  const LogoutOutcome({
    required this.localSessionCleared,
    required this.remoteRevocation,
    this.allDevices = false,
    this.failure,
  });

  final bool localSessionCleared;
  final RemoteRevocationStatus remoteRevocation;
  final bool allDevices;
  final Failure? failure;

  bool get isFullyConfirmed => localSessionCleared && remoteRevocation == RemoteRevocationStatus.confirmed;

  @override
  List<Object?> get props => [localSessionCleared, remoteRevocation, allDevices, failure];
}
