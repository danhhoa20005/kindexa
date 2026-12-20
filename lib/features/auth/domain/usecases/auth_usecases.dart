import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../entities/auth_entities.dart';
import '../repositories/auth_repository.dart';

/// Đăng nhập với username/mật khẩu và mã trường tùy chọn.
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call(LoginCredentials credentials) {
    final username = credentials.username.trim();
    final schoolCode = credentials.schoolCode?.trim().toUpperCase();
    if (username.isEmpty || credentials.password.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'EMPTY_CREDENTIALS')));
    }
    return _repository.login(
      LoginCredentials(
        username: username,
        password: credentials.password,
        schoolCode: (schoolCode?.isEmpty ?? true) ? null : schoolCode,
      ),
    );
  }
}

/// Khôi phục phiên hoặc đăng xuất gọi trực tiếp [AuthRepository] từ `AuthBloc`.
/// Giữ lại các use case có luật kiểm tra đầu vào thật ([LoginUseCase], [ChangePasswordUseCase]).

/// Đổi mật khẩu theo ràng buộc backend: 8–72 ký tự, khác mật khẩu cũ.
class ChangePasswordUseCase {
  const ChangePasswordUseCase(this._repository);

  final AuthRepository _repository;

  static const minLength = 8;
  static const maxLength = 72;

  Future<Result<void>> call({required String currentPassword, required String newPassword}) {
    if (currentPassword.trim().isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CURRENT_REQUIRED')));
    }
    if (newPassword.trim().isEmpty || newPassword.length < minLength || newPassword.length > maxLength) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PASSWORD_LENGTH')));
    }
    if (newPassword == currentPassword) {
      return Future.value(const Result.failure(ValidationFailure(code: 'PASSWORD_SAME')));
    }
    return _repository.changePassword(currentPassword: currentPassword, newPassword: newPassword);
  }
}
