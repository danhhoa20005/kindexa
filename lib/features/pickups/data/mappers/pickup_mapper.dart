import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/pickup_entities.dart';

/// Mapper DTO đón trả trẻ — đối chiếu response thực tế từ `/pickups/*`.
///
/// SECURITY:
/// - Cố ý bỏ qua `pickupQrPayload` và `pickupCode` để không bao giờ rò rỉ hoặc hiển thị mã QR/OTP.
/// - Kiểm tra nghiêm ngặt phạm vi `(classroomId, pickupDate)`, `studentId` duy nhất và liên kết
///   `scheduledPickup` / `confirmedPickup` theo hợp đồng fail-closed (`HN9-006`).
abstract final class PickupMapper {
  static final RegExp _plainDatePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// Kiểm tra khóa ngày nghiệp vụ chuẩn `yyyy-MM-dd` hợp lệ trên lịch thực.
  static bool isValidDateKey(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || !_plainDatePattern.hasMatch(trimmed)) return false;
    final parsed = SchoolTime.parseDateKey(trimmed);
    return parsed != null && SchoolTime.dateKey(parsed) == trimmed;
  }

  static PickerInfo pickerInfo(JsonMap? json) {
    if (json == null) return const PickerInfo();
    final photoUrl = _sanitizePhotoUrl(json.strOr('photoURL'));
    final rawHasPhoto = json.boolOr('hasPhoto');
    return PickerInfo(
      pickerId: json.id('pickerId') ?? json.id('_id') ?? '',
      fullName: json.strOr('fullName'),
      phone: json.strOr('phone'),
      relationship: json.strOr('relationship'),
      hasPhoto: photoUrl != null || rawHasPhoto,
      photoUrl: photoUrl,
      vehicleType: json.strOr('vehicleType'),
      vehiclePlate: json.strOr('vehiclePlate'),
    );
  }

  /// SECURITY: chỉ chấp nhận URL ảnh `http://` hoặc `https://` hợp lệ.
  static String? _sanitizePhotoUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https') || uri.host.isEmpty) {
      return null;
    }
    return trimmed;
  }

  static PickupRecord record(JsonMap json, {String fallbackDate = ''}) => PickupRecord(
    id: (json.id('_id') ?? json.id('id') ?? '').trim(),
    studentId: (json.id('studentId') ?? '').trim(),
    studentName: json.str('studentName') ?? json.obj('studentId')?.str('fullName') ?? '',
    className: json.str('className') ?? json.obj('classroomId')?.str('name') ?? '',
    pickupDate: _dateKey(json.str('pickupDate')) ?? fallbackDate,
    expectedPickupTime: json.strOr('expectedPickupTime'),
    picker: pickerInfo(json.obj('picker')),
    status: json.strOr('status'),
    note: json.strOr('note'),
    confirmationNote: json.strOr('confirmationNote'),
    confirmedByName: json.strOr('confirmedByName'),
    confirmedAt: json.dateTime('confirmedAt'),
    cancellationReason: json.strOr('cancellationReason'),
    authorizationMethod: json.strOr('authorizationMethod', 'registered'),
  );

  static PickupOption option(JsonMap json) => PickupOption(
    key: json.str('key') ?? json.id('pickerId') ?? json.id('_id') ?? '',
    pickerId: json.id('pickerId') ?? '',
    fullName: json.strOr('fullName'),
    phone: json.strOr('phone'),
    relationship: json.strOr('relationship'),
  );

  static PickupRosterItem rosterItem(JsonMap json, {required String pickupDate, String classroomId = ''}) {
    final studentId = (json.id('studentId') ?? json.id('_id') ?? '').trim();
    if (studentId.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing studentId in pickup roster item'));
    }
    final scheduledPickup = _strictLinkedPickup(
      json['scheduledPickup'],
      fieldName: 'scheduledPickup',
      expectedStudentId: studentId,
      expectedPickupDate: pickupDate,
      expectedClassroomId: classroomId,
    );
    final confirmedPickup = _strictLinkedPickup(
      json['confirmedPickup'],
      fieldName: 'confirmedPickup',
      expectedStudentId: studentId,
      expectedPickupDate: pickupDate,
      expectedClassroomId: classroomId,
    );
    final explicitConfirmedId = (json.id('confirmedPickupId') ?? '').trim();
    if (confirmedPickup != null && explicitConfirmedId.isNotEmpty && explicitConfirmedId != confirmedPickup.id) {
      throw const AppException(MalformedResponseFailure(message: 'Mismatched confirmedPickupId in pickup roster item'));
    }
    return PickupRosterItem(
      studentId: studentId,
      studentCode: json.strOr('studentCode'),
      fullName: json.strOr('fullName'),
      className: json.strOr('className'),
      attendanceStatus: json.strOr('attendanceStatus', 'unmarked'),
      isPresentToday: json.boolOr('isPresentToday'),
      checkInTime: json.dateTime('checkInTime'),
      pickerOptions: json
          .strictObjList('pickerOptions')
          .map(option)
          .where((o) => o.key.isNotEmpty || o.pickerId.isNotEmpty)
          .toList(growable: false),
      scheduledPickup: scheduledPickup,
      confirmedPickup: confirmedPickup,
      confirmedPickupId: explicitConfirmedId.isNotEmpty ? explicitConfirmedId : confirmedPickup?.id,
      departed: json.boolOr('departed'),
      departedAt: json.dateTime('departedAt'),
      departedPickerName: json.strOr('departedPickerName'),
      departedRelationship: json.strOr('departedRelationship'),
      departedConfirmedBy: json.strOr('departedConfirmedBy'),
    );
  }

  static PickupRecord? _strictLinkedPickup(
    Object? raw, {
    required String fieldName,
    required String expectedStudentId,
    required String expectedPickupDate,
    required String expectedClassroomId,
  }) {
    if (raw == null) return null;
    if (raw is! Map) {
      throw AppException(MalformedResponseFailure(message: 'Expected JSON object for "$fieldName"'));
    }
    final subMap = raw.map((key, value) => MapEntry(key.toString(), value));
    final pickupId = (subMap.id('_id') ?? subMap.id('id') ?? '').trim();
    if (pickupId.isEmpty) {
      throw AppException(MalformedResponseFailure(message: 'Missing _id in "$fieldName"'));
    }
    final subStudentId = (subMap.id('studentId') ?? '').trim();
    if (subStudentId.isEmpty || subStudentId != expectedStudentId) {
      throw AppException(MalformedResponseFailure(message: 'Mismatched studentId in "$fieldName"'));
    }
    if (subMap.containsKey('pickupDate') && subMap['pickupDate'] != null) {
      final rawSubDate = subMap['pickupDate'];
      final subDate = rawSubDate is String ? _dateKey(rawSubDate) : null;
      if (subDate == null || (expectedPickupDate.isNotEmpty && subDate != expectedPickupDate)) {
        throw AppException(MalformedResponseFailure(message: 'Mismatched pickupDate in "$fieldName"'));
      }
    }
    if (subMap.containsKey('classroomId') && subMap['classroomId'] != null) {
      final subClassId = (subMap.id('classroomId') ?? '').trim();
      if (subClassId.isEmpty || (expectedClassroomId.isNotEmpty && subClassId != expectedClassroomId)) {
        throw AppException(MalformedResponseFailure(message: 'Mismatched classroomId in "$fieldName"'));
      }
    }
    return record(subMap, fallbackDate: expectedPickupDate);
  }

  static PickupClassRoster classRoster(JsonMap data, {String? expectedClassroomId, String? expectedPickupDate}) {
    final classroom = data.obj('classroom');
    final classroomId = (classroom?.id('_id') ?? '').trim();
    if (classroom == null || classroomId.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing classroom._id in pickup roster'));
    }
    final targetClassId = expectedClassroomId?.trim() ?? '';
    if (targetClassId.isNotEmpty && classroomId != targetClassId) {
      throw const AppException(MalformedResponseFailure(message: 'Pickup roster classroomId mismatch'));
    }

    if (expectedPickupDate != null && !isValidDateKey(expectedPickupDate)) {
      throw const AppException(MalformedResponseFailure(message: 'Invalid requested pickupDate'));
    }
    final rawPickupDate = data['pickupDate'];
    if (rawPickupDate is! String || rawPickupDate.trim().isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing pickupDate in pickup roster'));
    }
    final pickupDate = _dateKey(rawPickupDate);
    if (pickupDate == null) {
      throw const AppException(MalformedResponseFailure(message: 'Unparseable pickupDate in pickup roster'));
    }
    if (expectedPickupDate != null && pickupDate != expectedPickupDate.trim()) {
      throw const AppException(MalformedResponseFailure(message: 'Pickup roster pickupDate mismatch'));
    }

    if (!data.containsKey('roster') || data['roster'] is! List) {
      throw const AppException(MalformedResponseFailure(message: 'Missing or invalid pickup roster list'));
    }

    final seenStudentIds = <String>{};
    final items = <PickupRosterItem>[];
    for (final rawItem in data.strictObjList('roster')) {
      final item = rosterItem(rawItem, pickupDate: pickupDate, classroomId: classroomId);
      if (!seenStudentIds.add(item.studentId)) {
        throw const AppException(MalformedResponseFailure(message: 'Duplicate studentId in pickup roster'));
      }
      items.add(item);
    }

    final summaryJson = data.obj('summary') ?? const <String, Object?>{};
    return PickupClassRoster(
      classroomId: classroomId,
      classroomName: classroom.strOr('name'),
      pickupDate: pickupDate,
      summary: PickupRosterSummary(
        totalStudents: summaryJson.intOr('totalStudents', items.length),
        presentCount: summaryJson.intOr('presentCount'),
        departedCount: summaryJson.intOr('departedCount'),
        waitingCount: summaryJson.intOr('waitingCount'),
      ),
      roster: List<PickupRosterItem>.unmodifiable(items),
    );
  }

  static JsonMap createBody(CreatePickupParams params) => {
    'studentId': params.studentId,
    'pickerId': params.pickerId,
    'pickupDate': params.pickupDate,
    if (params.expectedPickupTime.isNotEmpty) 'expectedPickupTime': params.expectedPickupTime,
    if (params.note.isNotEmpty) 'note': params.note,
  };

  static JsonMap confirmBody(ConfirmPickupParams params) => {
    'identityVerified': true,
    'confirmationNote': params.confirmationNote,
    'photoCompared': params.photoCompared,
    'vehicleCompared': params.vehicleCompared,
    if (params.forceAbsentHandover) 'forceAbsentHandover': true,
  };

  static JsonMap directHandoverBody(DirectHandoverParams params) => {
    'studentId': params.studentId,
    'pickupDate': params.pickupDate,
    if (params.pickerId.isNotEmpty) 'pickerId': params.pickerId,
    if (params.pickerKey.isNotEmpty) 'pickerKey': params.pickerKey,
    if (params.note.isNotEmpty) 'note': params.note,
    if (params.forceAbsentHandover) 'forceAbsentHandover': true,
    if (params.skipAfternoonSnack) 'skipAfternoonSnack': true,
  };

  static JsonMap saveAuthorizedPickersBody(SaveAuthorizedPickersParams params) => {
    'mode': 'save_authorized_pickers',
    'studentId': params.studentId.trim(),
    'authorizedPickers': [
      for (final p in params.authorizedPickers)
        <String, Object?>{
          if (p.id.trim().isNotEmpty) '_id': p.id.trim(),
          'fullName': p.fullName.trim(),
          'phone': p.phone.trim(),
          if (p.relationship.trim().isNotEmpty) 'relationship': p.relationship.trim(),
          if (p.identityCard != null && p.identityCard!.trim().isNotEmpty) 'identityCard': p.identityCard!.trim(),
          if (p.photoUrl.trim().isNotEmpty) 'photoURL': p.photoUrl.trim(),
          if (p.vehicleType.trim().isNotEmpty) 'vehicleType': p.vehicleType.trim(),
          if (p.vehiclePlate.trim().isNotEmpty) 'vehiclePlate': p.vehiclePlate.trim().toUpperCase(),
          'isActive': p.isActive,
        },
    ],
  };

  static String? _dateKey(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (_plainDatePattern.hasMatch(trimmed)) {
      final parsed = SchoolTime.parseDateKey(trimmed);
      return parsed == null ? null : SchoolTime.dateKey(parsed);
    }
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) return SchoolTime.dateKey(parsed);
    final fallback = SchoolTime.parseDateKey(trimmed);
    return fallback == null ? null : SchoolTime.dateKey(fallback);
  }
}
