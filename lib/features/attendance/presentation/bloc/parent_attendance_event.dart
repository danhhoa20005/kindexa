part of 'parent_attendance_bloc.dart';

sealed class ParentAttendanceEvent extends Equatable {
  const ParentAttendanceEvent();

  @override
  List<Object?> get props => [];
}

/// Mở màn hoặc đổi con đang chọn (tùy chọn `rollingDays` cho chế độ 30 ngày gần nhất).
final class ParentAttendanceStarted extends ParentAttendanceEvent {
  const ParentAttendanceStarted(this.studentId, {this.rollingDays});

  final String studentId;
  final int? rollingDays;

  @override
  List<Object?> get props => [studentId, rollingDays];
}

/// Đổi tháng xem (chỉ dùng năm + tháng).
final class ParentAttendanceMonthChanged extends ParentAttendanceEvent {
  const ParentAttendanceMonthChanged(this.month);

  final DateTime month;

  @override
  List<Object?> get props => [month];
}

final class ParentAttendanceRefreshed extends ParentAttendanceEvent {
  const ParentAttendanceRefreshed();
}

final class ParentAttendanceCleared extends ParentAttendanceEvent {
  const ParentAttendanceCleared();
}
