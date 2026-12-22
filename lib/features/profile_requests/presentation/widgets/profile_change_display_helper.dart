import 'package:flutter/material.dart';

import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../students/domain/entities/student.dart';

/// Tiện ích hiển thị nhãn trường và đối chiếu giá trị cũ/mới cho yêu cầu sửa hồ sơ.
abstract final class ProfileChangeDisplayHelper {
  static String fieldLabel(BuildContext context, String field) {
    final l10n = context.l10n;
    return switch (field) {
      'fullName' => l10n.rdProfReqFieldFullName,
      'birthDate' => l10n.rdProfReqFieldBirthDate,
      'gender' => l10n.rdProfReqFieldGender,
      'address' => l10n.profileReqFieldAddress,
      'nationality' => l10n.rdProfReqFieldNationality,
      'ethnicity' => l10n.rdProfReqFieldEthnicity,
      'birthPlace' => l10n.rdProfReqFieldBirthPlace,
      'healthInsuranceCode' => l10n.profileReqFieldHealthInsuranceCode,
      'bloodType' => l10n.profileReqFieldBloodType,
      'allergies' => l10n.profileReqFieldAllergies,
      'disease' => l10n.profileReqFieldDisease,
      'emergencyContact' => l10n.profileReqFieldEmergencyContact,
      'authorizedPickers' => l10n.profileReqFieldAuthorizedPickers,
      _ => field,
    };
  }

  /// Trích giá trị hiện tại từ [student] cho [field]; trả `l10n.rdProfReqCurrentEmpty` nếu trống.
  ///
  /// SECURITY (`P-10`): Mặc định che mã BHYT (`healthInsuranceCode`) bằng [PrivacyMask.code]
  /// trong danh sách/lịch sử yêu cầu để chống nhìn trộm thông tin định danh trẻ.
  static String currentValueForField(
    BuildContext context, {
    required String field,
    required StudentDetail? student,
    required String locale,
    bool maskSensitive = true,
  }) {
    final l10n = context.l10n;
    if (student == null) return l10n.rdProfReqCurrentEmpty;

    final raw = switch (field) {
      'fullName' => student.summary.fullName.trim(),
      'birthDate' => student.summary.birthDate != null ? Formatters.date(student.summary.birthDate, locale) : '',
      'gender' => _genderLabelOrEmpty(context, student.summary.gender),
      'address' => student.address.trim(),
      'nationality' => student.nationality.trim(),
      'ethnicity' =>
        student.ethnicity.trim().isEmpty ? '' : PreschoolEnums.ethnicityLabel(student.ethnicity.trim(), locale),
      'birthPlace' => student.birthPlace.trim(),
      'healthInsuranceCode' =>
        student.healthInsuranceCode.trim().isEmpty
            ? ''
            : (maskSensitive
                  ? PrivacyMask.code(student.healthInsuranceCode.trim(), revealed: false)
                  : student.healthInsuranceCode.trim()),
      'bloodType' => student.bloodType.trim(),
      'allergies' =>
        student.resolvedAllergyItems
            .map(
              (a) => PreschoolEnums.formatAllergyDisplay(
                allergen: a.allergen,
                severity: a.severity,
                note: a.note,
                locale: locale,
                includeAllSeverities: true,
              ),
            )
            .where((s) => s.isNotEmpty)
            .join('; '),
      'disease' => student.resolvedDiseaseInfo?.summaryText ?? student.diseaseNote.trim(),
      'emergencyContact' => [
        student.emergencyContactName.trim(),
        if (student.emergencyContactRelationship.trim().isNotEmpty)
          PreschoolEnums.pickerRelationLabel(student.emergencyContactRelationship.trim(), locale),
        student.emergencyContactPhone.trim(),
      ].where((s) => s.isNotEmpty).join(' · '),
      'authorizedPickers' =>
        student.authorizedPickers
            .where((p) => p.isActive)
            .map(
              (p) => [
                p.fullName.trim(),
                if (p.relationship.trim().isNotEmpty) PreschoolEnums.pickerRelationLabel(p.relationship.trim(), locale),
                p.phone.trim(),
                if (p.vehicleType.trim().isNotEmpty) PreschoolEnums.vehicleTypeLabel(p.vehicleType.trim(), locale),
                p.vehiclePlate.trim(),
              ].where((s) => s.isNotEmpty).join(' · '),
            )
            .where((s) => s.isNotEmpty)
            .join('; '),
      _ => '',
    };

    final cleaned = raw.trim();
    if (cleaned.isEmpty || cleaned == '—') return l10n.rdProfReqCurrentEmpty;
    return cleaned;
  }

  /// Định dạng giá trị đề nghị từ `ProfileChangeEntry.displayValue` (lịch sử yêu cầu).
  static String proposedValueForEntry(
    BuildContext context, {
    required String field,
    required String rawDisplayValue,
    required String locale,
    bool maskSensitive = true,
  }) {
    final trimmed = rawDisplayValue.trim();
    if (trimmed.isEmpty || trimmed == '—') return context.l10n.rdProfReqCurrentEmpty;
    return switch (field) {
      'birthDate' => _formatBirthDateString(trimmed, locale),
      'gender' => _genderLabelOrFallback(context, trimmed),
      'ethnicity' => PreschoolEnums.ethnicityLabel(trimmed, locale),
      'healthInsuranceCode' => maskSensitive ? PrivacyMask.code(trimmed, revealed: false) : trimmed,
      _ => trimmed,
    };
  }

  /// Định dạng giá trị đề nghị từ map `changes` trước khi gửi (dùng cho bảng xem trước).
  static String proposedValueFromDiffObject(
    BuildContext context, {
    required String field,
    required Object? rawValue,
    required String locale,
  }) {
    final formatted = _formatRawObject(rawValue, locale);
    return proposedValueForEntry(
      context,
      field: field,
      rawDisplayValue: formatted,
      locale: locale,
      maskSensitive: false,
    );
  }

  static String _formatBirthDateString(String raw, String locale) {
    final parsed = SchoolTime.parseDateKey(raw);
    if (parsed != null) return Formatters.date(parsed, locale);
    return raw;
  }

  static String _genderLabelOrEmpty(BuildContext context, String raw) {
    final l10n = context.l10n;
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) return '';
    if (lower == 'male' || lower == 'm' || lower == 'nam' || lower == l10n.healthGenderMale.toLowerCase()) {
      return l10n.healthGenderMale;
    }
    if (lower == 'female' || lower == 'f' || lower == 'nu' || lower == l10n.healthGenderFemale.toLowerCase()) {
      return l10n.healthGenderFemale;
    }
    if (lower == 'other' || lower == 'khac' || lower == l10n.healthGenderOther.toLowerCase()) {
      return l10n.healthGenderOther;
    }
    return raw.trim();
  }

  static String _genderLabelOrFallback(BuildContext context, String raw) {
    final mapped = _genderLabelOrEmpty(context, raw);
    return mapped.isEmpty ? raw : mapped;
  }

  static String _formatRawObject(Object? value, String locale) {
    if (value == null) return '—';
    if (value is String) return value.trim().isEmpty ? '—' : value.trim();
    if (value is num || value is bool) return value.toString();
    if (value is List<Object?>) {
      if (value.isEmpty) return '—';
      final parts = value
          .where((item) => !(item is Map<String, Object?> && item['isActive'] == false))
          .map((item) => _formatRawItem(item, locale))
          .where((s) => s.isNotEmpty)
          .toList(growable: false);
      return parts.isEmpty ? '—' : parts.join('; ');
    }
    if (value is Map<String, Object?>) {
      final formatted = _formatRawMap(value, locale);
      return formatted.isEmpty ? '—' : formatted;
    }
    return '—';
  }

  static String _formatRawItem(Object? item, String locale) {
    if (item is String) return item.trim();
    if (item is Map<String, Object?>) return _formatRawMap(item, locale);
    return item?.toString() ?? '';
  }

  static String _formatRawMap(Map<String, Object?> map, String locale) {
    String strOf(String key) => (map[key] as String?)?.trim() ?? '';
    if (map['isActive'] == false) return '';
    final rawAllergen = strOf('allergen');
    if (rawAllergen.isNotEmpty) {
      final rawSeverity = strOf('severity');
      final formattedHead = PreschoolEnums.formatAllergyDisplay(
        allergen: rawAllergen,
        severity: rawSeverity,
        locale: locale,
        includeAllSeverities: rawSeverity.isNotEmpty,
      );
      final rawNote = strOf('note');
      return [formattedHead, if (rawNote.isNotEmpty) rawNote].where((s) => s.isNotEmpty).join(' · ');
    }
    final relation = strOf('relationship');
    final vehicleType = strOf('vehicleType');
    final preferred = [
      strOf('fullName'),
      strOf('name'),
      if (relation.isNotEmpty) PreschoolEnums.pickerRelationLabel(relation, locale),
      strOf('phone'),
      if (vehicleType.isNotEmpty) PreschoolEnums.vehicleTypeLabel(vehicleType, locale),
      strOf('vehiclePlate'),
      strOf('description'),
      strOf('medication'),
      strOf('note'),
    ].where((s) => s.isNotEmpty).toList(growable: false);
    if (preferred.isNotEmpty) return preferred.join(' · ');

    final fallback = map.entries
        .where((e) => e.key != '_id' && e.key != 'isActive' && e.key != 'photoURL' && e.value != null)
        .map((e) => '${e.value}'.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return fallback.join(' · ');
  }
}
