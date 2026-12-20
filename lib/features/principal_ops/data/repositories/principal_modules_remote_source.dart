import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../../domain/entities/principal_report_entities.dart';
import '../mappers/principal_operations_mapper.dart';
import '../mappers/principal_report_mapper.dart';
import 'principal_core_remote_source.dart';

/// Nguồn dữ liệu từ xa cho Điều hành trường (Tab 3) và Báo cáo (Tab 4).
class PrincipalModulesRemoteSource
    with _PrincipalClassStudentRemoteMixin, _PrincipalParentSecurityRemoteMixin, _PrincipalReportRemoteMixin {
  PrincipalModulesRemoteSource(this._client);

  @override
  final ApiClient _client;
}

/// Các endpoint quản trị lớp học và học sinh (Tab 3 — Lớp & HS).
mixin _PrincipalClassStudentRemoteMixin {
  ApiClient get _client;

  Future<Result<List<PrincipalClassroom>>> getClassrooms({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.classrooms, cancellation: cancellation);
      return requireDataList(body).map(PrincipalOperationsMapper.classroomFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> createClassroom({
    required String name,
    required String ageGroup,
    required int maxSize,
    required String schoolYear,
    String fullName = '',
    String campus = '',
  }) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.classrooms,
        body: {
          'name': name,
          'ageGroup': ageGroup,
          'maxSize': maxSize,
          'schoolYear': schoolYear,
          if (fullName.isNotEmpty) 'fullName': fullName,
          if (campus.isNotEmpty) 'campus': campus,
        },
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgClassroomCreated());
    });
  }

  Future<Result<List<TeacherCandidate>>> getTeacherCandidates({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.classroomTeacherCandidates, cancellation: cancellation);
      return requireDataList(body).map(PrincipalOperationsMapper.teacherCandidateFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> assignHomeroomTeacher({required String classroomId, String? teacherId}) {
    return guardResult(() async {
      final body = await _client.put(
        ApiEndpoints.classroomHomeroomTeacher(classroomId),
        body: {'teacherId': teacherId},
      );
      return PrincipalCoreRemoteSource.extractMsg(
        body,
        teacherId == null ? PureL10n.pPrinMsgHomeroomUnassigned() : PureL10n.pPrinMsgHomeroomAssigned(),
      );
    });
  }

  Future<Result<List<PrincipalStudent>>> getStudents({
    String? classroomId,
    String? search,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      const maxPages = 10;
      final all = <PrincipalStudent>[];
      final seenIds = <String>{};
      for (var page = 1; page <= maxPages; page++) {
        final body = await _client.get(
          ApiEndpoints.students,
          query: {
            'classroomId': classroomId,
            'search': search,
            'status': 'all',
            'limit': 60,
            if (page > 1) 'page': page,
          },
          cancellation: cancellation,
        );
        final batch = requireDataList(body).map(PrincipalOperationsMapper.studentFromJson).toList(growable: false);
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
  }

  Future<Result<String>> changeStudentStatus({required String studentId, required String status, String reason = ''}) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.studentStatus(studentId),
        body: {'status': status, 'reason': reason},
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgStudentStatusUpdated());
    });
  }

  Future<Result<String>> transferStudent({
    required String studentId,
    required String toClassroomId,
    required String reason,
    String? idempotencyKey,
  }) {
    return guardResult(() async {
      final trimmedKey = idempotencyKey?.trim();
      final key = (trimmedKey != null && trimmedKey.length >= 16) ? trimmedKey : generateIdempotencyKey();
      final body = await _client.post(
        ApiEndpoints.studentTransfer(studentId),
        headers: {'Idempotency-Key': key},
        body: {'toClassroomId': toClassroomId, 'reason': reason},
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgStudentTransferred());
    });
  }
}

/// Các endpoint phụ huynh, hồ sơ và an ninh cổng trường (Tab 3 — Phụ huynh & An ninh).
mixin _PrincipalParentSecurityRemoteMixin {
  ApiClient get _client;

  Future<Result<List<StudentLeaveItem>>> getStudentLeaveRequests({String? status, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.leaveRequests, query: {'status': status}, cancellation: cancellation);
      return requireDataList(body).map(PrincipalOperationsMapper.studentLeaveFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> reviewStudentLeave({required String id, required String decision, String reviewNote = ''}) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.leaveRequestReview(id),
        body: {'decision': decision, 'reviewNote': reviewNote},
      );
      return PrincipalCoreRemoteSource.extractMsg(
        body,
        decision == 'approved' ? PureL10n.pPrinMsgStudentLeaveApproved() : PureL10n.pPrinMsgStudentLeaveRejected(),
      );
    });
  }

  Future<Result<List<ParentFeedbackItem>>> getParentFeedback({String? status, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.parentFeedback,
        query: {'status': status},
        cancellation: cancellation,
      );
      return requireDataList(body).map(PrincipalOperationsMapper.parentFeedbackFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> respondParentFeedback({
    required String id,
    required String response,
    String status = 'responded',
  }) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.parentFeedbackRespond(id),
        body: {'response': response, 'status': status},
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgFeedbackResponded());
    });
  }

  Future<Result<List<ProfileChangeRequestItem>>> getProfileChangeRequests({
    String? status,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.profileChangeRequests,
        query: {'status': status},
        cancellation: cancellation,
      );
      return requireDataList(body).map(PrincipalOperationsMapper.profileChangeFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> reviewProfileChangeRequest({
    required String id,
    required String decision,
    String reviewNote = '',
  }) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.profileChangeRequestReview(id),
        body: {'decision': decision, 'reviewNote': reviewNote},
      );
      return PrincipalCoreRemoteSource.extractMsg(
        body,
        decision == 'approved' ? PureL10n.pPrinMsgProfileChangeApproved() : PureL10n.pPrinMsgProfileChangeRejected(),
      );
    });
  }

  Future<Result<GuardLiveDashboard>> getGuardDashboard({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.guardDashboard, cancellation: cancellation);
      return PrincipalOperationsMapper.guardDashboardFromJson(requireDataMap(body));
    });
  }

  Future<Result<List<SecurityIncidentItem>>> getSecurityIncidents({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.guardIncidents, cancellation: cancellation);
      return requireDataList(body).map(PrincipalOperationsMapper.securityIncidentFromJson).toList(growable: false);
    });
  }

  Future<Result<String>> acknowledgeIncident(String id) {
    return guardResult(() async {
      final body = await _client.patch(ApiEndpoints.guardIncidentAcknowledge(id));
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgIncidentAcknowledged());
    });
  }

  Future<Result<String>> closeIncident({required String id, required String resolutionNote}) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.guardIncident(id),
        body: {'status': 'closed', 'resolutionNote': resolutionNote},
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pPrinMsgIncidentClosed());
    });
  }

  Future<Result<PrincipalTeacherContinuitySummary>> getTeacherContinuity({String? date, Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.teacherContinuityOverview,
        query: {if (date != null && date.isNotEmpty) 'date': date},
        cancellation: cancellation,
      );
      final data = requireDataMap(body);
      final summary = data.obj('summary');
      final alerts = data.objList('alerts');
      return PrincipalTeacherContinuitySummary(
        date: data.strOr('date'),
        criticalUnassignedCount: summary?.intOr('criticalUnassignedCount', 0) ?? 0,
        absentTeacherClassCount: summary?.intOr('absentTeacherClassCount', 0) ?? 0,
        orphanReferenceClassCount: summary?.intOr('orphanReferenceClassCount', 0) ?? 0,
        alertCount: alerts.length,
      );
    });
  }

  Future<Result<String>> reconcileTeacherContinuity({bool autoPromoteSupport = true}) {
    return guardResult(() async {
      final body = await _client.post(
        ApiEndpoints.teacherContinuityReconcile,
        body: {'autoPromoteSupport': autoPromoteSupport},
      );
      return PrincipalCoreRemoteSource.extractMsg(body, PureL10n.pHrContinuityReconciledFallback());
    });
  }
}

/// Các endpoint báo cáo tổng hợp trường học (Tab 4).
mixin _PrincipalReportRemoteMixin {
  ApiClient get _client;

  Future<Result<AccountingSummaryReport>> getAccountingSummary(String month, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.accountingSummary,
        query: {'month': month},
        cancellation: cancellation,
      );
      return PrincipalReportMapper.accountingSummaryFromJson(requireDataMap(body));
    });
  }

  Future<Result<FinancePeriodReport>> getFinanceReport(String period, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.financeReport, query: {'period': period}, cancellation: cancellation);
      return PrincipalReportMapper.financePeriodFromJson(requireDataMap(body));
    });
  }

  Future<Result<ClassQualityReport>> getClassQualityReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.classQualityReport,
        query: {'startDate': startDate, 'endDate': endDate},
        cancellation: cancellation,
      );
      return PrincipalReportMapper.classQualityFromJson(requireDataMap(body));
    });
  }

  Future<Result<GuardSummaryReport>> getGuardReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.guardReports,
        query: {'startDate': startDate, 'endDate': endDate},
        cancellation: cancellation,
      );
      return PrincipalReportMapper.guardReportFromJson(requireDataMap(body));
    });
  }

  Future<Result<List<HrAuditEntry>>> getHrAudit({
    required String fromDate,
    required String toDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.hrAudit,
        query: {'fromDate': fromDate, 'toDate': toDate, 'page': 1},
        cancellation: cancellation,
      );
      return PrincipalReportMapper.hrAuditListFromJson(requireDataMap(body));
    });
  }

  Future<Result<AbsenceReport>> getAbsenceReport({
    required String startDate,
    required String endDate,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.attendanceAbsenceReport,
        query: {'startDate': startDate, 'endDate': endDate},
        cancellation: cancellation,
      );
      return PrincipalReportMapper.absenceReportFromJson(requireDataMap(body));
    });
  }

  Future<Result<DailyServingsReport>> getDailyServings(String date, {Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.mealServingsDaily, query: {'date': date}, cancellation: cancellation);
      return PrincipalReportMapper.dailyServingsFromJson(requireDataMap(body));
    });
  }
}
