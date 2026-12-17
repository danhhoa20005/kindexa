part of 'chef_safety_inventory_bloc.dart';

class ChefSafetyInventoryState extends Equatable {
  const ChefSafetyInventoryState({
    this.status = LoadStatus.initial,
    this.dateKey = '',
    this.safetyDay,
    this.foodSamples = const [],
    this.inventoryAlerts = const KitchenInventoryAlerts(),
    this.inventoryLots = const [],
    this.transactions = const [],
    this.ingredients = const [],
    this.kitchenRequests = const [],
    this.procurementItems = const [],
    this.procurementRequests = const [],
    this.procurementAvailable = true,
    this.suppliers = const [],
    this.equipments = const [],
    this.partialLoadErrors = const [],
    this.failure,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.unknownOutcome = false,
    this.feedbackMessage,
    this.lastUpdated,
  });

  final LoadStatus status;
  final String dateKey;
  final KitchenSafetyDayReport? safetyDay;
  final List<KitchenFoodSample> foodSamples;
  final KitchenInventoryAlerts inventoryAlerts;
  final List<KitchenInventoryLot> inventoryLots;
  final List<KitchenInventoryTransaction> transactions;
  final List<KitchenIngredient> ingredients;
  final List<KitchenRequest> kitchenRequests;
  final List<ProcurementCatalogItem> procurementItems;
  final List<KitchenProcurementRequest> procurementRequests;
  final bool procurementAvailable;
  final List<KitchenSupplier> suppliers;
  final List<KitchenEquipment> equipments;
  final List<String> partialLoadErrors;
  final Failure? failure;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final bool unknownOutcome;
  final String? feedbackMessage;
  final DateTime? lastUpdated;

  bool get hasPartialLoadErrors => partialLoadErrors.isNotEmpty;
  bool get hasUnknownWrite => unknownOutcome;

  ChefSafetyInventoryState copyWith({
    LoadStatus? status,
    String? dateKey,
    KitchenSafetyDayReport? safetyDay,
    bool clearSafetyDay = false,
    List<KitchenFoodSample>? foodSamples,
    KitchenInventoryAlerts? inventoryAlerts,
    List<KitchenInventoryLot>? inventoryLots,
    List<KitchenInventoryTransaction>? transactions,
    List<KitchenIngredient>? ingredients,
    List<KitchenRequest>? kitchenRequests,
    List<ProcurementCatalogItem>? procurementItems,
    List<KitchenProcurementRequest>? procurementRequests,
    bool? procurementAvailable,
    List<KitchenSupplier>? suppliers,
    List<KitchenEquipment>? equipments,
    List<String>? partialLoadErrors,
    Failure? failure,
    bool clearFailure = false,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    bool? unknownOutcome,
    bool clearUnknownOutcome = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    DateTime? lastUpdated,
  }) => ChefSafetyInventoryState(
    status: status ?? this.status,
    dateKey: dateKey ?? this.dateKey,
    safetyDay: clearSafetyDay ? null : (safetyDay ?? this.safetyDay),
    foodSamples: foodSamples ?? this.foodSamples,
    inventoryAlerts: inventoryAlerts ?? this.inventoryAlerts,
    inventoryLots: inventoryLots ?? this.inventoryLots,
    transactions: transactions ?? this.transactions,
    ingredients: ingredients ?? this.ingredients,
    kitchenRequests: kitchenRequests ?? this.kitchenRequests,
    procurementItems: procurementItems ?? this.procurementItems,
    procurementRequests: procurementRequests ?? this.procurementRequests,
    procurementAvailable: procurementAvailable ?? this.procurementAvailable,
    suppliers: suppliers ?? this.suppliers,
    equipments: equipments ?? this.equipments,
    partialLoadErrors: partialLoadErrors ?? this.partialLoadErrors,
    failure: clearFailure ? null : (failure ?? this.failure),
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    unknownOutcome: clearUnknownOutcome ? false : (unknownOutcome ?? this.unknownOutcome),
    feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    dateKey,
    safetyDay,
    foodSamples,
    inventoryAlerts,
    inventoryLots,
    transactions,
    ingredients,
    kitchenRequests,
    procurementItems,
    procurementRequests,
    procurementAvailable,
    suppliers,
    equipments,
    partialLoadErrors,
    failure,
    submitStatus,
    submitFailure,
    unknownOutcome,
    feedbackMessage,
    lastUpdated,
  ];
}

List<String> _collectInventoryPartialErrors(_SafetyInventoryBundle d, {required bool procurementAvailable}) => [
  for (final (label, f) in [
    (PureL10n.pKitchPartialSafety(), d.safetyRes.failureOrNull),
    (PureL10n.pKitchPartialSamples(), d.samplesRes.failureOrNull),
    (PureL10n.pKitchPartialAlerts(), d.alertsRes.failureOrNull),
    (PureL10n.pKitchPartialLots(), d.lotsRes.failureOrNull),
    (PureL10n.pKitchPartialTx(), d.txRes.failureOrNull),
    (PureL10n.pKitchPartialIngredients(), d.ingRes.failureOrNull),
    (PureL10n.pKitchPartialRequests(), d.reqRes.failureOrNull),
    if (procurementAvailable)
      (PureL10n.pKitchPartialRequests(), d.procReqRes.failureOrNull ?? d.procItemsRes.failureOrNull),
    (PureL10n.pKitchPartialSuppliers(), d.supRes.failureOrNull),
    (PureL10n.pKitchPartialEquipments(), d.eqRes.failureOrNull),
  ])
    if (f != null && f is! CancelledFailure) label,
];
