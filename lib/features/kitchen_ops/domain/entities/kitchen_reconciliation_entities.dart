import 'package:equatable/equatable.dart';

import '../../../../l10n/gen/pure_l10n.dart';

/// Ghi chú lịch sử thao tác trong một dòng đối soát suất ăn cuối ngày.
class ReconciliationNoteItem extends Equatable {
  const ReconciliationNoteItem({required this.action, required this.note});

  final String action;
  final String note;

  String get actionLabel => switch (action) {
    'cooked' => PureL10n.pKitchActionCooked(),
    'delivered' => PureL10n.pKitchActionDelivered(),
    'received' => PureL10n.pKitchActionReceived(),
    _ => action,
  };

  @override
  List<Object?> get props => [action, note];
}

/// Biến động nguyên liệu tổng hợp trong ngày (`stockMovements[]`).
class ReconciliationStockMovement extends Equatable {
  const ReconciliationStockMovement({
    required this.ingredientId,
    required this.ingredientName,
    required this.unit,
    this.exported = 0,
    this.returned = 0,
    this.spoiled = 0,
    this.adjusted = 0,
  });

  final String ingredientId;
  final String ingredientName;
  final String unit;
  final double exported;
  final double returned;
  final double spoiled;
  final double adjusted;

  @override
  List<Object?> get props => [ingredientId, ingredientName, unit, exported, returned, spoiled, adjusted];
}

/// Một dòng đối chiếu suất ăn cuối ngày theo lớp.
class ReconciliationRow extends Equatable {
  const ReconciliationRow({
    required this.classroomId,
    required this.className,
    this.planned = 0,
    this.unmarked = 0,
    this.cooked,
    this.delivered,
    this.received,
    this.cookedAt,
    this.deliveredAt,
    this.receivedAt,
    this.notes = const [],
  });

  final String classroomId;
  final String className;
  final int planned;
  final int unmarked;
  final int? cooked;
  final int? delivered;
  final int? received;
  final DateTime? cookedAt;
  final DateTime? deliveredAt;
  final DateTime? receivedAt;
  final List<ReconciliationNoteItem> notes;

  bool get hasVariance => cooked != null && (planned != cooked || cooked != delivered || delivered != received);

  @override
  List<Object?> get props => [
    classroomId,
    className,
    planned,
    unmarked,
    cooked,
    delivered,
    received,
    cookedAt,
    deliveredAt,
    receivedAt,
    notes,
  ];
}

/// Tổng hợp tiến độ kiểm thực bữa ăn trong báo cáo đối chiếu.
class ReconciliationSafetyStatus extends Equatable {
  const ReconciliationSafetyStatus({
    required this.mealType,
    this.dishes = 0,
    this.ready = false,
    this.allergyConflicts = 0,
  });

  final String mealType;
  final int dishes;
  final bool ready;
  final int allergyConflicts;

  @override
  List<Object?> get props => [mealType, dishes, ready, allergyConflicts];
}

/// Bản ghi đã chốt sổ bếp cuối ngày (`KitchenDayClosing`).
class KitchenDayClosing extends Equatable {
  const KitchenDayClosing({
    required this.id,
    required this.dateKey,
    this.note = '',
    this.leftoverCookedCount = 0,
    this.disposedCookedCount = 0,
    this.closedAt,
  });

  final String id;
  final String dateKey;
  final String note;
  final int leftoverCookedCount;
  final int disposedCookedCount;
  final DateTime? closedAt;

  @override
  List<Object?> get props => [id, dateKey, note, leftoverCookedCount, disposedCookedCount, closedAt];
}

/// Báo cáo đối soát suất ăn cuối ngày (`GET /nutrition/servings/reconciliation`).
class KitchenReconciliationReport extends Equatable {
  const KitchenReconciliationReport({
    required this.dateKey,
    this.rows = const [],
    this.stockMovements = const [],
    this.safety = const [],
    this.blockers = const [],
    this.warnings = const [],
    this.scopedClassesCount = 0,
    this.skippedUnpublishedClasses = 0,
    this.hasVariance = false,
    this.totalPlanned = 0,
    this.totalCooked = 0,
    this.totalDelivered = 0,
    this.totalReceived = 0,
    this.closing,
  });

  final String dateKey;
  final List<ReconciliationRow> rows;
  final List<ReconciliationStockMovement> stockMovements;
  final List<ReconciliationSafetyStatus> safety;
  final List<String> blockers;
  final List<String> warnings;
  final int scopedClassesCount;
  final int skippedUnpublishedClasses;
  final bool hasVariance;
  final int totalPlanned;
  final int totalCooked;
  final int totalDelivered;
  final int totalReceived;
  final KitchenDayClosing? closing;

  bool get isClosed => closing != null;
  bool get canClose => !isClosed && blockers.isEmpty;
  int get undeliveredCookedCount => (totalCooked - totalDelivered).clamp(0, 1000000);

  @override
  List<Object?> get props => [
    dateKey,
    rows,
    stockMovements,
    safety,
    blockers,
    warnings,
    scopedClassesCount,
    skippedUnpublishedClasses,
    hasVariance,
    totalPlanned,
    totalCooked,
    totalDelivered,
    totalReceived,
    closing,
  ];
}
