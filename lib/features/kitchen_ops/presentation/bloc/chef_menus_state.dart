part of 'chef_menus_bloc.dart';

class ChefMenusState extends Equatable {
  const ChefMenusState({
    this.status = LoadStatus.initial,
    this.classrooms = const [],
    this.selectedClassroomId,
    this.menus = const [],
    this.dietaryAlerts,
    this.failedAllergyClassroomIds = const [],
    this.failedAllergyClassroomNames = const [],
    this.dishes = const [],
    this.catalogDishes = const [],
    this.dishesFailure,
    this.dishSearch = '',
    this.dishCategory,
    this.checkedWarnings = const [],
    this.hasCheckedAllergies = false,
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final List<KitchenClassroomSummary> classrooms;
  final String? selectedClassroomId;
  final List<KitchenWeeklyMenu> menus;
  final ClassroomAllergySummary? dietaryAlerts;
  final List<String> failedAllergyClassroomIds;
  final List<String> failedAllergyClassroomNames;
  final List<KitchenDish> dishes;
  final List<KitchenDish> catalogDishes;
  final Failure? dishesFailure;
  final String dishSearch;
  final String? dishCategory;
  final List<KitchenMenuAllergyWarning> checkedWarnings;
  final bool hasCheckedAllergies;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  List<KitchenDish> get editorDishes => catalogDishes.isNotEmpty ? catalogDishes : dishes;

  bool get allergyLoadFailed => failedAllergyClassroomIds.isNotEmpty;

  KitchenClassroomSummary? get selectedClassroom {
    for (final c in classrooms) {
      if (c.id == selectedClassroomId) return c;
    }
    return classrooms.isNotEmpty ? classrooms.first : null;
  }

  ChefMenusState copyWith({
    LoadStatus? status,
    List<KitchenClassroomSummary>? classrooms,
    String? selectedClassroomId,
    List<KitchenWeeklyMenu>? menus,
    ClassroomAllergySummary? dietaryAlerts,
    bool clearDietaryAlerts = false,
    List<String>? failedAllergyClassroomIds,
    List<String>? failedAllergyClassroomNames,
    List<KitchenDish>? dishes,
    List<KitchenDish>? catalogDishes,
    Failure? dishesFailure,
    bool clearDishesFailure = false,
    String? dishSearch,
    String? dishCategory,
    bool clearDishCategory = false,
    List<KitchenMenuAllergyWarning>? checkedWarnings,
    bool? hasCheckedAllergies,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => ChefMenusState(
    status: status ?? this.status,
    classrooms: classrooms ?? this.classrooms,
    selectedClassroomId: selectedClassroomId ?? this.selectedClassroomId,
    menus: menus ?? this.menus,
    dietaryAlerts: clearDietaryAlerts ? null : (dietaryAlerts ?? this.dietaryAlerts),
    failedAllergyClassroomIds: failedAllergyClassroomIds ?? this.failedAllergyClassroomIds,
    failedAllergyClassroomNames: failedAllergyClassroomNames ?? this.failedAllergyClassroomNames,
    dishes: dishes ?? this.dishes,
    catalogDishes: catalogDishes ?? this.catalogDishes,
    dishesFailure: clearDishesFailure ? null : (dishesFailure ?? this.dishesFailure),
    dishSearch: dishSearch ?? this.dishSearch,
    dishCategory: clearDishCategory ? null : (dishCategory ?? this.dishCategory),
    checkedWarnings: checkedWarnings ?? this.checkedWarnings,
    hasCheckedAllergies: hasCheckedAllergies ?? this.hasCheckedAllergies,
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    classrooms,
    selectedClassroomId,
    menus,
    dietaryAlerts,
    failedAllergyClassroomIds,
    failedAllergyClassroomNames,
    dishes,
    catalogDishes,
    dishesFailure,
    dishSearch,
    dishCategory,
    checkedWarnings,
    hasCheckedAllergies,
    failure,
    submitStatus,
    submitFailure,
    feedbackMessage,
    lastUpdated,
  ];
}
