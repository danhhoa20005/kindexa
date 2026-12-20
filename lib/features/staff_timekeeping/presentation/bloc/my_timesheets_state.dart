part of 'my_timesheets_bloc.dart';

/// Trạng thái danh sách bảng công tháng và thao tác xác nhận/phản hồi.
final class MyTimesheetsState extends Equatable {
  const MyTimesheetsState({
    this.status = LoadStatus.initial,
    this.items = const [],
    this.calendarSummary,
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.lastUpdated,
    this.respondStatus = SubmitStatus.idle,
    this.respondingId,
    this.respondFailure,
  });

  final LoadStatus status;
  final List<MonthlyTimesheet> items;
  final PersonalMonthlyTimesheetSummary? calendarSummary;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus respondStatus;
  final String? respondingId;
  final Failure? respondFailure;

  bool get hasUnknownWrite =>
      respondStatus == SubmitStatus.failure &&
      (respondFailure is TimeoutFailure ||
          respondFailure is NetworkFailure ||
          respondFailure is MalformedResponseFailure);

  MyTimesheetsState copyWith({
    LoadStatus? status,
    List<MonthlyTimesheet>? items,
    PersonalMonthlyTimesheetSummary? calendarSummary,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? respondStatus,
    String? respondingId,
    bool clearRespondingId = false,
    Failure? respondFailure,
    bool clearRespondFailure = false,
  }) {
    return MyTimesheetsState(
      status: status ?? this.status,
      items: items ?? this.items,
      calendarSummary: calendarSummary ?? this.calendarSummary,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      respondStatus: respondStatus ?? this.respondStatus,
      respondingId: clearRespondingId ? null : (respondingId ?? this.respondingId),
      respondFailure: clearRespondFailure ? null : (respondFailure ?? this.respondFailure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    items,
    calendarSummary,
    page,
    hasMore,
    loadingMore,
    failure,
    lastUpdated,
    respondStatus,
    respondingId,
    respondFailure,
  ];
}
