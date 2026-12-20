import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/allergy_safety_parser.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/student.dart';

/// Mapper DTO học sinh — đối chiếu response `/students`, `/students/:id`
/// và `/students/:id/transfer-history` đã kiểm chứng runtime.
abstract final class StudentMapper {
  static const int _maxDataUriLength = 2800000;
  static final RegExp _dataUriImagePrefix = RegExp(r'^data:image/(?:jpeg|jpg|png|webp);base64,', caseSensitive: false);
  static final RegExp _yearMonthPattern = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

  /// Chuẩn hóa đường dẫn ảnh khuôn mặt học sinh từ trường `avatar` của backend:
  /// - Chấp nhận HTTPS hợp lệ, ảnh nhúng `data:image/...;base64,...` (<= ~2MB) hoặc đường dẫn
  ///   tương đối (`/uploads/...`) nối vào [baseOrigin].
  /// - Không cho phép `http://` ở môi trường HTTPS để tránh rò rỉ dữ liệu trẻ em qua cleartext.
  static String resolveAvatarUrl(String? raw, {Uri? baseOrigin}) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return '';
    if (_dataUriImagePrefix.hasMatch(trimmed)) {
      return trimmed.length <= _maxDataUriLength ? trimmed : '';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return '';
    if (uri.hasScheme) {
      final scheme = uri.scheme.toLowerCase();
      if (scheme == 'https' && uri.host.isNotEmpty) return trimmed;
      if (scheme == 'http' && uri.host.isNotEmpty && baseOrigin?.scheme.toLowerCase() == 'http') {
        return trimmed;
      }
      return '';
    }
    if (baseOrigin == null) return '';
    final resolved = baseOrigin.resolveUri(uri);
    final resolvedScheme = resolved.scheme.toLowerCase();
    if ((resolvedScheme == 'https' || resolvedScheme == 'http') && resolved.host.isNotEmpty) {
      return resolved.toString();
    }
    return '';
  }

  static StudentSummary summary(JsonMap json, {Uri? baseOrigin}) {
    final id = json.id('_id')?.trim() ?? '';
    if (id.isEmpty) {
      throw const AppException(MalformedResponseFailure(message: 'Missing student _id'));
    }
    final rawAvatar = json.str('avatar') ?? json.str('avatarUrl') ?? json.str('photoUrl') ?? json.str('photoURL');
    return StudentSummary(
      id: id,
      fullName: json.strOr('fullName'),
      studentCode: json.strOr('studentCode'),
      classroomId: json.id('currentClassroomId') ?? json.id('classroomId'),
      className: json.str('currentClassName') ?? json.strOr('className'),
      birthDate: json.dateTime('birthDate'),
      admissionDate: json.dateTime('admissionDate') ?? json.dateTime('enrollmentDate'),
      gender: _normalizeGender(json.strOr('gender')),
      status: json.strOr('status'),
      avatarUrl: resolveAvatarUrl(rawAvatar, baseOrigin: baseOrigin),
      attendanceCardId: json.strOr('attendanceCardId').trim(),
    );
  }

  static StudentDetail detail(JsonMap json, {Uri? baseOrigin}) {
    final emergency = json.obj('emergencyContact') ?? const <String, Object?>{};
    final allergyItems = _allergyItems(json);
    final diseaseInfo = _diseaseInfo(json);
    final conditions = _conditions(json, diseaseInfo);
    return StudentDetail(
      summary: summary(json, baseOrigin: baseOrigin),
      schoolYear: json.strOr('schoolYear'),
      address: json.strOr('address'),
      nationality: json.strOr('nationality'),
      ethnicity: json.strOr('ethnicity'),
      birthPlace: json.strOr('birthPlace'),
      healthInsuranceCode: json.strOr('healthInsuranceCode'),
      bloodType: json.strOr('bloodType'),
      allergies: allergyItems.map((item) => item.displayLabel).toList(growable: false),
      allergyItems: allergyItems,
      diseaseNote: diseaseInfo?.summaryText ?? conditions.join(' · '),
      diseaseInfo: diseaseInfo,
      conditions: conditions,
      notes: json.strOr('notes'),
      growthRecords: json.objList('growthRecords').map(_growth).toList(growable: false)..sort(_compareGrowthRecords),
      vaccinations: json.strictObjList('vaccinations').map(_vaccination).toList(growable: false),
      authorizedPickers: json
          .strictObjList('authorizedPickers')
          .map((item) => picker(item, baseOrigin: baseOrigin))
          .where((p) => p.isActive)
          .toList(growable: false),
      parents: json.objList('parents').map(_parentContact).where((p) => p.fullName.isNotEmpty).toList(growable: false),
      emergencyContactName: emergency.strOr('name'),
      emergencyContactPhone: emergency.strOr('phone'),
      emergencyContactRelationship: emergency.strOr('relationship'),
      mealProvisionMode: _normalizeMealProvisionMode(json.strOr('mealProvisionMode')),
      dietaryRestrictions: json.strOr('dietaryRestrictions').trim(),
      foodTexture: json.strOr('foodTexture').trim(),
    );
  }

  static String _normalizeMealProvisionMode(String raw) =>
      raw.trim().toLowerCase() == 'bring_own_meal' ? 'bring_own_meal' : 'school_meal';

  static StudentParentContact _parentContact(JsonMap json) => StudentParentContact(
    fullName: json.strOr('fullName').trim(),
    phone: json.strOr('phone').trim(),
    email: json.strOr('email').trim(),
    relationship: json.strOr('relationship').trim(),
    isPrimary: json.boolOr('isPrimary'),
  );

  static AuthorizedPicker picker(JsonMap json, {Uri? baseOrigin}) {
    if (json.containsKey('isActive') && json['isActive'] != null && json['isActive'] is! bool) {
      throw const AppException(MalformedResponseFailure(message: 'Invalid picker isActive'));
    }
    return AuthorizedPicker(
      id: json.id('_id') ?? json.strOr('pickerId'),
      fullName: json.strOr('fullName'),
      phone: json.strOr('phone').trim(),
      relationship: json.strOr('relationship'),
      hasIdentityCard: json.boolOr('hasIdentityCard') || json.strOr('identityCard').trim().isNotEmpty,
      photoUrl: resolveAvatarUrl(json.str('photoURL') ?? json.str('photoUrl'), baseOrigin: baseOrigin),
      vehicleType: json.strOr('vehicleType'),
      vehiclePlate: json.strOr('vehiclePlate'),
      isActive: json.boolOr('isActive', true),
    );
  }

  static StudentTransferRecord transferRecord(JsonMap json) => StudentTransferRecord(
    id: json.id('_id') ?? json.strOr('id'),
    fromClassName: json.strOr('fromClassName').trim(),
    toClassName: json.strOr('toClassName').trim(),
    schoolYear: json.strOr('schoolYear').trim(),
    reason: json.strOr('reason').trim(),
    effectiveDate: json.dateTime('effectiveDate') ?? json.dateTime('createdAt'),
    transferredByName: json.strOr('transferredByName').trim(),
  );

  /// Chuẩn hóa giới tính về mã chuẩn (`male` | `female` | `other`) để UI dịch theo locale.
  static String _normalizeGender(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return switch (trimmed.toLowerCase()) {
      'male' || 'm' || 'nam' => 'male',
      'female' || 'f' || 'nữ' || 'nu' => 'female',
      'other' || 'khác' || 'khac' => 'other',
      _ => trimmed,
    };
  }

  /// `allergies` có thể là mảng string cũ hoặc mảng `{allergen, severity, note}`.
  /// SECURITY (`HN9-004` Child Safety): Fail-closed qua [AllergySafetyParser] cho mọi sai lệch kiểu/mức độ.
  static List<StudentAllergyItem> _allergyItems(JsonMap json) {
    final entries = AllergySafetyParser.parseStrictAllergyEntries(json['allergies'], fieldName: 'allergies');
    return List<StudentAllergyItem>.unmodifiable([
      for (final entry in entries)
        StudentAllergyItem(allergen: entry.allergen, severity: entry.severity, note: entry.note),
    ]);
  }

  /// `disease` có thể là object `{name, description, medication, note}`, chuỗi cũ hoặc danh sách chuỗi cũ.
  static StudentDiseaseInfo? _diseaseInfo(JsonMap json) {
    if (json.containsKey('medicalNotes')) {
      AllergySafetyParser.strictOptionalString(json, 'medicalNotes', context: 'student detail');
    }
    if (json['disease'] is List) {
      final list = AllergySafetyParser.parseStrictAllergenStrings(json, 'disease');
      return list.isEmpty ? null : StudentDiseaseInfo(name: list.join(', '));
    }
    final parsed = AllergySafetyParser.parseStrictDiseaseEntry(json['disease'], fieldName: 'disease');
    if (parsed == null) return null;
    return StudentDiseaseInfo(
      name: parsed.name,
      description: parsed.description,
      medication: parsed.medication,
      note: parsed.note,
    );
  }

  static List<String> _conditions(JsonMap json, StudentDiseaseInfo? diseaseInfo) {
    if (json['disease'] is List) {
      return AllergySafetyParser.parseStrictAllergenStrings(json, 'disease');
    }
    return diseaseInfo?.parts ?? const [];
  }

  static int _compareGrowthRecords(GrowthRecord a, GrowthRecord b) {
    final keyCmp = _growthChronologicalKey(a).compareTo(_growthChronologicalKey(b));
    if (keyCmp != 0) return keyCmp;
    return (a.date?.toUtc() ?? DateTime.utc(0)).compareTo(b.date?.toUtc() ?? DateTime.utc(0));
  }

  static DateTime _growthChronologicalKey(GrowthRecord record) {
    final match = _yearMonthPattern.firstMatch(record.month.trim());
    if (match != null) {
      return DateTime.utc(int.parse(match.group(1)!), int.parse(match.group(2)!), 1);
    }
    return record.date?.toUtc() ?? DateTime.utc(0);
  }

  static GrowthRecord _growth(JsonMap json) {
    final month = json.str('month');
    final measured = json.dateTime('measuredAt') ?? (month == null ? null : DateTime.tryParse('$month-01'));
    double? toPositiveDouble(String key) {
      final value = switch (json[key]) {
        final num n => n.toDouble(),
        final String s => double.tryParse(s.trim()),
        _ => null,
      };
      if (value == null || !value.isFinite || value <= 0) return null;
      return value;
    }

    return GrowthRecord(
      id: json.id('_id'),
      date: measured,
      month: month?.trim() ?? '',
      heightCm: toPositiveDouble('heightCm'),
      weightKg: toPositiveDouble('weightKg'),
      bmi: toPositiveDouble('bmi'),
      nutritionStatus: json.strOr('nutritionStatus').trim(),
      note: json.strOr('note'),
      recordedByName: json.strOr('recordedByName').trim(),
    );
  }

  static VaccinationRecord _vaccination(JsonMap json) {
    final dose = json.integer('doseNumber');
    final name = json.str('vaccineName') ?? json.strOr('name');
    final rawStatus = json.str('status')?.trim().toLowerCase() ?? '';
    final status = switch (rawStatus) {
      'completed' => 'completed',
      'scheduled' => 'scheduled',
      'missed' => 'missed',
      _ => throw const AppException(MalformedResponseFailure(message: 'Invalid vaccination status')),
    };
    return VaccinationRecord(
      id: json.id('_id'),
      name: name,
      doseNumber: dose != null && dose > 0 ? dose : null,
      date: json.dateTime('vaccinatedDate') ?? json.dateTime('date'),
      status: status,
      facility: json.strOr('facility').trim(),
      note: json.strOr('note'),
      recordedByName: json.strOr('recordedByName').trim(),
    );
  }
}
