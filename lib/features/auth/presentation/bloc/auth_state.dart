part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Lý do đang ở trạng thái chưa đăng nhập (để hiển thị đúng ngữ cảnh).
enum SignedOutReason { none, loggedOut, sessionExpired, passwordChanged }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.loginStatus = SubmitStatus.idle,
    this.loginFailure,
    this.requiresSchoolCode = false,
    this.signedOutReason = SignedOutReason.none,
    this.sessionExpiredFailure,
    this.restoreFailure,
    this.maintenanceFailure,
    this.lastSchoolCode,
    this.isSigningOut = false,
    this.lastLogoutOutcome,
    this.passwordReconciledTick = 0,
  });

  final AuthStatus status;
  final AuthSession? session;
  final SubmitStatus loginStatus;
  final Failure? loginFailure;

  /// true sau khi server trả `SCHOOL_CODE_REQUIRED` — hiện ô nhập mã trường.
  final bool requiresSchoolCode;
  final SignedOutReason signedOutReason;

  /// Chi tiết lỗi server khi phiên bị thu hồi (401 hoặc 403 khóa trường).
  final Failure? sessionExpiredFailure;

  /// Lỗi khôi phục phiên không phải thu hồi phiên (mất mạng / 5xx / storage lỗi lúc mở app).
  final Failure? restoreFailure;

  /// Cảnh báo toàn cục khi server trả `503 MAINTENANCE_MODE` giữa phiên.
  final Failure? maintenanceFailure;

  /// Mã trường đăng nhập gần nhất (đọc từ DI lúc khởi tạo, không nhạy cảm).
  final String? lastSchoolCode;

  /// true khi đang thực hiện thu hồi phiên phía server + xóa bộ nhớ cục bộ (HN-R02).
  final bool isSigningOut;

  /// Kết quả trung thực của lần đăng xuất gần nhất để UI không khẳng định sai.
  final LogoutOutcome? lastLogoutOutcome;

  /// Tăng khi `/auth/me` xác nhận phiên vẫn hợp lệ (`200 OK`) trong luồng đối soát đổi mật khẩu.
  final int passwordReconciledTick;

  UserRole? get role => session?.user.role;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    SubmitStatus? loginStatus,
    Failure? loginFailure,
    bool clearLoginFailure = false,
    bool? requiresSchoolCode,
    SignedOutReason? signedOutReason,
    Failure? sessionExpiredFailure,
    bool clearSessionExpiredFailure = false,
    Failure? restoreFailure,
    bool clearRestoreFailure = false,
    Failure? maintenanceFailure,
    bool clearMaintenanceFailure = false,
    String? lastSchoolCode,
    bool? isSigningOut,
    LogoutOutcome? lastLogoutOutcome,
    bool clearLastLogoutOutcome = false,
    int? passwordReconciledTick,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      loginStatus: loginStatus ?? this.loginStatus,
      loginFailure: clearLoginFailure ? null : (loginFailure ?? this.loginFailure),
      requiresSchoolCode: requiresSchoolCode ?? this.requiresSchoolCode,
      signedOutReason: signedOutReason ?? this.signedOutReason,
      sessionExpiredFailure: clearSessionExpiredFailure ? null : (sessionExpiredFailure ?? this.sessionExpiredFailure),
      restoreFailure: clearRestoreFailure ? null : (restoreFailure ?? this.restoreFailure),
      maintenanceFailure: clearMaintenanceFailure ? null : (maintenanceFailure ?? this.maintenanceFailure),
      lastSchoolCode: lastSchoolCode ?? this.lastSchoolCode,
      isSigningOut: isSigningOut ?? this.isSigningOut,
      lastLogoutOutcome: clearLastLogoutOutcome ? null : (lastLogoutOutcome ?? this.lastLogoutOutcome),
      passwordReconciledTick: passwordReconciledTick ?? this.passwordReconciledTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    loginStatus,
    loginFailure,
    requiresSchoolCode,
    signedOutReason,
    sessionExpiredFailure,
    restoreFailure,
    maintenanceFailure,
    lastSchoolCode,
    isSigningOut,
    lastLogoutOutcome,
    passwordReconciledTick,
  ];
}
