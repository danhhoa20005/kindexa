part of 'profile_request_form_bloc.dart';

/// Trạng thái màn tạo yêu cầu cập nhật hồ sơ (tải baseline + gửi diff).
final class ProfileRequestFormState extends Equatable {
  const ProfileRequestFormState({
    this.prefillStatus = LoadStatus.initial,
    this.studentId,
    this.baseline,
    this.prefillFailure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.pendingChanges,
  });

  final LoadStatus prefillStatus;
  final String? studentId;
  final StudentDetail? baseline;
  final Failure? prefillFailure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Map<String, Object?>? pendingChanges;

  static bool isUnknownWriteFailure(Failure? failure) =>
      failure is TimeoutFailure || failure is NetworkFailure || failure is MalformedResponseFailure;

  bool get hasUnknownWrite => submitStatus == SubmitStatus.failure && isUnknownWriteFailure(submitFailure);

  ProfileRequestFormState copyWith({
    LoadStatus? prefillStatus,
    String? studentId,
    StudentDetail? baseline,
    bool clearBaseline = false,
    Failure? prefillFailure,
    bool clearPrefillFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Map<String, Object?>? pendingChanges,
    bool clearPendingChanges = false,
  }) {
    return ProfileRequestFormState(
      prefillStatus: prefillStatus ?? this.prefillStatus,
      studentId: studentId ?? this.studentId,
      baseline: clearBaseline ? null : (baseline ?? this.baseline),
      prefillFailure: clearPrefillFailure ? null : (prefillFailure ?? this.prefillFailure),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      pendingChanges: clearPendingChanges ? null : (pendingChanges ?? this.pendingChanges),
    );
  }

  @override
  List<Object?> get props => [
    prefillStatus,
    studentId,
    baseline,
    prefillFailure,
    submitStatus,
    submitFailure,
    pendingChanges,
  ];
}
