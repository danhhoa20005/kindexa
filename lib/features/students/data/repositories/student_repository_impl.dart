import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/student.dart';
import '../../domain/repositories/student_repository.dart';
import '../mappers/student_mapper.dart';

/// Triển khai [StudentRepository] qua `/students`.
///
/// SECURITY: Không cache hồ sơ/sức khỏe trẻ; mỗi lần mở đều đọc từ server để
/// backend kiểm quyền theo phiên hiện tại.
class StudentRepositoryImpl implements StudentRepository {
  const StudentRepositoryImpl(this._client);

  final ApiClient _client;

  static bool _isActiveParentChildStatus(String rawStatus) {
    return switch (rawStatus.trim().toLowerCase()) {
      '' || 'enrolled' || 'temporarily_absent' || 'studying' || 'active' => true,
      _ => false,
    };
  }

  @override
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation}) {
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.students,
        query: {'limit': 50, 'status': 'all'},
        cancellation: cancellation,
      );
      final origin = _client.baseOrigin;
      return requireStrictDataList(body)
          .map((json) => StudentMapper.summary(json, baseOrigin: origin))
          .where((item) => _isActiveParentChildStatus(item.status))
          .toList(growable: false);
    });
  }

  @override
  Future<Result<StudentPage>> getClassStudents({
    required String classroomId,
    String search = '',
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) {
    final targetClassId = classroomId.trim();
    if (targetClassId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure(code: 'CLASSROOM_REQUIRED')));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.students,
        query: {'classroomId': targetClassId, 'search': search, 'page': page, 'limit': limit},
        cancellation: cancellation,
      );
      final origin = _client.baseOrigin;
      final items = requireStrictDataList(body)
          .map((json) => StudentMapper.summary(json, baseOrigin: origin))
          .toList(growable: false);
      for (final item in items) {
        final itemClassId = item.classroomId;
        if (itemClassId != null && itemClassId.isNotEmpty && itemClassId != targetClassId) {
          throw const AppException(ForbiddenFailure());
        }
      }
      final pagination = requireMap(body).obj('pagination');
      final info = PageInfo.fromJson(pagination, fallbackCount: items.length);
      return StudentPage(
        items: items,
        page: info.page,
        hasMore: info.hasMore,
        total: info.total,
        paginationVerified: _isStudentPaginationVerified(pagination, requestedPage: page, itemCount: items.length),
      );
    });
  }

  @override
  Future<Result<StudentDetail>> getStudentDetail(String studentId, {Cancellation? cancellation}) {
    final targetId = studentId.trim();
    if (targetId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.student(targetId), cancellation: cancellation);
      final detail = StudentMapper.detail(requireDataMap(body), baseOrigin: _client.baseOrigin);
      if (detail.summary.id.isNotEmpty && detail.summary.id != targetId) {
        throw const AppException(ForbiddenFailure());
      }
      return detail;
    });
  }

  @override
  Future<Result<List<StudentTransferRecord>>> getStudentTransferHistory(
    String studentId, {
    Cancellation? cancellation,
  }) {
    final targetId = studentId.trim();
    if (targetId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await _client.get(ApiEndpoints.studentTransferHistory(targetId), cancellation: cancellation);
      return requireDataList(body).map(StudentMapper.transferRecord).toList(growable: false);
    });
  }

  @override
  Future<Result<StudentDetail>> createStudent(CreateStudentInput input) {
    return guardResult(() async {
      final idemKey = input.idempotencyKey?.trim();
      final body = await _client.post(
        ApiEndpoints.students,
        body: input.toJson(),
        headers: (idemKey != null && idemKey.isNotEmpty) ? {'Idempotency-Key': idemKey} : null,
      );
      return StudentMapper.detail(requireDataMap(body), baseOrigin: _client.baseOrigin);
    });
  }

  @override
  Future<Result<StudentDetail>> updateStudentByTeacher(String studentId, UpdateStudentTeacherInput input) =>
      _guardStudentMutation(studentId, (targetId) => _client.put(ApiEndpoints.student(targetId), body: input.toJson()));

  @override
  Future<Result<StudentDetail>> upsertGrowthRecord(String studentId, UpsertGrowthRecordInput input) =>
      _guardStudentMutation(
        studentId,
        (targetId) => _client.post(ApiEndpoints.studentGrowthRecords(targetId), body: input.toJson()),
      );

  @override
  Future<Result<StudentDetail>> deleteGrowthRecord(String studentId, String recordId) {
    final targetRecordId = recordId.trim();
    if (targetRecordId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return _guardStudentMutation(
      studentId,
      (targetId) => _client.delete(ApiEndpoints.studentGrowthRecordById(targetId, targetRecordId)),
    );
  }

  @override
  Future<Result<StudentDetail>> addVaccination(String studentId, CreateVaccinationInput input) => _guardStudentMutation(
    studentId,
    (targetId) => _client.post(ApiEndpoints.studentVaccinations(targetId), body: input.toJson()),
  );

  @override
  Future<Result<StudentDetail>> deleteVaccination(String studentId, String vaxId) {
    final targetVaxId = vaxId.trim();
    if (targetVaxId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return _guardStudentMutation(
      studentId,
      (targetId) => _client.delete(ApiEndpoints.studentVaccinationById(targetId, targetVaxId)),
    );
  }

  Future<Result<StudentDetail>> _guardStudentMutation(
    String studentId,
    Future<Object?> Function(String targetId) request,
  ) {
    final targetId = studentId.trim();
    if (targetId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await request(targetId);
      final detail = StudentMapper.detail(requireDataMap(body), baseOrigin: _client.baseOrigin);
      if (detail.summary.id != targetId) {
        throw AppException(
          MalformedResponseFailure(
            message: 'Post-mutation studentId mismatch: expected "$targetId", got "${detail.summary.id}"',
          ),
        );
      }
      return detail;
    });
  }
}

bool _isStudentPaginationVerified(JsonMap? metadata, {required int requestedPage, required int itemCount}) {
  if (metadata == null) return false;
  final page = metadata.strictInt('page');
  final limit = metadata.strictInt('limit');
  final total = metadata.strictInt('total');
  final totalPages = metadata.strictInt('totalPages');
  if (page == null || limit == null || total == null || totalPages == null) return false;
  if (page < 1 || page != requestedPage || limit <= 0 || total < 0 || itemCount > limit || itemCount > total) {
    return false;
  }
  if (total == 0) {
    // Both existing empty-page conventions are usable; neither may carry items.
    return itemCount == 0 && page == 1 && (totalPages == 0 || totalPages == 1);
  }
  return totalPages >= 1 && page <= totalPages;
}
