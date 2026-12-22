import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// 5 bữa ăn chuẩn theo `kitchenSafetyController.js` & `FoodSample.js` (`MEALS`).
enum KitchenMealSlot {
  breakfast('breakfast'),
  morningSnack('morningSnack'),
  lunch('lunch'),
  afternoonSnack('afternoonSnack'),
  dinner('dinner');

  const KitchenMealSlot(this.apiValue);

  final String apiValue;

  String get label => switch (this) {
    KitchenMealSlot.breakfast => PureL10n.pKitchMealBreakfast(),
    KitchenMealSlot.morningSnack => PureL10n.pKitchMealMorningSnack(),
    KitchenMealSlot.lunch => PureL10n.pKitchMealLunch(),
    KitchenMealSlot.afternoonSnack => PureL10n.pKitchMealAfternoonSnack(),
    KitchenMealSlot.dinner => PureL10n.pKitchMealDinner(),
  };

  static KitchenMealSlot? fromApi(String? value) => switch (value) {
    'breakfast' => KitchenMealSlot.breakfast,
    'morningSnack' => KitchenMealSlot.morningSnack,
    'lunch' => KitchenMealSlot.lunch,
    'afternoonSnack' => KitchenMealSlot.afternoonSnack,
    'dinner' => KitchenMealSlot.dinner,
    _ => null,
  };

  static String labelFor(String apiValue) => fromApi(apiValue)?.label ?? apiValue;
}

/// Kiểm thực Bước 1: nguyên liệu đầu vào.
class SafetyStep1Check extends Equatable {
  const SafetyStep1Check({
    this.sourceVerified = false,
    this.packagingPassed = false,
    this.sensoryPassed = false,
    this.note = '',
    this.checkTime,
  });

  final bool sourceVerified;
  final bool packagingPassed;
  final bool sensoryPassed;
  final String note;
  final DateTime? checkTime;

  bool get isCompleted => checkTime != null;
  bool get passed => sourceVerified && packagingPassed && sensoryPassed;

  Map<String, Object?> toChecksJson() => {
    'sourceVerified': sourceVerified,
    'packagingPassed': packagingPassed,
    'sensoryPassed': sensoryPassed,
  };

  @override
  List<Object?> get props => [sourceVerified, packagingPassed, sensoryPassed, note, checkTime];
}

/// Kiểm thực Bước 2: quá trình chế biến.
class SafetyStep2Check extends Equatable {
  const SafetyStep2Check({
    this.kitchenHygiene = false,
    this.equipmentHygiene = false,
    this.staffHygiene = false,
    this.rawCookedSeparated = false,
    this.cookingVerified = false,
    this.note = '',
    this.checkTime,
  });

  final bool kitchenHygiene;
  final bool equipmentHygiene;
  final bool staffHygiene;
  final bool rawCookedSeparated;
  final bool cookingVerified;
  final String note;
  final DateTime? checkTime;

  bool get isCompleted => checkTime != null;
  bool get passed => kitchenHygiene && equipmentHygiene && staffHygiene && rawCookedSeparated && cookingVerified;

  Map<String, Object?> toChecksJson() => {
    'kitchenHygiene': kitchenHygiene,
    'equipmentHygiene': equipmentHygiene,
    'staffHygiene': staffHygiene,
    'rawCookedSeparated': rawCookedSeparated,
    'cookingVerified': cookingVerified,
  };

  @override
  List<Object?> get props => [
    kitchenHygiene,
    equipmentHygiene,
    staffHygiene,
    rawCookedSeparated,
    cookingVerified,
    note,
    checkTime,
  ];
}

/// Kiểm thực Bước 3: trước khi ăn / chia suất.
class SafetyStep3Check extends Equatable {
  const SafetyStep3Check({this.sensoryPassed = false, this.utensilsHygiene = false, this.note = '', this.checkTime});

  final bool sensoryPassed;
  final bool utensilsHygiene;
  final String note;
  final DateTime? checkTime;

  bool get isCompleted => checkTime != null;
  bool get passed => sensoryPassed && utensilsHygiene;

  Map<String, Object?> toChecksJson() => {'sensoryPassed': sensoryPassed, 'utensilsHygiene': utensilsHygiene};

  @override
  List<Object?> get props => [sensoryPassed, utensilsHygiene, note, checkTime];
}

/// Hồ sơ kiểm thực 3 bước cho một bữa ăn (`FoodInspection`).
class KitchenFoodInspection extends Equatable {
  const KitchenFoodInspection({
    required this.id,
    required this.mealDateKey,
    required this.mealType,
    required this.stage,
    this.inspectorName = '',
    this.mealDate,
    this.notes = '',
    this.updatedAt,
    this.step1,
    this.step2,
    this.step3,
  });

  final String id;
  final String mealDateKey;
  final String mealType;
  final String stage;
  final String inspectorName;
  final DateTime? mealDate;
  final String notes;
  final DateTime? updatedAt;
  final SafetyStep1Check? step1;
  final SafetyStep2Check? step2;
  final SafetyStep3Check? step3;

  bool get isReady => stage == 'ready';
  bool get isHeld => stage == 'held';

  /// Khớp đúng rule backend `kitchenSafetyController.js:89-92`.
  bool canEditStep(int step) {
    if (isReady) return false;
    return switch (step) {
      1 => !(step2?.isCompleted ?? false),
      2 => stage == 'raw_checked' || (stage == 'held' && (step2?.isCompleted ?? false)),
      3 => stage == 'processing_checked' || (stage == 'held' && (step3?.isCompleted ?? false)),
      _ => false,
    };
  }

  String get stageLabel => switch (stage) {
    'raw_checked' => PureL10n.pKitchStageRawChecked(),
    'processing_checked' => PureL10n.pKitchStageProcessingChecked(),
    'ready' => PureL10n.pKitchStageReady(),
    'held' => PureL10n.pKitchStageHeld(),
    _ => PureL10n.pKitchStageUnchecked(),
  };

  @override
  List<Object?> get props => [
    id,
    mealDateKey,
    mealType,
    stage,
    inspectorName,
    mealDate,
    notes,
    updatedAt,
    step1,
    step2,
    step3,
  ];
}

/// Mẫu lưu thức ăn 24 giờ (`FoodSample`), kèm quy tắc khóa hủy thường trước 24h.
class KitchenFoodSample extends Equatable {
  const KitchenFoodSample({
    required this.id,
    required this.sampleCode,
    required this.mealType,
    required this.dishName,
    this.mealDate,
    this.dishCategory = '',
    this.sampleWeightGram = 100,
    this.sampleUnit = 'g',
    this.storageTemperature,
    this.storageFridge = '',
    this.storedAt,
    this.storedByName = '',
    this.status = 'stored',
    this.disposedAt,
    this.disposedByName = '',
    this.notes = '',
  });

  static const Duration retentionDuration = Duration(hours: 24);

  final String id;
  final String sampleCode;
  final DateTime? mealDate;
  final String mealType;
  final String dishName;
  final String dishCategory;
  final double sampleWeightGram;
  final String sampleUnit;
  final double? storageTemperature;
  final String storageFridge;
  final DateTime? storedAt;
  final String storedByName;
  final String status;
  final DateTime? disposedAt;
  final String disposedByName;
  final String notes;

  bool get isActiveForAction => status == 'stored' || status == 'investigating';

  /// Thời gian còn lại trước khi đủ 24 giờ lưu mẫu theo quy định VSATTP.
  Duration remainingUntil24h([DateTime? now]) {
    final stored = storedAt;
    if (stored == null) return Duration.zero;
    final current = (now ?? DateTime.now()).toUtc();
    final elapsed = current.difference(stored.toUtc());
    final remaining = retentionDuration - elapsed;
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Backend chặn `disposed_normal` nếu chưa đủ 24 giờ kể từ `storedAt` (fail-closed nếu thiếu `storedAt`).
  bool canDisposeNormal([DateTime? now]) =>
      isActiveForAction && storedAt != null && remainingUntil24h(now) == Duration.zero;

  String get statusLabel => switch (status) {
    'stored' => PureL10n.pKitchSampleStored(),
    'investigating' => PureL10n.pKitchSampleInvestigating(),
    'sent_to_lab' => PureL10n.pKitchSampleSentToLab(),
    'disposed_normal' => PureL10n.pKitchSampleDisposed(),
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    sampleCode,
    mealDate,
    mealType,
    dishName,
    dishCategory,
    sampleWeightGram,
    sampleUnit,
    storageTemperature,
    storageFridge,
    storedAt,
    storedByName,
    status,
    disposedAt,
    disposedByName,
    notes,
  ];
}

/// Dữ liệu ATTP trong ngày (`GET /nutrition/safety/day`).
class KitchenSafetyDayReport extends Equatable {
  const KitchenSafetyDayReport({
    required this.dateKey,
    this.inspections = const [],
    this.samples = const [],
    this.expectedByMeal = const {},
    this.missingMenus = 0,
    this.allergyConflictsByMeal = const {},
  });

  final String dateKey;
  final List<KitchenFoodInspection> inspections;
  final List<KitchenFoodSample> samples;
  final Map<String, List<String>> expectedByMeal;
  final int missingMenus;
  final Map<String, int> allergyConflictsByMeal;

  KitchenFoodInspection? inspectionFor(KitchenMealSlot slot) {
    for (final item in inspections) {
      if (item.mealType == slot.apiValue) return item;
    }
    return null;
  }

  List<String> expectedDishesFor(KitchenMealSlot slot) => expectedByMeal[slot.apiValue] ?? const [];

  int allergyConflictsFor(KitchenMealSlot slot) => allergyConflictsByMeal[slot.apiValue] ?? 0;

  @override
  List<Object?> get props => [dateKey, inspections, samples, expectedByMeal, missingMenus, allergyConflictsByMeal];
}
