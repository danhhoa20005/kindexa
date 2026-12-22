import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../../domain/repositories/kitchen_ops_repository.dart';

part 'chef_daily_event.dart';
part 'chef_daily_state.dart';

typedef _ResolvedTodayMenu = (KitchenWeeklyMenu?, KitchenMenuDay?);
typedef _AllergyLoadResult = ({
  Map<String, ClassroomAllergySummary> loaded,
  List<String> failedIds,
  List<String> failedNames,
});

/// BLoC điều phối màn hình **Bếp hôm nay** (`/chef/home`).
///
/// Tải song song kế hoạch suất ăn, vận hành nấu/giao/nhận, đối soát cuối ngày
/// và cảnh báo dị ứng theo từng lớp (`GET /nutrition/classrooms/:id/dietary-alerts`).
/// Lỗi tải cảnh báo dị ứng của bất kỳ lớp nào đều được ghi nhận rõ, tuyệt đối
/// không âm thầm bỏ qua hay suy diễn là "không có dị ứng".
class ChefDailyBloc extends Bloc<ChefDailyEvent, ChefDailyState> {
  ChefDailyBloc(this._repo, {DateTime Function()? clock, bool isKitchenHelper = false})
    : _clock = clock ?? DateTime.now,
      _isKitchenHelper = isKitchenHelper,
      super(const ChefDailyState()) {
    on<ChefDailyLoaded>(_onLoaded, transformer: restartable());
    on<ChefDailyRefreshed>(_onRefreshed, transformer: droppable());
    on<ChefDailyAllergiesRetried>(_onAllergiesRetried, transformer: droppable());
    on<ChefDailyCookedRecorded>(_onCooked, transformer: droppable());
    on<ChefDailyDeliveredRecorded>(_onDelivered, transformer: droppable());
    on<ChefDailyReconciliationClosed>(_onCloseReconciliation, transformer: droppable());
    on<ChefDailyFeedbackCleared>(
      (_, emit) => emit(state.copyWith(submitStatus: SubmitStatus.idle, clearSubmitFailure: true, clearFeedback: true)),
    );
  }

  final KitchenOpsRepository _repo;
  final DateTime Function() _clock;
  final bool _isKitchenHelper;
  int _loadEpoch = 0;
  String? _unknownWriteOpKey;
  Cancellation? _loadCancel;
  Cancellation? _allergyCancel;

  Cancellation _resetLoadCancel() {
    _loadCancel?.cancel();
    _allergyCancel?.cancel();
    return _loadCancel = Cancellation();
  }

  @override
  Future<void> close() {
    _loadCancel?.cancel();
    _allergyCancel?.cancel();
    return super.close();
  }

  Future<void> _onLoaded(ChefDailyLoaded event, Emitter<ChefDailyState> emit) async {
    final targetDate = event.dateKey?.isNotEmpty == true ? event.dateKey! : SchoolTime.todayKey(_clock());
    final dateChanged = state.dateKey != targetDate;
    emit(
      state.copyWith(
        status: LoadStatus.loading,
        dateKey: targetDate,
        clearServingPlan: dateChanged,
        operationsByClass: dateChanged ? const {} : null,
        allergyByClass: dateChanged ? const {} : null,
        failedAllergyClassroomIds: dateChanged ? const [] : null,
        failedAllergyClassroomNames: dateChanged ? const [] : null,
        clearTodayMenu: dateChanged,
        clearOperationsFailure: true,
        clearReconciliation: dateChanged,
        clearWriteRecoveryFailure: dateChanged,
        clearFailure: true,
      ),
    );
    await _fetchAll(emit, targetDate, preserveOnError: !dateChanged);
  }

  Future<void> _onRefreshed(ChefDailyRefreshed event, Emitter<ChefDailyState> emit) async {
    final targetDate = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(status: state.status.hasContent ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true),
    );
    await _fetchAll(emit, targetDate, preserveOnError: true);
  }

  Future<void> _onAllergiesRetried(ChefDailyAllergiesRetried event, Emitter<ChefDailyState> emit) async {
    final plan = state.servingPlan;
    if (plan == null) {
      await _onRefreshed(const ChefDailyRefreshed(), emit);
      return;
    }
    final epoch = _loadEpoch;
    _allergyCancel?.cancel();
    final cancellation = _allergyCancel = Cancellation();
    final allergyResult = await _loadAllergyMap(plan, cancellation);
    if (emit.isDone || epoch != _loadEpoch || cancellation.isCancelled) return;
    emit(
      state.copyWith(
        allergyByClass: Map.unmodifiable(allergyResult.loaded),
        failedAllergyClassroomIds: List.unmodifiable(allergyResult.failedIds),
        failedAllergyClassroomNames: List.unmodifiable(allergyResult.failedNames),
        lastUpdated: _clock(),
      ),
    );
  }

  Future<void> _fetchAll(Emitter<ChefDailyState> emit, String dateKey, {bool preserveOnError = false}) async {
    final epoch = ++_loadEpoch;
    final cancellation = _resetLoadCancel();
    final (planRes, opsRes, recRes, menuPair) = await (
      _repo.getDailyServingPlan(dateKey: dateKey, cancellation: cancellation),
      _repo.getServingOperations(dateKey: dateKey, cancellation: cancellation),
      _repo.getReconciliation(dateKey: dateKey, cancellation: cancellation),
      _loadTodayMenuSafely(dateKey, cancellation),
    ).wait;
    if (emit.isDone || epoch != _loadEpoch || cancellation.isCancelled) return;

    final plan = planRes.valueOrNull;
    if (plan == null) {
      final primaryFailure = planRes.failureOrNull ?? opsRes.failureOrNull ?? recRes.failureOrNull;
      if (primaryFailure is CancelledFailure) return;
      emit(
        state.copyWith(
          status: state.servingPlan == null ? LoadStatus.failure : LoadStatus.success,
          failure: primaryFailure ?? UnknownFailure(message: PureL10n.pKitchErrLoadDaily()),
        ),
      );
      return;
    }

    final sameDate = preserveOnError && state.dateKey == dateKey;
    final opsFailure = opsRes.failureOrNull;
    final opsFailed = opsFailure != null && opsFailure is! CancelledFailure;
    final resolvedOps = opsRes.isSuccess
        ? {for (final op in opsRes.valueOrNull!) op.classroomId: op}
        : (sameDate ? state.operationsByClass : const <String, MealServingOperation>{});

    final recValue = recRes.valueOrNull;
    final keepPrevRec = !recRes.isSuccess && sameDate;

    final allergyResult = await _loadAllergyMap(plan, cancellation);
    if (emit.isDone || epoch != _loadEpoch || cancellation.isCancelled) return;

    final (activeMenu, todayMenuDay) = menuPair;
    if (!opsFailed && recRes.isSuccess) {
      _unknownWriteOpKey = null;
    }
    emit(
      state.copyWith(
        status: plan.classBreakdown.isEmpty ? LoadStatus.empty : LoadStatus.success,
        dateKey: dateKey,
        servingPlan: plan,
        operationsByClass: Map.unmodifiable(resolvedOps),
        operationsFailure: opsFailed ? opsFailure : null,
        clearOperationsFailure: !opsFailed,
        reconciliation: recRes.isSuccess ? recValue : (keepPrevRec ? state.reconciliation : null),
        clearReconciliation: recRes.isSuccess ? recValue == null : !keepPrevRec,
        allergyByClass: Map.unmodifiable(allergyResult.loaded),
        failedAllergyClassroomIds: List.unmodifiable(allergyResult.failedIds),
        failedAllergyClassroomNames: List.unmodifiable(allergyResult.failedNames),
        activeMenu: activeMenu,
        todayMenuDay: todayMenuDay,
        clearTodayMenu: todayMenuDay == null,
        lastUpdated: _clock(),
        clearFailure: true,
        clearWriteRecoveryFailure: !opsFailed && recRes.isSuccess,
      ),
    );
  }

  Future<_AllergyLoadResult> _loadAllergyMap(DailyServingPlan plan, Cancellation cancellation) async {
    if (plan.classBreakdown.isEmpty) {
      return (
        loaded: const <String, ClassroomAllergySummary>{},
        failedIds: const <String>[],
        failedNames: const <String>[],
      );
    }
    final results = await Future.wait(
      plan.classBreakdown.map(
        (cls) => _repo.getClassroomDietaryAlerts(classroomId: cls.classroomId, cancellation: cancellation),
      ),
    );
    final loaded = <String, ClassroomAllergySummary>{};
    final failedIds = <String>[];
    final failedNames = <String>[];
    for (var i = 0; i < plan.classBreakdown.length; i++) {
      final cls = plan.classBreakdown[i];
      final summary = results[i].valueOrNull;
      if (summary != null) {
        loaded[cls.classroomId] = summary;
      } else {
        failedIds.add(cls.classroomId);
        failedNames.add(cls.className);
      }
    }
    return (loaded: loaded, failedIds: failedIds, failedNames: failedNames);
  }

  /// Tải tóm tắt thực đơn cho ngày đang xem một cách không chặn (lỗi không làm hỏng kế hoạch suất ăn).
  Future<_ResolvedTodayMenu> _loadTodayMenuSafely(String dateKey, Cancellation cancellation) async {
    try {
      final res = await _repo.getMenus(cancellation: cancellation);
      final menus = res.valueOrNull;
      if (menus == null || menus.isEmpty) return (null, null);
      return _resolveMenuForDate(menus, dateKey);
    } on Object {
      return (null, null);
    }
  }

  void _emitMutationFailure(Emitter<ChefDailyState> emit, Failure f, String opKey) {
    final isRecovery = f is TimeoutFailure || f is NetworkFailure || f is MalformedResponseFailure;
    _unknownWriteOpKey = isRecovery ? opKey : null;
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.failure,
        submitFailure: f,
        writeRecoveryFailure: isRecovery ? f : null,
        clearWriteRecoveryFailure: !isRecovery,
      ),
    );
  }

  Future<void> _onCooked(ChefDailyCookedRecorded event, Emitter<ChefDailyState> emit) async {
    final opKey = 'cooked:${event.classroomId}';
    if (state.submitStatus == SubmitStatus.submitting ||
        (state.writeRecoveryFailure != null && _unknownWriteOpKey == opKey)) {
      return;
    }
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.recordCooked(
      classroomId: event.classroomId,
      dateKey: dateKey,
      count: event.count,
      note: event.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => _emitMutationFailure(emit, f, opKey), (_) async {
      _unknownWriteOpKey = null;
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pKitchMsgCookedRecorded(event.count),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey, preserveOnError: true);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onDelivered(ChefDailyDeliveredRecorded event, Emitter<ChefDailyState> emit) async {
    final opKey = 'delivered:${event.classroomId}';
    if (state.submitStatus == SubmitStatus.submitting ||
        (state.writeRecoveryFailure != null && _unknownWriteOpKey == opKey)) {
      return;
    }
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.recordDelivered(
      classroomId: event.classroomId,
      dateKey: dateKey,
      count: event.count,
      note: event.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => _emitMutationFailure(emit, f, opKey), (_) async {
      _unknownWriteOpKey = null;
      emit(
        state.copyWith(
          submitStatus: SubmitStatus.success,
          feedbackMessage: PureL10n.pKitchMsgDeliveredRecorded(event.count),
        ),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey, preserveOnError: true);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }

  Future<void> _onCloseReconciliation(ChefDailyReconciliationClosed event, Emitter<ChefDailyState> emit) async {
    final dateKey = state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(_clock());
    final opKey = 'close:$dateKey';
    if (state.submitStatus == SubmitStatus.submitting ||
        (state.writeRecoveryFailure != null && _unknownWriteOpKey == opKey)) {
      return;
    }
    if (_isKitchenHelper) {
      emit(state.copyWith(submitStatus: SubmitStatus.failure, submitFailure: const ForbiddenFailure()));
      return;
    }
    emit(
      state.copyWith(
        submitStatus: SubmitStatus.submitting,
        clearSubmitFailure: true,
        clearWriteRecoveryFailure: true,
        clearFeedback: true,
      ),
    );
    final res = await _repo.closeReconciliation(
      dateKey: dateKey,
      leftoverCookedCount: event.leftoverCookedCount,
      disposedCookedCount: event.disposedCookedCount,
      note: event.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => _emitMutationFailure(emit, f, opKey), (_) async {
      _unknownWriteOpKey = null;
      emit(
        state.copyWith(submitStatus: SubmitStatus.success, feedbackMessage: PureL10n.pKitchMsgReconciliationClosed()),
      );
      await _fetchAll(emit, state.dateKey.isNotEmpty ? state.dateKey : dateKey, preserveOnError: true);
      if (emit.isDone) return;
      emit(state.copyWith(submitStatus: SubmitStatus.idle));
    });
  }
}

_ResolvedTodayMenu _resolveMenuForDate(List<KitchenWeeklyMenu> menus, String dateKey) {
  final ordered = menus.where((m) => m.status != 'archived').toList()
    ..sort((a, b) => _menuStatusRank(a.status).compareTo(_menuStatusRank(b.status)));
  final exact = _matchExactDate(ordered, dateKey);
  if (exact.$2 != null) return exact;
  return _matchWeekdayInRange(ordered, dateKey);
}

int _menuStatusRank(String status) => switch (status) {
  'published' => 0,
  'pending_approval' => 1,
  'draft' => 2,
  _ => 3,
};

_ResolvedTodayMenu _matchExactDate(List<KitchenWeeklyMenu> menus, String dateKey) {
  for (final menu in menus) {
    for (final day in menu.days) {
      if (day.date != null && SchoolTime.dateKey(day.date!) == dateKey) return (menu, day);
    }
  }
  return (null, null);
}

_ResolvedTodayMenu _matchWeekdayInRange(List<KitchenWeeklyMenu> menus, String dateKey) {
  final weekdayKey = _weekdayKeyOf(SchoolTime.parseDateKey(dateKey));
  if (weekdayKey == null) return (null, null);
  for (final menu in menus) {
    if (!_isDateInMenuRange(menu, dateKey)) continue;
    for (final day in menu.days) {
      if (day.dayOfWeek.toLowerCase() == weekdayKey) return (menu, day);
    }
  }
  return (null, null);
}

bool _isDateInMenuRange(KitchenWeeklyMenu menu, String dateKey) {
  final start = menu.startDate;
  final end = menu.endDate;
  if (start == null || end == null) return false;
  return dateKey.compareTo(SchoolTime.dateKey(start)) >= 0 && dateKey.compareTo(SchoolTime.dateKey(end)) <= 0;
}

String? _weekdayKeyOf(DateTime? date) => switch (date?.weekday) {
  DateTime.monday => 'monday',
  DateTime.tuesday => 'tuesday',
  DateTime.wednesday => 'wednesday',
  DateTime.thursday => 'thursday',
  DateTime.friday => 'friday',
  DateTime.saturday => 'saturday',
  _ => null,
};
