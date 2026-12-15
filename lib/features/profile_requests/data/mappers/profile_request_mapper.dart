import '../../../../core/network/api_response.dart';
import '../../domain/entities/profile_change_request.dart';

/// Mapper DTO cho `/student-profile-change-requests`.
abstract final class ProfileRequestMapper {
  static ProfileChangeRequest fromJson(JsonMap json) {
    final changesMap = json.obj('changes') ?? const <String, Object?>{};
    return ProfileChangeRequest(
      id: json.id('_id') ?? '',
      studentId: json.id('studentId') ?? '',
      studentName: json.strOr('studentName'),
      className: json.strOr('className'),
      changes: formatProfileChangeEntries(changesMap),
      status: json.strOr('status', 'pending'),
      reviewNote: json.strOr('reviewNote'),
      reviewerName: json.strOr('reviewerName'),
      createdAt: json.dateTime('createdAt'),
      reviewedAt: json.dateTime('reviewedAt'),
    );
  }
}
