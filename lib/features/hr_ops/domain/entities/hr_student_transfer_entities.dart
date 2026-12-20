import 'package:equatable/equatable.dart';

/// Học sinh rút gọn phục vụ màn Chuyển lớp của HR (`GET /students`).
class HrStudentItem extends Equatable {
  const HrStudentItem({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.status,
    this.classroomId,
    this.className = '',
    this.schoolYear = '',
    this.gender = '',
    this.attendanceCardId = '',
  });

  final String id;
  final String studentCode;
  final String fullName;
  final String status;
  final String? classroomId;
  final String className;
  final String schoolYear;
  final String gender;
  final String attendanceCardId;

  @override
  List<Object?> get props => [
    id,
    studentCode,
    fullName,
    status,
    classroomId,
    className,
    schoolYear,
    gender,
    attendanceCardId,
  ];
}

/// Bản ghi lịch sử chuyển lớp học sinh (`GET /students/:id/transfer-history`).
class StudentTransferRecord extends Equatable {
  const StudentTransferRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.fromClassName,
    required this.toClassName,
    required this.schoolYear,
    this.reason = '',
    this.effectiveDate,
    this.transferredByName = '',
    this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String fromClassName;
  final String toClassName;
  final String schoolYear;
  final String reason;
  final DateTime? effectiveDate;
  final String transferredByName;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    fromClassName,
    toClassName,
    schoolYear,
    reason,
    effectiveDate,
    transferredByName,
    createdAt,
  ];
}
