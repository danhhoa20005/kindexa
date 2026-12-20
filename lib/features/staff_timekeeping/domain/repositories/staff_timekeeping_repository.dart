import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/staff_timekeeping_entities.dart';

/// Hợp đồng truy xuất chấm công, đơn điều chỉnh, lịch phân công, bảng công tháng và thông báo nội bộ.
abstract interface class StaffTimekeepingRepository {
  Future<Result<MyTimekeepingData>> getMyTimekeeping({Cancellation? cancellation});

  Future<Result<TimekeepingCorrection>> submitCorrection(CorrectionRequestInput input, {Cancellation? cancellation});

  Future<Result<List<AttendanceAdjustmentItem>>> getAdjustments({int limit = 50, Cancellation? cancellation});

  Future<Result<AttendanceAdjustmentItem>> createAdjustmentDraft({
    required String workDate,
    required String adjustmentType,
    required String requestedTime,
    int requestedDayOffset = 0,
    required String reason,
    Cancellation? cancellation,
  });

  Future<Result<AttendanceAdjustmentItem>> updateAdjustment(
    String id, {
    required int version,
    String? workDate,
    String? adjustmentType,
    String? requestedTime,
    int? requestedDayOffset,
    String? reason,
    Cancellation? cancellation,
  });

  Future<Result<AttendanceAdjustmentItem>> submitAdjustment(
    String id, {
    required int version,
    Cancellation? cancellation,
  });

  Future<Result<AttendanceAdjustmentItem>> cancelAdjustment(
    String id, {
    required int version,
    String cancelReason = '',
    Cancellation? cancellation,
  });

  Future<Result<MyStaffingData>> getMyStaffing({String? date, Cancellation? cancellation});

  Future<Result<TimesheetPage>> getMyTimesheets({int page = 1, Cancellation? cancellation});

  Future<Result<PersonalMonthlyTimesheetSummary?>> getMyTimesheetCalendar({
    int? month,
    int? year,
    Cancellation? cancellation,
  });

  Future<Result<MonthlyTimesheet>> respondTimesheet({
    required String id,
    required String status,
    required String note,
    required int version,
    Cancellation? cancellation,
  });

  Future<Result<InternalNoticesPage>> getMyInternalNotices({int page = 1, Cancellation? cancellation});
}

extension StaffTimekeepingRepositoryX on StaffTimekeepingRepository {
  Future<Result<InternalNoticesPage>> getMyInternalAnnouncements({int page = 1, Cancellation? cancellation}) =>
      getMyInternalNotices(page: page, cancellation: cancellation);
}
