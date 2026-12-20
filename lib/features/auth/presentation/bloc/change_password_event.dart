part of 'change_password_bloc.dart';

sealed class ChangePasswordEvent extends Equatable {
  const ChangePasswordEvent();

  @override
  List<Object?> get props => [];
}

final class ChangePasswordSubmitted extends ChangePasswordEvent {
  const ChangePasswordSubmitted({
    required this.currentPassword,
    required this.newPassword,
    required this.confirmPassword,
  });

  final String currentPassword;
  final String newPassword;
  final String confirmPassword;

  // SECURITY: không đưa mật khẩu vào props/toString để tránh lộ qua log BLoC.
  @override
  List<Object?> get props => [identityHashCode(this)];

  @override
  String toString() => 'ChangePasswordSubmitted(***)';
}

final class ChangePasswordUnknownCleared extends ChangePasswordEvent {
  const ChangePasswordUnknownCleared();
}

final class ChangePasswordErrorCleared extends ChangePasswordEvent {
  const ChangePasswordErrorCleared();
}
