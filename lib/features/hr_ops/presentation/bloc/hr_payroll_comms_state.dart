import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/hr_payroll_comms_entities.dart';
import 'hr_payroll_comms_event.dart';

/// Trạng thái bảng lương nháp, bảng công, thông báo nội bộ & kiểm toán HR (Tab 4 HR).
class HrPayrollCommsState extends Equatable {
  const HrPayrollCommsState({
    required this.month,
    this.segment = HrPayrollCommsSegment.payroll,
    this.status = LoadStatus.initial,
    this.submitStatus = SubmitStatus.idle,
    this.salaryRevealed = false,
    this.monthlyTimesheetReport,
    this.payrollReport,
    this.internalOverview,
    this.auditOptions = const [],
    this.selectedAuditCategory,
    this.auditPage,
    this.auditRows = const [],
    this.loadingMoreAudit = false,
    this.failure,
    this.partialFailure,
    this.actionFailure,
    this.actionMessage,
    this.lastUpdated,
  });

  final HrPayrollMonth month;
  final HrPayrollCommsSegment segment;
  final LoadStatus status;
  final SubmitStatus submitStatus;
  final bool salaryRevealed;
  final HrMonthlyTimesheetSummaryReport? monthlyTimesheetReport;
  final HrPayrollReport? payrollReport;
  final HrInternalOverview? internalOverview;
  final List<HrAuditCategoryOption> auditOptions;
  final String? selectedAuditCategory;
  final HrAuditPage? auditPage;
  final List<HrAuditEntry> auditRows;
  final bool loadingMoreAudit;
  final Failure? failure;
  final Failure? partialFailure;
  final Failure? actionFailure;
  final String? actionMessage;
  final DateTime? lastUpdated;

  bool get hasMoreAudit => auditPage?.hasMore ?? false;

  HrPayrollCommsState copyWith({
    HrPayrollMonth? month,
    HrPayrollCommsSegment? segment,
    LoadStatus? status,
    SubmitStatus? submitStatus,
    bool? salaryRevealed,
    HrMonthlyTimesheetSummaryReport? monthlyTimesheetReport,
    bool clearMonthlyTimesheetReport = false,
    HrPayrollReport? payrollReport,
    bool clearPayrollReport = false,
    HrInternalOverview? internalOverview,
    List<HrAuditCategoryOption>? auditOptions,
    String? selectedAuditCategory,
    bool clearAuditCategory = false,
    HrAuditPage? auditPage,
    bool clearAuditPage = false,
    List<HrAuditEntry>? auditRows,
    bool? loadingMoreAudit,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? actionMessage,
    bool clearActionMessage = false,
    DateTime? lastUpdated,
  }) => HrPayrollCommsState(
    month: month ?? this.month,
    segment: segment ?? this.segment,
    status: status ?? this.status,
    submitStatus: submitStatus ?? this.submitStatus,
    salaryRevealed: salaryRevealed ?? this.salaryRevealed,
    monthlyTimesheetReport: clearMonthlyTimesheetReport
        ? null
        : (monthlyTimesheetReport ?? this.monthlyTimesheetReport),
    payrollReport: clearPayrollReport ? null : (payrollReport ?? this.payrollReport),
    internalOverview: internalOverview ?? this.internalOverview,
    auditOptions: auditOptions ?? this.auditOptions,
    selectedAuditCategory: clearAuditCategory ? null : (selectedAuditCategory ?? this.selectedAuditCategory),
    auditPage: clearAuditPage ? null : (auditPage ?? this.auditPage),
    auditRows: auditRows ?? this.auditRows,
    loadingMoreAudit: loadingMoreAudit ?? this.loadingMoreAudit,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    actionFailure: clearActionFailure ? null : (actionFailure ?? this.actionFailure),
    actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
    lastUpdated: lastUpdated ?? this.lastUpdated,
  );

  @override
  List<Object?> get props => [
    month,
    segment,
    status,
    submitStatus,
    salaryRevealed,
    monthlyTimesheetReport,
    payrollReport,
    internalOverview,
    auditOptions,
    selectedAuditCategory,
    auditPage,
    auditRows,
    loadingMoreAudit,
    failure,
    partialFailure,
    actionFailure,
    actionMessage,
    lastUpdated,
  ];
}
