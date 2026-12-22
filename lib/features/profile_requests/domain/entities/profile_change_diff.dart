part of 'profile_change_request.dart';

/// Giá trị hiển thị ban đầu trong ô nhập bệnh nền để khớp chính xác với [buildProfileChangesDiff].
String baselineDiseaseFieldValue(StudentDetail detail) {
  final info = detail.resolvedDiseaseInfo;
  if (info == null) return '';
  if (info.name.isNotEmpty) return info.name;
  return info.summaryText;
}

/// Gộp danh sách dị ứng có cấu trúc hiện tại với chuỗi mới gõ thêm, luôn ưu tiên
/// giữ lại `severity` và `note` của dị nguyên đã tồn tại trong [baselineItems].
List<StudentAllergyItem> mergeAllergyInputs({
  required List<StudentAllergyItem> current,
  required String pendingRaw,
  String defaultSeverity = 'moderate',
  List<StudentAllergyItem> baselineItems = const [],
}) {
  final baselineLookup = _buildAllergyLookup(baselineItems);
  final seen = <String>{};
  final merged = <StudentAllergyItem>[];

  for (final raw in current) {
    final normalized = raw.normalized();
    if (normalized.allergen.isEmpty) continue;
    final key = normalized.allergen.toLowerCase();
    if (seen.add(key)) merged.add(normalized);
  }

  for (final token in _parseAllergies(pendingRaw)) {
    final lookupKey = token.toLowerCase();
    final matched = baselineLookup[lookupKey];
    final item = matched ?? StudentAllergyItem(allergen: token, severity: normalizeAllergySeverity(defaultSeverity));
    final key = item.allergen.toLowerCase();
    if (seen.add(key)) merged.add(item);
  }
  return List<StudentAllergyItem>.unmodifiable(merged);
}

/// Tính map `changes` chỉ chứa đúng những trường người dùng thực sự thay đổi so với [baseline].
///
/// NOTE: Backend áp dụng `student.set(changes)` khi duyệt, nên gửi thừa trường
/// chưa đổi có thể ghi đè không cần thiết hoặc gây xung đột duyệt.
///
/// SAFETY: Không bao giờ hạ `severity` của dị ứng sẵn có về `moderate`, không làm
/// mất `disease.description`/`disease.medication`, và luôn giữ `_id` người đón để
/// backend bảo toàn CCCD/ảnh gốc.
Map<String, Object?> buildProfileChangesDiff({required ProfileChangeFormInput input, StudentDetail? baseline}) {
  final changes = <String, Object?>{};

  final fullName = input.fullName.trim();
  final baseFullName = baseline?.summary.fullName.trim() ?? '';
  if (baseline != null ? (fullName.isNotEmpty && fullName != baseFullName) : fullName.isNotEmpty) {
    changes['fullName'] = fullName;
  }

  final birthDate = input.birthDate.trim();
  final baseBirthDate = baseline?.summary.birthDate != null ? _studentDateIso(baseline!.summary.birthDate!) : '';
  if (baseline != null ? (birthDate.isNotEmpty && birthDate != baseBirthDate) : birthDate.isNotEmpty) {
    changes['birthDate'] = birthDate;
  }

  final gender = input.gender.trim().toLowerCase();
  final baseGender = baseline?.summary.gender.trim().toLowerCase() ?? '';
  if ((gender == 'male' || gender == 'female') && (baseline == null || gender != baseGender)) {
    changes['gender'] = gender;
  }

  final address = input.address.trim();
  final baseAddress = baseline?.address.trim() ?? '';
  if (baseline != null ? address != baseAddress : address.isNotEmpty) {
    changes['address'] = address;
  }

  final nationality = input.nationality.trim();
  final baseNationality = baseline?.nationality.trim() ?? '';
  if (baseline != null ? (nationality.isNotEmpty && nationality != baseNationality) : nationality.isNotEmpty) {
    changes['nationality'] = nationality;
  }

  final healthInsuranceCode = input.healthInsuranceCode.trim().toUpperCase();
  final baseHealthInsuranceCode = baseline?.healthInsuranceCode.trim().toUpperCase() ?? '';
  if (baseline != null ? healthInsuranceCode != baseHealthInsuranceCode : healthInsuranceCode.isNotEmpty) {
    changes['healthInsuranceCode'] = healthInsuranceCode;
  }

  final ethnicity = input.ethnicity.trim();
  final baseEthnicity = baseline?.ethnicity.trim() ?? '';
  if (baseline != null ? (ethnicity.isNotEmpty && ethnicity != baseEthnicity) : ethnicity.isNotEmpty) {
    changes['ethnicity'] = ethnicity;
  }

  final birthPlace = input.birthPlace.trim();
  final baseBirthPlace = baseline?.birthPlace.trim() ?? '';
  if (baseline != null ? (birthPlace.isNotEmpty && birthPlace != baseBirthPlace) : birthPlace.isNotEmpty) {
    changes['birthPlace'] = birthPlace;
  }

  final bloodType = input.bloodType.trim().toUpperCase();
  final baseBloodType = baseline?.bloodType.trim().toUpperCase() ?? '';
  if (baseline != null ? bloodType != baseBloodType : bloodType.isNotEmpty) {
    changes['bloodType'] = bloodType;
  }

  final baseAllergies =
      baseline?.resolvedAllergyItems.map((e) => e.normalized()).where((e) => e.allergen.isNotEmpty).toList() ??
      const <StudentAllergyItem>[];
  final allergies = _resolveSubmittedAllergies(input, baseAllergies);
  if (baseline != null ? !_listEquals(allergies, baseAllergies) : allergies.isNotEmpty) {
    changes['allergies'] = allergies.map((a) => a.toJson()).toList(growable: false);
  }

  final diseaseChange = _buildDiseaseDiff(input, baseline);
  if (diseaseChange != null) {
    changes['disease'] = diseaseChange;
  }

  final emergencyName = input.emergencyName.trim();
  final emergencyPhone = input.emergencyPhone.trim();
  final baseEmergencyName = baseline?.emergencyContactName.trim() ?? '';
  final baseEmergencyPhone = baseline?.emergencyContactPhone.trim() ?? '';
  final baseEmergencyRelation = baseline?.emergencyContactRelationship.trim() ?? '';
  // SAFETY (Khoa): Khi caller không truyền relationship mới thì bảo toàn relationship gốc
  // để backend không ghi đè thành chuỗi rỗng khi duyệt yêu cầu.
  final emergencyRelation = input.emergencyRelationship.trim().isNotEmpty
      ? input.emergencyRelationship.trim()
      : baseEmergencyRelation;
  final emergencyChanged = baseline != null
      ? (emergencyName != baseEmergencyName ||
            emergencyPhone != baseEmergencyPhone ||
            emergencyRelation != baseEmergencyRelation)
      : (emergencyName.isNotEmpty || emergencyPhone.isNotEmpty || emergencyRelation.isNotEmpty);
  if (emergencyChanged) {
    changes['emergencyContact'] = <String, Object?>{
      'name': emergencyName,
      'phone': emergencyPhone,
      'relationship': emergencyRelation,
    };
  }

  final pickers = input.authorizedPickers.where((p) => p.isActive).map((p) => p.normalized()).toList(growable: false);
  final basePickers =
      baseline?.authorizedPickers
          .where((p) => p.isActive)
          .map(EditablePickerInput.fromEntity)
          .toList(growable: false) ??
      const <EditablePickerInput>[];
  final inactiveBasePickers =
      baseline?.authorizedPickers
          .where((p) => !p.isActive)
          .map(EditablePickerInput.fromEntity)
          .toList(growable: false) ??
      const <EditablePickerInput>[];
  if (baseline != null ? !_listEquals(pickers, basePickers) : pickers.isNotEmpty) {
    final fullPickers = [...pickers, ...inactiveBasePickers];
    changes['authorizedPickers'] = fullPickers.map((p) => p.toJson()).toList(growable: false);
  }

  return Map<String, Object?>.unmodifiable(
    Map.fromEntries(changes.entries.where((e) => ProfileChangeWhitelist.allowedFields.contains(e.key))),
  );
}

Map<String, StudentAllergyItem> _buildAllergyLookup(List<StudentAllergyItem> items) {
  final lookup = <String, StudentAllergyItem>{};
  for (final raw in items) {
    final normalized = raw.normalized();
    if (normalized.allergen.isEmpty) continue;
    lookup.putIfAbsent(normalized.allergen.toLowerCase(), () => normalized);
    final labelKey = normalized.displayLabel.toLowerCase();
    if (labelKey.isNotEmpty) lookup.putIfAbsent(labelKey, () => normalized);
  }
  return lookup;
}

List<StudentAllergyItem> _resolveSubmittedAllergies(
  ProfileChangeFormInput input,
  List<StudentAllergyItem> baseAllergies,
) {
  return mergeAllergyInputs(
    current: input.allergyItems ?? const [],
    pendingRaw: input.allergiesRaw,
    defaultSeverity: input.pendingAllergySeverity,
    baselineItems: baseAllergies,
  );
}

Map<String, Object?>? _buildDiseaseDiff(ProfileChangeFormInput input, StudentDetail? baseline) {
  final baseInfo = baseline?.resolvedDiseaseInfo;
  if (input.diseaseInfo != null) {
    final normalized = StudentDiseaseInfo(
      name: input.diseaseInfo!.name.trim(),
      description: input.diseaseInfo!.description.trim(),
      medication: input.diseaseInfo!.medication.trim(),
      note: input.diseaseInfo!.note.trim(),
    );
    final changed = baseline != null
        ? (normalized.isEmpty ? baseInfo != null : normalized != baseInfo)
        : normalized.isNotEmpty;
    return changed ? normalized.toJson() : null;
  }

  final trimmed = input.diseaseNote.trim();
  final basePrimary = baseInfo == null ? '' : (baseInfo.name.isNotEmpty ? baseInfo.name : baseInfo.summaryText);
  final baseSummary = baseline != null && baseline.diseaseNote.trim().isNotEmpty
      ? baseline.diseaseNote.trim()
      : (baseInfo?.summaryText ?? '');
  final changed = baseline != null ? (trimmed != basePrimary && trimmed != baseSummary) : trimmed.isNotEmpty;
  if (!changed) return null;
  if (trimmed.isEmpty) {
    return const <String, Object?>{'name': '', 'description': '', 'medication': '', 'note': ''};
  }
  // SAFETY: Bảo toàn mô tả y tế và thuốc đang dùng từ hồ sơ gốc khi sửa tên/ghi chú bệnh nền.
  return <String, Object?>{
    'name': trimmed,
    'description': baseInfo?.description ?? '',
    'medication': baseInfo?.medication ?? '',
    'note': baseInfo?.note ?? '',
  };
}

List<String> _parseAllergies(String raw) {
  final seen = <String>{};
  final result = <String>[];
  for (final part in raw.split(RegExp(r'[,\n;]+'))) {
    final trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    if (seen.add(trimmed.toLowerCase())) result.add(trimmed);
  }
  return List<String>.unmodifiable(result);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

String _studentDateIso(DateTime dt) {
  final d = dt.isUtc ? dt.add(const Duration(hours: 7)) : dt;
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}
