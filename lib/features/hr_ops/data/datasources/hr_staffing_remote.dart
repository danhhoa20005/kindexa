import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../mappers/hr_staffing_mapper.dart';
import '../repositories/hr_ops_base.dart';

/// Nguồn dữ liệu API cho phân công lớp, ca trực, dạy thay và chuyển lớp học sinh.
mixin HrStaffingRemote on HrOpsBaseRepository {
  Future<Result<StaffingOverview>> getStaffing({required String date, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(ApiEndpoints.hrStaffing, query: {'date': date}, cancellation: cancellation);
        return HrStaffingMapper.staffingOverviewFromJson(requireMap(body));
      });

  Future<Result<List<ClassroomOption>>> getClassrooms({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.classrooms, cancellation: cancellation);
    return requireDataList(body).map(HrStaffingMapper.classroomOptionFromJson).toList(growable: false);
  });

  Future<Result<List<TeacherCandidate>>> getTeacherCandidates({Cancellation? cancellation}) => guardResult(() async {
    final body = await client.get(ApiEndpoints.classroomTeacherCandidates, cancellation: cancellation);
    return requireDataList(body).map(HrStaffingMapper.teacherCandidateFromJson).toList(growable: false);
  });

  Future<Result<void>> assignHomeroomTeacher(String classroomId, {String? teacherId}) => guardResult(() async {
    await client.put(ApiEndpoints.classroomHomeroomTeacher(classroomId), body: {'teacherId': teacherId});
  });

  Future<Result<void>> assignClassroomStaff(
    String classroomId, {
    String? homeroomTeacherId,
    List<String> supportTeacherIds = const [],
    int requiredTeachers = 1,
    List<int> teachingWeekdays = const [1, 2, 3, 4, 5],
  }) => guardResult(() async {
    await client.put(
      ApiEndpoints.hrStaffingClassroom(classroomId),
      body: <String, Object?>{
        'homeroomTeacherId': homeroomTeacherId,
        'supportTeacherIds': supportTeacherIds,
        'requiredTeachers': requiredTeachers,
        'teachingWeekdays': teachingWeekdays,
      },
    );
  });

  Future<Result<void>> createShift({
    required String employeeId,
    required String name,
    required String startTime,
    required String endTime,
    required List<int> weekdays,
    required String validFrom,
    required String validUntil,
  }) => guardResult(() async {
    await client.post(
      ApiEndpoints.hrStaffingShifts,
      body: <String, Object?>{
        'employeeId': employeeId,
        'name': name.trim(),
        'startTime': startTime,
        'endTime': endTime,
        'weekdays': weekdays,
        'validFrom': validFrom,
        'validUntil': validUntil,
      },
    );
  });

  Future<Result<void>> cancelShift(String shiftId) => guardResult(() async {
    await client.delete(ApiEndpoints.hrStaffingShift(shiftId));
  });

  Future<Result<void>> createReplacement({
    required String date,
    required String kind,
    required String absentEmployeeId,
    required String replacementEmployeeId,
    String? classroomId,
    String? shiftId,
    String note = '',
  }) => guardResult(() async {
    await client.post(
      ApiEndpoints.hrStaffingReplacements,
      body: <String, Object?>{
        'date': date,
        'kind': kind,
        'absentEmployeeId': absentEmployeeId,
        'replacementEmployeeId': replacementEmployeeId,
        if (classroomId != null && classroomId.isNotEmpty) 'classroomId': classroomId,
        if (shiftId != null && shiftId.isNotEmpty) 'shiftId': shiftId,
        'note': note.trim(),
      },
    );
  });

  Future<Result<void>> cancelReplacement(String replacementId) => guardResult(() async {
    await client.delete(ApiEndpoints.hrStaffingReplacement(replacementId));
  });

  Future<Result<List<HrStudentItem>>> searchStudents({
    String? search,
    String? classroomId,
    Cancellation? cancellation,
  }) => guardResult(() async {
    const maxPages = 10;
    final all = <HrStudentItem>[];
    final seenIds = <String>{};
    for (var page = 1; page <= maxPages; page++) {
      final body = await client.get(
        ApiEndpoints.students,
        query: {'search': search, 'classroomId': classroomId, 'limit': 50, if (page > 1) 'page': page},
        cancellation: cancellation,
      );
      final batch = requireDataList(body).map(HrStaffingMapper.studentFromJson).toList(growable: false);
      var added = 0;
      for (final student in batch) {
        if (student.id.isEmpty || seenIds.add(student.id)) {
          all.add(student);
          added++;
        }
      }
      final hasMore = PageInfo.fromJson(requireMap(body).obj('pagination'), fallbackCount: batch.length).hasMore;
      if (!hasMore || batch.isEmpty || added == 0) break;
    }
    return List.unmodifiable(all);
  });

  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(
    String studentId, {
    Cancellation? cancellation,
  }) => guardResult(() async {
    final body = await client.get(ApiEndpoints.studentTransferHistory(studentId), cancellation: cancellation);
    return requireDataList(body).map(HrStaffingMapper.transferRecordFromJson).toList(growable: false);
  });

  Future<Result<void>> transferStudent(
    String studentId, {
    required String toClassroomId,
    required String reason,
    String? effectiveDate,
    String? idempotencyKey,
  }) => guardResult(() async {
    // SECURITY/CONTRACT: POST /students/:id/transfer bắt buộc gửi Idempotency-Key (16-128 ký tự).
    final trimmedKey = idempotencyKey?.trim();
    final key = (trimmedKey != null && trimmedKey.length >= 16) ? trimmedKey : generateIdempotencyKey();
    await client.post(
      ApiEndpoints.studentTransfer(studentId),
      headers: {'Idempotency-Key': key},
      body: <String, Object?>{
        'toClassroomId': toClassroomId,
        'reason': reason.trim(),
        if (effectiveDate != null && effectiveDate.isNotEmpty) 'effectiveDate': effectiveDate,
      },
    );
  });
}
