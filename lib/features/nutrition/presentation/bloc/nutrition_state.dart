part of 'nutrition_bloc.dart';

/// Trạng thái thực đơn tuần, cảnh báo dị ứng và nhận suất ăn lớp (cho giáo viên).
final class NutritionState extends Equatable {
  const NutritionState({
    this.status = LoadStatus.initial,
    this.classroomId,
    this.studentId,
    this.isTeacher = false,
    this.menus = const [],
    this.selectedMenuId,
    this.childAllergies = const [],
    this.childAllergiesStatus = LoadStatus.initial,
    this.childAllergiesFailure,
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
    this.servingStatus = LoadStatus.initial,
    this.mealServing,
    this.plannedServings,
    this.dailySummaryFailure,
    this.servingFailure,
    String? servingDateKey,
    String? selectedServingDateKey,
    this.mealCancellations = const [],
    this.kitchenActionStatus = SubmitStatus.idle,
    this.kitchenActionFailure,
    this.kitchenActionMessage,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.failure,
    this.lastUpdated,
  }) : servingDateKey = selectedServingDateKey ?? servingDateKey;

  final LoadStatus status;
  final String? classroomId;
  final String? studentId;
  final bool isTeacher;
  final List<WeeklyMenu> menus;
  final String? selectedMenuId;
  final List<StudentAllergyItem> childAllergies;
  final LoadStatus childAllergiesStatus;
  final Failure? childAllergiesFailure;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final LoadStatus servingStatus;
  final MealServingRecord? mealServing;
  final int? plannedServings;
  final Failure? dailySummaryFailure;
  final Failure? servingFailure;
  final String? servingDateKey;
  final List<ClassMealCancellationNotice> mealCancellations;
  final SubmitStatus kitchenActionStatus;
  final Failure? kitchenActionFailure;
  final String? kitchenActionMessage;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? failure;
  final DateTime? lastUpdated;

  /// Ngày đang xem thông tin suất ăn & lịch sử giao nhận (mặc định `todayKey`).
  String? get selectedServingDateKey => servingDateKey;

  static bool isUnknownWriteFailure(Failure? failure) =>
      failure is TimeoutFailure ||
      failure is NetworkFailure ||
      failure is MalformedResponseFailure ||
      failure is UnknownFailure;

  bool get hasUnknownWrite => submitStatus == SubmitStatus.failure && isUnknownWriteFailure(submitFailure);

  bool get hasUnknownKitchenAction =>
      kitchenActionStatus == SubmitStatus.failure && isUnknownWriteFailure(kitchenActionFailure);

  WeeklyMenu? get selectedMenu {
    if (menus.isEmpty) return null;
    for (final menu in menus) {
      if (menu.id == selectedMenuId) return menu;
    }
    return menus.first;
  }

  NutritionState copyWith({
    LoadStatus? status,
    String? classroomId,
    String? studentId,
    bool clearStudentId = false,
    bool? isTeacher,
    List<WeeklyMenu>? menus,
    String? selectedMenuId,
    bool clearSelectedMenu = false,
    List<StudentAllergyItem>? childAllergies,
    LoadStatus? childAllergiesStatus,
    Failure? childAllergiesFailure,
    bool clearChildAllergiesFailure = false,
    ClassroomDietaryAlerts? dietaryAlerts,
    bool clearDietaryAlerts = false,
    Failure? dietaryAlertsFailure,
    bool clearDietaryAlertsFailure = false,
    LoadStatus? servingStatus,
    MealServingRecord? mealServing,
    bool clearMealServing = false,
    int? plannedServings,
    bool clearPlannedServings = false,
    Failure? dailySummaryFailure,
    bool clearDailySummaryFailure = false,
    Failure? servingFailure,
    bool clearServingFailure = false,
    String? servingDateKey,
    String? selectedServingDateKey,
    bool clearServingDateKey = false,
    List<ClassMealCancellationNotice>? mealCancellations,
    SubmitStatus? kitchenActionStatus,
    Failure? kitchenActionFailure,
    bool clearKitchenActionFailure = false,
    String? kitchenActionMessage,
    bool clearKitchenActionMessage = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? failure,
    bool clearFailure = false,
    DateTime? lastUpdated,
  }) {
    final nextDateKey = clearServingDateKey ? null : (selectedServingDateKey ?? servingDateKey ?? this.servingDateKey);
    return NutritionState(
      status: status ?? this.status,
      classroomId: classroomId ?? this.classroomId,
      studentId: clearStudentId ? null : (studentId ?? this.studentId),
      isTeacher: isTeacher ?? this.isTeacher,
      menus: menus ?? this.menus,
      selectedMenuId: clearSelectedMenu ? null : (selectedMenuId ?? this.selectedMenuId),
      childAllergies: childAllergies ?? this.childAllergies,
      childAllergiesStatus: childAllergiesStatus ?? this.childAllergiesStatus,
      childAllergiesFailure: clearChildAllergiesFailure ? null : (childAllergiesFailure ?? this.childAllergiesFailure),
      dietaryAlerts: clearDietaryAlerts ? null : (dietaryAlerts ?? this.dietaryAlerts),
      dietaryAlertsFailure: clearDietaryAlertsFailure ? null : (dietaryAlertsFailure ?? this.dietaryAlertsFailure),
      servingStatus: servingStatus ?? this.servingStatus,
      mealServing: clearMealServing ? null : (mealServing ?? this.mealServing),
      plannedServings: clearPlannedServings ? null : (plannedServings ?? this.plannedServings),
      dailySummaryFailure: clearDailySummaryFailure ? null : (dailySummaryFailure ?? this.dailySummaryFailure),
      servingFailure: clearServingFailure ? null : (servingFailure ?? this.servingFailure),
      servingDateKey: nextDateKey,
      mealCancellations: mealCancellations ?? this.mealCancellations,
      kitchenActionStatus: kitchenActionStatus ?? this.kitchenActionStatus,
      kitchenActionFailure: clearKitchenActionFailure ? null : (kitchenActionFailure ?? this.kitchenActionFailure),
      kitchenActionMessage: clearKitchenActionMessage ? null : (kitchenActionMessage ?? this.kitchenActionMessage),
      submitStatus: submitStatus ?? this.submitStatus,
      submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
      failure: clearFailure ? null : (failure ?? this.failure),
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    status,
    classroomId,
    studentId,
    isTeacher,
    menus,
    selectedMenuId,
    childAllergies,
    childAllergiesStatus,
    childAllergiesFailure,
    dietaryAlerts,
    dietaryAlertsFailure,
    servingStatus,
    mealServing,
    plannedServings,
    dailySummaryFailure,
    servingFailure,
    servingDateKey,
    mealCancellations,
    kitchenActionStatus,
    kitchenActionFailure,
    kitchenActionMessage,
    submitStatus,
    submitFailure,
    failure,
    lastUpdated,
  ];
}
