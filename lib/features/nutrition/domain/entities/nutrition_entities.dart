import 'package:equatable/equatable.dart';

import '../../../students/domain/entities/student.dart' show StudentAllergyItem;

export '../../../students/domain/entities/student.dart' show StudentAllergyItem;

/// Một bữa ăn đơn (bữa sáng, phụ sáng, xế chiều).
class MealEntry extends Equatable {
  const MealEntry({this.dishes = const [], this.calories = 0, this.notes = ''});

  final List<String> dishes;
  final int calories;
  final String notes;

  bool get isEmpty => dishes.isEmpty && notes.isEmpty;

  @override
  List<Object?> get props => [dishes, calories, notes];
}

/// Bữa trưa phân tách theo nhóm món (mặn, xào, canh, tráng miệng) + món bổ sung.
class LunchMeal extends Equatable {
  const LunchMeal({
    this.mainDishes = const [],
    this.stirFryDishes = const [],
    this.soupDishes = const [],
    this.desserts = const [],
    this.extraDishes = const [],
    this.calories = 0,
    this.notes = '',
  });

  final List<String> mainDishes;
  final List<String> stirFryDishes;
  final List<String> soupDishes;
  final List<String> desserts;
  final List<String> extraDishes;
  final int calories;
  final String notes;

  bool get isEmpty =>
      mainDishes.isEmpty &&
      stirFryDishes.isEmpty &&
      soupDishes.isEmpty &&
      desserts.isEmpty &&
      extraDishes.isEmpty &&
      notes.isEmpty;

  List<String> get allDishes => [...mainDishes, ...stirFryDishes, ...soupDishes, ...desserts, ...extraDishes];

  @override
  List<Object?> get props => [mainDishes, stirFryDishes, soupDishes, desserts, extraDishes, calories, notes];
}

/// Thực đơn một ngày trong tuần (`monday`..`saturday`).
class DayMenu extends Equatable {
  const DayMenu({
    required this.dayOfWeek,
    this.date,
    this.breakfast = const MealEntry(),
    this.morningSnack = const MealEntry(),
    this.lunch = const LunchMeal(),
    this.afternoonSnack = const MealEntry(),
    this.dinner = const MealEntry(),
    this.totalCalories = 0,
  });

  final String dayOfWeek;
  final DateTime? date;
  final MealEntry breakfast;
  final MealEntry morningSnack;
  final LunchMeal lunch;
  final MealEntry afternoonSnack;
  final MealEntry dinner;
  final int totalCalories;

  bool get hasAnyMeal =>
      !breakfast.isEmpty || !morningSnack.isEmpty || !lunch.isEmpty || !afternoonSnack.isEmpty || !dinner.isEmpty;

  @override
  List<Object?> get props => [dayOfWeek, date, breakfast, morningSnack, lunch, afternoonSnack, dinner, totalCalories];
}

/// Cảnh báo xung đột dị ứng cụ thể trên thực đơn tuần trả về cho giáo viên.
class MenuAllergyWarning extends Equatable {
  const MenuAllergyWarning({
    this.studentId = '',
    required this.studentName,
    this.allergenMatched = '',
    this.diseaseMatched = '',
    required this.dishName,
    this.dayOfWeek = '',
    this.mealType = '',
    this.resolved = false,
    this.replacementDishId,
    this.replacementDishName = '',
    this.warningType = '',
    this.replacementSafetyIssue = '',
  });

  final String studentId;
  final String studentName;
  final String allergenMatched;
  final String diseaseMatched;
  final String dishName;
  final String dayOfWeek;
  final String mealType;
  final bool resolved;
  final String? replacementDishId;
  final String replacementDishName;
  final String warningType;
  final String replacementSafetyIssue;

  bool get hasReplacement => replacementDishName.trim().isNotEmpty && replacementSafetyIssue.trim().isEmpty;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    allergenMatched,
    diseaseMatched,
    dishName,
    dayOfWeek,
    mealType,
    resolved,
    replacementDishId,
    replacementDishName,
    warningType,
    replacementSafetyIssue,
  ];
}

/// Thực đơn tuần của một lớp học.
class WeeklyMenu extends Equatable {
  const WeeklyMenu({
    required this.id,
    this.classroomId,
    this.className = '',
    this.schoolYear = '',
    this.weekNumber = 0,
    this.startDate,
    this.endDate,
    this.status = 'published',
    this.dietaryType = 'standard',
    this.approvalNote = '',
    this.medicalNotes = '',
    this.allergensExcluded = const [],
    this.allergyWarnings = const [],
    this.days = const [],
  });

  final String id;
  final String? classroomId;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final DateTime? startDate;
  final DateTime? endDate;
  final String status;
  final String dietaryType;
  final String approvalNote;
  final String medicalNotes;
  final List<String> allergensExcluded;
  final List<MenuAllergyWarning> allergyWarnings;
  final List<DayMenu> days;

  bool get isPublished => status.trim().toLowerCase() == 'published';

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    schoolYear,
    weekNumber,
    startDate,
    endDate,
    status,
    dietaryType,
    approvalNote,
    medicalNotes,
    allergensExcluded,
    allergyWarnings,
    days,
  ];
}

/// Học sinh cần lưu ý dị ứng/chế độ ăn đặc biệt trong lớp.
class StudentDietaryAlert extends Equatable {
  const StudentDietaryAlert({
    required this.studentId,
    required this.studentName,
    this.allergies = const [],
    this.medicalReviewRequired = false,
    this.medicalNote = '',
  });

  final String studentId;
  final String studentName;
  final List<StudentAllergyItem> allergies;
  final bool medicalReviewRequired;
  final String medicalNote;

  @override
  List<Object?> get props => [studentId, studentName, allergies, medicalReviewRequired, medicalNote];
}

/// Tổng hợp cảnh báo dị ứng của một lớp học (chỉ dành cho giáo viên/nhân sự).
class ClassroomDietaryAlerts extends Equatable {
  const ClassroomDietaryAlerts({
    required this.classroomName,
    required this.count,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomName;
  final int count;
  final List<String> blockedAllergens;
  final List<StudentDietaryAlert> alerts;

  @override
  List<Object?> get props => [classroomName, count, blockedAllergens, alerts];
}

/// Một mốc nhật ký vận hành suất ăn (`cooked` | `delivered` | `received`).
class MealServingHistoryEntry extends Equatable {
  const MealServingHistoryEntry({required this.action, required this.count, this.note = '', this.at});

  final String action;
  final int count;
  final String note;
  final DateTime? at;

  @override
  List<Object?> get props => [action, count, note, at];
}

/// Bản ghi vận hành suất ăn trong ngày của một lớp (`GET /nutrition/servings/operations`).
///
/// NOTE: Giáo viên chỉ được xác nhận nhận suất khi bếp đã giao (`deliveredAt != null`),
/// lớp chưa xác nhận (`receivedAt == null`) và `dateKey` là ngày hiện tại theo giờ trường.
class MealServingRecord extends Equatable {
  const MealServingRecord({
    required this.id,
    required this.dateKey,
    required this.classroomId,
    this.plannedAtCook,
    this.standardServingsCount,
    this.allergyTraysCount,
    this.morningReported = false,
    this.cookedCount,
    this.deliveredCount,
    this.deliveredAt,
    this.receivedCount,
    this.receivedAt,
    this.history = const [],
  });

  static const int noteMaxLength = 500;

  final String id;
  final String dateKey;
  final String classroomId;
  final int? plannedAtCook;
  final int? standardServingsCount;
  final int? allergyTraysCount;
  final bool morningReported;
  final int? cookedCount;
  final int? deliveredCount;
  final DateTime? deliveredAt;
  final int? receivedCount;
  final DateTime? receivedAt;
  final List<MealServingHistoryEntry> history;

  bool get isDelivered => deliveredAt != null;

  bool get isReceived => receivedAt != null;

  bool get canConfirmReceived => deliveredAt != null && receivedAt == null;

  @override
  List<Object?> get props => [
    id,
    dateKey,
    classroomId,
    plannedAtCook,
    standardServingsCount,
    allergyTraysCount,
    morningReported,
    cookedCount,
    deliveredCount,
    deliveredAt,
    receivedCount,
    receivedAt,
    history,
  ];
}

/// Phiếu báo cắt suất ăn của lớp (`GET /nutrition/meal-cancellations`).
class ClassMealCancellationNotice extends Equatable {
  const ClassMealCancellationNotice({
    required this.id,
    required this.classroomId,
    required this.targetDateKey,
    required this.title,
    this.eventType = 'class_party',
    this.cancelledMeals = const [],
    this.billingPolicy = 'convert_to_party_fund',
    this.status = 'pending',
    this.reason = '',
  });

  final String id;
  final String classroomId;
  final String targetDateKey;
  final String title;
  final String eventType;
  final List<String> cancelledMeals;
  final String billingPolicy;
  final String status;
  final String reason;

  @override
  List<Object?> get props => [
    id,
    classroomId,
    targetDateKey,
    title,
    eventType,
    cancelledMeals,
    billingPolicy,
    status,
    reason,
  ];
}

/// Đầu vào giáo viên đăng ký phiếu báo cắt suất ăn lớp (`POST /nutrition/meal-cancellations`).
class CreateClassMealCancellationParams extends Equatable {
  const CreateClassMealCancellationParams({
    required this.classroomId,
    required this.targetDateKey,
    required this.cancelledMeals,
    required this.title,
    this.eventType = 'class_party',
    this.billingPolicy = 'convert_to_party_fund',
    this.reason = '',
  });

  final String classroomId;
  final String targetDateKey;
  final List<String> cancelledMeals;
  final String title;
  final String eventType;
  final String billingPolicy;
  final String reason;

  @override
  List<Object?> get props => [classroomId, targetDateKey, cancelledMeals, title, eventType, billingPolicy, reason];
}

/// Bí danh chuẩn theo data-model cho bản ghi giao nhận suất ăn lớp (`MealDeliverySummary`).
typedef MealDeliverySummary = MealServingRecord;

/// Bộ đối chiếu dị nguyên song ngữ VI/EN thuần Dart (không chứa chuỗi tiếng Việt có dấu).
abstract final class AllergenMatcher {
  static final String _viCaFish = String.fromCharCodes(const [0x63, 0x00E1]);
  static final String _viMeSesame = String.fromCharCodes(const [0x6D, 0x00E8]);
  static final String _viOcSnail = String.fromCharCodes(const [0x1ED1, 0x63]);
  static final String _viSoClam = String.fromCharCodes(const [0x73, 0x00F2]);

  static const Set<String> _ambiguousShortAscii = {'ca', 'me', 'oc', 'so'};

  static const Map<String, List<String>> _aliasGroups = {
    'crustacean': ['crustacean', 'seafood', 'shrimp', 'crab', 'prawn', 'tom', 'cua', 'hai san', 'giap xac'],
    'peanut': ['peanut', 'peanuts', 'dau phong', 'lac'],
    'milk': ['milk', 'dairy', 'lactose', 'cheese', 'yogurt', 'sua', 'sua bo', 'pho mai'],
    'egg': ['egg', 'eggs', 'trung'],
    'fish': ['fish', 'salmon'],
    'soy': ['soy', 'soybean', 'dau nanh'],
    'sesame': ['sesame', 'vung'],
    'tree_nut': ['tree_nut', 'almond', 'walnut', 'cashew', 'hat cay', 'hanh nhan', 'oc cho', 'hat dieu'],
    'gluten': ['gluten', 'wheat', 'lua mi', 'bot mi'],
    'mollusc': ['mollusc', 'squid', 'clam', 'snail', 'nhuyen the', 'muc', 'ngheu'],
  };

  static const Map<String, List<String>> _asciiExclusions = {
    'fish': ['ca chua', 'ca rot', 'ca tim', 'ca phao', 'ca ri', 'ca phe', 'ca cao'],
    'sesame': ['chua me', 'cot me', 'sot me', 'nuoc me', 'da me', 'me ga', 'me vit'],
    'mollusc': ['oc cho', 'oc heo', 'so ri'],
  };

  /// Trả về danh sách nhãn dị nguyên của bé khớp với tên món ăn [dishName].
  static List<String> matchedAllergens(String dishName, List<StudentAllergyItem> allergies) {
    final cleanDish = dishName.trim();
    if (cleanDish.isEmpty || allergies.isEmpty) return const [];
    final matched = <String>[];
    for (final item in allergies) {
      final raw = item.allergen.trim();
      if (raw.isEmpty) continue;
      if (dishMatchesAllergen(cleanDish, raw) && !matched.contains(raw)) {
        matched.add(raw);
      }
    }
    return matched;
  }

  /// Kiểm tra một món ăn có khớp với từ khóa dị nguyên [allergen] hay không.
  static bool dishMatchesAllergen(String dishName, String allergen) {
    final dishLower = dishName.trim().toLowerCase();
    final allergenLower = allergen.trim().toLowerCase();
    if (dishLower.isEmpty || allergenLower.isEmpty) return false;

    final dishFolded = _foldAscii(dishLower);
    final allergenFolded = _foldAscii(allergenLower);
    if (!_ambiguousShortAscii.contains(allergenFolded)) {
      if (_hasViDiacritic(allergenLower) && _hasViDiacritic(dishLower)) {
        if (_containsUnicodeWholeWord(dishLower, allergenLower)) return true;
      } else if (allergenFolded.length >= 3 && _containsWholePhrase(dishFolded, allergenFolded)) {
        return true;
      }
    }

    for (final entry in _aliasGroups.entries) {
      final matchesAllergen = _matchesGroupSide(entry.key, entry.value, lower: allergenLower, folded: allergenFolded);
      if (matchesAllergen && _matchesGroupSide(entry.key, entry.value, lower: dishLower, folded: dishFolded)) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesGroupSide(
    String groupKey,
    List<String> aliases, {
    required String lower,
    required String folded,
  }) {
    if (aliases.any((a) => _containsWholePhrase(folded, a))) return true;
    return _matchesShortGroupWord(groupKey, lower: lower, folded: folded);
  }

  static bool _matchesShortGroupWord(String groupKey, {required String lower, required String folded}) {
    if (_hasViDiacritic(lower)) {
      return switch (groupKey) {
        'fish' => _containsUnicodeWholeWord(lower, _viCaFish),
        'sesame' => _containsUnicodeWholeWord(lower, _viMeSesame),
        'mollusc' => _containsUnicodeWholeWord(lower, _viOcSnail) || _containsUnicodeWholeWord(lower, _viSoClam),
        _ => false,
      };
    }
    final sanitized = _stripPhrases(folded, _asciiExclusions[groupKey] ?? const []);
    return switch (groupKey) {
      'fish' => _containsWholePhrase(sanitized, 'ca'),
      'sesame' => _containsWholePhrase(sanitized, 'me'),
      'mollusc' => _containsWholePhrase(sanitized, 'oc') || _containsWholePhrase(sanitized, 'so'),
      _ => false,
    };
  }

  static String _stripPhrases(String text, List<String> phrases) {
    var result = text;
    for (final phrase in phrases) {
      result = result.replaceAll(RegExp('(^|[^a-z0-9])${RegExp.escape(phrase)}(?=\$|[^a-z0-9])'), ' ');
    }
    return result;
  }

  static bool _containsUnicodeWholeWord(String haystack, String needle) {
    if (needle.isEmpty) return false;
    final pattern = RegExp('(^|[^\\p{L}\\p{N}])${RegExp.escape(needle)}(\$|[^\\p{L}\\p{N}])', unicode: true);
    return pattern.hasMatch(haystack);
  }

  static bool _hasViDiacritic(String lower) => lower.runes.any((r) => r > 0x7F);

  static bool _containsWholePhrase(String haystack, String needle) {
    if (needle.isEmpty) return false;
    final pattern = RegExp('(^|[^a-z0-9])${RegExp.escape(needle)}(\$|[^a-z0-9])');
    return pattern.hasMatch(haystack);
  }

  static String _foldAscii(String lower) {
    final buf = StringBuffer();
    for (final rune in lower.runes) {
      final mapped = _foldRune(rune);
      if (mapped != null) buf.writeCharCode(mapped);
    }
    return buf.toString();
  }

  static int? _foldRune(int r) {
    if (r >= 0x0300 && r <= 0x036F) return null;
    if ((r >= 0x00E0 && r <= 0x00E3) || r == 0x0103 || (r >= 0x1EA0 && r <= 0x1EB7)) return 0x61;
    if ((r >= 0x00E8 && r <= 0x00EA) || (r >= 0x1EB8 && r <= 0x1EC7)) return 0x65;
    if (r == 0x00EC || r == 0x00ED || r == 0x0129 || (r >= 0x1EC8 && r <= 0x1ECB)) return 0x69;
    if ((r >= 0x00F2 && r <= 0x00F5) || r == 0x01A1 || (r >= 0x1ECC && r <= 0x1EE3)) return 0x6F;
    if (r == 0x00F9 || r == 0x00FA || r == 0x0169 || r == 0x01B0 || (r >= 0x1EE4 && r <= 0x1EF1)) return 0x75;
    if (r == 0x00FD || (r >= 0x1EF2 && r <= 0x1EF9)) return 0x79;
    if (r == 0x0110 || r == 0x0111) return 0x64;
    return r;
  }
}
