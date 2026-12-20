import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

export 'kitchen_dish_entities.dart';

/// Tham chiếu một món ăn trong từng bữa của thực đơn tuần.
class KitchenMenuMealItem extends Equatable {
  const KitchenMenuMealItem({required this.dishName, this.dishId, this.calories = 0, this.notes = ''});

  final String? dishId;
  final String dishName;
  final double calories;
  final String notes;

  @override
  List<Object?> get props => [dishId, dishName, calories, notes];
}

/// Một bữa ăn đơn (`breakfast`, `morningSnack`, `afternoonSnack`).
class KitchenMenuMeal extends Equatable {
  const KitchenMenuMeal({this.items = const [], this.calories = 0, this.notes = ''});

  final List<KitchenMenuMealItem> items;
  final double calories;
  final String notes;

  bool get isEmpty => items.isEmpty;
  String get summaryText => items.map((e) => e.dishName).where((n) => n.isNotEmpty).join(', ');

  @override
  List<Object?> get props => [items, calories, notes];
}

/// Bữa trưa gồm 4 nhóm món: mặn, xào, canh, tráng miệng.
class KitchenMenuLunch extends Equatable {
  const KitchenMenuLunch({
    this.mainDishes = const [],
    this.stirFryDishes = const [],
    this.soupDishes = const [],
    this.desserts = const [],
    this.calories = 0,
    this.notes = '',
  });

  final List<KitchenMenuMealItem> mainDishes;
  final List<KitchenMenuMealItem> stirFryDishes;
  final List<KitchenMenuMealItem> soupDishes;
  final List<KitchenMenuMealItem> desserts;
  final double calories;
  final String notes;

  bool get isReadyForSubmit => mainDishes.isNotEmpty && soupDishes.isNotEmpty;

  @override
  List<Object?> get props => [mainDishes, stirFryDishes, soupDishes, desserts, calories, notes];
}

/// Một ngày phục vụ trong thực đơn tuần (`monday`..`friday`).
class KitchenMenuDay extends Equatable {
  const KitchenMenuDay({
    required this.dayOfWeek,
    this.date,
    this.breakfast = const KitchenMenuMeal(),
    this.morningSnack = const KitchenMenuMeal(),
    this.lunch = const KitchenMenuLunch(),
    this.afternoonSnack = const KitchenMenuMeal(),
    this.dinner = const KitchenMenuMeal(),
    this.totalCalories = 0,
  });

  final String dayOfWeek;
  final DateTime? date;
  final KitchenMenuMeal breakfast;
  final KitchenMenuMeal morningSnack;
  final KitchenMenuLunch lunch;
  final KitchenMenuMeal afternoonSnack;
  final KitchenMenuMeal dinner;
  final double totalCalories;

  bool get isCompleteForSubmit =>
      !breakfast.isEmpty && !morningSnack.isEmpty && lunch.isReadyForSubmit && !afternoonSnack.isEmpty;

  static String dayLabel(String dayOfWeek) => switch (dayOfWeek.toLowerCase()) {
    'monday' => PureL10n.pKitchDayMon(),
    'tuesday' => PureL10n.pKitchDayTue(),
    'wednesday' => PureL10n.pKitchDayWed(),
    'thursday' => PureL10n.pKitchDayThu(),
    'friday' => PureL10n.pKitchDayFri(),
    'saturday' => PureL10n.pKitchDaySat(),
    _ => dayOfWeek,
  };

  @override
  List<Object?> get props => [dayOfWeek, date, breakfast, morningSnack, lunch, afternoonSnack, dinner, totalCalories];
}

/// Cảnh báo xung đột dị ứng giữa thực đơn và hồ sơ học sinh lớp.
class KitchenMenuAllergyWarning extends Equatable {
  const KitchenMenuAllergyWarning({
    required this.studentName,
    required this.allergenMatched,
    required this.dishName,
    this.studentId = '',
    this.severity = 'moderate',
    this.dayOfWeek = '',
    this.mealType = '',
    this.resolved = false,
    this.replacementDishId,
    this.replacementDishName = '',
    this.warningType = '',
  });

  final String studentId;
  final String studentName;
  final String allergenMatched;
  final String severity;
  final String dishName;
  final String dayOfWeek;
  final String mealType;
  final bool resolved;
  final String? replacementDishId;
  final String replacementDishName;
  final String warningType;

  @override
  List<Object?> get props => [
    studentId,
    studentName,
    allergenMatched,
    severity,
    dishName,
    dayOfWeek,
    mealType,
    resolved,
    replacementDishId,
    replacementDishName,
    warningType,
  ];
}

/// Thực đơn tuần của một lớp (`GET /nutrition/menus`).
class KitchenWeeklyMenu extends Equatable {
  const KitchenWeeklyMenu({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.weekNumber,
    this.schoolYear = '',
    this.startDate,
    this.endDate,
    this.dietaryType = 'standard',
    this.medicalNotes = '',
    this.allergensExcluded = const [],
    this.days = const [],
    this.allergyWarnings = const [],
    this.status = 'draft',
    this.createdByName = '',
    this.approvedByName = '',
    this.approvalNote = '',
  });

  final String id;
  final String classroomId;
  final String className;
  final int weekNumber;
  final String schoolYear;
  final DateTime? startDate;
  final DateTime? endDate;
  final String dietaryType;
  final String medicalNotes;
  final List<String> allergensExcluded;
  final List<KitchenMenuDay> days;
  final List<KitchenMenuAllergyWarning> allergyWarnings;
  final String status;
  final String createdByName;
  final String approvedByName;
  final String approvalNote;

  bool get isDraft => status == 'draft';
  bool get isPendingApproval => status == 'pending_approval';
  bool get isPublished => status == 'published';
  bool get hasUnresolvedWarnings => allergyWarnings.any((w) => !w.resolved);

  String get dietaryTypeLabel => switch (dietaryType) {
    'standard' => PureL10n.pKitchDietStandard(),
    'allergy_free' || 'allergy_adjusted' => PureL10n.pKitchDietAllergyFree(),
    'medical' || 'medical_diet' => PureL10n.pKitchDietMedical(),
    'vegetarian' => PureL10n.pKitchDietVegetarian(),
    'custom' => PureL10n.pKitchDietCustom(),
    _ => dietaryType,
  };

  String get statusLabel => switch (status) {
    'draft' => PureL10n.pKitchMenuDraft(),
    'pending_approval' => PureL10n.pKitchMenuPending(),
    'published' => PureL10n.pKitchMenuPublished(),
    'archived' => PureL10n.pKitchMenuArchived(),
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    weekNumber,
    schoolYear,
    startDate,
    endDate,
    dietaryType,
    medicalNotes,
    allergensExcluded,
    days,
    allergyWarnings,
    status,
    createdByName,
    approvedByName,
    approvalNote,
  ];
}
