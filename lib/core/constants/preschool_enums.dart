import '../../l10n/gen/pure_l10n.dart';

/// Danh mục chuẩn hóa đồng bộ `backend/src/constants/preschoolEnums.js` (nhánh Khoa).
///
/// NOTE: Thuần Dart (không import Flutter) để tầng domain & presentation dùng chung.
abstract final class PreschoolEnums {
  static Map<String, String> staffPositionLabelsFor([String? locale]) => {
    'principal': PureL10n.pEnumPosPrincipal(locale),
    'vice_principal': PureL10n.pEnumPosVicePrincipal(locale),
    'general_supervisor': PureL10n.pEnumPosGeneralSupervisor(locale),
    'youth_leader': PureL10n.pEnumPosYouthLeader(locale),
    'campus_admin': PureL10n.pEnumPosCampusAdmin(locale),
    'head_teacher': PureL10n.pEnumPosHeadTeacher(locale),
    'teacher': PureL10n.pEnumPosTeacher(locale),
    'assistant_teacher': PureL10n.pEnumPosAssistantTeacher(locale),
    'chief_accountant': PureL10n.pEnumPosChiefAccountant(locale),
    'accountant': PureL10n.pEnumPosAccountant(locale),
    'hr': PureL10n.pEnumPosHr(locale),
    'office_admin': PureL10n.pEnumPosOfficeAdmin(locale),
    'head_chef': PureL10n.pEnumPosHeadChef(locale),
    'chef': PureL10n.pEnumPosChef(locale),
    'kitchen_helper': PureL10n.pEnumPosKitchenHelper(locale),
    'nurse': PureL10n.pEnumPosNurse(locale),
    'security': PureL10n.pEnumPosGuard(locale),
    'guard': PureL10n.pEnumPosGuard(locale),
    'cleaner': PureL10n.pEnumPosCleaner(locale),
    'maintenance': PureL10n.pEnumPosMaintenance(locale),
    'driver': PureL10n.pEnumPosDriver(locale),
    'admin': PureL10n.pEnumPosAdmin(locale),
  };

  static Map<String, String> get staffPositionLabels => staffPositionLabelsFor();

  /// Tên dân tộc chuẩn hóa gửi backend (tên riêng tiếng Việt + mục "Khác").
  static List<String> get ethnicities => [
    'Kinh',
    'Tày',
    'Thái',
    'Mường',
    'Khmer',
    'Hoa',
    'Nùng',
    'H\'Mông',
    'Dao',
    'Gia Rai',
    'Ê Đê',
    'Ba Na',
    'Xơ Đăng',
    'Sán Chay',
    'Cơ Ho',
    'Chăm',
    'Sán Dìu',
    'Hrê',
    PureL10n.pEnumOther('vi'),
  ];

  static const List<String> bloodTypes = ['A', 'B', 'AB', 'O', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  /// Giá trị quan hệ mặc định khi gửi API đón trả trẻ.
  static String get defaultPickerRelation => PureL10n.pEnumPickerRelative('vi');

  /// Giá trị phương tiện mặc định khi gửi API đón trả trẻ.
  static String get defaultVehicleType => PureL10n.pEnumVehicleMotorbike('vi');

  /// Giá trị enum quan hệ người đón chuẩn hóa gửi backend.
  static List<String> get pickerRelations => [
    PureL10n.pEnumPickerFather('vi'),
    PureL10n.pEnumPickerMother('vi'),
    PureL10n.pEnumPickerPaternalGrandfather('vi'),
    PureL10n.pEnumPickerPaternalGrandmother('vi'),
    PureL10n.pEnumPickerMaternalGrandfather('vi'),
    PureL10n.pEnumPickerMaternalGrandmother('vi'),
    PureL10n.pEnumPickerGrandfather('vi'),
    PureL10n.pEnumPickerGrandmother('vi'),
    PureL10n.pEnumPickerSibling('vi'),
    PureL10n.pEnumPickerAuntUncle('vi'),
    PureL10n.pEnumPickerGuardian('vi'),
    PureL10n.pEnumPickerRelative('vi'),
    PureL10n.pEnumOther('vi'),
  ];

  /// Giá trị enum phương tiện đón trả chuẩn hóa gửi backend.
  static List<String> get vehicleTypes => [
    PureL10n.pEnumVehicleMotorbike('vi'),
    PureL10n.pEnumVehicleCar('vi'),
    PureL10n.pEnumVehicleBikeElectric('vi'),
    PureL10n.pEnumVehicleWalking('vi'),
    PureL10n.pEnumOther('vi'),
  ];

  static Map<String, String> familyRelationLabelsFor([String? locale]) => {
    'spouse': PureL10n.pEnumFamilySpouse(locale),
    'father': PureL10n.pEnumPickerFather(locale),
    'mother': PureL10n.pEnumPickerMother(locale),
    'child': PureL10n.pEnumFamilyChild(locale),
    'sibling': PureL10n.pEnumFamilySibling(locale),
    'grandparent': PureL10n.pEnumFamilyGrandparent(locale),
    'guardian': PureL10n.pEnumPickerGuardian(locale),
    'relative': PureL10n.pEnumPickerRelative(locale),
    'other': PureL10n.pEnumOther(locale),
  };

  static Map<String, String> get familyRelationLabels => familyRelationLabelsFor();

  static Map<String, String> maritalStatusLabelsFor([String? locale]) => {
    'single': PureL10n.pEnumMaritalSingle(locale),
    'married': PureL10n.pEnumMaritalMarried(locale),
    'other': PureL10n.pEnumOther(locale),
  };

  static Map<String, String> get maritalStatusLabels => maritalStatusLabelsFor();

  static Map<String, String> bankLabelsFor([String? locale]) => {
    'VCB': 'Vietcombank (VCB)',
    'BIDV': 'BIDV',
    'CTG': 'VietinBank (CTG)',
    'VBA': 'Agribank (VBA)',
    'MBB': 'MB Bank (MBB)',
    'TCB': 'Techcombank (TCB)',
    'ACB': 'ACB',
    'VPB': 'VPBank (VPB)',
    'TPB': 'TPBank (TPB)',
    'STB': 'Sacombank (STB)',
    'VIB': 'VIB',
    'SHB': 'SHB',
    'HDB': 'HDBank (HDB)',
    'MSB': 'MSB',
    'OCB': 'OCB',
    'SSB': 'SeABank (SSB)',
    'LPB': 'LPBank (LPB)',
    'EIB': 'Eximbank (EIB)',
    'OTHER': PureL10n.pEnumBankOther(locale),
  };

  static Map<String, String> get bankLabels => bankLabelsFor();

  static Map<String, String> degreeLabelsFor([String? locale]) => {
    'postgraduate': PureL10n.pEnumDegreePostgraduate(locale),
    'bachelor': PureL10n.pEnumDegreeBachelor(locale),
    'college': PureL10n.pEnumDegreeCollege(locale),
    'intermediate': PureL10n.pEnumDegreeIntermediate(locale),
    'vocational': PureL10n.pEnumDegreeVocational(locale),
    'high_school': PureL10n.pEnumDegreeHighSchool(locale),
    'other': PureL10n.pEnumOther(locale),
  };

  static Map<String, String> get degreeLabels => degreeLabelsFor();

  static Map<String, String> idCardIssuePlaceLabelsFor([String? locale]) => {
    'CUC_CS_QLHC_TTXH': PureL10n.pEnumIdPlaceCucCs(locale),
    'BO_CONG_AN': PureL10n.pEnumIdPlaceBoCongAn(locale),
    'CONG_AN_TINH_TP': PureL10n.pEnumIdPlaceProvincial(locale),
    'OTHER': PureL10n.pEnumIdPlaceOther(locale),
  };

  static Map<String, String> get idCardIssuePlaceLabels => idCardIssuePlaceLabelsFor();

  static Map<String, String> contractTypeLabelsFor([String? locale]) => {
    'probation': PureL10n.pEnumContractProbation(locale),
    'fixed_1_year': PureL10n.pEnumContractFixed1Year(locale),
    'fixed_3_year': PureL10n.pEnumContractFixed3Year(locale),
    'indefinite': PureL10n.pEnumContractIndefinite(locale),
  };

  static Map<String, String> get contractTypeLabels => contractTypeLabelsFor();

  static String positionLabel(String code, [String? locale]) => staffPositionLabelsFor(locale)[code] ?? code;
  static String familyRelationLabel(String code, [String? locale]) => familyRelationLabelsFor(locale)[code] ?? code;
  static String maritalStatusLabel(String code, [String? locale]) => maritalStatusLabelsFor(locale)[code] ?? code;
  static String bankLabel(String code, [String? locale]) => bankLabelsFor(locale)[code] ?? code;
  static String degreeLabel(String code, [String? locale]) => degreeLabelsFor(locale)[code] ?? code;
  static String idCardIssuePlaceLabel(String code, [String? locale]) => idCardIssuePlaceLabelsFor(locale)[code] ?? code;
  static String contractTypeLabel(String code, [String? locale]) => contractTypeLabelsFor(locale)[code] ?? code;

  static String ethnicityLabel(String raw, [String? locale]) =>
      raw == PureL10n.pEnumOther('vi') ? PureL10n.pEnumOther(locale) : raw;

  static String pickerRelationLabel(String raw, [String? locale]) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final canonicalVi = switch (trimmed.toLowerCase()) {
      'father' => PureL10n.pEnumPickerFather('vi'),
      'mother' => PureL10n.pEnumPickerMother('vi'),
      'paternal_grandfather' => PureL10n.pEnumPickerPaternalGrandfather('vi'),
      'paternal_grandmother' => PureL10n.pEnumPickerPaternalGrandmother('vi'),
      'maternal_grandfather' => PureL10n.pEnumPickerMaternalGrandfather('vi'),
      'maternal_grandmother' => PureL10n.pEnumPickerMaternalGrandmother('vi'),
      'grandparent' => PureL10n.pEnumFamilyGrandparent('vi'),
      'grandfather' => PureL10n.pEnumPickerGrandfather('vi'),
      'grandmother' => PureL10n.pEnumPickerGrandmother('vi'),
      'sibling' || 'brother' || 'sister' => PureL10n.pEnumPickerSibling('vi'),
      'aunt_uncle' || 'aunt' || 'uncle' => PureL10n.pEnumPickerAuntUncle('vi'),
      'guardian' => PureL10n.pEnumPickerGuardian('vi'),
      'relative' => PureL10n.pEnumPickerRelative('vi'),
      'parent' => PureL10n.pEnumPickerParent('vi'),
      'other' => PureL10n.pEnumOther('vi'),
      _ => trimmed,
    };
    final map = <String, String>{
      PureL10n.pEnumPickerFather('vi'): PureL10n.pEnumPickerFather(locale),
      PureL10n.pEnumPickerMother('vi'): PureL10n.pEnumPickerMother(locale),
      PureL10n.pEnumPickerPaternalGrandfather('vi'): PureL10n.pEnumPickerPaternalGrandfather(locale),
      PureL10n.pEnumPickerPaternalGrandmother('vi'): PureL10n.pEnumPickerPaternalGrandmother(locale),
      PureL10n.pEnumPickerMaternalGrandfather('vi'): PureL10n.pEnumPickerMaternalGrandfather(locale),
      PureL10n.pEnumPickerMaternalGrandmother('vi'): PureL10n.pEnumPickerMaternalGrandmother(locale),
      PureL10n.pEnumFamilyGrandparent('vi'): PureL10n.pEnumFamilyGrandparent(locale),
      PureL10n.pEnumPickerGrandfather('vi'): PureL10n.pEnumPickerGrandfather(locale),
      PureL10n.pEnumPickerGrandmother('vi'): PureL10n.pEnumPickerGrandmother(locale),
      PureL10n.pEnumPickerSibling('vi'): PureL10n.pEnumPickerSibling(locale),
      PureL10n.pEnumPickerAuntUncle('vi'): PureL10n.pEnumPickerAuntUncle(locale),
      PureL10n.pEnumPickerGuardian('vi'): PureL10n.pEnumPickerGuardian(locale),
      PureL10n.pEnumPickerRelative('vi'): PureL10n.pEnumPickerRelative(locale),
      PureL10n.pEnumPickerParent('vi'): PureL10n.pEnumPickerParent(locale),
      PureL10n.pEnumOther('vi'): PureL10n.pEnumOther(locale),
    };
    return map[canonicalVi] ?? trimmed;
  }

  static String vehicleTypeLabel(String raw, [String? locale]) {
    final map = <String, String>{
      PureL10n.pEnumVehicleMotorbike('vi'): PureL10n.pEnumVehicleMotorbike(locale),
      PureL10n.pEnumVehicleCar('vi'): PureL10n.pEnumVehicleCar(locale),
      PureL10n.pEnumVehicleBikeElectric('vi'): PureL10n.pEnumVehicleBikeElectric(locale),
      PureL10n.pEnumVehicleWalking('vi'): PureL10n.pEnumVehicleWalking(locale),
      PureL10n.pEnumOther('vi'): PureL10n.pEnumOther(locale),
    };
    return map[raw] ?? raw;
  }

  /// Dịch mã dị nguyên chuẩn hóa từ backend (`ALLERGEN_CODES` trong `nutritionService.js`:
  /// `crustacean`, `milk`, `egg`, `peanut`, `soy`, `gluten`, `fish`, `sesame`, `tree_nut`, `mollusc`...)
  /// sang nhãn dễ đọc theo [locale], giữ nguyên văn bản tiếng Việt tự do nếu đã có sẵn.
  static String allergenLabel(String raw, [String? locale]) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return switch (trimmed.toLowerCase()) {
      'crustacean' || 'crustaceans' || 'shellfish' => PureL10n.pEnumAllergenCrustacean(locale),
      'mollusc' || 'molluscs' => PureL10n.pKitchAllergenMollusc(locale),
      'seafood' => PureL10n.pEnumAllergenSeafood(locale),
      'fish' => PureL10n.pEnumAllergenFish(locale),
      'milk' || 'dairy' || 'lactose' => PureL10n.pEnumAllergenMilk(locale),
      'egg' || 'eggs' => PureL10n.pEnumAllergenEgg(locale),
      'peanut' || 'peanuts' => PureL10n.pEnumAllergenPeanut(locale),
      'tree_nut' || 'tree_nuts' || 'treenut' || 'nuts' => PureL10n.pEnumAllergenTreeNut(locale),
      'soy' || 'soybean' => PureL10n.pEnumAllergenSoy(locale),
      'wheat' || 'gluten' => PureL10n.pEnumAllergenWheatGluten(locale),
      'sesame' => PureL10n.pEnumAllergenSesame(locale),
      'beef' => PureL10n.pEnumAllergenBeef(locale),
      'chicken' => PureL10n.pEnumAllergenChicken(locale),
      'pork' => PureL10n.pEnumAllergenPork(locale),
      _ => trimmed,
    };
  }

  /// Dịch chuỗi danh sách mã dị nguyên ngăn cách bằng dấu phẩy (ví dụ `'crustacean, peanut'`).
  static String allergenCsvLabel(String rawCsv, [String? locale]) {
    final parts = rawCsv
        .split(',')
        .map((e) => allergenEntryLabel(e, locale))
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    return parts.join(', ');
  }

  /// Dịch mã mức độ dị ứng chuẩn backend (`mild` | `moderate` | `severe` | `anaphylaxis`).
  static String allergySeverityLabel(String raw, [String? locale]) {
    final trimmed = raw.trim();
    return switch (trimmed.toLowerCase()) {
      'anaphylaxis' => PureL10n.pKitchSeverityAnaphylaxis(locale),
      'severe' => PureL10n.pKitchSeveritySevere(locale),
      'moderate' || '' => PureL10n.pKitchSeverityModerate(locale),
      'mild' => PureL10n.pKitchSeverityMild(locale),
      _ => trimmed,
    };
  }

  /// Dịch một chuỗi mục dị ứng có thể chứa thẻ mức độ `[anaphylaxis]`/`[severe]` và hậu tố ghi chú `' — note'`.
  static String allergenEntryLabel(String raw, [String? locale]) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final sepIndex = trimmed.indexOf(' — ');
    final rawHead = sepIndex <= 0 ? trimmed : trimmed.substring(0, sepIndex).trim();
    final tail = sepIndex <= 0 ? '' : trimmed.substring(sepIndex + 3).trim();

    String? taggedSeverity;
    var cleanCode = rawHead;
    final tagMatch = RegExp(
      r'^(.*?)\s*\[(anaphylaxis|severe|moderate|mild)\]$',
      caseSensitive: false,
    ).firstMatch(rawHead);
    if (tagMatch != null) {
      cleanCode = (tagMatch.group(1) ?? '').trim();
      taggedSeverity = (tagMatch.group(2) ?? '').toLowerCase();
    }

    final translatedName = allergenLabel(cleanCode, locale);
    final sevLabel = taggedSeverity == null ? '' : allergySeverityLabel(taggedSeverity, locale);
    final noteHasSeverity = sevLabel.isNotEmpty && tail.toLowerCase().contains(sevLabel.toLowerCase());
    final head = (sevLabel.isNotEmpty && !noteHasSeverity && translatedName.isNotEmpty)
        ? '$translatedName ($sevLabel)'
        : translatedName;
    return tail.isEmpty ? head : '$head — $tail';
  }

  /// Định dạng dị nguyên kèm mức độ cảnh báo (`anaphylaxis` / `severe` hoặc khi [includeAllSeverities] bật) và ghi chú.
  static String formatAllergyDisplay({
    required String allergen,
    String severity = 'moderate',
    String note = '',
    String? locale,
    bool includeAllSeverities = false,
  }) {
    final name = allergenEntryLabel(allergen, locale);
    final cleanNote = note.trim();
    final sevCode = severity.trim().toLowerCase();
    final isHighDanger = sevCode == 'anaphylaxis' || sevCode == 'severe';
    final showSeverity = (includeAllSeverities && sevCode.isNotEmpty) || isHighDanger;
    final sevLabel = showSeverity ? allergySeverityLabel(sevCode, locale) : '';
    final noteContainsSeverity = sevLabel.isNotEmpty && cleanNote.toLowerCase().contains(sevLabel.toLowerCase());
    final headWithSeverity = (sevLabel.isNotEmpty && !noteContainsSeverity && name.isNotEmpty)
        ? '$name ($sevLabel)'
        : (name.isNotEmpty ? name : sevLabel);
    if (cleanNote.isEmpty) return headWithSeverity;
    if (headWithSeverity.isEmpty) return cleanNote;
    return '$headWithSeverity — $cleanNote';
  }

  /// Dịch mã độ thô / kết cấu khẩu phần ăn của bé (`porridge`, `minced`, `pureed`, `soft`).
  static String foodTextureLabel(String raw, [String? locale]) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return switch (trimmed.toLowerCase()) {
      'porridge' => PureL10n.pEnumTexturePorridge(locale),
      'minced' || 'chopped' => PureL10n.pEnumTextureMinced(locale),
      'pureed' || 'blended' => PureL10n.pEnumTexturePureed(locale),
      'soft' || 'soft_rice' => PureL10n.pEnumTextureSoft(locale),
      _ => trimmed,
    };
  }

  /// Ghép tên người đón kèm quan hệ mà không bị lặp hai lần như `"Nguyễn Thị Lan (Bà nội) (Bà nội)"`.
  static String pickerNameWithRelation(String fullName, String relationLabel) {
    final name = fullName.trim();
    final rel = relationLabel.trim();
    if (name.isEmpty || rel.isEmpty) return name;
    if (name.toLowerCase().endsWith('(${rel.toLowerCase()})')) return name;
    return '$name ($rel)';
  }
}
