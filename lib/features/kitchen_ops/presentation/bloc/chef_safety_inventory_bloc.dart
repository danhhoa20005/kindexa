import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_safety_inventory_event.dart';
part 'chef_safety_inventory_state.dart';

/// BLoC quản lý Tab 3 **Kho FEFO, ATTP 3 bước, Lưu mẫu 24h & Đề xuất/Thiết bị** (`/chef/inventory`).
class ChefSafetyInventoryBloc extends Bloc<ChefSafetyInventoryEvent, ChefSafetyInventoryState> {
  ChefSafetyInventoryBloc(this._repo, {DateTime Function()? clock, bool isKitchenHelper = false})
    : _clock = clock ?? DateTime.now,
      _isKitchenHelper = isKitchenHelper,
      super(const ChefSafetyInventoryState()) {
    on<ChefSafetyInventoryLoaded>(_onLoaded, transformer: restartable());
    on<ChefSafetyInventoryRefreshed>(_onRefreshed, transformer: droppable());
    on<ChefSafetySampleWriteEvent>(_onSafetySampleWrite, transformer: droppable());
    on<ChefInventoryStockWriteEvent>(_onInventoryStockWrite, transformer: droppable());
    on<ChefResourceRequestWriteEvent>(_onResourceRequestWrite, transformer: droppable());
    on<ChefSafetyInventoryFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final KitchenOpsRepository _repo;
  final DateTime Function() _clock;
  final bool _isKitchenHelper;
  int _loadEpoch = 0;
  Cancellation? _loadCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(ChefSafetyInventoryLoaded event, Emitter<ChefSafetyInventoryState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    final dateChanged = state.dateKey != targetDate;
    emit(
      state.copyWith(status: LoadStatus.loading, dateKey: targetDate, clearSafetyDay: dateChanged, clearFailure: true),
    );
    await _fetchAll(emit, targetDate);
  }

  Future<void> _onRefreshed(ChefSafetyInventoryRefreshed event, Emitter<ChefSafetyInventoryState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true),
    );
    await _fetchAll(emit, targetDate);
  }

  Future<void> _fetchAll(Emitter<ChefSafetyInventoryState> emit, String dateKey) async {
    final epoch = ++_loadEpoch;
    final c = _loadCancel = _replaceCancel(_loadCancel);
    final data = await _fetchSafetyInventoryBundle(_repo, dateKey, c, isKitchenHelper: _isKitchenHelper);
    if (emit.isDone || epoch != _loadEpoch || c.isCancelled) return;

    final primaryFail = data.safetyRes.failureOrNull ?? data.lotsRes.failureOrNull;
    if (data.safetyRes.valueOrNull == null && data.lotsRes.valueOrNull == null) {
      if (primaryFail is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: primaryFail ?? const UnknownFailure()));
      return;
    }

    final procFail = data.procReqRes.failureOrNull ?? data.procItemsRes.failureOrNull;
    final procurementAvailable =
        !_isKitchenHelper &&
        (procFail == null ||
            (procFail is! ForbiddenFailure && procFail is! ModuleUnavailableFailure && procFail is! NotFoundFailure));
    final nextSafetyDay = data.safetyRes.valueOrNull;
    final keepSafetyDay = nextSafetyDay == null && state.safetyDay?.dateKey == dateKey;
    final partialErrors = List<String>.unmodifiable(
      _collectInventoryPartialErrors(data, procurementAvailable: procurementAvailable),
    );

    emit(
      state.copyWith(
        status: LoadStatus.success,
        dateKey: dateKey,
        safetyDay: nextSafetyDay ?? (keepSafetyDay ? state.safetyDay : null),
        clearSafetyDay: nextSafetyDay == null && !keepSafetyDay,
        foodSamples: data.samplesRes.valueOrNull ?? state.foodSamples,
        inventoryAlerts: data.alertsRes.valueOrNull ?? state.inventoryAlerts,
        inventoryLots: data.lotsRes.valueOrNull ?? state.inventoryLots,
        transactions: data.txRes.valueOrNull ?? state.transactions,
        ingredients: data.ingRes.valueOrNull ?? state.ingredients,
        kitchenRequests: data.reqRes.valueOrNull ?? state.kitchenRequests,
        procurementItems: data.procItemsRes.valueOrNull ?? (procurementAvailable ? state.procurementItems : const []),
        procurementRequests:
            data.procReqRes.valueOrNull ?? (procurementAvailable ? state.procurementRequests : const []),
        procurementAvailable: procurementAvailable,
        suppliers: data.supRes.valueOrNull ?? state.suppliers,
        equipments: data.eqRes.valueOrNull ?? state.equipments,
        partialLoadErrors: partialErrors,
        lastUpdated: _clock(),
        clearFailure: true,
        clearUnknownOutcome: partialErrors.isEmpty,
      ),
    );
  }

  Future<void> _runWrite<T>(
    Emitter<ChefSafetyInventoryState> emit,
    Future<Result<T>> Function() action,
    String successMessage, {
    bool chefOnly = false,
  }) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (chefOnly && _isKitchenHelper) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const ForbiddenFailure()));
      return;
    }
    if (state.hasUnknownWrite) return;
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await action();
    if (emit.isDone) return;
    await res.fold(
      (f) async {
        final isUnknown = f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure;
        emit(
          state.copyWith(
            submitStatus: SubmitStatus.failure,
            submitFailure: f,
            unknownOutcome: isUnknown ? true : state.unknownOutcome,
          ),
        );
      },
      (_) async {
        emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: successMessage));
        await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey);
        if (emit.isDone) return;
        emit(state.copyWith(submitStatus: SubmitStatus.idle));
      },
    );
  }

  Future<void> _onSafetySampleWrite(ChefSafetySampleWriteEvent event, Emitter<ChefSafetyInventoryState> emit) {
    final effectiveDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    return switch (event) {
      ChefSafetyStepSubmitted() => _runWrite(
        emit,
        () => _repo.recordSafetyStep(
          dateKey: effectiveDate,
          mealType: event.mealType,
          step: event.step,
          checks: event.checks,
          note: event.note,
        ),
        PureL10n.pKitchMsgSafetyStepSaved(event.step, event.mealType.label),
        chefOnly: true,
      ),
      ChefFoodSampleCreated() => _runWrite(
        emit,
        () => _repo.createFoodSample(
          sampleCode: event.sampleCode,
          mealDateKey: effectiveDate,
          mealType: event.mealType,
          dishName: event.dishName,
          dishCategory: event.dishCategory,
          sampleWeightGram: event.sampleWeightGram,
          sampleUnit: event.sampleUnit,
          storageTemperature: event.storageTemperature,
          storageFridge: event.storageFridge,
          notes: event.notes,
        ),
        PureL10n.pKitchMsgSampleCreated(event.dishName),
        chefOnly: true,
      ),
      ChefFoodSampleDisposed(:final sampleId, :final status, :final notes) => _runWrite(
        emit,
        () => _repo.disposeFoodSample(sampleId: sampleId, status: status, notes: notes),
        status == 'disposed_normal'
            ? PureL10n.pKitchMsgSampleDisposedNormal()
            : PureL10n.pKitchMsgSampleStatusUpdated(),
        chefOnly: true,
      ),
    };
  }

  Future<void> _onInventoryStockWrite(ChefInventoryStockWriteEvent event, Emitter<ChefSafetyInventoryState> emit) {
    final todayDate = SchoolTime.todayKey(_clock());
    return switch (event) {
      ChefIngredientCreated() => _runWrite(
        emit,
        () => _repo.createIngredient(
          name: event.name,
          category: event.category,
          unit: event.unit,
          minStockAlert: event.minStockAlert,
          description: event.description,
        ),
        PureL10n.pKitchMsgIngredientCreated(event.name),
        chefOnly: true,
      ),
      ChefInventoryImported() => _runWrite(
        emit,
        () => _repo.importInventory(
          ingredientId: event.ingredientId,
          quantity: event.quantity,
          unit: event.unit,
          costPerUnit: event.costPerUnit,
          expiryDateKey: event.expiryDateKey,
          supplierName: event.supplierName,
          storageLocation: event.storageLocation,
          supplierId: event.supplierId,
          batchNumber: event.batchNumber,
        ),
        PureL10n.pKitchMsgInventoryImported(),
        chefOnly: true,
      ),
      ChefInventoryExported() => _runWrite(
        emit,
        () => _repo.exportInventoryFefo(
          ingredientId: event.ingredientId,
          quantity: event.quantity,
          mealDateKey: todayDate,
          mealType: event.mealType,
          reason: event.reason,
        ),
        PureL10n.pKitchMsgInventoryExported(),
        chefOnly: true,
      ),
      ChefInventoryReturned() => _runWrite(
        emit,
        () => _repo.returnInventoryLot(
          lotId: event.lotId,
          quantity: event.quantity,
          sourceExportTransactionId: event.sourceExportTransactionId,
          reason: event.reason,
        ),
        PureL10n.pKitchMsgInventoryReturned(),
        chefOnly: true,
      ),
      ChefInventoryDisposed(:final lotId, :final reason) => _runWrite(
        emit,
        () => _repo.disposeInventoryLot(lotId: lotId, reason: reason),
        PureL10n.pKitchMsgLotDisposed(),
        chefOnly: true,
      ),
    };
  }

  Future<void> _onResourceRequestWrite(ChefResourceRequestWriteEvent event, Emitter<ChefSafetyInventoryState> emit) {
    return switch (event) {
      ChefKitchenRequestCreated() => _runWrite(
        emit,
        () => _repo.createKitchenRequest(
          requestCode: event.requestCode,
          requestType: event.requestType,
          title: event.title,
          items: event.items,
          priority: event.priority,
          neededByDateKey: event.neededByDateKey,
        ),
        PureL10n.pKitchMsgKitchenRequestSent(),
        chefOnly: true,
      ),
      ChefProcurementRequestCreated() => _runWrite(
        emit,
        () => _repo.createProcurementRequest(
          category: event.category,
          reason: event.reason,
          items: event.items,
          urgency: event.urgency,
        ),
        PureL10n.pKitchMsgProcurementSent(),
        chefOnly: true,
      ),
      ChefSupplierCreated() => _runWrite(
        emit,
        () => _repo.createSupplier(
          name: event.name,
          code: event.code,
          phone: event.phone,
          contactPerson: event.contactPerson,
          address: event.address,
          categories: event.categories,
          note: event.note,
        ),
        PureL10n.pKitchMsgSupplierCreated(event.name),
        chefOnly: true,
      ),
      ChefEquipmentCreated() => _runWrite(
        emit,
        () => _repo.createEquipment(
          name: event.name,
          code: event.code,
          category: event.category,
          condition: event.condition,
          location: event.location,
          notes: event.notes,
        ),
        PureL10n.pKitchMsgEquipmentCreated(event.name),
        chefOnly: true,
      ),
      ChefEquipmentMaintenanceLogged() => _runWrite(
        emit,
        () => _repo.logEquipmentMaintenance(
          equipmentId: event.equipmentId,
          description: event.description,
          cost: event.cost,
          technician: event.technician,
          notes: event.notes,
          newCondition: event.newCondition,
        ),
        PureL10n.pKitchMsgMaintenanceLogged(),
        chefOnly: true,
      ),
    };
  }
}

Cancellation _replaceCancel(Cancellation? prev) {
  prev?.cancel();
  return Cancellation();
}

typedef _SafetyInventoryBundle = ({
  Result<KitchenSafetyDayReport> safetyRes,
  Result<List<KitchenFoodSample>> samplesRes,
  Result<KitchenInventoryAlerts> alertsRes,
  Result<List<KitchenInventoryLot>> lotsRes,
  Result<List<KitchenInventoryTransaction>> txRes,
  Result<List<KitchenIngredient>> ingRes,
  Result<List<KitchenRequest>> reqRes,
  Result<List<ProcurementCatalogItem>> procItemsRes,
  Result<List<KitchenProcurementRequest>> procReqRes,
  Result<List<KitchenSupplier>> supRes,
  Result<List<KitchenEquipment>> eqRes,
});

Future<_SafetyInventoryBundle> _fetchSafetyInventoryBundle(
  KitchenOpsRepository repo,
  String dateKey,
  Cancellation c, {
  bool isKitchenHelper = false,
}) async {
  final safetyF = repo.getSafetyDay(dateKey: dateKey, cancellation: c);
  final samplesF = repo.getFoodSamples(cancellation: c);
  if (isKitchenHelper) {
    return (
      safetyRes: await safetyF,
      samplesRes: await samplesF,
      alertsRes: const Result.success(KitchenInventoryAlerts()),
      lotsRes: const Result.success(<KitchenInventoryLot>[]),
      txRes: const Result.success(<KitchenInventoryTransaction>[]),
      ingRes: const Result.success(<KitchenIngredient>[]),
      reqRes: const Result.success(<KitchenRequest>[]),
      procItemsRes: const Result.success(<ProcurementCatalogItem>[]),
      procReqRes: const Result.success(<KitchenProcurementRequest>[]),
      supRes: const Result.success(<KitchenSupplier>[]),
      eqRes: const Result.success(<KitchenEquipment>[]),
    );
  }
  final alertsF = repo.getInventoryAlerts(cancellation: c);
  final lotsF = repo.getInventory(cancellation: c);
  final txF = repo.getInventoryTransactions(cancellation: c);
  final ingF = repo.getIngredients(cancellation: c);
  final reqF = repo.getKitchenRequests(cancellation: c);
  final procItemsF = repo.getProcurementItems(cancellation: c);
  final procReqF = repo.getProcurementRequests(cancellation: c);
  final supF = repo.getSuppliers(cancellation: c);
  final eqF = repo.getEquipments(cancellation: c);
  return (
    safetyRes: await safetyF,
    samplesRes: await samplesF,
    alertsRes: await alertsF,
    lotsRes: await lotsF,
    txRes: await txF,
    ingRes: await ingF,
    reqRes: await reqF,
    procItemsRes: await procItemsF,
    procReqRes: await procReqF,
    supRes: await supF,
    eqRes: await eqF,
  );
}
