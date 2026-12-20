import '../../../../core/localization/app_locale.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../mappers/hr_staffing_mapper.dart';
import '../repositories/hr_ops_base.dart';

/// Nguồn dữ liệu API cho chuyển lớp học sinh, gán thẻ RFID và giám sát liên tục giáo viên.
mixin HrStudentContinuityRemote on HrOpsBaseRepository {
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

  Future<Result<HrTeacherContinuityReport>> getTeacherContinuity({required String date, Cancellation? cancellation}) =>
      guardResult(() async {
        final body = await client.get(
          ApiEndpoints.teacherContinuityOverview,
          query: {'date': date},
          cancellation: cancellation,
        );
        return HrStaffingMapper.teacherContinuityFromJson(requireDataMap(body));
      });

  Future<Result<String>> reconcileTeacherContinuity({String? classroomId, bool autoPromoteSupport = false}) =>
      guardResult(() async {
        final body = await client.post(
          ApiEndpoints.teacherContinuityReconcile,
          body: <String, Object?>{
            if (classroomId != null && classroomId.isNotEmpty) 'classroomId': classroomId,
            'autoPromoteSupport': autoPromoteSupport,
          },
        );
        return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pHrContinuityReconciledFallback());
      });

  Future<Result<String>> updateStudentAttendanceCard(String studentId, {required String attendanceCardId}) =>
      guardResult(() async {
        final body = await client.put(
          ApiEndpoints.studentAttendanceCard(studentId),
          body: {'attendanceCardId': attendanceCardId.trim()},
        );
        return AppLocale.serverMessageOr(requireMap(body).str('message'), PureL10n.pHrStudentRfidUpdatedFallback());
      });
}
