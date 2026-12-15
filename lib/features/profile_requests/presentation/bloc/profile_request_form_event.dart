part of 'profile_request_form_bloc.dart';

/// Sự kiện tải hồ sơ gốc để điền trước và gửi yêu cầu cập nhật hồ sơ mới.
sealed class ProfileRequestFormEvent extends Equatable {
  const ProfileRequestFormEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileRequestFormStarted extends ProfileRequestFormEvent {
  const ProfileRequestFormStarted(this.studentId);

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

final class ProfileRequestFormSubmitted extends ProfileRequestFormEvent {
  const ProfileRequestFormSubmitted({required this.studentId, required this.input});

  final String studentId;
  final ProfileChangeFormInput input;

  @override
  List<Object?> get props => [studentId, input];
}

final class ProfileRequestFormReconcileRequested extends ProfileRequestFormEvent {
  const ProfileRequestFormReconcileRequested(this.studentId, {this.input});

  final String studentId;
  final ProfileChangeFormInput? input;

  @override
  List<Object?> get props => [studentId, input];
}
