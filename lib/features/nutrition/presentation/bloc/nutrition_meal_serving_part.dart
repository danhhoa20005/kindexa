part of 'nutrition_bloc.dart';

/// Phần xử lý giao/nhận suất ăn, chọn ngày suất ăn và chọn thực đơn của [NutritionBloc].
extension _NutritionServingHandlers on NutritionBloc {
  Future<void> _onServingDateSelected(NutritionServingDateSelected event, Emitter<NutritionState> emit) {
    final targetDateKey = event.dateKey.trim();
    if (targetDateKey.isEmpty) return Future.value();
    return _reloadServingsForDate(dateKey: targetDateKey, isDateSwitch: true, emit: emit);
  }

  Future<void> _onMealServingRefreshed(NutritionMealServingRefreshed event, Emitter<NutritionState> emit) {
    final targetDateKey = event.dateKey?.trim().isNotEmpty == true
        ? event.dateKey!.trim()
        : (state.servingDateKey ?? SchoolTime.todayKey(_clock()));
    return _reloadServingsForDate(dateKey: targetDateKey, isDateSwitch: false, emit: emit);
  }

  Future<void> _reloadServingsForDate({
    required String dateKey,
    required bool isDateSwitch,
    required Emitter<NutritionState> emit,
  }) async {
    final classroomId = state.classroomId;
    if (!state.isTeacher || classroomId == null || classroomId.isEmpty || _getMealServings == null) return;

    _servingCancellation?.cancel();
    final cancellation = _servingCancellation = Cancellation();
    final generation = _generation;
    final hasExisting = !isDateSwitch && state.mealServing != null;

    emit(
      state.copyWith(
        servingStatus: hasExisting ? LoadStatus.refreshing : LoadStatus.loading,
        servingDateKey: dateKey,
        clearMealServing: isDateSwitch,
        clearPlannedServings: isDateSwitch,
        clearDailySummaryFailure: true,
        clearServingFailure: true,
      ),
    );

    final servingsFuture = _getMealServings(dateKey: dateKey, cancellation: cancellation);
    final plannedFuture = _getPlannedClassServings?.call(
      classroomId: classroomId,
      dateKey: dateKey,
      cancellation: cancellation,
    );

    final result = await servingsFuture;
    final plannedResult = plannedFuture == null ? null : await plannedFuture;
    if (emit.isDone || cancellation.isCancelled || generation != _generation || state.classroomId != classroomId) {
      return;
    }

    final (planned, dailyFailure) = _resolvePlannedResult(
      plannedResult,
      fallback: isDateSwitch ? null : state.plannedServings,
    );

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(
          state.copyWith(
            servingStatus: hasExisting ? LoadStatus.success : LoadStatus.failure,
            servingFailure: failure,
            plannedServings: planned,
            clearPlannedServings: planned == null,
            dailySummaryFailure: dailyFailure,
            clearDailySummaryFailure: dailyFailure == null,
            servingDateKey: dateKey,
          ),
        );
      },
      (records) {
        final serving = records.where((r) => r.classroomId == classroomId).firstOrNull;
        final clearUnknownWrite = state.hasUnknownWrite && dateKey == SchoolTime.todayKey(_clock());
        emit(
          state.copyWith(
            servingStatus: serving == null ? LoadStatus.empty : LoadStatus.success,
            mealServing: serving,
            clearMealServing: serving == null,
            plannedServings: planned,
            clearPlannedServings: planned == null,
            dailySummaryFailure: dailyFailure,
            clearDailySummaryFailure: dailyFailure == null,
            clearServingFailure: true,
            servingDateKey: dateKey,
            submitStatus: clearUnknownWrite ? SubmitStatus.idle : null,
            clearSubmitFailure: clearUnknownWrite,
          ),
        );
      },
    );
  }

  Future<void> _onMealReceiptSubmitted(NutritionMealReceiptSubmitted event, Emitter<NutritionState> emit) async {
    if (state.hasUnknownWrite || state.submitStatus == SubmitStatus.submitting) return;
    final classroomId = state.classroomId;
    final serving = state.mealServing;
    if (!state.isTeacher || classroomId == null || classroomId.isEmpty || serving == null) return;
    if (_confirmMealReceived == null) return;

    final todayKey = SchoolTime.todayKey(_clock());
    final selectedDateKey = state.selectedServingDateKey ?? todayKey;
    final delivered = serving.deliveredCount;
    final trimmedNote = event.note.trim();

    if (selectedDateKey != todayKey ||
        serving.dateKey != todayKey ||
        !serving.canConfirmReceived ||
        delivered == null ||
        event.count < 0 ||
        event.count > delivered ||
        (event.count != delivered && trimmedNote.isEmpty) ||
        trimmedNote.length > MealServingRecord.noteMaxLength) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const ValidationFailure()));
      return;
    }

    final generation = _generation;
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearSubmitFailure: true));

    // SECURITY/UX: Không optimistic update — chỉ cập nhật khi server trả 200 rồi tải lại từ server.
    final result = await _confirmMealReceived(
      classroomId: classroomId,
      dateKey: todayKey,
      count: event.count,
      note: trimmedNote,
    );
    if (emit.isDone || isClosed || generation != _generation || state.classroomId != classroomId) return;

    MealServingRecord? confirmed;
    result.fold(
      (failure) => emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: failure)),
      (record) => confirmed = record,
    );
    if (confirmed == null) return;

    emit(
      state.copyWith(
        mealServing: confirmed,
        servingStatus: LoadStatus.success,
        clearServingFailure: true,
        submitStatus: SubmitStatus.success,
        clearSubmitFailure: true,
      ),
    );

    await _reloadConfirmedServing(classroomId: classroomId, todayKey: todayKey, generation: generation, emit: emit);
  }

  Future<void> _reloadConfirmedServing({
    required String classroomId,
    required String todayKey,
    required int generation,
    required Emitter<NutritionState> emit,
  }) async {
    if (isClosed || _getMealServings == null) return;
    _servingCancellation?.cancel();
    final reloadCancellation = _servingCancellation = Cancellation();
    final reload = await _getMealServings(dateKey: todayKey, cancellation: reloadCancellation);
    if (emit.isDone ||
        isClosed ||
        reloadCancellation.isCancelled ||
        generation != _generation ||
        state.classroomId != classroomId) {
      return;
    }
    reload.fold((_) {}, (records) {
      final fresh = records.where((r) => r.classroomId == classroomId).firstOrNull;
      if (fresh != null) {
        emit(
          state.copyWith(
            mealServing: fresh,
            servingStatus: LoadStatus.success,
            clearServingFailure: true,
            servingDateKey: todayKey,
          ),
        );
      }
    });
  }

  Future<void> _onMealCancellationsLoaded(NutritionMealCancellationsLoaded event, Emitter<NutritionState> emit) async {
    final repo = _repository;
    final classroomId = state.classroomId;
    if (repo == null || !state.isTeacher || classroomId == null || classroomId.isEmpty) return;
    _cancellationsCancellation?.cancel();
    final cancel = _cancellationsCancellation = Cancellation();
    final generation = _generation;
    final todayKey = SchoolTime.todayKey(_clock());
    final res = await repo.getMealCancellations(classroomId: classroomId, startDateKey: todayKey, cancellation: cancel);
    if (emit.isDone ||
        isClosed ||
        cancel.isCancelled ||
        generation != _generation ||
        state.classroomId != classroomId) {
      return;
    }
    res.fold(
      (_) {},
      (list) => emit(
        state.copyWith(
          mealCancellations: list,
          kitchenActionStatus: state.hasUnknownKitchenAction ? SubmitStatus.idle : null,
          clearKitchenActionFailure: state.hasUnknownKitchenAction,
        ),
      ),
    );
  }

  Future<void> _onTeacherKitchenAction(NutritionTeacherKitchenActionEvent event, Emitter<NutritionState> emit) async {
    final repo = _repository;
    final classroomId = state.classroomId;
    if (repo == null || !state.isTeacher || classroomId == null || classroomId.isEmpty) return;
    if (state.kitchenActionStatus == SubmitStatus.submitting || state.hasUnknownKitchenAction) return;

    final generation = _generation;
    final todayKey = SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        kitchenActionStatus: SubmitStatus.submitting,
        clearKitchenActionFailure: true,
        clearKitchenActionMessage: true,
      ),
    );

    final Result<String?> res = await switch (event) {
      NutritionMorningReportConfirmed() => repo.confirmMorningMealReport(
        classroomId: classroomId,
        dateKey: state.selectedServingDateKey ?? todayKey,
      ),
      NutritionMealCancellationCreated(:final params) => repo.createMealCancellation(params),
      NutritionMealCancellationRevoked(:final cancellationId) => repo.revokeMealCancellation(cancellationId),
    };
    if (emit.isDone || isClosed || generation != _generation || state.classroomId != classroomId) return;

    res.fold(
      (failure) => emit(state.copyWith(kitchenActionStatus: SubmitStatus.failure, kitchenActionFailure: failure)),
      (msg) {
        emit(
          state.copyWith(
            kitchenActionStatus: SubmitStatus.success,
            kitchenActionMessage: msg,
            clearKitchenActionFailure: true,
          ),
        );
        if (!isClosed) {
          add(NutritionMealServingRefreshed(dateKey: state.selectedServingDateKey));
          add(const NutritionMealCancellationsLoaded());
        }
      },
    );
  }

  (ClassroomDietaryAlerts?, Failure?) _resolveAlertsResult(Result<ClassroomDietaryAlerts>? alertsResult) {
    if (alertsResult == null) return (null, null);
    ClassroomDietaryAlerts? alerts;
    Failure? failure;
    alertsResult.fold((f) {
      if (f is! CancelledFailure) failure = f;
    }, (data) => alerts = data);
    return (alerts, failure);
  }

  (LoadStatus, MealServingRecord?, Failure?) _resolveServingResult(
    Result<List<MealServingRecord>>? servingsResult, {
    required String? classroomId,
    required bool preserveOnFailure,
  }) {
    if (servingsResult == null) return (LoadStatus.initial, null, null);
    var servingStatus = LoadStatus.initial;
    MealServingRecord? serving;
    Failure? servingFailure;
    servingsResult.fold(
      (f) {
        if (f is CancelledFailure) return;
        servingFailure = f;
        if (preserveOnFailure && state.mealServing != null) {
          serving = state.mealServing;
          servingStatus = LoadStatus.success;
        } else {
          servingStatus = LoadStatus.failure;
        }
      },
      (records) {
        serving = records.where((r) => r.classroomId == classroomId).firstOrNull;
        servingStatus = serving == null ? LoadStatus.empty : LoadStatus.success;
      },
    );
    return (servingStatus, serving, servingFailure);
  }

  (int?, Failure?) _resolvePlannedResult(Result<int?>? plannedResult, {required int? fallback}) {
    if (plannedResult == null) return (fallback, null);
    int? count = fallback;
    Failure? failure;
    plannedResult.fold((f) {
      if (f is! CancelledFailure) failure = f;
    }, (value) => count = value);
    return (count, failure);
  }

  (List<StudentAllergyItem>, LoadStatus, Failure?) _resolveChildAllergies(
    Result<StudentDetail>? detailResult, {
    required bool hasParentStudent,
    required bool canFetchStudentAllergies,
    required List<StudentAllergyItem> fallback,
  }) {
    if (!hasParentStudent) return (const [], LoadStatus.initial, null);
    if (!canFetchStudentAllergies) {
      return (fallback, LoadStatus.failure, const ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN'));
    }
    if (detailResult == null) {
      return (fallback, LoadStatus.failure, const ForbiddenFailure(code: 'MODULE_DISABLED_BY_SUPERADMIN'));
    }
    var items = fallback;
    var status = LoadStatus.success;
    Failure? failure;
    detailResult.fold((f) {
      if (f is! CancelledFailure) {
        status = LoadStatus.failure;
        failure = f;
      }
    }, (detail) => items = detail.resolvedAllergyItems);
    return (items, status, failure);
  }

  void _emitMenusFailure({
    required Emitter<NutritionState> emit,
    required Failure failure,
    required bool isRefresh,
    required bool hasContent,
    required String? classroomId,
    required String? studentId,
    required bool isTeacher,
    required List<StudentAllergyItem> childAllergies,
    required LoadStatus childAllergiesStatus,
    required Failure? childAllergiesFailure,
    required ClassroomDietaryAlerts? alerts,
    required Failure? alertsFailure,
    required bool shouldFetchServing,
    required LoadStatus servingStatus,
    required MealServingRecord? serving,
    required int? plannedServings,
    required Failure? dailySummaryFailure,
    required Failure? servingFailure,
    required String activeDateKey,
    Failure? preservedUnknownFailure,
    Failure? preservedKitchenUnknown,
  }) {
    if (failure is CancelledFailure) return;
    if (isRefresh && hasContent) {
      final clearUnknown = state.hasUnknownWrite && preservedUnknownFailure == null;
      final clearKitchenUnknown = state.hasUnknownKitchenAction && preservedKitchenUnknown == null;
      emit(
        state.copyWith(
          status: LoadStatus.success,
          failure: failure,
          childAllergies: childAllergies,
          childAllergiesStatus: childAllergiesStatus,
          childAllergiesFailure: childAllergiesFailure,
          clearChildAllergiesFailure: childAllergiesFailure == null,
          dietaryAlerts: alerts ?? state.dietaryAlerts,
          dietaryAlertsFailure: alertsFailure,
          clearDietaryAlertsFailure: alertsFailure == null,
          servingStatus: shouldFetchServing ? servingStatus : state.servingStatus,
          mealServing: shouldFetchServing ? serving : state.mealServing,
          clearMealServing: shouldFetchServing && serving == null,
          plannedServings: shouldFetchServing ? plannedServings : state.plannedServings,
          clearPlannedServings: shouldFetchServing && plannedServings == null,
          dailySummaryFailure: shouldFetchServing ? dailySummaryFailure : state.dailySummaryFailure,
          clearDailySummaryFailure: shouldFetchServing && dailySummaryFailure == null,
          servingFailure: shouldFetchServing ? servingFailure : state.servingFailure,
          clearServingFailure: shouldFetchServing && servingFailure == null,
          servingDateKey: shouldFetchServing ? activeDateKey : state.servingDateKey,
          kitchenActionStatus: clearKitchenUnknown ? SubmitStatus.idle : null,
          clearKitchenActionFailure: clearKitchenUnknown,
          submitStatus: clearUnknown ? SubmitStatus.idle : null,
          clearSubmitFailure: clearUnknown,
        ),
      );
      return;
    }
    emit(
      NutritionState(
        status: LoadStatus.failure,
        classroomId: classroomId,
        studentId: studentId,
        isTeacher: isTeacher,
        childAllergies: childAllergies,
        childAllergiesStatus: childAllergiesStatus,
        childAllergiesFailure: childAllergiesFailure,
        dietaryAlerts: alerts,
        dietaryAlertsFailure: alertsFailure,
        servingStatus: servingStatus,
        mealServing: serving,
        plannedServings: plannedServings,
        dailySummaryFailure: dailySummaryFailure,
        servingFailure: servingFailure,
        servingDateKey: shouldFetchServing ? activeDateKey : null,
        mealCancellations: state.classroomId == classroomId ? state.mealCancellations : const [],
        kitchenActionStatus: preservedKitchenUnknown != null ? SubmitStatus.failure : SubmitStatus.idle,
        kitchenActionFailure: preservedKitchenUnknown,
        submitStatus: preservedUnknownFailure != null ? SubmitStatus.failure : SubmitStatus.idle,
        submitFailure: preservedUnknownFailure,
        failure: failure,
      ),
    );
  }

  void _emitMenusSuccess({
    required Emitter<NutritionState> emit,
    required List<WeeklyMenu> allMenus,
    required bool sameScope,
    required String? classroomId,
    required String? studentId,
    required bool isTeacher,
    required List<StudentAllergyItem> childAllergies,
    required LoadStatus childAllergiesStatus,
    required Failure? childAllergiesFailure,
    required ClassroomDietaryAlerts? alerts,
    required Failure? alertsFailure,
    required bool shouldFetchServing,
    required LoadStatus servingStatus,
    required MealServingRecord? serving,
    required int? plannedServings,
    required Failure? dailySummaryFailure,
    required Failure? servingFailure,
    required String activeDateKey,
    Failure? preservedUnknownFailure,
    Failure? preservedKitchenUnknown,
  }) {
    final filtered = _filterMenus(allMenus, classroomId: classroomId, isTeacher: isTeacher);
    if (filtered.isEmpty) {
      emit(
        NutritionState(
          status: LoadStatus.empty,
          classroomId: classroomId,
          studentId: studentId,
          isTeacher: isTeacher,
          menus: const [],
          childAllergies: childAllergies,
          childAllergiesStatus: childAllergiesStatus,
          childAllergiesFailure: childAllergiesFailure,
          dietaryAlerts: alerts,
          dietaryAlertsFailure: alertsFailure,
          servingStatus: servingStatus,
          mealServing: serving,
          plannedServings: plannedServings,
          dailySummaryFailure: dailySummaryFailure,
          servingFailure: servingFailure,
          servingDateKey: shouldFetchServing ? activeDateKey : null,
          mealCancellations: sameScope ? state.mealCancellations : const [],
          kitchenActionStatus: preservedKitchenUnknown != null ? SubmitStatus.failure : SubmitStatus.idle,
          kitchenActionFailure: preservedKitchenUnknown,
          submitStatus: preservedUnknownFailure != null ? SubmitStatus.failure : SubmitStatus.idle,
          submitFailure: preservedUnknownFailure,
          lastUpdated: _clock(),
        ),
      );
      return;
    }
    final selectedId = _pickInitialMenuId(filtered, previousId: sameScope ? state.selectedMenuId : null);
    emit(
      NutritionState(
        status: LoadStatus.success,
        classroomId: classroomId,
        studentId: studentId,
        isTeacher: isTeacher,
        menus: filtered,
        selectedMenuId: selectedId,
        childAllergies: childAllergies,
        childAllergiesStatus: childAllergiesStatus,
        childAllergiesFailure: childAllergiesFailure,
        dietaryAlerts: alerts,
        dietaryAlertsFailure: alertsFailure,
        servingStatus: servingStatus,
        mealServing: serving,
        plannedServings: plannedServings,
        dailySummaryFailure: dailySummaryFailure,
        servingFailure: servingFailure,
        servingDateKey: shouldFetchServing ? activeDateKey : null,
        mealCancellations: sameScope ? state.mealCancellations : const [],
        kitchenActionStatus: preservedKitchenUnknown != null ? SubmitStatus.failure : SubmitStatus.idle,
        kitchenActionFailure: preservedKitchenUnknown,
        submitStatus: preservedUnknownFailure != null ? SubmitStatus.failure : SubmitStatus.idle,
        submitFailure: preservedUnknownFailure,
        lastUpdated: _clock(),
      ),
    );
  }

  List<WeeklyMenu> _filterMenus(List<WeeklyMenu> allMenus, {required String? classroomId, required bool isTeacher}) {
    final visible = isTeacher ? allMenus : allMenus.where((m) => m.isPublished).toList(growable: false);
    if (classroomId == null || classroomId.isEmpty) return visible;
    final matched = visible.where((m) => m.classroomId == classroomId).toList(growable: false);
    return matched;
  }

  String _pickInitialMenuId(List<WeeklyMenu> menus, {String? previousId}) {
    if (previousId != null && menus.any((m) => m.id == previousId)) return previousId;
    final today = SchoolTime.now(_clock());
    final todayDay = DateTime(today.year, today.month, today.day);
    for (final menu in menus) {
      final start = menu.startDate;
      final end = menu.endDate;
      if (start == null || end == null) continue;
      final s = SchoolTime.toSchool(start);
      final e = SchoolTime.toSchool(end);
      final startDay = DateTime(s.year, s.month, s.day);
      final endDay = DateTime(e.year, e.month, e.day);
      if (!todayDay.isBefore(startDay) && !todayDay.isAfter(endDay)) return menu.id;
    }
    return menus.first.id;
  }
}
