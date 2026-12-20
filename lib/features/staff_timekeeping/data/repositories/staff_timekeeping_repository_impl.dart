import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../../domain/repositories/staff_timekeeping_repository.dart';
import '../mappers/staff_timekeeping_mapper.dart';

/// Triển khai [StaffTimekeepingRepository] cho nhóm màn hình công việc cá nhân nhân sự.
class StaffTimekeepingRepositoryImpl implements StaffTimekeepingRepository {
  const StaffTimekeepingRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<MyTimekeepingData>> getMyTimekeeping({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.myTimekeeping, cancellation: cancellation);
      return StaffTimekeepingMapper.myTimekeeping(requireDataMap(body));
    });
  }

  @override
  Future<Result<TimekeepingCorrection>> submitCorrection(CorrectionRequestInput input, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.timekeepingCorrections,
        body: {
          'workDate': input.workDate,
          'adjustmentType': input.adjustmentType,
          'requestedTime': input.requestedTime,
          'reason': input.reason.trim(),
        },
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.correction(requireDataMap(body));
    });
  }

  @override
  Future<Result<List<AttendanceAdjustmentItem>>> getAdjustments({int limit = 50, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.timekeepingAdjustments,
        query: {'limit': limit},
        cancellation: cancellation,
      );
      return requireDataList(body).map(StaffTimekeepingMapper.adjustment).toList(growable: false);
    });
  }

  @override
  Future<Result<AttendanceAdjustmentItem>> createAdjustmentDraft({
    required String workDate,
    required String adjustmentType,
    required String requestedTime,
    int requestedDayOffset = 0,
    required String reason,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.timekeepingAdjustments,
        body: {
          'workDate': workDate,
          'adjustmentType': adjustmentType,
          'requestedTime': requestedTime,
          'requestedDayOffset': requestedDayOffset,
          'reason': reason.trim(),
        },
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.adjustment(requireDataMap(body));
    });
  }

  @override
  Future<Result<AttendanceAdjustmentItem>> updateAdjustment(
    String id, {
    required int version,
    String? workDate,
    String? adjustmentType,
    String? requestedTime,
    int? requestedDayOffset,
    String? reason,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.timekeepingAdjustmentById(id),
        body: {
          'version': version,
          if (workDate != null && workDate.isNotEmpty) 'workDate': workDate,
          if (adjustmentType != null && adjustmentType.isNotEmpty) 'adjustmentType': adjustmentType,
          if (requestedTime != null && requestedTime.isNotEmpty) 'requestedTime': requestedTime,
          'requestedDayOffset': ?requestedDayOffset,
          if (reason != null) 'reason': reason.trim(),
        },
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.adjustment(requireDataMap(body));
    });
  }

  @override
  Future<Result<AttendanceAdjustmentItem>> submitAdjustment(
    String id, {
    required int version,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.timekeepingAdjustmentSubmit(id),
        body: {'version': version},
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.adjustment(requireDataMap(body));
    });
  }

  @override
  Future<Result<AttendanceAdjustmentItem>> cancelAdjustment(
    String id, {
    required int version,
    String cancelReason = '',
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.timekeepingAdjustmentCancel(id),
        body: {'version': version, 'cancelReason': cancelReason.trim()},
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.adjustment(requireDataMap(body));
    });
  }

  @override
  Future<Result<MyStaffingData>> getMyStaffing({String? date, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.myStaffing,
        query: {if (date != null && date.isNotEmpty) 'date': date},
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.myStaffing(requireDataMap(body));
    });
  }

  @override
  Future<Result<TimesheetPage>> getMyTimesheets({int page = 1, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.myTimesheets, query: {'page': page}, cancellation: cancellation);
      final items = requireDataList(body).map(StaffTimekeepingMapper.timesheet).toList(growable: false);
      final info = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: items.length);
      return TimesheetPage(items: items, page: info.page, hasMore: info.hasMore, total: info.total);
    });
  }

  @override
  Future<Result<PersonalMonthlyTimesheetSummary?>> getMyTimesheetCalendar({
    int? month,
    int? year,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.myTimesheetCalendar,
        query: {'month': ?month, 'year': ?year},
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.personalTimesheetCalendar(requireDataMap(body));
    });
  }

  @override
  Future<Result<MonthlyTimesheet>> respondTimesheet({
    required String id,
    required String status,
    required String note,
    required int version,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.timesheetRespond(id),
        body: {'status': status, 'note': note.trim(), 'version': version},
        cancellation: cancellation,
      );
      return StaffTimekeepingMapper.timesheet(requireDataMap(body));
    });
  }

  @override
  Future<Result<InternalNoticesPage>> getMyInternalNotices({int page = 1, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.myInternalAnnouncements,
        query: {'page': page},
        cancellation: cancellation,
      );
      final items = requireDataList(body).map(StaffTimekeepingMapper.notice).toList(growable: false);
      final info = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: items.length);
      return InternalNoticesPage(items: items, page: info.page, hasMore: info.hasMore, total: info.total);
    });
  }
}
