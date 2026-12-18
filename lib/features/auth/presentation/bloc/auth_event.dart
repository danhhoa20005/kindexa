part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Ứng dụng khởi động: khôi phục phiên từ secure storage.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Người dùng gửi form đăng nhập.
final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.username, required this.password, this.schoolCode});

  final String username;
  final String password;
  final String? schoolCode;

  @override
  List<Object?> get props => [username, schoolCode];
}

/// Kiểm tra lại phiên với `GET /auth/me` khi ứng dụng quay lại từ nền.
final class AuthSessionRevalidated extends AuthEvent {
  const AuthSessionRevalidated();
}

/// Đối soát `/auth/me` sau khi lệnh đổi mật khẩu rơi vào trạng thái chưa rõ kết quả (`unknownWrite`).
final class AuthPasswordReconcileRequested extends AuthEvent {
  const AuthPasswordReconcileRequested();
}

/// Nhóm sự kiện kết thúc phiên — xử lý tuần tự trong cùng một bucket để
/// logout thủ công và 401/403 thu hồi phiên không đua nhau.
sealed class AuthSessionEndEvent extends AuthEvent {
  const AuthSessionEndEvent();
}

/// Server báo phiên hết hạn/bị thu hồi (401 hoặc 403 khóa/thu hồi tenant).
final class AuthSessionExpired extends AuthSessionEndEvent {
  const AuthSessionExpired(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Người dùng chủ động đăng xuất (`allDevices: true` thu hồi mọi thiết bị).
final class AuthLogoutRequested extends AuthSessionEndEvent {
  const AuthLogoutRequested({this.allDevices = false});

  final bool allDevices;

  @override
  List<Object?> get props => [allDevices];
}

/// Mật khẩu vừa đổi thành công: backend tăng authVersion nên phải đăng nhập lại.
final class AuthPasswordChanged extends AuthSessionEndEvent {
  const AuthPasswordChanged();
}

/// Người dùng chọn đăng nhập tài khoản khác từ màn hình lỗi khôi phục phiên.
final class AuthSwitchAccountRequested extends AuthSessionEndEvent {
  const AuthSwitchAccountRequested();
}

/// Người dùng tắt ô mã trường / thông báo lỗi đã xem.
final class AuthMessageDismissed extends AuthEvent {
  const AuthMessageDismissed();
}

/// Người dùng sửa sang tài khoản đăng nhập khác: thu lại ô mã trường để hệ thống tự dò lại từ đầu.
final class AuthSchoolCodeRequirementReset extends AuthEvent {
  const AuthSchoolCodeRequirementReset();
}

/// Đồng bộ nhanh tên/liên hệ vào phiên sau khi người dùng cập nhật `PUT /auth/me/profile`.
///
/// SECURITY (HN-R03): Gắn [userId]/[tenantId] của phiên mở màn chỉnh sửa để bản
/// cập nhật đến trễ sau khi đổi tài khoản bị loại bỏ thay vì ghi đè chéo.
final class AuthUserProfileSynced extends AuthEvent {
  const AuthUserProfileSynced({required this.fullName, this.phone, this.email, this.userId, this.tenantId});

  final String fullName;
  final String? phone;
  final String? email;
  final String? userId;
  final String? tenantId;

  @override
  List<Object?> get props => [fullName, phone, email, userId, tenantId];
}

/// Server phát `503 MAINTENANCE_MODE` trong phiên đang hoạt động.
final class AuthMaintenanceNotified extends AuthEvent {
  const AuthMaintenanceNotified(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Người dùng đóng tạm banner bảo trì sau khi đã xem.
final class AuthMaintenanceDismissed extends AuthEvent {
  const AuthMaintenanceDismissed();
}
