import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/allergy_safety_parser.dart';
import '../../../../core/network/api_response.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Mapper phòng thủ cho `/nutrition/menus`, `/nutrition/classrooms/:id/dietary-alerts`,
/// `/nutrition/servings/operations` và `/nutrition/servings/daily`.
///
/// NOTE: Backend `Menu.js` đồng thời lưu cả trường đơn cũ (`dishName`, `mainDish`)
/// lẫn mảng mới (`items[]`, `mainDishes[]`). Mapper ưu tiên mảng và fallback về
/// trường đơn để không bao giờ rỗng hoặc trùng lặp món.
abstract final class NutritionMapper {
  static const _dayOrder = <String, int>{
    'monday': 1,
    'tuesday': 2,
    'wednesday': 3,
    'thursday': 4,
    'friday': 5,
    'saturday': 6,
  };

  static WeeklyMenu weeklyMenu(JsonMap json) {
    final days = json.objList('days').map(_dayMenu).toList(growable: false)
      ..sort((a, b) => (_dayOrder[a.dayOfWeek] ?? 99).compareTo(_dayOrder[b.dayOfWeek] ?? 99));
    final warnings = json.strictObjList('allergyWarnings').map(_menuAllergyWarning).toList(growable: false);
    return WeeklyMenu(
      id: json.id('_id') ?? '',
      classroomId: json.id('classroomId'),
      className: json.strOr('className'),
      schoolYear: json.strOr('schoolYear'),
      weekNumber: json.intOr('weekNumber'),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      status: json.strOr('status'),
      dietaryType: json.strOr('dietaryType', 'standard'),
      approvalNote: json.strOr('approvalNote'),
      medicalNotes: AllergySafetyParser.strictOptionalString(json, 'medicalNotes', context: 'weekly menu') ?? '',
      allergensExcluded: AllergySafetyParser.parseStrictAllergenStrings(json, 'allergensExcluded'),
      allergyWarnings: warnings,
      days: days,
    );
  }

  static ClassroomDietaryAlerts dietaryAlerts(JsonMap root) {
    final alerts = requireStrictDataList(root).map(_studentAlert).toList(growable: false);
    final blockedAllergens = AllergySafetyParser.parseStrictAllergenStrings(root, 'blockedAllergens');
    final rawCount = root.integer('count') ?? 0;
    final minEffective = alerts.isNotEmpty ? alerts.length : (blockedAllergens.isNotEmpty ? 1 : 0);
    return ClassroomDietaryAlerts(
      classroomName: root.strOr('classroomName'),
      count: rawCount >= minEffective ? rawCount : minEffective,
      blockedAllergens: blockedAllergens,
      alerts: alerts,
    );
  }

  /// Đọc danh sách vận hành suất ăn từ envelope `{ success: true, data: [...] }`.
  static List<MealServingRecord> mealServings(Object? body) {
    return requireDataList(body).map(mealServing).toList(growable: false);
  }

  /// Đọc một bản ghi vận hành suất ăn của lớp kèm lịch sử `history[]`.
  static MealServingRecord mealServing(JsonMap json) {
    final history = json.objList('history').map(_servingHistoryEntry).toList(growable: false);
    final morningObj = json.obj('morningReport');
    final morningStatus = morningObj?.strOr('status').trim() ?? '';
    return MealServingRecord(
      id: json.id('_id') ?? '',
      dateKey: json.strOr('dateKey'),
      classroomId: json.id('classroomId') ?? '',
      plannedAtCook: _nonNegativeIntOrNull(json, 'plannedAtCook'),
      standardServingsCount: _nonNegativeIntOrNull(json, 'standardServingsCount'),
      allergyTraysCount: _nonNegativeIntOrNull(json, 'allergyTraysCount'),
      morningReported:
          json.boolOr('morningReported') || morningStatus == 'teacher_confirmed' || json['reportedMorningAt'] != null,
      cookedCount: _nonNegativeIntOrNull(json, 'cookedCount'),
      deliveredCount: _nonNegativeIntOrNull(json, 'deliveredCount'),
      deliveredAt: json.dateTime('deliveredAt'),
      receivedCount: _nonNegativeIntOrNull(json, 'receivedCount'),
      receivedAt: json.dateTime('receivedAt'),
      history: history,
    );
  }

  /// Đọc danh sách phiếu báo cắt suất ăn của lớp (`GET /nutrition/meal-cancellations`).
  static List<ClassMealCancellationNotice> mealCancellations(Object? body) {
    return requireDataList(body)
        .map(
          (json) => ClassMealCancellationNotice(
            id: json.id('_id') ?? '',
            classroomId: json.id('classroomId') ?? '',
            targetDateKey: json.strOr('targetDateKey').trim(),
            title: json.strOr('title').trim(),
            eventType: json.strOr('eventType', 'class_party').trim(),
            cancelledMeals: json.strList('cancelledMeals'),
            billingPolicy: json.strOr('billingPolicy', 'convert_to_party_fund').trim(),
            status: json.strOr('status', 'pending').trim(),
            reason: json.strOr('reason').trim(),
          ),
        )
        .where((item) => item.id.isNotEmpty && item.status != 'cancelled')
        .toList(growable: false);
  }

  /// Trích `recommendedServings` của [classroomId] từ `GET /nutrition/servings/daily`.
  static int? plannedClassServings(Object? body, {required String classroomId}) {
    final data = requireDataMap(body);
    for (final row in data.objList('classBreakdown')) {
      if (row.id('classroomId') == classroomId) {
        return _nonNegativeIntOrNull(row, 'recommendedServings');
      }
    }
    return null;
  }

  static int? _nonNegativeIntOrNull(JsonMap json, String key) {
    final value = json.integer(key);
    if (value == null || value < 0) return null;
    return value;
  }

  static MealServingHistoryEntry _servingHistoryEntry(JsonMap json) {
    return MealServingHistoryEntry(
      action: json.strOr('action').trim().toLowerCase(),
      count: json.intOr('count'),
      note: json.strOr('note').trim(),
      at: json.dateTime('at'),
    );
  }

  static MenuAllergyWarning _menuAllergyWarning(JsonMap json) {
    final allergenMatched =
        AllergySafetyParser.strictOptionalString(json, 'allergenMatched', context: 'menu allergy warning') ?? '';
    final diseaseMatched =
        AllergySafetyParser.strictOptionalString(json, 'diseaseMatched', context: 'menu allergy warning') ?? '';
    if (allergenMatched.isEmpty && diseaseMatched.isEmpty) {
      throw const AppException(
        MalformedResponseFailure(message: 'Missing allergenMatched/diseaseMatched in menu allergy warning'),
      );
    }
    return MenuAllergyWarning(
      studentId: AllergySafetyParser.requireStudentId(json, context: 'menu allergy warning'),
      studentName: _resolveStudentName(json, context: 'menu allergy warning'),
      allergenMatched: allergenMatched,
      diseaseMatched: diseaseMatched,
      dishName: AllergySafetyParser.strictOptionalString(json, 'dishName', context: 'menu allergy warning') ?? '',
      dayOfWeek: json.strOr('dayOfWeek').trim().toLowerCase(),
      mealType: json.strOr('mealType').trim(),
      resolved: json.boolOr('resolved'),
      replacementDishId: json.id('replacementDishId'),
      replacementDishName:
          AllergySafetyParser.strictOptionalString(json, 'replacementDishName', context: 'menu allergy warning') ?? '',
      warningType: json.strOr('warningType').trim(),
      replacementSafetyIssue: json.strOr('replacementSafetyIssue').trim(),
    );
  }

  static DayMenu _dayMenu(JsonMap json) {
    return DayMenu(
      dayOfWeek: json.strOr('dayOfWeek').toLowerCase(),
      date: json.dateTime('date'),
      breakfast: _mealEntry(json['breakfast']),
      morningSnack: _mealEntry(json['morningSnack']),
      lunch: _lunchMeal(json['lunch']),
      afternoonSnack: _mealEntry(json['afternoonSnack']),
      dinner: _mealEntry(json['dinner']),
      totalCalories: json.intOr('totalCalories'),
    );
  }

  static MealEntry _mealEntry(Object? raw) {
    if (raw is String) {
      final clean = raw.trim();
      return clean.isEmpty ? const MealEntry() : MealEntry(dishes: [clean]);
    }
    if (raw is! Map<String, Object?>) return const MealEntry();
    final dishes = _extractItemNames(raw['items']);
    if (dishes.isEmpty) {
      final single = raw.str('dishName')?.trim() ?? raw.str('name')?.trim() ?? '';
      if (single.isNotEmpty) dishes.add(single);
    }
    return MealEntry(
      dishes: List<String>.unmodifiable(dishes),
      calories: raw.intOr('calories'),
      notes: raw.strOr('notes').trim(),
    );
  }

  static LunchMeal _lunchMeal(Object? raw) {
    if (raw is String) {
      final clean = raw.trim();
      return clean.isEmpty ? const LunchMeal() : LunchMeal(extraDishes: [clean]);
    }
    if (raw is! Map<String, Object?>) return const LunchMeal();

    final main = _lunchGroup(raw, 'mainDishes', 'mainDish');
    final stirFry = _lunchGroup(raw, 'stirFryDishes', 'stirFryDish');
    final soup = _lunchGroup(raw, 'soupDishes', 'soupDish');
    final dessert = _lunchGroup(raw, 'desserts', 'dessert');

    // NOTE: Nếu không có nhóm con nào (dữ liệu dạng phẳng `items[]`), đọc fallback.
    final hasGroups = main.isNotEmpty || stirFry.isNotEmpty || soup.isNotEmpty || dessert.isNotEmpty;
    final extra = hasGroups ? const <String>[] : _extractItemNames(raw['items']);
    if (!hasGroups && extra.isEmpty) {
      final single = raw.str('dishName')?.trim() ?? '';
      if (single.isNotEmpty) {
        return LunchMeal(extraDishes: [single], calories: raw.intOr('calories'), notes: raw.strOr('notes').trim());
      }
    }
    return LunchMeal(
      mainDishes: main,
      stirFryDishes: stirFry,
      soupDishes: soup,
      desserts: dessert,
      extraDishes: extra,
      calories: raw.intOr('calories'),
      notes: raw.strOr('notes').trim(),
    );
  }

  static List<String> _lunchGroup(JsonMap lunch, String listKey, String legacyKey) {
    final fromList = _extractItemNames(lunch[listKey]);
    if (fromList.isNotEmpty) return List<String>.unmodifiable(fromList);
    final legacy = lunch[legacyKey];
    if (legacy is String && legacy.trim().isNotEmpty) return [legacy.trim()];
    if (legacy is Map<String, Object?>) {
      final nested = _extractItemNames(legacy['items']);
      if (nested.isNotEmpty) return List<String>.unmodifiable(nested);
      final name = legacy.str('dishName')?.trim() ?? legacy.str('name')?.trim() ?? '';
      if (name.isNotEmpty) return [name];
    }
    return const [];
  }

  static List<String> _extractItemNames(Object? rawList) {
    if (rawList is! List<Object?>) return <String>[];
    final names = <String>[];
    for (final item in rawList) {
      final name = switch (item) {
        final String s => s.trim(),
        final Map<String, Object?> m => (m.str('dishName') ?? m.str('name') ?? '').trim(),
        _ => '',
      };
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    return names;
  }

  static StudentDietaryAlert _studentAlert(JsonMap json) {
    if (json.containsKey('disease') || json.containsKey('medicalNotes')) {
      AllergySafetyParser.hasStrictMedicalNote(json);
    }
    final rawReview = json['medicalReviewRequired'];
    if (rawReview != null && rawReview is! bool) {
      throw const AppException(MalformedResponseFailure(message: 'Invalid medicalReviewRequired type'));
    }
    final entries = AllergySafetyParser.parseStrictAllergyEntries(
      json['allergies'],
      fieldName: 'dietary alert allergies',
    );
    return StudentDietaryAlert(
      studentId: AllergySafetyParser.requireStudentId(json, context: 'nutrition dietary alert'),
      studentName: _resolveStudentName(json, context: 'nutrition dietary alert'),
      allergies: List<StudentAllergyItem>.unmodifiable([
        for (final entry in entries)
          StudentAllergyItem(allergen: entry.allergen, severity: entry.severity, note: entry.note),
      ]),
      medicalReviewRequired: json.boolOr('medicalReviewRequired'),
      medicalNote:
          AllergySafetyParser.strictOptionalString(json, 'medicalNote', context: 'nutrition dietary alert') ?? '',
    );
  }

  static String _resolveStudentName(JsonMap json, {required String context}) {
    final direct = AllergySafetyParser.strictOptionalString(json, 'studentName', context: context);
    if (direct != null && direct.isNotEmpty) return direct;
    final full = AllergySafetyParser.strictOptionalString(json, 'fullName', context: context);
    if (full != null && full.isNotEmpty) return full;
    final rawStudent = json['studentId'];
    if (rawStudent is Map) {
      final studentMap = Map<String, Object?>.from(rawStudent);
      final nestedFull = AllergySafetyParser.strictOptionalString(
        studentMap,
        'fullName',
        context: '$context.studentId',
      );
      if (nestedFull != null && nestedFull.isNotEmpty) return nestedFull;
      final nestedName = AllergySafetyParser.strictOptionalString(studentMap, 'name', context: '$context.studentId');
      if (nestedName != null && nestedName.isNotEmpty) return nestedName;
    }
    return '';
  }
}
