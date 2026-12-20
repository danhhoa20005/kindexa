import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/pickup_entities.dart';
import '../../domain/repositories/pickup_repository.dart';
import '../mappers/pickup_mapper.dart';
import '../mappers/pickup_otp_mapper.dart';

/// Triển khai [PickupRepository] qua REST.
///
/// SECURITY: không cache danh sách đón trả xuống đĩa; không retry mutation.
class PickupRepositoryImpl implements PickupRepository {
  const PickupRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<Result<List<PickupRecord>>> getPickups({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  }) {
    final targetStudentId = studentId.trim();
    if (targetStudentId.isEmpty) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickups,
        query: {
          'studentId': targetStudentId,
          if (pickupDate != null && pickupDate.isNotEmpty) 'pickupDate': pickupDate,
        },
        cancellation: cancellation,
      );
      final items = requireStrictDataList(body).map(PickupMapper.record).toList(growable: false);
      for (final item in items) {
        if (item.studentId.isNotEmpty && item.studentId != targetStudentId) {
          throw const AppException(ForbiddenFailure());
        }
      }
      return items;
    });
  }

  @override
  Future<Result<PickupRecord>> createPickup(CreatePickupParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickups, body: PickupMapper.createBody(params));
      return PickupMapper.record(requireDataMap(body));
    });
  }

  @override
  Future<Result<String?>> saveParentAuthorizedPickers(SaveAuthorizedPickersParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickups, body: PickupMapper.saveAuthorizedPickersBody(params));
      final map = requireMap(body);
      if (map['success'] == false) {
        throw const AppException(MalformedResponseFailure(message: 'save_authorized_pickers reported success=false'));
      }
      return map.str('message');
    });
  }

  @override
  Future<Result<String?>> cancelPickup({required String pickupId, required String reason}) {
    return guardResult(() async {
      final body = await _client.patch(ApiEndpoints.pickupCancel(pickupId), body: {'reason': reason});
      return requireMap(body).str('message');
    });
  }

  @override
  Future<Result<PickupClassRoster>> getClassRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  }) {
    final targetClassId = classroomId.trim();
    final targetPickupDate = pickupDate.trim();
    if (targetClassId.isEmpty || !PickupMapper.isValidDateKey(targetPickupDate)) {
      return Future.value(const Result.failure(ValidationFailure()));
    }
    return guardResult(() async {
      final body = await _client.get(
        ApiEndpoints.pickupRoster(targetClassId),
        query: {'pickupDate': targetPickupDate},
        cancellation: cancellation,
      );
      return PickupMapper.classRoster(
        requireDataMap(body),
        expectedClassroomId: targetClassId,
        expectedPickupDate: targetPickupDate,
      );
    });
  }

  static String? _requireVerifiedMutationMessage(
    Object? body, {
    required Set<String> allowedStatuses,
    String? expectedPickupId,
    String? expectedStudentId,
    String? expectedPickupDate,
  }) {
    final map = requireMap(body);
    if (map['success'] == false) {
      throw const AppException(MalformedResponseFailure(message: 'Pickup mutation reported success=false on 2xx'));
    }
    final rawData = map['data'];
    if (rawData != null) {
      if (rawData is! Map<String, Object?>) {
        throw const AppException(MalformedResponseFailure(message: 'Pickup mutation data must be an object'));
      }
      final id = (rawData.id('_id') ?? rawData.id('id') ?? '').trim();
      final studentId = (rawData.id('studentId') ?? '').trim();
      final status = rawData.strOr('status').trim();
      final pickupDate = rawData.strOr('pickupDate').trim();
      if (id.isEmpty ||
          studentId.isEmpty ||
          !allowedStatuses.contains(status) ||
          (expectedPickupId != null && expectedPickupId.isNotEmpty && id != expectedPickupId) ||
          (expectedStudentId != null && expectedStudentId.isNotEmpty && studentId != expectedStudentId) ||
          (expectedPickupDate != null &&
              expectedPickupDate.isNotEmpty &&
              pickupDate.isNotEmpty &&
              pickupDate != expectedPickupDate)) {
        throw const AppException(MalformedResponseFailure(message: 'Pickup mutation post-condition mismatch'));
      }
    }
    return map.str('message');
  }

  @override
  Future<Result<String?>> confirmPickup(ConfirmPickupParams params) {
    return guardResult(() async {
      final body = await _client.patch(
        ApiEndpoints.pickupConfirm(params.pickupId),
        body: PickupMapper.confirmBody(params),
      );
      return _requireVerifiedMutationMessage(
        body,
        allowedStatuses: const {'confirmed'},
        expectedPickupId: params.pickupId.trim(),
      );
    });
  }

  @override
  Future<Result<String?>> directHandover(DirectHandoverParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.directHandover, body: PickupMapper.directHandoverBody(params));
      return _requireVerifiedMutationMessage(
        body,
        allowedStatuses: const {'confirmed'},
        expectedStudentId: params.studentId.trim(),
        expectedPickupDate: params.pickupDate.trim(),
      );
    });
  }

  @override
  Future<Result<String?>> undoHandover({required String pickupId, required String reason}) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupUndo(pickupId), body: {'reason': reason});
      return _requireVerifiedMutationMessage(
        body,
        allowedStatuses: const {'scheduled', 'cancelled'},
        expectedPickupId: pickupId.trim(),
      );
    });
  }

  @override
  Future<Result<PickupStudentSearchPage>> searchStudents({
    required String search,
    int page = 1,
    Cancellation? cancellation,
  }) {
    return guardResult(() async {
      // NOTE: Khoa `guardController.searchStudents` dùng query `search` (KHÔNG phải `q`).
      final body = await _client.get(
        ApiEndpoints.pickupStudentsSearch,
        query: {'search': search, 'page': page},
        cancellation: cancellation,
      );
      return PickupOtpMapper.searchPage(requireMap(body));
    });
  }

  @override
  Future<Result<PickupOtpChallenge>> requestPickupOtp(RequestPickupOtpParams params) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupOtp, body: PickupOtpMapper.requestOtpBody(params));
      return PickupOtpMapper.challenge(requireMap(body));
    });
  }

  @override
  Future<Result<PickupRecord>> verifyPickupOtp({required String challengeId, required String otp}) {
    return guardResult(() async {
      final body = await _client.post(ApiEndpoints.pickupOtpVerify(challengeId), body: {'otp': otp});
      return PickupMapper.record(requireDataMap(body));
    });
  }
}
