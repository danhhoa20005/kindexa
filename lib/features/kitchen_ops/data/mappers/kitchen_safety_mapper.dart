import '../../../../core/network/api_response.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import 'kitchen_json_helpers.dart';

/// Mapper cho kiểm thực 3 bước (`GET /nutrition/safety/day`) và sổ lưu mẫu 24h (`FoodSample`).
abstract final class KitchenSafetyMapper {
  static KitchenSafetyDayReport safetyDay(Object? body) {
    final data = requireDataMap(body);
    final expectedRaw = data.obj('expected');
    final expectedByMeal = <String, List<String>>{};
    if (expectedRaw != null) {
      for (final slot in KitchenMealSlot.values) {
        expectedByMeal[slot.apiValue] = expectedRaw.strList(slot.apiValue);
      }
    }
    final conflictsRaw = data.obj('allergyConflicts');
    final conflictsByMeal = <String, int>{};
    if (conflictsRaw != null) {
      for (final slot in KitchenMealSlot.values) {
        conflictsByMeal[slot.apiValue] = conflictsRaw.intOr(slot.apiValue);
      }
    }
    return KitchenSafetyDayReport(
      dateKey: data.strOr('date'),
      inspections: data.objList('inspections').map(inspection).toList(growable: false),
      samples: data.objList('samples').map(foodSample).toList(growable: false),
      expectedByMeal: Map.unmodifiable(expectedByMeal),
      missingMenus: data.intOr('missingMenus'),
      allergyConflictsByMeal: Map.unmodifiable(conflictsByMeal),
    );
  }

  static List<KitchenFoodInspection> inspections(Object? body) =>
      requireDataList(body).map(inspection).toList(growable: false);

  static KitchenFoodInspection inspection(JsonMap json) {
    final s1 = json.obj('step1Check');
    final s2 = json.obj('step2Check');
    final s3 = json.obj('step3Check');
    return KitchenFoodInspection(
      id: json.id('_id') ?? '',
      mealDateKey: json.strOr('mealDateKey'),
      mealType: json.strOr('mealType'),
      stage: json.strOr('stage', 'held'),
      inspectorName: json.strOr('inspectorName'),
      mealDate: json.dateTime('mealDate'),
      notes: json.strOr('notes'),
      updatedAt: json.dateTime('updatedAt') ?? json.dateTime('inspectionDate'),
      step1: s1 == null
          ? null
          : SafetyStep1Check(
              sourceVerified: s1.boolOr('sourceVerified'),
              packagingPassed: s1.boolOr('packagingPassed'),
              sensoryPassed: s1.boolOr('sensoryPassed'),
              note: s1.strOr('note'),
              checkTime: s1.dateTime('checkTime'),
            ),
      step2: s2 == null
          ? null
          : SafetyStep2Check(
              kitchenHygiene: s2.boolOr('kitchenHygiene'),
              equipmentHygiene: s2.boolOr('equipmentHygiene'),
              staffHygiene: s2.boolOr('staffHygiene'),
              rawCookedSeparated: s2.boolOr('rawCookedSeparated'),
              cookingVerified: s2.boolOr('cookingVerified'),
              note: s2.strOr('note'),
              checkTime: s2.dateTime('checkTime'),
            ),
      step3: s3 == null
          ? null
          : SafetyStep3Check(
              sensoryPassed: s3.boolOr('sensoryPassed'),
              utensilsHygiene: s3.boolOr('utensilsHygiene'),
              note: s3.strOr('note'),
              checkTime: s3.dateTime('checkTime'),
            ),
    );
  }

  static List<KitchenFoodSample> foodSamples(Object? body) =>
      requireDataList(body).map(foodSample).toList(growable: false);

  static KitchenFoodSample foodSample(JsonMap json) => KitchenFoodSample(
    id: json.id('_id') ?? '',
    sampleCode: json.strOr('sampleCode'),
    mealDate: json.dateTime('mealDate'),
    mealType: json.strOr('mealType'),
    dishName: json.strOr('dishName'),
    dishCategory: json.strOr('dishCategory', PureL10n.pKitchDefaultMainDish()),
    sampleWeightGram: json.strictPositiveDoubleOr('sampleWeightGram', 100),
    sampleUnit: json.strOr('sampleUnit', 'g'),
    storageTemperature: json.doubleVal('storageTemperature'),
    storageFridge: json.strOr('storageFridge'),
    storedAt: json.dateTime('storedAt') ?? json.dateTime('createdAt'),
    storedByName: json.strOr('storedByName'),
    status: json.strOr('status', 'stored'),
    disposedAt: json.dateTime('disposedAt'),
    disposedByName: json.strOr('disposedByName'),
    notes: json.strOr('notes'),
  );
}
