import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/hr_attendance_entities.dart';

/// Chuyển đổi JSON từ `timekeepingController.js`, `timekeepingDeviceController.js` & `hrController.js` (nghỉ phép).
abstract final class HrAttendanceMapper {
  static DailyTimekeepingReport dailyReportFromJson(JsonMap data) {
    return DailyTimekeepingReport(
      date: data.strOr('date'),
      rows: data.objList('rows').map(_dailyRowFromJson).toList(growable: false),
    );
  }

  static DailyTimekeepingRow _dailyRowFromJson(JsonMap json) {
    final shift = json.obj('shift');
    final record = json.obj('record');
    return DailyTimekeepingRow(
      employeeId: json.id('employeeId') ?? '',
      employeeName: json.strOr('employeeName'),
      employeeCode: json.strOr('employeeCode'),
      role: json.strOr('role'),
      shiftName: shift?.str('name'),
      shiftStart: shift?.str('startTime'),
      shiftEnd: shift?.str('endTime'),
      scheduledStartTime: record?.str('scheduledStartTime'),
      checkInTime: record?.dateTime('checkInTime'),
      checkOutTime: record?.dateTime('checkOutTime'),
      status: record?.strOr('status') ?? '',
      source: record?.strOr('source') ?? '',
      checkInSource: record?.strOr('checkInSource') ?? '',
      checkOutSource: record?.strOr('checkOutSource') ?? '',
      workingMinutes: record?.integer('workingMinutes'),
      lateMinutes: json.integer('lateMinutes') ?? record?.integer('lateMinutes'),
      earlyLeaveMinutes: json.integer('earlyLeaveMinutes'),
      overtimeMinutes: json.integer('overtimeMinutes'),
      note: record?.strOr('note') ?? '',
      missing: json.boolOr('missing', false),
      finalized: record?.boolOr('finalized', false) ?? false,
    );
  }

  static PendingCorrectionItem pendingCorrectionFromJson(JsonMap json) {
    final user = json.obj('userId');
    final userProfile = user?.obj('profile');
    return PendingCorrectionItem(
      id: json.strOr('_id'),
      userId: json.id('userId') ?? '',
      employeeName: json.str('employeeName') ?? userProfile?.str('fullName') ?? user?.strOr('username') ?? '',
      username: user?.strOr('username') ?? '',
      workDate: json.dateTime('workDate'),
      adjustmentType: json.strOr('adjustmentType', json.strOr('requestType')),
      requestType: json.strOr('requestType', json.strOr('adjustmentType')),
      requestedTime: json.strOr('requestedTime'),
      requestedAt: json.dateTime('requestedAt'),
      reason: json.strOr('reason'),
      status: json.strOr('status', 'PENDING'),
      version: json.intOr('version', 1),
      submittedAt: json.dateTime('submittedAt') ?? json.dateTime('createdAt'),
    );
  }

  static LiveScanEvent liveScanEventFromJson(JsonMap json) => LiveScanEvent(
    id: json.strOr('id', json.strOr('_id')),
    type: json.strOr('type'),
    tone: json.strOr('tone', 'info'),
    title: json.strOr('title'),
    message: json.strOr('message'),
    subjectType: json.strOr('subjectType'),
    personCode: json.strOr('personCode'),
    fullName: json.strOr('fullName'),
    className: json.strOr('className'),
    deviceName: json.strOr('deviceName'),
    occurredAt: json.dateTime('occurredAt'),
  );

  static LeaveOverviewReport leaveOverviewFromJson(JsonMap data) {
    final impact = data.obj('impact');
    final employees = data
        .objList('employees')
        .map(
          (e) => EmployeeLeaveSummary(
            employeeId: e.strOr('_id'),
            employeeCode: e.strOr('employeeCode'),
            fullName: e.strOr('fullName'),
            payrollRole: e.strOr('payrollRole'),
            approvedDays: e.intOr('approvedDays', 0),
            pendingDays: e.intOr('pendingDays', 0),
          ),
        )
        .toList(growable: false);

    final shortageClasses =
        impact?.objList('teacherShortages').map((c) => c.strOr('name')).where((s) => s.isNotEmpty).toList() ??
        const <String>[];

    final uncoveredShifts =
        impact
            ?.objList('uncoveredShifts')
            .map(
              (s) => UncoveredShiftImpact(
                id: s.strOr('_id'),
                shiftName: s.strOr('name'),
                employeeName: s.strOr('employeeName'),
              ),
            )
            .toList(growable: false) ??
        const <UncoveredShiftImpact>[];

    return LeaveOverviewReport(
      year: data.intOr('year', SchoolTime.now().year),
      date: data.strOr('date'),
      missingTeacherTotal: impact?.intOr('missingTeacherTotal', 0) ?? 0,
      employees: employees,
      shortageClassroomNames: shortageClasses,
      uncoveredShifts: uncoveredShifts,
    );
  }

  static HrLeaveRequestItem leaveRequestFromJson(JsonMap json) {
    final rawTotal = json['totalDays'];
    final parsedTotal = rawTotal is num ? rawTotal.toDouble() : double.tryParse(rawTotal?.toString().trim() ?? '');
    final totalDays = parsedTotal != null && parsedTotal.isFinite && parsedTotal >= 0 ? parsedTotal : 0.0;
    return HrLeaveRequestItem(
      id: json.strOr('_id'),
      employeeId: json.id('employeeId') ?? '',
      employeeCode: json.strOr('employeeCode'),
      employeeName: json.strOr('employeeName'),
      departmentName: json.strOr('departmentName'),
      leaveType: json.strOr('leaveType', 'annual'),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      workDates: json.strList('workDates'),
      totalDays: totalDays,
      reason: json.strOr('reason'),
      status: json.strOr('status', 'pending'),
      approvedByName: json.strOr('approvedByName'),
      rejectionReason: json.strOr('rejectionReason'),
    );
  }

  static BiometricOverview biometricOverviewFromJson(JsonMap data) {
    final school = data.obj('school');
    final kpi = data.obj('kpi');
    return BiometricOverview(
      schoolName: school?.strOr('name') ?? '',
      totalDevices: kpi?.intOr('totalDevices', 0) ?? 0,
      totalSlotCapacity: kpi?.intOr('totalSlotCapacity', 0) ?? 0,
      activeWithCodeCount: kpi?.intOr('activeWithCodeCount', 0) ?? 0,
      activeStaffCount: kpi?.intOr('activeStaffCount', 0) ?? 0,
      activeStudentCount: kpi?.intOr('activeStudentCount', 0) ?? 0,
      withBiometricFaceCount: kpi?.intOr('withBiometricFaceCount', 0) ?? 0,
      withStudentCardCount: kpi?.intOr('withStudentCardCount', 0) ?? 0,
      storedOnDevicesCount: kpi?.intOr('storedOnDevicesCount', 0) ?? 0,
      unmatchedOnDevicesCount: kpi?.intOr('unmatchedOnDevicesCount', 0) ?? 0,
      devices: data.objList('devices').map(deviceFromJson).toList(growable: false),
      quickLinkCandidates: data.objList('quickLinkCandidates').map(_candidateFromJson).toList(growable: false),
    );
  }

  static QuickLinkCandidate _candidateFromJson(JsonMap json) => QuickLinkCandidate(
    subjectType: json.strOr('subjectType', 'EMPLOYEE'),
    subjectId: json.strOr('subjectId'),
    mappingSubjectId: json.strOr('mappingSubjectId'),
    personCode: json.strOr('personCode'),
    fullName: json.strOr('fullName'),
    campus: json.strOr('campus'),
    roleOrClassLabel: json.strOr('roleOrClassLabel'),
  );

  static BiometricDevice deviceFromJson(JsonMap json) => BiometricDevice(
    id: json.strOr('_id'),
    deviceCode: json.strOr('deviceCode'),
    name: json.strOr('name'),
    campus: json.strOr('campus'),
    location: json.strOr('location'),
    vendor: json.strOr('vendor', 'HIKVISION'),
    model: json.strOr('model'),
    host: json.strOr('host'),
    status: json.strOr('status', 'UNVERIFIED'),
    enabled: json.boolOr('enabled', true),
    maxUserCapacity: json.intOr('maxUserCapacity', 500),
    currentStoredUsers: json.intOr('currentStoredUsers', 0),
    currentStoredFaces: json.intOr('currentStoredFaces', 0),
    unmappedCount: json.intOr('unmappedCount', 0),
    lastSeenAt: json.dateTime('lastSeenAt'),
  );

  static UnmappedScanEvent unmappedEventFromJson(JsonMap json) => UnmappedScanEvent(
    id: json.strOr('_id'),
    deviceCode: json.strOr('deviceId'),
    externalPersonId: json.strOr('externalPersonId'),
    eventType: json.strOr('eventType', 'PUNCH'),
    authenticationMethod: json.strOr('authenticationMethod', 'UNKNOWN'),
    occurredAt: json.dateTime('occurredAt'),
  );

  static DevicePersonMapping personMappingFromJson(JsonMap json) {
    final user = json.obj('userId');
    final student = json.obj('studentId');
    final meta = json.obj('metadata');
    final userProfile = user?.obj('profile');
    final empInfo = user?.obj('employeeInfo');

    final displayName =
        meta?.str('displayName') ??
        userProfile?.str('fullName') ??
        student?.str('fullName') ??
        user?.strOr('username') ??
        '';
    final personCode = empInfo?.str('employeeId') ?? student?.str('studentCode') ?? '';

    return DevicePersonMapping(
      id: json.strOr('_id'),
      deviceId: json.id('deviceId') ?? '',
      externalPersonId: json.strOr('externalPersonId'),
      subjectType: json.strOr('subjectType', 'EMPLOYEE'),
      subjectId: json.id('subjectId') ?? '',
      displayName: displayName,
      personCode: personCode,
      note: meta?.strOr('note') ?? '',
      active: json.boolOr('active', true),
      lastMatchedAt: json.dateTime('lastMatchedAt'),
    );
  }
}
