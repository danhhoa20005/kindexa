part of 'my_timesheets_bloc.dart';

/// Sự kiện tải và phản hồi bảng công tháng (`/hr/internal/my-timesheets`).
sealed class MyTimesheetsEvent extends Equatable {
  const MyTimesheetsEvent();

  @override
  List<Object?> get props => [];
}

final class MyTimesheetsLoaded extends MyTimesheetsEvent {
  const MyTimesheetsLoaded();
}

final class MyTimesheetsRefreshed extends MyTimesheetsEvent {
  const MyTimesheetsRefreshed();
}

final class MyTimesheetsLoadMore extends MyTimesheetsEvent {
  const MyTimesheetsLoadMore();
}

final class TimesheetResponded extends MyTimesheetsEvent {
  const TimesheetResponded({required this.id, required this.status, required this.note, required this.version});

  final String id;

  /// `confirmed` hoặc `disputed`.
  final String status;
  final String note;
  final int version;

  @override
  List<Object?> get props => [id, status, note, version];
}

final class MyTimesheetCalendarLoaded extends MyTimesheetsEvent {
  const MyTimesheetCalendarLoaded({this.month, this.year});

  final int? month;
  final int? year;

  @override
  List<Object?> get props => [month, year];
}
