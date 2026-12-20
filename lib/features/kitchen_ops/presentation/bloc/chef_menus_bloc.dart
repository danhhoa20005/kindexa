import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_menus_event.dart';
part 'chef_menus_state.dart';

/// BLoC quản lý Thực đơn tuần theo lớp, cảnh báo dị ứng và Danh mục món ăn (`/chef/menus`).
class ChefMenusBloc extends Bloc<ChefMenusEvent, ChefMenusState> {
  ChefMenusBloc(this._repo, {bool isKitchenHelper = false})
    : _isKitchenHelper = isKitchenHelper,
      super(const ChefMenusState()) {
    on<ChefMenusStarted>(_onStarted, transformer: restartable());
    on<ChefMenusRefreshed>(_onRefreshed, transformer: restartable());
    on<ChefMenusClassroomSelected>(_onClassroomSelected, transformer: restartable());
    on<ChefMenuCreated>(_onMenuCreated, transformer: droppable());
    on<ChefMenuUpdated>(_onMenuUpdated, transformer: droppable());
    on<ChefMenuAllergiesChecked>(_onAllergiesChecked, transformer: droppable());
    on<ChefMenuCloned>(_onMenuCloned, transformer: droppable());
    on<ChefMenuSubmitted>(_onMenuSubmitted, transformer: droppable());
    on<ChefDishesFiltered>(_onDishesFiltered, transformer: restartable());
    on<ChefDishSaved>(_onDishSaved, transformer: droppable());
    on<ChefDishDeleted>(_onDishDeleted, transformer: droppable());
    on<ChefMenusFeedbackCleared>(
      (_, emit) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.idle,
          clearSubmitFailure: true,
          clearFeedback: true,
          hasCheckedAllergies: false,
          checkedWarnings: const [],
        ),
      ),
    );
  }

  final KitchenOpsRepository _repo;
  final bool _isKitchenHelper;
  int _loadGen = 0;
  int _classroomGen = 0;
  int _dishesGen = 0;
  Cancellation? _loadCancel;
  Cancellation? _classroomCancel;
  Cancellation? _dishesCancel;

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _classroomCancel?.cancel();
    _dishesCancel?.cancel();
    return super.close();
  }

  Future<void> _onStarted(ChefMenusStarted event, Emitter<ChefMenusState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true, clearDishesFailure: true));
    await _loadAll(emit, requestedClassroomId: state.selectedClassroomId);
  }

  Future<void> _onRefreshed(ChefMenusRefreshed event, Emitter<ChefMenusState> emit) async {
    emit(
      state.copyWith(
        status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading,
        clearFailure: true,
        clearDishesFailure: true,
      ),
    );
    await _loadAll(emit, requestedClassroomId: state.selectedClassroomId);
  }

  Future<void> _onClassroomSelected(ChefMenusClassroomSelected event, Emitter<ChefMenusState> emit) async {
    emit(
      state.copyWith(
        selectedClassroomId: event.classroomId,
        status: LoadStatus.refreshing,
        menus: const [],
        clearDietaryAlerts: true,
        failedAllergyClassroomIds: const [],
        failedAllergyClassroomNames: const [],
        hasCheckedAllergies: false,
        checkedWarnings: const [],
        clearFailure: true,
      ),
    );
    await _loadClassroomData(emit, event.classroomId);
  }

  Future<void> _loadAll(Emitter<ChefMenusState> emit, {String? requestedClassroomId}) async {
    final gen = ++_loadGen;
    _loadCancel?.cancel();
    _classroomCancel?.cancel();
    final c = _loadCancel = Cancellation();
    final (classesRes, dishesRes) = await (
      _repo.getKitchenClassrooms(cancellation: c),
      _isKitchenHelper
          ? Future.value(const Result.success(<KitchenDish>[]))
          : _repo.getDishes(
              search: state.dishSearch.isEmpty ? null : state.dishSearch,
              category: state.dishCategory,
              cancellation: c,
            ),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _loadGen) return;

    final classes = classesRes.valueOrNull;
    if (classes == null) {
      final f = classesRes.failureOrNull;
      if (f is CancelledFailure) return;
      emit(state.copyWith(status: LoadStatus.failure, failure: f ?? const UnknownFailure()));
      return;
    }

    final selectedId = (requestedClassroomId != null && classes.any((x) => x.id == requestedClassroomId))
        ? requestedClassroomId
        : (classes.isNotEmpty ? classes.first.id : null);
    final dishesFail = dishesRes.failureOrNull;
    final recordDishesFail = dishesFail != null && dishesFail is! CancelledFailure;

    final loadedDishes = dishesRes.valueOrNull;
    final nextCatalog = loadedDishes != null
        ? (state.dishSearch.trim().isEmpty && state.dishCategory == null
              ? loadedDishes
              : <String, KitchenDish>{
                  for (final d in state.catalogDishes) d.id: d,
                  for (final d in loadedDishes) d.id: d,
                }.values.toList(growable: false))
        : state.catalogDishes;

    emit(
      state.copyWith(
        classrooms: classes,
        selectedClassroomId: selectedId,
        dishes: loadedDishes ?? state.dishes,
        catalogDishes: nextCatalog,
        dishesFailure: recordDishesFail ? dishesFail : null,
        clearDishesFailure: !recordDishesFail,
      ),
    );

    if (selectedId == null) {
      emit(
        state.copyWith(
          status: LoadStatus.success,
          menus: const [],
          clearDietaryAlerts: true,
          failedAllergyClassroomIds: const [],
          failedAllergyClassroomNames: const [],
          lastUpdated: DateTime.now(),
        ),
      );
      return;
    }
    await _loadClassroomData(emit, selectedId);
  }

  Future<void> _loadClassroomData(Emitter<ChefMenusState> emit, String classroomId) async {
    final gen = ++_classroomGen;
    _classroomCancel?.cancel();
    final c = _classroomCancel = Cancellation();
    final (menusRes, alertsRes) = await (
      _repo.getMenus(classroomId: classroomId, cancellation: c),
      _repo.getClassroomDietaryAlerts(classroomId: classroomId, cancellation: c),
    ).wait;
    if (emit.isDone || c.isCancelled || gen != _classroomGen || state.selectedClassroomId != classroomId) return;
    final className = _classroomNameFor(state.classrooms, classroomId);
    final alerts = alertsRes.valueOrNull;
    final allergyFailed = alerts == null && alertsRes.failureOrNull is! CancelledFailure;

    menusRes.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, failure: f));
      },
      (menus) => emit(
        state.copyWith(
          status: LoadStatus.success,
          selectedClassroomId: classroomId,
          menus: menus,
          dietaryAlerts: alerts,
          clearDietaryAlerts: alerts == null,
          failedAllergyClassroomIds: allergyFailed ? List.unmodifiable([classroomId]) : const [],
          failedAllergyClassroomNames: allergyFailed ? List.unmodifiable([className]) : const [],
          lastUpdated: DateTime.now(),
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onDishesFiltered(ChefDishesFiltered event, Emitter<ChefMenusState> emit) async {
    final gen = ++_dishesGen;
    emit(
      state.copyWith(
        dishSearch: event.search,
        dishCategory: event.category,
        clearDishCategory: event.category == null,
        clearDishesFailure: true,
      ),
    );
    _dishesCancel?.cancel();
    final c = _dishesCancel = Cancellation();
    final res = await _repo.getDishes(
      search: event.search.trim().isEmpty ? null : event.search.trim(),
      category: event.category,
      cancellation: c,
    );
    if (emit.isDone || c.isCancelled || gen != _dishesGen) return;
    res.fold(
      (f) {
        if (f is CancelledFailure) return;
        emit(state.copyWith(dishesFailure: f));
      },
      (dishes) {
        final isUnfiltered = event.search.trim().isEmpty && event.category == null;
        final nextCatalog = isUnfiltered
            ? dishes
            : <String, KitchenDish>{
                for (final d in state.catalogDishes) d.id: d,
                for (final d in dishes) d.id: d,
              }.values.toList(growable: false);
        emit(
          state.copyWith(
            dishes: dishes,
            catalogDishes: nextCatalog,
            clearDishesFailure: true,
            lastUpdated: DateTime.now(),
          ),
        );
      },
    );
  }

  Future<void> _onAllergiesChecked(ChefMenuAllergiesChecked event, Emitter<ChefMenusState> emit) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await _repo.checkMenuAllergies(classroomId: event.classroomId, days: event.days);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)),
      (warnings) => emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          checkedWarnings: warnings,
          hasCheckedAllergies: true,
          feedbackMessage: warnings.isEmpty
              ? PureL10n.pKitchMsgMenuAllergySafe()
              : PureL10n.pKitchMsgMenuAllergyFound(warnings.length),
        ),
      ),
    );
  }

  Future<void> _runMenuWrite(
    Emitter<ChefMenusState> emit,
    Future<Result<Object?>> Function() action,
    String successMessage, {
    bool reloadDishes = false,
  }) async {
    if (state.submitStatus == SubmitStatus.submitting) return;
    if (_isKitchenHelper) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const ForbiddenFailure()));
      return;
    }
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true, clearFeedback: true));
    final res = await action();
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: f)), (
      value,
    ) async {
      final msg = value is String && value.isNotEmpty ? value : successMessage;
      emit(state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: msg));
      if (reloadDishes) {
        final dishesRes = await _repo.getDishes(
          search: state.dishSearch.isEmpty ? null : state.dishSearch,
          category: state.dishCategory,
        );
        if (emit.isDone) return;
        dishesRes.fold((_) {}, (dishes) => emit(state.copyWith(dishes: dishes)));
      }
      final classId = state.selectedClassroomId;
      if (classId != null) await _loadClassroomData(emit, classId);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onMenuCreated(ChefMenuCreated e, Emitter<ChefMenusState> emit) => _runMenuWrite(
    emit,
    () => _repo.createMenu(
      classroomId: e.classroomId,
      startDateKey: e.startDateKey,
      days: e.days,
      dietaryType: e.dietaryType,
      medicalNotes: e.medicalNotes,
      allergensExcluded: e.allergensExcluded,
    ),
    PureL10n.pKitchMsgMenuCreated(),
  );

  Future<void> _onMenuUpdated(ChefMenuUpdated e, Emitter<ChefMenusState> emit) => _runMenuWrite(
    emit,
    () => _repo.updateMenu(
      menuId: e.menuId,
      days: e.days,
      dietaryType: e.dietaryType,
      medicalNotes: e.medicalNotes,
      allergensExcluded: e.allergensExcluded,
    ),
    PureL10n.pKitchMsgMenuUpdated(),
  );

  Future<void> _onMenuCloned(ChefMenuCloned e, Emitter<ChefMenusState> emit) => _runMenuWrite(
    emit,
    () => _repo.cloneMenu(
      sourceMenuId: e.sourceMenuId,
      targetClassroomId: e.targetClassroomId,
      targetWeekNumber: e.targetWeekNumber,
      targetSchoolYear: e.targetSchoolYear,
      targetStartDateKey: e.targetStartDateKey,
      targetEndDateKey: e.targetEndDateKey,
    ),
    PureL10n.pKitchMsgMenuCloned(),
  );

  Future<void> _onMenuSubmitted(ChefMenuSubmitted e, Emitter<ChefMenusState> emit) =>
      _runMenuWrite(emit, () => _repo.submitMenu(menuId: e.menuId, note: e.note), PureL10n.pKitchMsgMenuSubmitted());

  Future<void> _onDishSaved(ChefDishSaved e, Emitter<ChefMenusState> emit) => _runMenuWrite(
    emit,
    () => e.dishId == null
        ? _repo.createDish(
            name: e.name,
            category: e.category,
            calories: e.calories,
            servingSizeGram: e.servingSizeGram,
            protein: e.protein,
            fat: e.fat,
            carbs: e.carbs,
            allergens: e.allergens,
            recipe: e.recipe,
          )
        : _repo.updateDish(
            dishId: e.dishId!,
            name: e.name,
            category: e.category,
            calories: e.calories,
            servingSizeGram: e.servingSizeGram,
            protein: e.protein,
            fat: e.fat,
            carbs: e.carbs,
            allergens: e.allergens,
            recipe: e.recipe,
          ),
    e.dishId == null ? PureL10n.pKitchMsgDishCreated() : PureL10n.pKitchMsgDishUpdated(),
    reloadDishes: true,
  );

  Future<void> _onDishDeleted(ChefDishDeleted e, Emitter<ChefMenusState> emit) => _runMenuWrite(
    emit,
    () => _repo.deleteDish(dishId: e.dishId),
    PureL10n.pKitchMsgDishDeleteProcessed(),
    reloadDishes: true,
  );
}

String _classroomNameFor(List<KitchenClassroomSummary> classrooms, String classroomId) {
  for (final cls in classrooms) {
    if (cls.id == classroomId) return cls.name;
  }
  return classroomId;
}
