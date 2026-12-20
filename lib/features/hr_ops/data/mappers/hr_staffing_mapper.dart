import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_staffing_entities.dart';

/// Chuyển đổi JSON từ `staffingController.js`, `classroomController.js` và `studentController.js`.
abstract final class HrStaffingMapper {
  static StaffingOverview staffingOverviewFromJson(JsonMap envelope) {
    final data = envelope.obj('data') ?? envelope;
    final summary = data.obj('summary');
    final classrooms = data.objList('classrooms').map(classroomStaffingFromJson).toList(growable: false);
    final duties = data.objList('duties').map(shiftFromJson).toList(growable: false);
    final dutiesById = <String, StaffShiftItem>{
      for (final d in duties)
        if (d.id.isNotEmpty) d.id: d,
    };
    final shifts = data
        .objList('shifts')
        .map((raw) {
          final parsed = shiftFromJson(raw);
          final duty = dutiesById[parsed.id];
          if (duty == null) return parsed;
          return StaffShiftItem(
            id: parsed.id,
            employeeId: parsed.employeeId,
            employeeName: parsed.employeeName,
            employeeCode: parsed.employeeCode,
            role: parsed.role,
            name: parsed.name,
            startTime: parsed.startTime,
            endTime: parsed.endTime,
            weekdays: parsed.weekdays,
            validFrom: parsed.validFrom,
            validUntil: parsed.validUntil,
            status: parsed.status,
            absent: parsed.absent || duty.absent,
            uncovered: parsed.uncovered || duty.uncovered,
            replacementName: parsed.replacementName ?? duty.replacementName,
          );
        })
        .toList(growable: false);
    final replacements = data.objList('replacements').map(replacementFromJson).toList(growable: false);

    return StaffingOverview(
      date: data.strOr('date'),
      totalClassrooms: summary?.intOr('totalClassrooms', classrooms.length) ?? classrooms.length,
      missingTeacherTotal:
          summary?.intOr('teacherShortages', data.intOr('missingTeacherTotal', 0)) ??
          data.intOr('missingTeacherTotal', 0),
      uncoveredShifts:
          summary?.intOr('uncoveredShifts', data.intOr('uncoveredShifts', 0)) ?? data.intOr('uncoveredShifts', 0),
      activeReplacements: summary?.intOr('activeReplacements', replacements.length) ?? replacements.length,
      classrooms: classrooms,
      duties: duties,
      shifts: shifts,
      replacements: replacements,
    );
  }

  static ClassroomStaffingItem classroomStaffingFromJson(JsonMap json) {
    final weekdaysRaw = json['teachingWeekdays'];
    final weekdays = weekdaysRaw is List<Object?>
        ? weekdaysRaw.whereType<num>().map((n) => n.toInt()).toList(growable: false)
        : const [1, 2, 3, 4, 5];
    return ClassroomStaffingItem(
      id: json.strOr('_id'),
      name: json.strOr('name'),
      schoolYear: json.strOr('schoolYear'),
      requiredTeachers: json.intOr('requiredTeachers', 1),
      teachingWeekdays: weekdays,
      schoolDay: json.boolOr('schoolDay', true),
      homeroomTeacherId: json.id('homeroomTeacherId'),
      supportTeacherIds: json.strList('supportTeacherIds'),
      assigned: json
          .objList('assigned')
          .map(
            (e) => AssignedTeacherRef(
              employeeId: e.strOr('_id'),
              name: e.strOr('name'),
              absent: e.boolOr('absent', false),
            ),
          )
          .toList(growable: false),
      replacements: json
          .objList('replacements')
          .map((e) => AssignedTeacherRef(employeeId: e.strOr('_id'), name: e.strOr('name')))
          .toList(growable: false),
      presentTeachers: json.intOr('presentTeachers', 0),
      missingTeachers: json.intOr('missingTeachers', 0),
      quotaStatus: json.strOr('quotaStatus', 'sufficient'),
    );
  }

  static StaffShiftItem shiftFromJson(JsonMap json) {
    final empObj = json.obj('employeeId');
    final replObj = json.obj('replacement');
    final weekdaysRaw = json['weekdays'];
    final weekdays = weekdaysRaw is List<Object?>
        ? weekdaysRaw.whereType<num>().map((n) => n.toInt()).toList(growable: false)
        : const <int>[];

    return StaffShiftItem(
      id: json.strOr('_id'),
      employeeId: json.id('employeeId') ?? '',
      employeeName: json.str('employeeName') ?? empObj?.strOr('fullName') ?? PureL10n.pHrDefaultStaffName(),
      employeeCode: empObj?.strOr('employeeCode') ?? '',
      role: json.strOr('role'),
      name: json.strOr('name'),
      startTime: json.strOr('startTime'),
      endTime: json.strOr('endTime'),
      weekdays: weekdays,
      validFrom: json.strOr('validFrom'),
      validUntil: json.strOr('validUntil'),
      status: json.strOr('status', 'active'),
      absent: json.boolOr('absent', false),
      uncovered: json.boolOr('uncovered', false),
      replacementName: replObj?.str('name'),
    );
  }

  static StaffReplacementItem replacementFromJson(JsonMap json) {
    final absentObj = json.obj('absentEmployeeId');
    final replObj = json.obj('replacementEmployeeId');
    final clsObj = json.obj('classroomId');
    final shiftObj = json.obj('shiftId');
    return StaffReplacementItem(
      id: json.strOr('_id'),
      date: json.strOr('date'),
      kind: json.strOr('kind', 'classroom'),
      classroomId: json.id('classroomId'),
      classroomName: clsObj?.strOr('name') ?? '',
      shiftId: json.id('shiftId'),
      shiftName: shiftObj?.strOr('name') ?? '',
      absentEmployeeId: json.id('absentEmployeeId') ?? '',
      absentEmployeeName: absentObj?.strOr('fullName') ?? '',
      replacementEmployeeId: json.id('replacementEmployeeId') ?? '',
      replacementEmployeeName: replObj?.strOr('fullName') ?? '',
      note: json.strOr('note'),
      status: json.strOr('status', 'active'),
    );
  }

  static ClassroomOption classroomOptionFromJson(JsonMap json) {
    final stats = json.obj('statistics');
    final teachers = json.objList('teachers');
    String homeroomName = '';
    for (final t in teachers) {
      if (t.str('role') == 'homeroom') {
        homeroomName = t.strOr('teacherName');
        break;
      }
    }
    return ClassroomOption(
      id: json.strOr('_id'),
      name: json.strOr('name'),
      schoolYear: json.strOr('schoolYear'),
      campus: json.strOr('campus'),
      ageGroup: json.strOr('ageGroup'),
      maxSize: json.intOr('maxSize', 25),
      currentStudents: stats?.intOr('currentStudents', 0) ?? 0,
      homeroomTeacherId: json.id('homeroomTeacherId'),
      homeroomTeacherName: homeroomName,
    );
  }

  static TeacherCandidate teacherCandidateFromJson(JsonMap json) {
    final profile = json.obj('profile');
    return TeacherCandidate(
      userId: json.strOr('_id'),
      username: json.strOr('username'),
      fullName: profile?.str('fullName') ?? json.strOr('username'),
      employeeCode: json.strOr('employeeCode'),
      campus: json.strOr('campus'),
    );
  }

  static HrStudentItem studentFromJson(JsonMap json) => HrStudentItem(
    id: json.strOr('_id'),
    studentCode: json.strOr('studentCode'),
    fullName: json.strOr('fullName'),
    status: json.strOr('status', 'enrolled'),
    classroomId: json.id('classroomId'),
    className: json.strOr('className'),
    schoolYear: json.strOr('schoolYear'),
    gender: json.strOr('gender'),
    attendanceCardId: json.strOr('attendanceCardId').trim(),
  );

  static HrTeacherContinuityReport teacherContinuityFromJson(JsonMap data) {
    final summary = data.obj('summary');
    final alerts = data.objList('alerts');
    return HrTeacherContinuityReport(
      date: data.strOr('date'),
      totalClassrooms: summary?.intOr('totalClassrooms', 0) ?? 0,
      criticalUnassignedCount: summary?.intOr('criticalUnassignedCount', 0) ?? 0,
      missingHomeroomCoveredCount: summary?.intOr('missingHomeroomCoveredCount', 0) ?? 0,
      absentTeacherClassCount: summary?.intOr('absentTeacherClassCount', 0) ?? 0,
      orphanReferenceClassCount: summary?.intOr('orphanReferenceClassCount', 0) ?? 0,
      alertCount: alerts.length,
    );
  }

  static StudentTransferRecord transferRecordFromJson(JsonMap json) => StudentTransferRecord(
    id: json.strOr('_id'),
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    fromClassName: json.strOr('fromClassName'),
    toClassName: json.strOr('toClassName'),
    schoolYear: json.strOr('schoolYear'),
    reason: json.strOr('reason'),
    effectiveDate: json.dateTime('effectiveDate'),
    transferredByName: json.strOr('transferredByName'),
    createdAt: json.dateTime('createdAt'),
  );
}
