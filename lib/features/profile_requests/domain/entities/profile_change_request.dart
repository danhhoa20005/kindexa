import 'package:equatable/equatable.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../students/domain/entities/student.dart';

part 'profile_change_diff.dart';

/// Danh sách whitelist trường phụ huynh được phép đề nghị thay đổi, đối chiếu
/// trực tiếp với `studentProfileChangeRequestController.js`.
abstract final class ProfileChangeWhitelist {
  static const allowedFields = <String>{
    'fullName',
    'birthDate',
    'gender',
    'address',
    'nationality',
    'ethnicity',
    'birthPlace',
    'healthInsuranceCode',
    'bloodType',
    'allergies',
    'disease',
    'emergencyContact',
    'authorizedPickers',
  };

  static const validBloodTypes = <String>['', 'A', 'B', 'AB', 'O', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const validGenders = <String>['', 'male', 'female'];

  static const maxFullNameLength = 120;
  static const maxPickers = 10;
  static const maxVehicleTypeLength = 80;
  static const maxVehiclePlateLength = 20;
}

/// Một trường thay đổi đã được định dạng để hiển thị trong lịch sử yêu cầu.
class ProfileChangeEntry extends Equatable {
  const ProfileChangeEntry({required this.field, required this.displayValue});

  final String field;
  final String displayValue;

  @override
  List<Object?> get props => [field, displayValue];
}

/// Định dạng map `changes` thành danh sách [ProfileChangeEntry] nhất quán cho cả mapper và đối soát.
List<ProfileChangeEntry> formatProfileChangeEntries(Map<String, Object?> changesMap) {
  final entries = <ProfileChangeEntry>[];
  for (final entry in changesMap.entries) {
    entries.add(ProfileChangeEntry(field: entry.key, displayValue: _formatChangeDisplayValue(entry.value)));
  }
  return List<ProfileChangeEntry>.unmodifiable(entries);
}

String _formatChangeDisplayValue(Object? value) {
  if (value == null) return '—';
  if (value is String) return value.trim().isEmpty ? '—' : value.trim();
  if (value is num || value is bool) return value.toString();
  if (value is List<Object?>) {
    if (value.isEmpty) return '—';
    final parts = value
        .where((item) => !(item is Map<String, Object?> && item['isActive'] == false))
        .map(_formatChangeItem)
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return parts.isEmpty ? '—' : parts.join('; ');
  }
  if (value is Map<String, Object?>) {
    final formatted = _formatChangeMap(value);
    return formatted.isEmpty ? '—' : formatted;
  }
  return '—';
}

String _formatChangeItem(Object? item) {
  if (item is String) return PreschoolEnums.allergenEntryLabel(item);
  if (item is Map<String, Object?>) return _formatChangeMap(item);
  return item?.toString() ?? '';
}

String _formatChangeMap(Map<String, Object?> map) {
  if (map['isActive'] == false) return '';
  String strOf(String key) => map[key] is String ? (map[key]! as String).trim() : '';
  final rawAllergen = strOf('allergen');
  if (rawAllergen.isNotEmpty) {
    final rawSeverity = strOf('severity');
    final head = PreschoolEnums.formatAllergyDisplay(
      allergen: rawAllergen,
      severity: rawSeverity,
      includeAllSeverities: rawSeverity.isNotEmpty,
    );
    final note = strOf('note');
    return [head, if (note.isNotEmpty) note].where((s) => s.isNotEmpty).join(' · ');
  }
  final relation = strOf('relationship');
  final vehicleType = strOf('vehicleType');
  final preferred = <String>[
    strOf('fullName'),
    strOf('name'),
    if (relation.isNotEmpty) PreschoolEnums.pickerRelationLabel(relation),
    strOf('phone'),
    if (vehicleType.isNotEmpty) PreschoolEnums.vehicleTypeLabel(vehicleType),
    strOf('vehiclePlate'),
    strOf('description'),
    strOf('medication'),
    strOf('note'),
  ].where((s) => s.isNotEmpty).toList(growable: false);
  if (preferred.isNotEmpty) return preferred.join(' · ');

  final fallback = map.entries
      .where((e) => e.key != '_id' && e.key != 'isActive' && e.value != null)
      .map((e) => '${e.value}'.trim())
      .where((s) => s.isNotEmpty)
      .toList(growable: false);
  return fallback.join(' · ');
}

/// Một yêu cầu cập nhật hồ sơ học sinh đã gửi lên nhà trường.
class ProfileChangeRequest extends Equatable {
  const ProfileChangeRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.className = '',
    this.changes = const [],
    this.status = 'pending',
    this.reviewNote = '',
    this.reviewerName = '',
    this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final List<ProfileChangeEntry> changes;
  final String status;
  final String reviewNote;
  final String reviewerName;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    changes,
    status,
    reviewNote,
    reviewerName,
    createdAt,
    reviewedAt,
  ];
}

/// Dữ liệu một người được phép đón trong form chỉnh sửa.
///
/// SECURITY/SAFETY: Giữ nguyên [id] (`_id`) và [photoUrl] từ hồ sơ gốc để khi
/// duyệt yêu cầu, backend đối chiếu lại người đón cũ và bảo toàn CCCD/ảnh gốc.
class EditablePickerInput extends Equatable {
  const EditablePickerInput({
    this.id = '',
    this.localKey = '',
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  factory EditablePickerInput.fromEntity(AuthorizedPicker picker) => EditablePickerInput(
    id: picker.id.trim(),
    localKey: picker.id.trim(),
    fullName: picker.fullName.trim(),
    phone: picker.phone.trim(),
    relationship: picker.relationship.trim(),
    photoUrl: picker.photoUrl.trim(),
    vehicleType: picker.vehicleType.trim(),
    vehiclePlate: picker.vehiclePlate.trim().toUpperCase(),
    isActive: picker.isActive,
  );

  final String id;

  /// Khóa ổn định cục bộ cho người đón mới chưa có `_id` để giữ nguyên FocusNode/IME khi thêm/xóa thẻ.
  final String localKey;
  final String fullName;
  final String phone;
  final String relationship;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;
  final bool isActive;

  EditablePickerInput normalized() => EditablePickerInput(
    id: id.trim(),
    localKey: localKey,
    fullName: fullName.trim(),
    phone: phone.trim(),
    relationship: relationship.trim(),
    photoUrl: photoUrl.trim(),
    vehicleType: vehicleType.trim(),
    vehiclePlate: vehiclePlate.trim().toUpperCase(),
    isActive: isActive,
  );

  Map<String, Object?> toJson() => {
    if (id.trim().isNotEmpty) '_id': id.trim(),
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'relationship': relationship.trim(),
    if (photoUrl.trim().isNotEmpty) 'photoURL': photoUrl.trim(),
    'vehicleType': vehicleType.trim(),
    'vehiclePlate': vehiclePlate.trim().toUpperCase(),
    'isActive': isActive,
  };

  @override
  List<Object?> get props => [id, fullName, phone, relationship, photoUrl, vehicleType, vehiclePlate, isActive];
}

/// Bản nháp thông tin người dùng chỉnh sửa trên form cập nhật hồ sơ.
class ProfileChangeFormInput extends Equatable {
  const ProfileChangeFormInput({
    required this.address,
    required this.bloodType,
    required this.allergiesRaw,
    required this.diseaseNote,
    required this.emergencyName,
    required this.emergencyPhone,
    required this.authorizedPickers,
    this.fullName = '',
    this.birthDate = '',
    this.gender = '',
    this.nationality = '',
    this.emergencyRelationship = '',
    this.healthInsuranceCode = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.pendingAllergySeverity = 'moderate',
    this.allergyItems,
    this.diseaseInfo,
  });

  final String fullName;
  final String birthDate;
  final String gender;
  final String address;
  final String nationality;
  final String bloodType;
  final String allergiesRaw;
  final String pendingAllergySeverity;
  final String diseaseNote;
  final String emergencyName;
  final String emergencyPhone;
  final String emergencyRelationship;
  final String healthInsuranceCode;
  final String ethnicity;
  final String birthPlace;
  final List<EditablePickerInput> authorizedPickers;

  /// Danh sách dị ứng có cấu trúc từ trình sửa dị ứng (giữ nguyên `severity` và `note`).
  final List<StudentAllergyItem>? allergyItems;

  /// Thông tin bệnh nền có cấu trúc nếu caller truyền đầy đủ cả 4 trường.
  final StudentDiseaseInfo? diseaseInfo;

  @override
  List<Object?> get props => [
    fullName,
    birthDate,
    gender,
    address,
    nationality,
    bloodType,
    allergiesRaw,
    diseaseNote,
    emergencyName,
    emergencyPhone,
    emergencyRelationship,
    healthInsuranceCode,
    ethnicity,
    birthPlace,
    pendingAllergySeverity,
    authorizedPickers,
    allergyItems,
    diseaseInfo,
  ];
}
