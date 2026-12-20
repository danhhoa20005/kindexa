import 'package:equatable/equatable.dart';

export 'principal_security_entities.dart';

/// Lớp học thuộc phân hệ điều hành (`GET /classrooms`).
class PrincipalClassroom extends Equatable {
  const PrincipalClassroom({
    required this.id,
    required this.name,
    required this.fullName,
    required this.ageGroup,
    required this.schoolYear,
    required this.campus,
    required this.maxSize,
    required this.currentStudents,
    required this.status,
    this.homeroomTeacherId = '',
    this.homeroomTeacherName = '',
  });

  final String id;
  final String name;
  final String fullName;
  final String ageGroup;
  final String schoolYear;
  final String campus;
  final int maxSize;
  final int currentStudents;
  final String status;
  final String homeroomTeacherId;
  final String homeroomTeacherName;

  @override
  List<Object?> get props => [
    id,
    name,
    fullName,
    ageGroup,
    schoolYear,
    campus,
    maxSize,
    currentStudents,
    status,
    homeroomTeacherId,
    homeroomTeacherName,
  ];
}

/// Ứng viên giáo viên chủ nhiệm (`GET /classrooms/teacher-candidates`).
class TeacherCandidate extends Equatable {
  const TeacherCandidate({
    required this.id,
    required this.fullName,
    required this.username,
    this.employeeCode = '',
    this.campus = '',
  });

  final String id;
  final String fullName;
  final String username;
  final String employeeCode;
  final String campus;

  @override
  List<Object?> get props => [id, fullName, username, employeeCode, campus];
}

/// Học sinh trong danh sách điều hành (`GET /students`).
class PrincipalStudent extends Equatable {
  const PrincipalStudent({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.classroomId,
    required this.className,
    required this.status,
    this.gender = '',
    this.birthDate,
  });

  final String id;
  final String studentCode;
  final String fullName;
  final String classroomId;
  final String className;
  final String status;
  final String gender;
  final DateTime? birthDate;

  @override
  List<Object?> get props => [id, studentCode, fullName, classroomId, className, status, gender, birthDate];
}

/// Đơn xin nghỉ học sinh (`GET /attendance/leave-requests`).
class StudentLeaveItem extends Equatable {
  const StudentLeaveItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.requesterName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.reviewNote = '',
  });

  final String id;
  final String studentName;
  final String className;
  final String requesterName;
  final String startDate;
  final String endDate;
  final String reason;
  final String status;
  final String reviewNote;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    requesterName,
    startDate,
    endDate,
    reason,
    status,
    reviewNote,
  ];
}

/// Góp ý từ phụ huynh (`GET /parent-feedback`).
class ParentFeedbackItem extends Equatable {
  const ParentFeedbackItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.parentName,
    required this.category,
    required this.subject,
    required this.message,
    required this.status,
    this.response = '',
    this.createdAt,
  });

  final String id;
  final String studentName;
  final String className;
  final String parentName;
  final String category;
  final String subject;
  final String message;
  final String status;
  final String response;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    parentName,
    category,
    subject,
    message,
    status,
    response,
    createdAt,
  ];
}

/// Yêu cầu cập nhật hồ sơ học sinh từ phụ huynh (`GET /student-profile-change-requests`).
class ProfileChangeRequestItem extends Equatable {
  const ProfileChangeRequestItem({
    required this.id,
    required this.studentName,
    required this.className,
    required this.requesterName,
    required this.changedFields,
    required this.status,
    this.changes = const {},
    this.reviewNote = '',
    this.createdAt,
  });

  final String id;
  final String studentName;
  final String className;
  final String requesterName;
  final List<String> changedFields;
  final Map<String, String> changes;
  final String status;
  final String reviewNote;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    studentName,
    className,
    requesterName,
    changedFields,
    changes,
    status,
    reviewNote,
    createdAt,
  ];
}

/// Cảnh báo liên tục giáo viên lớp học cho Ban Giám hiệu (`GET /teacher-continuity/overview`).
class PrincipalTeacherContinuitySummary extends Equatable {
  const PrincipalTeacherContinuitySummary({
    required this.date,
    this.criticalUnassignedCount = 0,
    this.absentTeacherClassCount = 0,
    this.orphanReferenceClassCount = 0,
    this.alertCount = 0,
  });

  final String date;
  final int criticalUnassignedCount;
  final int absentTeacherClassCount;
  final int orphanReferenceClassCount;
  final int alertCount;

  bool get hasAlerts => alertCount > 0 || criticalUnassignedCount > 0 || absentTeacherClassCount > 0;

  @override
  List<Object?> get props => [
    date,
    criticalUnassignedCount,
    absentTeacherClassCount,
    orphanReferenceClassCount,
    alertCount,
  ];
}
