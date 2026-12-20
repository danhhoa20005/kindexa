import '../../../../core/network/api_response.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import 'kitchen_json_helpers.dart';

/// Mapper cho thực đơn tuần, kiểm tra dị ứng và danh mục món ăn.
abstract final class KitchenMenuMapper {
  static const Map<String, int> _dayOrder = {
    'monday': 1,
    'tuesday': 2,
    'wednesday': 3,
    'thursday': 4,
    'friday': 5,
    'saturday': 6,
  };

  static List<KitchenWeeklyMenu> menus(Object? body) => requireStrictDataList(body).map(menu).toList(growable: false);

  static KitchenWeeklyMenu menu(JsonMap json) {
    final days = json.strictObjList('days').map(_day).toList(growable: false)
      ..sort((a, b) => (_dayOrder[a.dayOfWeek] ?? 99).compareTo(_dayOrder[b.dayOfWeek] ?? 99));
    return KitchenWeeklyMenu(
      id: json.id('_id') ?? '',
      classroomId: json.id('classroomId') ?? '',
      className: json.strOr('className'),
      weekNumber: json.intOr('weekNumber'),
      schoolYear: json.strOr('schoolYear'),
      startDate: json.dateTime('startDate'),
      endDate: json.dateTime('endDate'),
      dietaryType: json.strOr('dietaryType', 'standard'),
      medicalNotes: json.strOr('medicalNotes'),
      allergensExcluded: json.strList('allergensExcluded'),
      days: days,
      allergyWarnings: json.strictObjList('allergyWarnings').map(allergyWarning).toList(growable: false),
      status: json.strOr('status', 'draft'),
      createdByName: json.strOr('createdByName'),
      approvedByName: json.strOr('approvedByName'),
      approvalNote: json.strOr('approvalNote'),
    );
  }

  static List<KitchenMenuAllergyWarning> checkAllergiesResponse(Object? body) {
    final root = requireMap(body);
    return root.strictObjList('warnings').map(allergyWarning).toList(growable: false);
  }

  static KitchenMenuAllergyWarning allergyWarning(JsonMap json) => KitchenMenuAllergyWarning(
    studentId: json.id('studentId') ?? '',
    studentName: json.strOr('studentName'),
    allergenMatched: json.strOr('allergenMatched'),
    severity: json.strOr('severity', 'moderate'),
    dishName: json.strOr('dishName'),
    dayOfWeek: json.strOr('dayOfWeek'),
    mealType: json.strOr('mealType'),
    resolved: json.boolOr('resolved'),
    replacementDishId: json.id('replacementDishId'),
    replacementDishName: json.strOr('replacementDishName'),
    warningType: json.strOr('warningType'),
  );

  static List<KitchenDish> dishes(Object? body) => requireDataList(body).map(dish).toList(growable: false);

  static KitchenDish dish(JsonMap json) => KitchenDish(
    id: json.id('_id') ?? '',
    name: json.strOr('name'),
    category: json.strOr('category', 'main_course'),
    ageGroup: json.strList('ageGroup'),
    calories: json.doubleOr('calories'),
    servingSizeGram: json.doubleOr('servingSizeGram', 100),
    protein: json.doubleOr('protein'),
    fat: json.doubleOr('fat'),
    carbs: json.doubleOr('carbs'),
    allergens: json.strList('allergens'),
    ingredients: json
        .objList('ingredients')
        .map(
          (i) => KitchenDishIngredient(
            ingredientId: i.id('ingredientId') ?? '',
            ingredientName: i.strOr('ingredientName'),
            quantity: i.doubleOr('quantity'),
            unit: i.strOr('unit'),
          ),
        )
        .where((i) => i.ingredientName.isNotEmpty)
        .toList(growable: false),
    recipe: json.strOr('recipe'),
    status: json.strOr('status', 'active'),
  );

  /// Chuyển đổi danh sách ngày thực đơn sang JSON khớp `prepareMenuDays` trong `nutritionController.js`.
  static List<JsonMap> serializeDays(List<KitchenMenuDay> days) => days
      .map(
        (d) => <String, Object?>{
          'dayOfWeek': d.dayOfWeek,
          'breakfast': {'items': _serializeItems(d.breakfast.items), 'notes': d.breakfast.notes},
          'morningSnack': {'items': _serializeItems(d.morningSnack.items), 'notes': d.morningSnack.notes},
          'lunch': {
            'mainDishes': _serializeItems(d.lunch.mainDishes),
            'stirFryDishes': _serializeItems(d.lunch.stirFryDishes),
            'soupDishes': _serializeItems(d.lunch.soupDishes),
            'desserts': _serializeItems(d.lunch.desserts),
            'notes': d.lunch.notes,
          },
          'afternoonSnack': {'items': _serializeItems(d.afternoonSnack.items), 'notes': d.afternoonSnack.notes},
          'dinner': {'items': _serializeItems(d.dinner.items), 'notes': d.dinner.notes},
        },
      )
      .toList(growable: false);

  static List<JsonMap> _serializeItems(List<KitchenMenuMealItem> items) => items
      .where((i) => (i.dishId != null && i.dishId!.isNotEmpty) || i.dishName.trim().isNotEmpty)
      .map(
        (i) => <String, Object?>{
          if (i.dishId != null && i.dishId!.isNotEmpty) 'dishId': i.dishId,
          'dishName': i.dishName.trim(),
          if (i.notes.isNotEmpty) 'notes': i.notes,
        },
      )
      .toList(growable: false);

  static KitchenMenuDay _day(JsonMap json) => KitchenMenuDay(
    dayOfWeek: json.strOr('dayOfWeek').toLowerCase(),
    date: json.dateTime('date'),
    breakfast: _meal(json.obj('breakfast')),
    morningSnack: _meal(json.obj('morningSnack')),
    lunch: _lunch(json.obj('lunch')),
    afternoonSnack: _meal(json.obj('afternoonSnack')),
    dinner: _meal(json.obj('dinner')),
    totalCalories: json.doubleOr('totalCalories'),
  );

  static KitchenMenuMeal _meal(JsonMap? raw) {
    if (raw == null) return const KitchenMenuMeal();
    final items = _extractItems(raw['items']);
    if (items.isEmpty) {
      final legacyName = raw.str('dishName')?.trim() ?? '';
      if (legacyName.isNotEmpty) {
        items.add(
          KitchenMenuMealItem(dishId: raw.id('dishId'), dishName: legacyName, calories: raw.doubleOr('calories')),
        );
      }
    }
    return KitchenMenuMeal(
      items: List.unmodifiable(items),
      calories: raw.doubleOr('calories'),
      notes: raw.strOr('notes'),
    );
  }

  static KitchenMenuLunch _lunch(JsonMap? raw) {
    if (raw == null) return const KitchenMenuLunch();
    return KitchenMenuLunch(
      mainDishes: _lunchGroup(raw, 'mainDishes', 'mainDish'),
      stirFryDishes: _lunchGroup(raw, 'stirFryDishes', 'stirFryDish'),
      soupDishes: _lunchGroup(raw, 'soupDishes', 'soupDish'),
      desserts: _lunchGroup(raw, 'desserts', 'dessert'),
      calories: raw.doubleOr('calories'),
      notes: raw.strOr('notes'),
    );
  }

  static List<KitchenMenuMealItem> _lunchGroup(JsonMap lunch, String listKey, String legacyKey) {
    final fromList = _extractItems(lunch[listKey]);
    if (fromList.isNotEmpty) return List.unmodifiable(fromList);
    final legacy = lunch.obj(legacyKey);
    if (legacy == null) return const [];
    final nested = _extractItems(legacy['items']);
    if (nested.isNotEmpty) return List.unmodifiable(nested);
    final name = legacy.str('dishName')?.trim() ?? '';
    if (name.isEmpty) return const [];
    return [KitchenMenuMealItem(dishId: legacy.id('dishId'), dishName: name, calories: legacy.doubleOr('calories'))];
  }

  static List<KitchenMenuMealItem> _extractItems(Object? raw) {
    if (raw is! List<Object?>) return <KitchenMenuMealItem>[];
    final result = <KitchenMenuMealItem>[];
    for (final entry in raw) {
      if (entry is Map<String, Object?>) {
        final name = (entry.str('dishName') ?? entry.str('name') ?? '').trim();
        if (name.isNotEmpty) {
          result.add(
            KitchenMenuMealItem(
              dishId: entry.id('dishId'),
              dishName: name,
              calories: entry.doubleOr('calories'),
              notes: entry.strOr('notes'),
            ),
          );
        }
      }
    }
    return result;
  }
}
