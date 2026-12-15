part of 'student_daily_report_bloc.dart';

final class StudentDailyReportState extends Equatable {
  const StudentDailyReportState({
    this.studentId,
    this.dateKey,
    this.status = LoadStatus.initial,
    this.existing,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.submitMessage,
  });

  final String? studentId;
  final String? dateKey;
  final LoadStatus status;
  final StudentDailyReport? existing;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? submitMessage;

  bool get hasUnknownWrite =>
      submitStatus == SubmitStatus.failure &&
      (submitFailure is TimeoutFailure || submitFailure is NetworkFailure || submitFailure is MalformedResponseFailure);

  StudentDailyReportState copyWith({
    LoadStatus? status,
    StudentDailyReport? Function()? existing,
    Failure? Function()? failure,
    SubmitStatus? submitStatus,
    Failure? Function()? submitFailure,
    String? Function()? submitMessage,
  }) {
    return StudentDailyReportState(
      studentId: studentId,
      dateKey: dateKey,
      status: status ?? this.status,
      existing: existing == null ? this.existing : existing(),
      failure: failure == null ? this.failure : failure(),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: submitFailure == null ? this.submitFailure : submitFailure(),
      submitMessage: submitMessage == null ? this.submitMessage : submitMessage(),
    );
  }

  @override
  List<Object?> get props => [
    studentId,
    dateKey,
    status,
    existing,
    failure,
    submitStatus,
    submitFailure,
    submitMessage,
  ];
}
