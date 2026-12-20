import 'package:equatable/equatable.dart';

/// Một dị ứng cụ thể của học sinh (dùng chung cho hồ sơ học sinh, sức khỏe,
/// yêu cầu cập nhật hồ sơ và cảnh báo dinh dưỡng lớp).
class StudentAllergyItem extends Equatable {
  const StudentAllergyItem({required this.allergen, this.severity = 'moderate', this.note = ''});

  /// Kiểm tra xem mã mức độ dị ứng có thuộc tập chuẩn backend (`mild` | `moderate` | `severe` | `anaphylaxis` hoặc rỗng) hay không.
  static bool isValidSeverity(String? raw) {
    final trimmed = raw?.trim().toLowerCase() ?? '';
    return trimmed.isEmpty ||
        trimmed == 'mild' ||
        trimmed == 'moderate' ||
        trimmed == 'severe' ||
        trimmed == 'anaphylaxis';
  }

  /// Chuẩn hóa mã mức độ dị ứng hợp lệ theo enum backend (`mild` | `moderate` | `severe` | `anaphylaxis`).
  static String normalizeSeverity(String? raw) => switch (raw?.trim().toLowerCase()) {
    'mild' => 'mild',
    'moderate' || '' || null => 'moderate',
    'severe' => 'severe',
    'anaphylaxis' => 'anaphylaxis',
    _ => throw FormatException('Invalid allergy severity: "$raw"'),
  };

  /// Kiểm tra mức dị ứng nguy hiểm cao (`severe` hoặc `anaphylaxis`).
  static bool isHighDangerSeverity(String? raw) {
    final trimmed = raw?.trim().toLowerCase() ?? '';
    return trimmed == 'severe' || trimmed == 'anaphylaxis';
  }

  final String allergen;
  final String severity;
  final String note;

  bool get isHighDanger => isHighDangerSeverity(severity);

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Thông tin tóm tắt học sinh (danh sách con / danh sách lớp / điểm danh).
class StudentSummary extends Equatable {
  const StudentSummary({
    required this.id,
    required this.fullName,
    this.studentCode = '',
    this.classroomId,
    this.className = '',
    this.birthDate,
    this.admissionDate,
    this.gender = '',
    this.status = '',
    this.avatarUrl = '',
    this.attendanceCardId = '',
  });

  final String id;
  final String fullName;
  final String studentCode;
  final String? classroomId;
  final String className;
  final DateTime? birthDate;
  final DateTime? admissionDate;
  final String gender;

  /// enrolled | temporarily_absent | ... (giá trị từ backend).
  final String status;

  /// URL hoặc data-URI ảnh chân dung khuôn mặt của bé (rỗng nếu chưa cập nhật).
  final String avatarUrl;

  /// Mã thẻ từ RFID điểm danh của bé (`attendanceCardId` trên nhánh Khoa; rỗng nếu chưa gán thẻ).
  final String attendanceCardId;

  bool get hasAttendanceCard => attendanceCardId.trim().isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    fullName,
    studentCode,
    classroomId,
    className,
    birthDate,
    admissionDate,
    gender,
    status,
    avatarUrl,
    attendanceCardId,
  ];
}

/// Chuẩn hóa mã mức độ dị ứng hợp lệ theo enum backend (`mild` | `moderate` | `severe`).
String normalizeAllergySeverity(String? raw) => StudentAllergyItem.normalizeSeverity(raw);

/// Tiện ích chuyển đổi & chuẩn hóa cho [StudentAllergyItem].
///
/// SAFETY: Luôn giữ nguyên `severity` và `note` khi hiển thị và khi gửi yêu cầu
/// cập nhật hồ sơ để không hạ mức cảnh báo dị ứng nặng của trẻ.
extension StudentAllergyItemX on StudentAllergyItem {
  /// Chuỗi hiển thị ngắn tương thích ngược với [StudentDetail.allergies].
  String get displayLabel {
    final trimmedAllergen = allergen.trim();
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) return trimmedAllergen;
    if (trimmedAllergen.isEmpty) return trimmedNote;
    return '$trimmedAllergen — $trimmedNote';
  }

  StudentAllergyItem normalized() =>
      StudentAllergyItem(allergen: allergen.trim(), severity: normalizeAllergySeverity(severity), note: note.trim());

  Map<String, Object?> toJson() => {
    'allergen': allergen.trim(),
    'severity': normalizeAllergySeverity(severity),
    'note': note.trim(),
  };
}

/// Thông tin bệnh nền có cấu trúc `{name, description, medication, note}`.
///
/// SAFETY: Lưu tách từng trường để khi phụ huynh chỉnh sửa tên/ghi chú bệnh nền,
/// mô tả chi tiết và thuốc đặc trị không bị ghi đè mất.
class StudentDiseaseInfo extends Equatable {
  const StudentDiseaseInfo({this.name = '', this.description = '', this.medication = '', this.note = ''});

  final String name;
  final String description;
  final String medication;
  final String note;

  bool get isEmpty =>
      name.trim().isEmpty && description.trim().isEmpty && medication.trim().isEmpty && note.trim().isEmpty;

  bool get isNotEmpty => !isEmpty;

  List<String> get parts => [
    name.trim(),
    description.trim(),
    medication.trim(),
    note.trim(),
  ].where((s) => s.isNotEmpty).toList(growable: false);

  String get summaryText => parts.join(' · ');

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'description': description.trim(),
    'medication': medication.trim(),
    'note': note.trim(),
  };

  @override
  List<Object?> get props => [name, description, medication, note];
}

/// Thông tin phụ huynh liên kết trong hồ sơ học sinh (dành cho giáo viên xem liên hệ).
class StudentParentContact extends Equatable {
  const StudentParentContact({
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.relationship = '',
    this.isPrimary = false,
  });

  final String fullName;
  final String phone;
  final String email;
  final String relationship;
  final bool isPrimary;

  Map<String, Object?> toJson() => {
    'fullName': fullName.trim(),
    if (phone.trim().isNotEmpty) 'phone': phone.trim(),
    if (email.trim().isNotEmpty) 'email': email.trim(),
    if (relationship.trim().isNotEmpty) 'relationship': relationship.trim(),
    'isPrimary': isPrimary,
  };

  @override
  List<Object?> get props => [fullName, phone, email, relationship, isPrimary];
}

/// Người được ủy quyền đón trẻ.
///
/// SECURITY: Không lưu số CCCD thô trong entity client; chỉ giữ cờ [hasIdentityCard]
/// và [id] (`_id`) để backend đối chiếu bảo toàn CCCD/ảnh khi duyệt cập nhật.
class AuthorizedPicker extends Equatable {
  const AuthorizedPicker({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.hasIdentityCard = false,
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final bool hasIdentityCard;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    relationship,
    hasIdentityCard,
    photoUrl,
    vehicleType,
    vehiclePlate,
    isActive,
  ];
}

/// Bản ghi tăng trưởng (chiều cao/cân nặng).
class GrowthRecord extends Equatable {
  const GrowthRecord({
    required this.date,
    this.heightCm,
    this.weightKg,
    this.note = '',
    this.id,
    this.month = '',
    this.bmi,
    this.nutritionStatus = '',
    this.recordedByName = '',
  });

  final String? id;
  final DateTime? date;
  final String month;
  final double? heightCm;
  final double? weightKg;
  final double? bmi;
  final String nutritionStatus;
  final String note;
  final String recordedByName;

  @override
  List<Object?> get props => [id, date, month, heightCm, weightKg, bmi, nutritionStatus, note, recordedByName];
}

/// Bản ghi tiêm chủng.
///
/// NOTE: [doseNumber] lưu riêng dạng số để tầng UI định dạng theo locale hiện tại
/// thay vì ghép chuỗi tiếng Việt cứng trong mapper.
class VaccinationRecord extends Equatable {
  const VaccinationRecord({
    required this.name,
    this.doseNumber,
    this.date,
    this.note = '',
    this.id,
    this.status = 'completed',
    this.facility = '',
    this.recordedByName = '',
  });

  final String? id;
  final String name;
  final int? doseNumber;
  final DateTime? date;
  final String status;
  final String facility;
  final String note;
  final String recordedByName;

  @override
  List<Object?> get props => [id, name, doseNumber, date, status, facility, note, recordedByName];
}

/// Một mốc lịch sử chuyển lớp của học sinh (`GET /students/:id/transfer-history`).
class StudentTransferRecord extends Equatable {
  const StudentTransferRecord({
    required this.id,
    this.fromClassName = '',
    this.toClassName = '',
    this.schoolYear = '',
    this.reason = '',
    this.effectiveDate,
    this.transferredByName = '',
  });

  final String id;
  final String fromClassName;
  final String toClassName;
  final String schoolYear;
  final String reason;
  final DateTime? effectiveDate;
  final String transferredByName;

  @override
  List<Object?> get props => [id, fromClassName, toClassName, schoolYear, reason, effectiveDate, transferredByName];
}

/// Hồ sơ chi tiết học sinh trong phạm vi được backend cho phép trả về.
///
/// SECURITY: Dữ liệu sức khỏe chỉ giữ trong bộ nhớ, không cache xuống đĩa.
class StudentDetail extends Equatable {
  const StudentDetail({
    required this.summary,
    this.schoolYear = '',
    this.address = '',
    this.nationality = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.healthInsuranceCode = '',
    this.bloodType = '',
    this.allergies = const [],
    this.allergyItems = const [],
    this.diseaseNote = '',
    this.diseaseInfo,
    this.conditions = const [],
    this.notes = '',
    this.growthRecords = const [],
    this.vaccinations = const [],
    this.authorizedPickers = const [],
    this.parents = const [],
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.emergencyContactRelationship = '',
    this.mealProvisionMode = 'school_meal',
    this.dietaryRestrictions = '',
    this.foodTexture = '',
  });

  final StudentSummary summary;
  final String schoolYear;
  final String address;
  final String nationality;
  final String ethnicity;
  final String birthPlace;
  final String healthInsuranceCode;
  final String bloodType;
  final List<String> allergies;
  final List<StudentAllergyItem> allergyItems;
  final String diseaseNote;
  final StudentDiseaseInfo? diseaseInfo;
  final List<String> conditions;
  final String notes;
  final List<GrowthRecord> growthRecords;
  final List<VaccinationRecord> vaccinations;
  final List<AuthorizedPicker> authorizedPickers;
  final List<StudentParentContact> parents;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactRelationship;
  final String mealProvisionMode;
  final String dietaryRestrictions;
  final String foodTexture;

  bool get bringsOwnMeal => mealProvisionMode.trim().toLowerCase() == 'bring_own_meal';

  /// Danh sách dị ứng có cấu trúc; tự suy diễn từ [allergies] cũ nếu caller chỉ truyền mảng chuỗi.
  List<StudentAllergyItem> get resolvedAllergyItems => allergyItems.isNotEmpty
      ? allergyItems
      : allergies
            .map((a) => a.trim())
            .where((a) => a.isNotEmpty)
            .map((a) => StudentAllergyItem(allergen: a))
            .toList(growable: false);

  /// Thông tin bệnh nền có cấu trúc; tự suy diễn từ [diseaseNote]/[conditions] cũ nếu cần.
  StudentDiseaseInfo? get resolvedDiseaseInfo {
    if (diseaseInfo != null && diseaseInfo!.isNotEmpty) return diseaseInfo;
    final trimmed = diseaseNote.trim();
    if (trimmed.isNotEmpty) return StudentDiseaseInfo(name: trimmed);
    if (conditions.isNotEmpty) {
      final joined = conditions.map((c) => c.trim()).where(sIsNotEmpty).join(' · ');
      if (joined.isNotEmpty) return StudentDiseaseInfo(name: joined);
    }
    return null;
  }

  static bool sIsNotEmpty(String s) => s.isNotEmpty;

  bool get hasHealthAlert =>
      allergies.isNotEmpty ||
      allergyItems.isNotEmpty ||
      diseaseNote.isNotEmpty ||
      (diseaseInfo?.isNotEmpty ?? false) ||
      conditions.isNotEmpty;

  @override
  List<Object?> get props => [
    summary,
    schoolYear,
    address,
    nationality,
    ethnicity,
    birthPlace,
    healthInsuranceCode,
    bloodType,
    allergies,
    allergyItems,
    diseaseNote,
    diseaseInfo,
    conditions,
    notes,
    growthRecords,
    vaccinations,
    authorizedPickers,
    parents,
    emergencyContactName,
    emergencyContactPhone,
    emergencyContactRelationship,
    mealProvisionMode,
    dietaryRestrictions,
    foodTexture,
  ];
}

/// Trang danh sách học sinh có phân trang.
class StudentPage extends Equatable {
  const StudentPage({
    required this.items,
    required this.page,
    required this.hasMore,
    required this.total,
    this.paginationVerified = false,
  });

  final List<StudentSummary> items;
  final int page;
  final bool hasMore;
  final int total;

  /// Metadata phân trang hiện diện và hợp lệ trước khi áp dụng giá trị dự phòng.
  /// Bắt buộc khi dùng tính đầy đủ của danh sách để đối soát thao tác ghi chưa xác nhận.
  /// Cờ kiểm chứng chỉ có trong ứng dụng, không được gửi lên API.
  final bool paginationVerified;

  @override
  List<Object?> get props => [items, page, hasMore, total, paginationVerified];
}

/// Dữ liệu đầu vào khi giáo viên thêm học sinh vào lớp phụ trách (`POST /students`).
///
/// SECURITY: Tuân thủ chặt `TEACHER_CREATE_FIELDS` trên backend — tuyệt đối không gửi
/// các trường ngoài danh mục cho phép để tránh bị từ chối `403`.
class CreateStudentInput extends Equatable {
  const CreateStudentInput({
    required this.classroomId,
    required this.fullName,
    required this.birthDateIso,
    required this.gender,
    this.studentCode = '',
    this.healthInsuranceCode = '',
    this.bloodType = '',
    this.address = '',
    this.nationality = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.notes = '',
    this.parents = const [],
    this.idempotencyKey,
  });

  final String classroomId;
  final String fullName;
  final String birthDateIso;
  final String gender;
  final String studentCode;
  final String healthInsuranceCode;
  final String bloodType;
  final String address;
  final String nationality;
  final String ethnicity;
  final String birthPlace;
  final String notes;
  final List<StudentParentContact> parents;

  /// Khóa khử trùng gửi qua HTTP header `Idempotency-Key` (tuyệt đối không đưa vào JSON body).
  final String? idempotencyKey;

  CreateStudentInput withIdempotencyKey(String key) => CreateStudentInput(
    classroomId: classroomId,
    fullName: fullName,
    birthDateIso: birthDateIso,
    gender: gender,
    studentCode: studentCode,
    healthInsuranceCode: healthInsuranceCode,
    bloodType: bloodType,
    address: address,
    nationality: nationality,
    ethnicity: ethnicity,
    birthPlace: birthPlace,
    notes: notes,
    parents: parents,
    idempotencyKey: key,
  );

  Map<String, Object?> toJson() => {
    'classroomId': classroomId.trim(),
    'fullName': fullName.trim(),
    'birthDate': birthDateIso.trim(),
    'gender': gender.trim(),
    if (studentCode.trim().isNotEmpty) 'studentCode': studentCode.trim(),
    if (healthInsuranceCode.trim().isNotEmpty) 'healthInsuranceCode': healthInsuranceCode.trim(),
    if (bloodType.trim().isNotEmpty) 'bloodType': bloodType.trim(),
    if (address.trim().isNotEmpty) 'address': address.trim(),
    if (nationality.trim().isNotEmpty) 'nationality': nationality.trim(),
    if (ethnicity.trim().isNotEmpty) 'ethnicity': ethnicity.trim(),
    if (birthPlace.trim().isNotEmpty) 'birthPlace': birthPlace.trim(),
    if (notes.trim().isNotEmpty) 'notes': notes.trim(),
    if (parents.isNotEmpty) 'parents': parents.map((p) => p.toJson()).toList(growable: false),
  };

  @override
  List<Object?> get props => [
    classroomId,
    fullName,
    birthDateIso,
    gender,
    studentCode,
    healthInsuranceCode,
    bloodType,
    address,
    nationality,
    ethnicity,
    birthPlace,
    notes,
    parents,
    idempotencyKey,
  ];
}

/// Dữ liệu đầu vào khi giáo viên cập nhật hồ sơ học sinh (`PUT /students/:id`).
///
/// SECURITY: Tuân thủ chặt `TEACHER_MUTABLE` (`healthInsuranceCode`, `bloodType`, `notes`, `avatar`).
class UpdateStudentTeacherInput extends Equatable {
  const UpdateStudentTeacherInput({this.healthInsuranceCode, this.bloodType, this.notes, this.avatar});

  final String? healthInsuranceCode;
  final String? bloodType;
  final String? notes;
  final String? avatar;

  Map<String, Object?> toJson() => {
    if (healthInsuranceCode != null) 'healthInsuranceCode': healthInsuranceCode!.trim(),
    if (bloodType != null) 'bloodType': bloodType!.trim(),
    if (notes != null) 'notes': notes!.trim(),
    if (avatar != null) 'avatar': avatar!.trim(),
  };

  @override
  List<Object?> get props => [healthInsuranceCode, bloodType, notes, avatar];
}

/// Dữ liệu đầu vào khi ghi nhận/cập nhật cân đo theo tháng (`POST /students/:id/growth-records`).
class UpsertGrowthRecordInput extends Equatable {
  const UpsertGrowthRecordInput({required this.month, required this.weightKg, required this.heightCm, this.note = ''});

  /// Định dạng `YYYY-MM` (ví dụ `2026-12`).
  final String month;
  final double weightKg;
  final double heightCm;
  final String note;

  Map<String, Object?> toJson() => {
    'month': month.trim(),
    'weightKg': weightKg,
    'heightCm': heightCm,
    if (note.trim().isNotEmpty) 'note': note.trim(),
  };

  @override
  List<Object?> get props => [month, weightKg, heightCm, note];
}

/// Dữ liệu đầu vào khi thêm mũi tiêm vào sổ tiêm chủng (`POST /students/:id/vaccinations`).
class CreateVaccinationInput extends Equatable {
  const CreateVaccinationInput({
    required this.vaccineName,
    this.doseNumber = 1,
    this.vaccinatedDateIso,
    this.status = 'completed',
    this.facility = '',
    this.note = '',
  });

  final String vaccineName;
  final int doseNumber;
  final String? vaccinatedDateIso;
  final String status;
  final String facility;
  final String note;

  Map<String, Object?> toJson() => {
    'vaccineName': vaccineName.trim(),
    'doseNumber': doseNumber,
    if (vaccinatedDateIso != null && vaccinatedDateIso!.trim().isNotEmpty) 'vaccinatedDate': vaccinatedDateIso!.trim(),
    'status': status.trim(),
    if (facility.trim().isNotEmpty) 'facility': facility.trim(),
    if (note.trim().isNotEmpty) 'note': note.trim(),
  };

  @override
  List<Object?> get props => [vaccineName, doseNumber, vaccinatedDateIso, status, facility, note];
}
