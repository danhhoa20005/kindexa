import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../../domain/entities/principal_report_entities.dart';

/// Sự kiện cho các sheet tra cứu chỉ đọc theo phân hệ (`PR08`, `PR09`, `PR10`, `PR11`, `PR13`).
sealed class PrincipalModuleDrilldownEvent extends Equatable {
  const PrincipalModuleDrilldownEvent();

  @override
  List<Object?> get props => [];
}

final class AttendanceOverviewLoaded extends PrincipalModuleDrilldownEvent {
  const AttendanceOverviewLoaded({this.month});

  final String? month;

  @override
  List<Object?> get props => [month];
}

final class ClassAttendanceDetailLoaded extends PrincipalModuleDrilldownEvent {
  const ClassAttendanceDetailLoaded({required this.classroomId, this.date});

  final String classroomId;
  final String? date;

  @override
  List<Object?> get props => [classroomId, date];
}

final class HrDrilldownLoaded extends PrincipalModuleDrilldownEvent {
  const HrDrilldownLoaded({this.date, this.isVicePrincipal = false});

  final String? date;
  final bool isVicePrincipal;

  @override
  List<Object?> get props => [date, isVicePrincipal];
}

final class FinanceDrilldownLoaded extends PrincipalModuleDrilldownEvent {
  const FinanceDrilldownLoaded({required this.month, required this.isVicePrincipal});

  final String month;
  final bool isVicePrincipal;

  @override
  List<Object?> get props => [month, isVicePrincipal];
}

final class KitchenDrilldownLoaded extends PrincipalModuleDrilldownEvent {
  const KitchenDrilldownLoaded({this.date});

  final String? date;

  @override
  List<Object?> get props => [date];
}

final class SavedReportsLoaded extends PrincipalModuleDrilldownEvent {
  const SavedReportsLoaded({this.reportType});

  final String? reportType;

  @override
  List<Object?> get props => [reportType];
}

final class SavedReportDetailLoaded extends PrincipalModuleDrilldownEvent {
  const SavedReportDetailLoaded(this.reportId);

  final String reportId;

  @override
  List<Object?> get props => [reportId];
}

/// Trạng thái chung cho các sheet tra cứu chuyên sâu chỉ đọc (`PR08`–`PR11`, `PR13`).
final class PrincipalModuleDrilldownState extends Equatable {
  const PrincipalModuleDrilldownState({
    this.status = LoadStatus.initial,
    this.detailStatus = LoadStatus.initial,
    this.month = '',
    this.date = '',
    this.executiveSummary,
    this.classAttendance,
    this.hrStaffing,
    this.dailyTimekeeping,
    this.accountingSummary,
    this.financeDebts,
    this.dailyServings,
    this.servingOperations = const [],
    this.kitchenReconciliation,
    this.inventoryAlerts,
    this.savedReports = const [],
    this.savedReportDetail,
    this.failure,
    this.detailFailure,
    this.partialFailure,
    this.lastUpdated,
  });

  final LoadStatus status;
  final LoadStatus detailStatus;
  final String month;
  final String date;
  final ExecutiveSummary? executiveSummary;
  final ClassAttendanceReport? classAttendance;
  final HrStaffingSnapshot? hrStaffing;
  final DailyTimekeepingSummary? dailyTimekeeping;
  final AccountingSummaryReport? accountingSummary;
  final FinanceDebtsReport? financeDebts;
  final DailyServingsReport? dailyServings;
  final List<MealServingOperationItem> servingOperations;
  final KitchenReconciliationReport? kitchenReconciliation;
  final InventoryAlertsReport? inventoryAlerts;
  final List<SavedReportSummary> savedReports;
  final SavedReportDetail? savedReportDetail;
  final Failure? failure;
  final Failure? detailFailure;
  final Failure? partialFailure;
  final DateTime? lastUpdated;

  PrincipalModuleDrilldownState copyWith({
    LoadStatus? status,
    LoadStatus? detailStatus,
    String? month,
    String? date,
    ExecutiveSummary? executiveSummary,
    ClassAttendanceReport? classAttendance,
    bool clearClassAttendance = false,
    HrStaffingSnapshot? hrStaffing,
    DailyTimekeepingSummary? dailyTimekeeping,
    AccountingSummaryReport? accountingSummary,
    FinanceDebtsReport? financeDebts,
    DailyServingsReport? dailyServings,
    List<MealServingOperationItem>? servingOperations,
    KitchenReconciliationReport? kitchenReconciliation,
    InventoryAlertsReport? inventoryAlerts,
    List<SavedReportSummary>? savedReports,
    SavedReportDetail? savedReportDetail,
    bool clearSavedReportDetail = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? detailFailure,
    bool clearDetailFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    DateTime? lastUpdated,
  }) => PrincipalModuleDrilldownState(
    status: status ?? this.status,
    detailStatus: detailStatus ?? this.detailStatus,
    month: month ?? this.month,
    date: date ?? this.date,
    executiveSummary: executiveSummary ?? this.executiveSummary,
    classAttendance: clearClassAttendance ? null : (classAttendance ?? this.classAttendance),
    hrStaffing: hrStaffing ?? this.hrStaffing,
    dailyTimekeeping: dailyTimekeeping ?? this.dailyTimekeeping,
    accountingSummary: accountingSummary ?? this.accountingSummary,
    financeDebts: financeDebts ?? this.financeDebts,
    dailyServings: dailyServings ?? this.dailyServings,
    servingOperations: servingOperations ?? this.servingOperations,
    kitchenReconciliation: kitchenReconciliation ?? this.kitchenReconciliation,
    inventoryAlerts: inventoryAlerts ?? this.inventoryAlerts,
    savedReports: savedReports ?? this.savedReports,
    savedReportDetail: clearSavedReportDetail ? null : (savedReportDetail ?? this.savedReportDetail),
    failure: clearFailure ? null : (failure ?? this.failure),
    detailFailure: clearDetailFailure ? null : (detailFailure ?? this.detailFailure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    detailStatus,
    month,
    date,
    executiveSummary,
    classAttendance,
    hrStaffing,
    dailyTimekeeping,
    accountingSummary,
    financeDebts,
    dailyServings,
    servingOperations,
    kitchenReconciliation,
    inventoryAlerts,
    savedReports,
    savedReportDetail,
    failure,
    detailFailure,
    partialFailure,
    lastUpdated,
  ];
}
