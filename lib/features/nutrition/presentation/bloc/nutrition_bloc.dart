import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../students/domain/entities/student.dart' show StudentDetail;
import '../../../students/domain/usecases/student_usecases.dart' show GetStudentDetail;
import '../../domain/entities/nutrition_entities.dart';
import '../../domain/repositories/nutrition_repository.dart';
import '../../domain/usecases/nutrition_usecases.dart';

part 'nutrition_event.dart';
part 'nutrition_meal_serving_part.dart';
part 'nutrition_state.dart';

/// BLoC thực đơn tuần (dùng chung cho phụ huynh & giáo viên), cảnh báo dị ứng
/// và xác nhận nhận suất ăn trong ngày (giáo viên).
///
/// NOTE: Phụ huynh chỉ xem thực đơn ở trạng thái `published`, đồng thời tự nạp
/// dị ứng thực tế của bé đang chọn (`GetStudentDetail`) khi module `students` bật.
/// Giáo viên tải thêm `dietary-alerts`, `servings/operations` và `servings/daily` độc lập.
class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  NutritionBloc({
    required GetWeeklyMenus getWeeklyMenus,
    required GetClassroomDietaryAlerts getDietaryAlerts,
    GetMealServings? getMealServings,
    GetPlannedClassServings? getPlannedClassServings,
    ConfirmMealReceived? confirmMealReceived,
    NutritionRepository? repository,
    GetStudentDetail? getStudentDetail,
    bool Function(String module)? isModuleEnabled,
    DateTime Function()? clock,
  }) : _getWeeklyMenus = getWeeklyMenus,
       _getDietaryAlerts = getDietaryAlerts,
       _getMealServings = getMealServings,
       _getPlannedClassServings = getPlannedClassServings,
       _confirmMealReceived = confirmMealReceived,
       _repository = repository,
       _getStudentDetail = getStudentDetail,
       _isModuleEnabled = isModuleEnabled ?? _allEnabled,
       _clock = clock ?? DateTime.now,
       super(const NutritionState()) {
    on<NutritionRequested>(_onLoad, transformer: restartable());
    on<NutritionRefreshed>(_onRefresh, transformer: restartable());
    on<NutritionMenuSelected>(_onMenuSelected);
    on<NutritionServingDateSelected>(_onServingDateSelected, transformer: restartable());
    on<NutritionMealServingRefreshed>(_onMealServingRefreshed, transformer: restartable());
    on<NutritionMealReceiptSubmitted>(_onMealReceiptSubmitted, transformer: droppable());
    on<NutritionMealReceiptStatusCleared>(_onMealReceiptStatusCleared);
    on<NutritionMealCancellationsLoaded>(_onMealCancellationsLoaded, transformer: restartable());
    on<NutritionTeacherKitchenActionEvent>(_onTeacherKitchenAction, transformer: droppable());
  }

  static bool _allEnabled(String _) => true;

  final GetWeeklyMenus _getWeeklyMenus;
  final GetClassroomDietaryAlerts _getDietaryAlerts;
  final GetMealServings? _getMealServings;
  final GetPlannedClassServings? _getPlannedClassServings;
  final ConfirmMealReceived? _confirmMealReceived;
  final NutritionRepository? _repository;
  final GetStudentDetail? _getStudentDetail;
  final bool Function(String module) _isModuleEnabled;
  final DateTime Function() _clock;
  Cancellation? _activeCancellation;
  Cancellation? _servingCancellation;
  Cancellation? _cancellationsCancellation;
  int _generation = 0;

  Future<void> _onLoad(NutritionRequested event, Emitter<NutritionState> emit) {
    return _fetch(
      classroomId: event.classroomId,
      studentId: event.studentId,
      isTeacher: event.isTeacher,
      isRefresh: false,
      emit: emit,
    );
  }

  Future<void> _onRefresh(NutritionRefreshed event, Emitter<NutritionState> emit) {
    return _fetch(
      classroomId: event.classroomId,
      studentId: event.studentId,
      isTeacher: event.isTeacher,
      isRefresh: true,
      emit: emit,
    );
  }

  void _onMenuSelected(NutritionMenuSelected event, Emitter<NutritionState> emit) {
    if (!state.menus.any((m) => m.id == event.menuId)) return;
    emit(state.copyWith(selectedMenuId: event.menuId, clearFailure: true));
  }

  void _onMealReceiptStatusCleared(NutritionMealReceiptStatusCleared event, Emitter<NutritionState> emit) {
    if (state.hasUnknownWrite) return;
    emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true));
  }

  Future<void> _fetch({
    required String? classroomId,
    required String? studentId,
    required bool isTeacher,
    required bool isRefresh,
    required Emitter<NutritionState> emit,
  }) async {
    _activeCancellation?.cancel();
    _servingCancellation?.cancel();
    _cancellationsCancellation?.cancel();
    final cancellation = _activeCancellation = Cancellation();
    final generation = ++_generation;

    final sameScope = state.classroomId == classroomId && state.studentId == studentId && state.isTeacher == isTeacher;
    final hasContent =
        sameScope && (state.menus.isNotEmpty || state.dietaryAlerts != null || state.mealServing != null);
    final shouldFetchServing = isTeacher && classroomId != null && classroomId.isNotEmpty && _getMealServings != null;
    final hasParentStudent = !isTeacher && studentId != null && studentId.isNotEmpty;
    final canFetchStudentAllergies =
        hasParentStudent && _isModuleEnabled(TenantModules.students) && _getStudentDetail != null;
    final todayKey = SchoolTime.todayKey(_clock());
    final activeDateKey = (isRefresh && sameScope && state.servingDateKey != null) ? state.servingDateKey! : todayKey;
    final pendingUnknownFailure = (sameScope && state.hasUnknownWrite) ? state.submitFailure : null;
    final pendingUnknownKitchenFailure = (sameScope && state.hasUnknownKitchenAction)
        ? state.kitchenActionFailure
        : null;

    if (isRefresh && hasContent) {
      emit(
        state.copyWith(
          status: LoadStatus.refreshing,
          childAllergiesStatus: hasParentStudent ? LoadStatus.refreshing : state.childAllergiesStatus,
          clearChildAllergiesFailure: true,
          clearDailySummaryFailure: true,
          clearFailure: true,
        ),
      );
    } else {
      emit(
        NutritionState(
          status: LoadStatus.loading,
          classroomId: classroomId,
          studentId: studentId,
          isTeacher: isTeacher,
          childAllergiesStatus: hasParentStudent ? LoadStatus.loading : LoadStatus.initial,
          servingStatus: shouldFetchServing ? LoadStatus.loading : LoadStatus.initial,
          servingDateKey: shouldFetchServing ? activeDateKey : null,
          kitchenActionStatus: pendingUnknownKitchenFailure != null ? SubmitStatus.failure : SubmitStatus.idle,
          kitchenActionFailure: pendingUnknownKitchenFailure,
          submitStatus: pendingUnknownFailure != null ? SubmitStatus.failure : SubmitStatus.idle,
          submitFailure: pendingUnknownFailure,
        ),
      );
    }

    final trimmedClassId = classroomId?.trim();
    final menusFuture = (!isTeacher && (trimmedClassId == null || trimmedClassId.isEmpty))
        ? Future.value(const Result.success(<WeeklyMenu>[]))
        : _getWeeklyMenus(classroomId: trimmedClassId, cancellation: cancellation);
    final alertsFuture = (isTeacher && classroomId != null && classroomId.isNotEmpty)
        ? _getDietaryAlerts(classroomId, cancellation: cancellation)
        : null;
    final servingsFuture = shouldFetchServing
        ? _getMealServings(dateKey: activeDateKey, cancellation: cancellation)
        : null;
    final plannedFuture = (shouldFetchServing && _getPlannedClassServings != null)
        ? _getPlannedClassServings(classroomId: classroomId, dateKey: activeDateKey, cancellation: cancellation)
        : null;
    final Future<Result<StudentDetail>>? detailFuture = canFetchStudentAllergies
        ? _getStudentDetail(studentId, cancellation: cancellation)
        : null;

    final menusResult = await menusFuture;
    final alertsResult = alertsFuture == null ? null : await alertsFuture;
    final servingsResult = servingsFuture == null ? null : await servingsFuture;
    final plannedResult = plannedFuture == null ? null : await plannedFuture;
    final detailResult = detailFuture == null ? null : await detailFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation) return;

    final (alerts, alertsFailure) = _resolveAlertsResult(alertsResult);
    final (servingStatus, serving, servingFailure) = _resolveServingResult(
      servingsResult,
      classroomId: classroomId,
      preserveOnFailure: isRefresh && sameScope,
    );
    final (plannedServings, dailySummaryFailure) = _resolvePlannedResult(
      plannedResult,
      fallback: sameScope ? state.plannedServings : null,
    );
    final (childAllergies, childAllergiesStatus, childAllergiesFailure) = _resolveChildAllergies(
      detailResult,
      hasParentStudent: hasParentStudent,
      canFetchStudentAllergies: canFetchStudentAllergies,
      fallback: sameScope ? state.childAllergies : const [],
    );

    final resolvedUnknownWrite = shouldFetchServing && servingFailure == null && activeDateKey == todayKey;
    final preservedUnknownFailure = resolvedUnknownWrite ? null : pendingUnknownFailure;
    final preservedKitchenUnknown = resolvedUnknownWrite ? null : pendingUnknownKitchenFailure;

    menusResult.fold(
      (failure) => _emitMenusFailure(
        emit: emit,
        failure: failure,
        isRefresh: isRefresh,
        hasContent: hasContent,
        classroomId: classroomId,
        studentId: studentId,
        isTeacher: isTeacher,
        childAllergies: childAllergies,
        childAllergiesStatus: childAllergiesStatus,
        childAllergiesFailure: childAllergiesFailure,
        alerts: alerts,
        alertsFailure: alertsFailure,
        shouldFetchServing: shouldFetchServing,
        servingStatus: servingStatus,
        serving: serving,
        plannedServings: plannedServings,
        dailySummaryFailure: dailySummaryFailure,
        servingFailure: servingFailure,
        activeDateKey: activeDateKey,
        preservedUnknownFailure: preservedUnknownFailure,
        preservedKitchenUnknown: preservedKitchenUnknown,
      ),
      (allMenus) => _emitMenusSuccess(
        emit: emit,
        allMenus: allMenus,
        sameScope: sameScope,
        classroomId: classroomId,
        studentId: studentId,
        isTeacher: isTeacher,
        childAllergies: childAllergies,
        childAllergiesStatus: childAllergiesStatus,
        childAllergiesFailure: childAllergiesFailure,
        alerts: alerts,
        alertsFailure: alertsFailure,
        shouldFetchServing: shouldFetchServing,
        servingStatus: servingStatus,
        serving: serving,
        plannedServings: plannedServings,
        dailySummaryFailure: dailySummaryFailure,
        servingFailure: servingFailure,
        activeDateKey: activeDateKey,
        preservedUnknownFailure: preservedUnknownFailure,
        preservedKitchenUnknown: preservedKitchenUnknown,
      ),
    );
    if (isTeacher && trimmedClassId != null && trimmedClassId.isNotEmpty && _repository != null && !isClosed) {
      add(const NutritionMealCancellationsLoaded());
    }
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    _servingCancellation?.cancel();
    _cancellationsCancellation?.cancel();
    return super.close();
  }
}
