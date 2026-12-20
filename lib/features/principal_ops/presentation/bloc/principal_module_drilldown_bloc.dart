import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../../domain/entities/principal_report_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';
import '../../domain/repositories/principal_ops_repository.dart';
import 'principal_module_drilldown_state.dart';

export 'principal_module_drilldown_state.dart';

/// BLoC tải dữ liệu tra cứu chuyên sâu chỉ đọc cho các phân hệ (`PR08`–`PR11`, `PR13`).
class PrincipalModuleDrilldownBloc extends Bloc<PrincipalModuleDrilldownEvent, PrincipalModuleDrilldownState> {
  PrincipalModuleDrilldownBloc({
    required PrincipalOpsRepository opsRepository,
    required PrincipalDrilldownRepository drilldownRepository,
  }) : _opsRepo = opsRepository,
       _drilldownRepo = drilldownRepository,
       super(const PrincipalModuleDrilldownState()) {
    on<AttendanceOverviewLoaded>(_onAttendanceOverview, transformer: restartable());
    on<ClassAttendanceDetailLoaded>(_onClassAttendanceDetail, transformer: restartable());
    on<HrDrilldownLoaded>(_onHrDrilldown, transformer: restartable());
    on<FinanceDrilldownLoaded>(_onFinanceDrilldown, transformer: restartable());
    on<KitchenDrilldownLoaded>(_onKitchenDrilldown, transformer: restartable());
    on<SavedReportsLoaded>(_onSavedReports, transformer: restartable());
    on<SavedReportDetailLoaded>(_onSavedReportDetail, transformer: restartable());
  }

  final PrincipalOpsRepository _opsRepo;
  final PrincipalDrilldownRepository _drilldownRepo;

  Future<void> _onAttendanceOverview(AttendanceOverviewLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true, clearPartialFailure: true));
    final res = await _opsRepo.getExecutiveSummary(month: e.month);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (summary) => emit(
        state.copyWith(
          status: LoadStatus.success,
          executiveSummary: summary,
          date: summary.today,
          clearFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _onClassAttendanceDetail(
    ClassAttendanceDetailLoaded e,
    Emitter<PrincipalModuleDrilldownState> emit,
  ) async {
    emit(state.copyWith(detailStatus: LoadStatus.loading, clearClassAttendance: true, clearDetailFailure: true));
    final res = await _drilldownRepo.getClassAttendanceReport(classroomId: e.classroomId, date: e.date);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(detailStatus: LoadStatus.failure, detailFailure: f)),
      (report) =>
          emit(state.copyWith(detailStatus: LoadStatus.success, classAttendance: report, clearDetailFailure: true)),
    );
  }

  Future<void> _onHrDrilldown(HrDrilldownLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    final targetDate = (e.date != null && e.date!.isNotEmpty) ? e.date! : SchoolTime.todayKey();
    emit(state.copyWith(status: LoadStatus.loading, date: targetDate, clearFailure: true, clearPartialFailure: true));
    if (e.isVicePrincipal) {
      final staffingRes = await _drilldownRepo.getHrStaffingSnapshot(date: targetDate);
      if (emit.isDone) return;
      staffingRes.fold(
        (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
        (snapshot) => emit(
          state.copyWith(
            status: LoadStatus.success,
            hrStaffing: snapshot,
            clearPartialFailure: true,
            clearFailure: true,
            lastUpdated: DateTime.now(),
          ),
        ),
      );
      return;
    }
    final res = await Future.wait<Object?>([
      _drilldownRepo.getHrStaffingSnapshot(date: targetDate),
      _drilldownRepo.getDailyTimekeeping(date: targetDate),
    ]);
    if (emit.isDone) return;
    final staffingRes = res[0]! as Result<HrStaffingSnapshot>;
    final timeRes = res[1]! as Result<DailyTimekeepingSummary>;
    if (!staffingRes.isSuccess && !timeRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: staffingRes.failureOrNull ?? timeRes.failureOrNull));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        hrStaffing: staffingRes.valueOrNull,
        dailyTimekeeping: timeRes.valueOrNull,
        partialFailure: staffingRes.failureOrNull ?? timeRes.failureOrNull,
        clearPartialFailure: staffingRes.isSuccess && timeRes.isSuccess,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _onFinanceDrilldown(FinanceDrilldownLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    if (e.isVicePrincipal) {
      emit(
        state.copyWith(
          status: LoadStatus.failure,
          failure: ForbiddenFailure(message: PureL10n.pPrinVpNoFinanceAccess()),
        ),
      );
      return;
    }
    final month = e.month.isNotEmpty ? e.month : _currentMonth();
    final parts = month.split('-');
    final period = parts.length == 2 ? '${parts[1]}-${parts[0]}' : month;
    emit(state.copyWith(status: LoadStatus.loading, month: month, clearFailure: true, clearPartialFailure: true));
    final res = await Future.wait<Object?>([
      _opsRepo.getAccountingSummary(month),
      _drilldownRepo.getFinanceDebts(period: period),
    ]);
    if (emit.isDone) return;
    final accRes = res[0]! as Result<AccountingSummaryReport>;
    final debtsRes = res[1]! as Result<FinanceDebtsReport>;
    if (!accRes.isSuccess && !debtsRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: accRes.failureOrNull ?? debtsRes.failureOrNull));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.success,
        accountingSummary: accRes.valueOrNull,
        financeDebts: debtsRes.valueOrNull,
        partialFailure: accRes.failureOrNull ?? debtsRes.failureOrNull,
        clearPartialFailure: accRes.isSuccess && debtsRes.isSuccess,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _onKitchenDrilldown(KitchenDrilldownLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    final targetDate = (e.date != null && e.date!.isNotEmpty) ? e.date! : SchoolTime.todayKey();
    emit(state.copyWith(status: LoadStatus.loading, date: targetDate, clearFailure: true, clearPartialFailure: true));
    final res = await Future.wait<Object?>([
      _opsRepo.getDailyServings(targetDate),
      _drilldownRepo.getMealServingOperations(date: targetDate),
      _drilldownRepo.getKitchenReconciliation(date: targetDate),
      _drilldownRepo.getInventoryAlerts(),
    ]);
    if (emit.isDone) return;
    final dailyRes = res[0]! as Result<DailyServingsReport>;
    final opsRes = res[1]! as Result<List<MealServingOperationItem>>;
    final reconRes = res[2]! as Result<KitchenReconciliationReport>;
    final invRes = res[3]! as Result<InventoryAlertsReport>;
    if (!dailyRes.isSuccess && !opsRes.isSuccess && !reconRes.isSuccess && !invRes.isSuccess) {
      emit(state.copyWith(status: LoadStatus.failure, failure: dailyRes.failureOrNull ?? reconRes.failureOrNull));
      return;
    }
    final partial = dailyRes.failureOrNull ?? opsRes.failureOrNull ?? reconRes.failureOrNull ?? invRes.failureOrNull;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dailyServings: dailyRes.valueOrNull,
        servingOperations: opsRes.valueOrNull ?? const [],
        kitchenReconciliation: reconRes.valueOrNull,
        inventoryAlerts: invRes.valueOrNull,
        partialFailure: partial,
        clearPartialFailure: partial == null,
        clearFailure: true,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<void> _onSavedReports(SavedReportsLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    final res = await _drilldownRepo.getSavedReports(reportType: e.reportType);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (rows) => emit(
        state.copyWith(
          status: rows.isEmpty ? LoadStatus.empty : LoadStatus.success,
          savedReports: List.unmodifiable(rows),
          clearFailure: true,
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _onSavedReportDetail(SavedReportDetailLoaded e, Emitter<PrincipalModuleDrilldownState> emit) async {
    emit(state.copyWith(detailStatus: LoadStatus.loading, clearSavedReportDetail: true, clearDetailFailure: true));
    final res = await _drilldownRepo.getSavedReportDetail(e.reportId);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(detailStatus: LoadStatus.failure, detailFailure: f)),
      (detail) =>
          emit(state.copyWith(detailStatus: LoadStatus.success, savedReportDetail: detail, clearDetailFailure: true)),
    );
  }

  static String _currentMonth() {
    final now = SchoolTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }
}
