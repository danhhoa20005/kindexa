part of 'feedback_form_bloc.dart';

final class FeedbackFormState extends Equatable {
  const FeedbackFormState({this.status = SubmitStatus.idle, this.failure});

  final SubmitStatus status;
  final Failure? failure;

  bool get isSubmitting => status == SubmitStatus.submitting;

  /// Gửi đi nhưng chưa rõ server đã lưu hay chưa (timeout/mất mạng/phản hồi lỗi định dạng).
  bool get isUnknownWrite =>
      status == SubmitStatus.failure &&
      (failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure);

  @override
  List<Object?> get props => [status, failure];
}
