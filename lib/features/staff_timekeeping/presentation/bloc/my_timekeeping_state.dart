part of 'my_timekeeping_bloc.dart';

/// Trạng thái lịch sử chấm công và vòng đời đơn điều chỉnh / bù công của giáo viên.
final class MyTimekeepingState extends Equatable {
  const MyTimekeepingState({
    this.status = LoadStatus.initial,
    this.data = const MyTimekeepingData(),
    this.adjustments = const [],
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
  });

  final LoadStatus status;
  final MyTimekeepingData data;
  final List<AttendanceAdjustmentItem> adjustments;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;

  bool get hasUnknownWrite =>
      submitStatus == SubmitStatus.failure &&
      (submitFailure is TimeoutFailure || submitFailure is NetworkFailure || submitFailure is MalformedResponseFailure);

  List<AttendanceAdjustmentItem> get effectiveAdjustments => adjustments.isNotEmpty
      ? adjustments
      : data.corrections.map(AttendanceAdjustmentItem.fromCorrection).toList(growable: false);

  MyTimekeepingState copyWith({
    LoadStatus? status,
    MyTimekeepingData? data,
    List<AttendanceAdjustmentItem>? adjustments,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) {
    return MyTimekeepingState(
      status: status ?? this.status,
      data: data ?? this.data,
      adjustments: adjustments ?? this.adjustments,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    );
  }

  @override
  List<Object?> get props => [status, data, adjustments, failure, lastUpdated, submitStatus, submitFailure];
}
