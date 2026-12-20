import '../../../../core/network/api_response.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';

/// Mapper DTO cho các endpoint chấm công, đơn điều chỉnh, phân công, bảng công và thông báo nội bộ.
abstract final class StaffTimekeepingMapper {
  static MyTimekeepingData myTimekeeping(JsonMap data) {
    return MyTimekeepingData(
      records: data.objList('records').map(record).toList(growable: false),
      corrections: data.objList('corrections').map(correction).toList(growable: false),
    );
  }

  static TimekeepingRecord record(JsonMap json) {
    final shiftObj = json.obj('shift');
    final shift = shiftObj == null
        ? null
        : TimekeepingShiftInfo(
            name: shiftObj.strOr('name'),
            startTime: shiftObj.strOr('startTime'),
            endTime: shiftObj.strOr('endTime'),
          );
    return TimekeepingRecord(
      id: json.id('_id') ?? '',
      workDate: json.dateTime('workDate'),
      checkInTime: json.dateTime('checkInTime'),
      checkOutTime: json.dateTime('checkOutTime'),
      workday: _toDouble(json['workday'], 0),
      status: json.strOr('status'),
      source: json.strOr('source'),
      note: json.strOr('note'),
      finalized: json.boolOr('finalized'),
      lateMinutes: json.integer('lateMinutes'),
      earlyLeaveMinutes: json.integer('earlyLeaveMinutes'),
      overtimeMinutes: json.integer('overtimeMinutes'),
      shift: shift,
    );
  }

  static TimekeepingCorrection correction(JsonMap json) {
    final rawStatus = json.strOr('status', 'PENDING');
    final note = json.str('reviewNote')?.trim();
    final fallbackNote = json.str('rejectionReason')?.trim();
    return TimekeepingCorrection(
      id: json.id('_id') ?? '',
      workDate: json.dateTime('workDate'),
      adjustmentType: json.str('adjustmentType') ?? json.strOr('requestType', 'MISSING_CHECK_IN'),
      requestedTime:
          json.str('requestedTime') ?? json.str('requestedCheckInTime') ?? json.strOr('requestedCheckOutTime'),
      reason: json.strOr('reason'),
      status: rawStatus.toLowerCase(),
      reviewNote: (note != null && note.isNotEmpty) ? note : (fallbackNote ?? ''),
      createdAt: json.dateTime('createdAt') ?? json.dateTime('submittedAt'),
      version: json.intOr('version', 1),
    );
  }

  static AttendanceAdjustmentItem adjustment(JsonMap json) {
    final rawStatus = json.strOr('status', 'DRAFT').trim().toUpperCase();
    final note = json.str('reviewNote')?.trim();
    final fallbackNote = json.str('rejectionReason')?.trim() ?? json.str('revokeReason')?.trim();
    return AttendanceAdjustmentItem(
      id: json.id('_id') ?? '',
      workDate: json.dateTime('workDate'),
      adjustmentType: json.str('adjustmentType') ?? json.strOr('requestType', 'MISSING_CHECK_IN'),
      requestedTime:
          json.str('requestedTime') ?? json.str('requestedCheckInTime') ?? json.strOr('requestedCheckOutTime'),
      requestedDayOffset: json.intOr('requestedDayOffset'),
      reason: json.strOr('reason').trim(),
      status: rawStatus,
      version: json.intOr('version', 1),
      reviewNote: (note != null && note.isNotEmpty) ? note : (fallbackNote ?? ''),
      cancelReason: json.strOr('cancelReason').trim(),
      submittedAt: json.dateTime('submittedAt') ?? json.dateTime('createdAt'),
    );
  }

  static MyStaffingData myStaffing(JsonMap data) {
    return MyStaffingData(
      date: data.strOr('date'),
      classrooms: data.objList('classrooms').map(_staffingClassroom).toList(growable: false),
      shifts: data.objList('shifts').map(_staffingShift).toList(growable: false),
      replacements: data.objList('replacements').map(_staffingReplacement).toList(growable: false),
      duties: data.objList('duties').map(_staffingDuty).toList(growable: false),
    );
  }

  static MonthlyTimesheet timesheet(JsonMap json) {
    return MonthlyTimesheet(
      id: json.id('_id') ?? '',
      period: json.strOr('period'),
      totalWorkdays: _toDouble(json['totalWorkdays'], 0),
      status: json.strOr('status', 'pending'),
      // NOTE: Backend dùng Mongoose optimisticConcurrency (`__v`) khi kiểm tra `version`.
      version: json.integer('__v') ?? json.intOr('version', 0),
      days: json.objList('days').map(_timesheetDay).toList(growable: false),
      employeeNote: json.strOr('employeeNote'),
      publishedAt: json.dateTime('publishedAt'),
      respondedAt: json.dateTime('respondedAt'),
      revision: json.intOr('revision', 1),
    );
  }

  static PersonalMonthlyTimesheetSummary? personalTimesheetCalendar(JsonMap data) {
    final period = data.obj('period');
    final ts = data.obj('timesheet');
    if (period == null && ts == null) return null;
    final rawDays = ts?.objList('days') ?? data.objList('days');
    final recordedDays = <TimesheetDay>[
      for (final d in rawDays)
        if (!d.boolOr('isFuture') &&
            (d['checkInTime'] != null || d['checkOutTime'] != null || _toDouble(d['dailyCong'] ?? d['workday'], 0) > 0))
          TimesheetDay(
            workDate: d.str('dateKey') ?? d.strOr('workDate'),
            checkInTime: d.dateTime('checkInTime'),
            checkOutTime: d.dateTime('checkOutTime'),
            workday: _toDouble(d['dailyCong'] ?? d['workday'], 0),
            status: d.str('statusCode') ?? d.strOr('status'),
          ),
    ];
    return PersonalMonthlyTimesheetSummary(
      month: period?.intOr('month', 1) ?? 1,
      year: period?.intOr('year', 2026) ?? 2026,
      standardWorkDays: period?.intOr('standardWorkDays', 26) ?? 26,
      actualPresentDays: ts?.intOr('actualPresentDays', 0) ?? 0,
      totalCong: _toDouble(ts?['totalCong'], 0),
      normalHours: _toDouble(ts?['normalHours'], 0),
      paidLeaveDays: _toDouble(ts?['paidLeaveDays'], 0),
      unpaidLeaveDays: _toDouble(ts?['unpaidLeaveDays'], 0),
      lateCount: ts?.intOr('lateCount', 0) ?? 0,
      missingCheckoutCount: ts?.intOr('missingCheckoutCount', 0) ?? 0,
      days: List<TimesheetDay>.unmodifiable(recordedDays),
    );
  }

  static InternalNotice notice(JsonMap json) {
    final rawRoles = json['targetRoles'];
    final targetRoles = rawRoles is List<Object?>
        ? rawRoles.whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).toList(growable: false)
        : const <String>[];
    return InternalNotice(
      id: json.id('_id') ?? '',
      title: json.strOr('title'),
      message: json.strOr('message'),
      category: json.strOr('category', 'general'),
      priority: json.strOr('priority', 'normal'),
      targetRoles: targetRoles,
      eventAt: json.dateTime('eventAt'),
      location: json.strOr('location'),
      createdAt: json.dateTime('createdAt'),
    );
  }

  static StaffingClassroom _staffingClassroom(JsonMap json) {
    final assignedNames = json
        .objList('assigned')
        .map((e) => e.strOr('name'))
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    return StaffingClassroom(
      id: json.id('_id') ?? '',
      name: json.strOr('name'),
      schoolYear: json.strOr('schoolYear'),
      schoolDay: json.boolOr('schoolDay', true),
      isCovering: json.boolOr('isCovering'),
      requiredTeachers: json.intOr('requiredTeachers', 1),
      presentTeachers: json.intOr('presentTeachers'),
      quotaStatus: json.strOr('quotaStatus', 'sufficient'),
      assignedNames: assignedNames,
    );
  }

  static StaffingShift _staffingShift(JsonMap json) {
    final rawWeekdays = json['weekdays'];
    final weekdays = rawWeekdays is List<Object?>
        ? rawWeekdays.whereType<num>().map((e) => e.toInt()).toList(growable: false)
        : const <int>[];
    return StaffingShift(
      id: json.id('_id') ?? '',
      name: json.strOr('name'),
      startTime: json.strOr('startTime'),
      endTime: json.strOr('endTime'),
      validFrom: json.strOr('validFrom'),
      validUntil: json.strOr('validUntil'),
      weekdays: weekdays,
    );
  }

  static StaffingReplacement _staffingReplacement(JsonMap json) {
    final classroom = json.obj('classroomId');
    final shift = json.obj('shiftId');
    final absent = json.obj('absentEmployeeId');
    final targetName = classroom?.str('name') ?? shift?.str('name') ?? '';
    return StaffingReplacement(
      id: json.id('_id') ?? '',
      date: json.strOr('date'),
      kind: json.strOr('kind', 'classroom'),
      targetName: targetName,
      absentEmployeeName: absent?.str('fullName') ?? '',
      note: json.strOr('note'),
    );
  }

  static StaffingDuty _staffingDuty(JsonMap json) {
    final replacement = json.obj('replacement');
    return StaffingDuty(
      id: json.id('_id') ?? '',
      name: json.strOr('name'),
      startTime: json.strOr('startTime'),
      endTime: json.strOr('endTime'),
      employeeName: json.strOr('employeeName'),
      replacementName: replacement?.str('name') ?? '',
      quotaStatus: json.strOr('quotaStatus', 'sufficient'),
    );
  }

  static TimesheetDay _timesheetDay(JsonMap json) {
    return TimesheetDay(
      workDate: json.strOr('workDate'),
      checkInTime: json.dateTime('checkInTime'),
      checkOutTime: json.dateTime('checkOutTime'),
      workday: _toDouble(json['workday'], 0),
      status: json.strOr('status'),
    );
  }

  static double _toDouble(Object? raw, double fallback) {
    if (raw is num) return raw.isFinite ? raw.toDouble() : fallback;
    if (raw is String) {
      final parsed = double.tryParse(raw.trim());
      return parsed != null && parsed.isFinite ? parsed : fallback;
    }
    return fallback;
  }
}
