import 'package:equatable/equatable.dart';

export 'hr_student_transfer_entities.dart';

/// Tham chiếu giáo viên đã phân công/dạy thay trong một lớp.
class AssignedTeacherRef extends Equatable {
  const AssignedTeacherRef({required this.employeeId, required this.name, this.absent = false});

  final String employeeId;
  final String name;
  final bool absent;

  @override
  List<Object?> get props => [employeeId, name, absent];
}

/// Trạng thái phân công giáo viên của một lớp học theo ngày (`GET /hr/staffing`).
class ClassroomStaffingItem extends Equatable {
  const ClassroomStaffingItem({
    required this.id,
    required this.name,
    required this.schoolYear,
    required this.requiredTeachers,
    required this.teachingWeekdays,
    required this.schoolDay,
    required this.presentTeachers,
    required this.missingTeachers,
    required this.quotaStatus,
    this.homeroomTeacherId,
    this.supportTeacherIds = const [],
    this.assigned = const [],
    this.replacements = const [],
  });

  final String id;
  final String name;
  final String schoolYear;
  final int requiredTeachers;
  final List<int> teachingWeekdays;
  final bool schoolDay;
  final int presentTeachers;
  final int missingTeachers;
  final String quotaStatus;
  final String? homeroomTeacherId;
  final List<String> supportTeacherIds;
  final List<AssignedTeacherRef> assigned;
  final List<AssignedTeacherRef> replacements;

  bool get hasShortage => missingTeachers > 0 || quotaStatus == 'shortage';

  @override
  List<Object?> get props => [
    id,
    name,
    schoolYear,
    requiredTeachers,
    teachingWeekdays,
    schoolDay,
    presentTeachers,
    missingTeachers,
    quotaStatus,
    homeroomTeacherId,
    supportTeacherIds,
    assigned,
    replacements,
  ];
}

/// Lớp học rút gọn dùng cho dropdown chuyển lớp và gán GVCN (`GET /classrooms`).
class ClassroomOption extends Equatable {
  const ClassroomOption({
    required this.id,
    required this.name,
    required this.schoolYear,
    this.campus = '',
    this.ageGroup = '',
    this.maxSize = 25,
    this.currentStudents = 0,
    this.homeroomTeacherId,
    this.homeroomTeacherName = '',
  });

  final String id;
  final String name;
  final String schoolYear;
  final String campus;
  final String ageGroup;
  final int maxSize;
  final int currentStudents;
  final String? homeroomTeacherId;
  final String homeroomTeacherName;

  @override
  List<Object?> get props => [
    id,
    name,
    schoolYear,
    campus,
    ageGroup,
    maxSize,
    currentStudents,
    homeroomTeacherId,
    homeroomTeacherName,
  ];
}

/// Ứng viên giáo viên đang hoạt động để gán GVCN / GV lớp (`GET /classrooms/teacher-candidates`).
class TeacherCandidate extends Equatable {
  const TeacherCandidate({
    required this.userId,
    required this.username,
    required this.fullName,
    this.employeeCode = '',
    this.campus = '',
  });

  final String userId;
  final String username;
  final String fullName;
  final String employeeCode;
  final String campus;

  @override
  List<Object?> get props => [userId, username, fullName, employeeCode, campus];
}

/// Ca trực bếp / bảo vệ (`GET /hr/staffing` → `shifts` / `duties`).
class StaffShiftItem extends Equatable {
  const StaffShiftItem({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.role,
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.weekdays,
    required this.validFrom,
    required this.validUntil,
    this.employeeCode = '',
    this.status = 'active',
    this.absent = false,
    this.uncovered = false,
    this.replacementName,
  });

  final String id;
  final String employeeId;
  final String employeeName;
  final String employeeCode;
  final String role;
  final String name;
  final String startTime;
  final String endTime;
  final List<int> weekdays;
  final String validFrom;
  final String validUntil;
  final String status;
  final bool absent;
  final bool uncovered;
  final String? replacementName;

  @override
  List<Object?> get props => [
    id,
    employeeId,
    employeeName,
    employeeCode,
    role,
    name,
    startTime,
    endTime,
    weekdays,
    validFrom,
    validUntil,
    status,
    absent,
    uncovered,
    replacementName,
  ];
}

/// Phân công dạy thay / thay ca (`GET /hr/staffing` → `replacements`).
class StaffReplacementItem extends Equatable {
  const StaffReplacementItem({
    required this.id,
    required this.date,
    required this.kind,
    required this.absentEmployeeId,
    required this.absentEmployeeName,
    required this.replacementEmployeeId,
    required this.replacementEmployeeName,
    this.classroomId,
    this.classroomName = '',
    this.shiftId,
    this.shiftName = '',
    this.note = '',
    this.status = 'active',
  });

  final String id;
  final String date;
  final String kind;
  final String? classroomId;
  final String classroomName;
  final String? shiftId;
  final String shiftName;
  final String absentEmployeeId;
  final String absentEmployeeName;
  final String replacementEmployeeId;
  final String replacementEmployeeName;
  final String note;
  final String status;

  @override
  List<Object?> get props => [
    id,
    date,
    kind,
    classroomId,
    classroomName,
    shiftId,
    shiftName,
    absentEmployeeId,
    absentEmployeeName,
    replacementEmployeeId,
    replacementEmployeeName,
    note,
    status,
  ];
}

/// Tổng hợp phân công nhân sự trong ngày (`GET /hr/staffing`).
class StaffingOverview extends Equatable {
  const StaffingOverview({
    required this.date,
    required this.totalClassrooms,
    required this.missingTeacherTotal,
    required this.uncoveredShifts,
    required this.activeReplacements,
    this.classrooms = const [],
    this.duties = const [],
    this.shifts = const [],
    this.replacements = const [],
  });

  final String date;
  final int totalClassrooms;
  final int missingTeacherTotal;
  final int uncoveredShifts;
  final int activeReplacements;
  final List<ClassroomStaffingItem> classrooms;
  final List<StaffShiftItem> duties;
  final List<StaffShiftItem> shifts;
  final List<StaffReplacementItem> replacements;

  @override
  List<Object?> get props => [
    date,
    totalClassrooms,
    missingTeacherTotal,
    uncoveredShifts,
    activeReplacements,
    classrooms,
    duties,
    shifts,
    replacements,
  ];
}

/// Tổng hợp cảnh báo liên tục giáo viên lớp học (`GET /teacher-continuity/overview`).
class HrTeacherContinuityReport extends Equatable {
  const HrTeacherContinuityReport({
    required this.date,
    this.totalClassrooms = 0,
    this.criticalUnassignedCount = 0,
    this.missingHomeroomCoveredCount = 0,
    this.absentTeacherClassCount = 0,
    this.orphanReferenceClassCount = 0,
    this.alertCount = 0,
  });

  final String date;
  final int totalClassrooms;
  final int criticalUnassignedCount;
  final int missingHomeroomCoveredCount;
  final int absentTeacherClassCount;
  final int orphanReferenceClassCount;
  final int alertCount;

  bool get hasActionableAlert =>
      alertCount > 0 || criticalUnassignedCount > 0 || absentTeacherClassCount > 0 || orphanReferenceClassCount > 0;

  @override
  List<Object?> get props => [
    date,
    totalClassrooms,
    criticalUnassignedCount,
    missingHomeroomCoveredCount,
    absentTeacherClassCount,
    orphanReferenceClassCount,
    alertCount,
  ];
}
