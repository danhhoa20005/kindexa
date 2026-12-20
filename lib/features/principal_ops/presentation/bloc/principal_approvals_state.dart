import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../domain/entities/principal_approval_entities.dart';
import '../../domain/entities/principal_operations_entities.dart';

/// Phân nhóm hàng đợi phê duyệt cho Hiệu trưởng.
enum PrincipalApprovalSegment { finance, hr, kitchen }

/// Phân nhóm hàng đợi phê duyệt cho Phó Hiệu trưởng (ẩn hoàn toàn Tài chính/Lương/Chi vận hành/Kỳ KT).
enum VicePrincipalApprovalSegment { menus, leaves, parents }

/// Trạng thái Trung tâm Phê duyệt Ban Giám hiệu.
class PrincipalApprovalsState extends Equatable {
  const PrincipalApprovalsState({
    this.status = LoadStatus.initial,
    this.isVicePrincipal = false,
    this.month = '',
    this.enabledModules = const {},
    this.moduleGateConfigured = false,
    this.principalSegment = PrincipalApprovalSegment.finance,
    this.vpSegment = VicePrincipalApprovalSegment.menus,
    this.payrolls = const [],
    this.operatingExpenses = const [],
    this.refunds = const [],
    this.accountingPeriod,
    this.staffLeaves = const [],
    this.timekeepingCorrections = const [],
    this.menus = const [],
    this.kitchenRequests = const [],
    this.procurementRequests = const [],
    this.studentLeaves = const [],
    this.parentFeedbacks = const [],
    this.profileChanges = const [],
    this.failure,
    this.partialFailure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.submitFailure,
    this.writeRecoveryFailure,
    this.feedbackMessage,
    this.actionTick = 0,
  });

  final LoadStatus status;
  final bool isVicePrincipal;
  final String month;
  final Set<String> enabledModules;
  final bool moduleGateConfigured;
  final PrincipalApprovalSegment principalSegment;
  final VicePrincipalApprovalSegment vpSegment;
  final List<PayrollApprovalItem> payrolls;
  final List<OperatingExpenseApprovalItem> operatingExpenses;
  final List<RefundApprovalItem> refunds;
  final AccountingPeriodInfo? accountingPeriod;
  final List<StaffLeaveApprovalItem> staffLeaves;
  final List<TimekeepingCorrectionItem> timekeepingCorrections;
  final List<WeeklyMenuApprovalItem> menus;
  final List<KitchenRequestApprovalItem> kitchenRequests;
  final List<ProcurementRequestApprovalItem> procurementRequests;
  final List<StudentLeaveItem> studentLeaves;
  final List<ParentFeedbackItem> parentFeedbacks;
  final List<ProfileChangeRequestItem> profileChanges;
  final Failure? failure;
  final Failure? partialFailure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;
  final Failure? submitFailure;
  final Failure? writeRecoveryFailure;
  final String? feedbackMessage;
  final int actionTick;

  /// Kiểm tra một phân hệ có đang được bật hay không (mặc định cho phép toàn bộ khi chưa cấu hình gate).
  bool isModuleEnabled(String moduleKey) => !moduleGateConfigured || enabledModules.contains(moduleKey);

  /// Danh sách phân mục phê duyệt hợp lệ của Hiệu trưởng theo các phân hệ trường đang bật (`HN9-010`).
  List<PrincipalApprovalSegment> get allowedPrincipalSegments => [
    if (isModuleEnabled(TenantModules.finance) || isModuleEnabled(TenantModules.hr)) PrincipalApprovalSegment.finance,
    if (isModuleEnabled(TenantModules.hr) || isModuleEnabled(TenantModules.timekeeping)) PrincipalApprovalSegment.hr,
    if (isModuleEnabled(TenantModules.nutrition) || isModuleEnabled(TenantModules.procurement))
      PrincipalApprovalSegment.kitchen,
  ];

  /// Danh sách phân mục phê duyệt hợp lệ của Phó Hiệu trưởng theo các phân hệ trường đang bật (`HN9-010`).
  List<VicePrincipalApprovalSegment> get allowedVpSegments => [
    if (isModuleEnabled(TenantModules.nutrition) || isModuleEnabled(TenantModules.procurement))
      VicePrincipalApprovalSegment.menus,
    if (isModuleEnabled(TenantModules.hr) || isModuleEnabled(TenantModules.attendance))
      VicePrincipalApprovalSegment.leaves,
    if (isModuleEnabled(TenantModules.students) ||
        isModuleEnabled(TenantModules.feedback) ||
        isModuleEnabled(TenantModules.pickups))
      VicePrincipalApprovalSegment.parents,
  ];

  /// Báo hiệu chức danh hiện tại không còn phân mục phê duyệt nào khả dụng trên trường này.
  bool get hasNoEnabledSegments => isVicePrincipal ? allowedVpSegments.isEmpty : allowedPrincipalSegments.isEmpty;

  PrincipalApprovalsState copyWith({
    LoadStatus? status,
    bool? isVicePrincipal,
    String? month,
    Set<String>? enabledModules,
    bool? moduleGateConfigured,
    PrincipalApprovalSegment? principalSegment,
    VicePrincipalApprovalSegment? vpSegment,
    List<PayrollApprovalItem>? payrolls,
    List<OperatingExpenseApprovalItem>? operatingExpenses,
    List<RefundApprovalItem>? refunds,
    AccountingPeriodInfo? accountingPeriod,
    bool clearAccountingPeriod = false,
    List<StaffLeaveApprovalItem>? staffLeaves,
    List<TimekeepingCorrectionItem>? timekeepingCorrections,
    List<WeeklyMenuApprovalItem>? menus,
    List<KitchenRequestApprovalItem>? kitchenRequests,
    List<ProcurementRequestApprovalItem>? procurementRequests,
    List<StudentLeaveItem>? studentLeaves,
    List<ParentFeedbackItem>? parentFeedbacks,
    List<ProfileChangeRequestItem>? profileChanges,
    Failure? failure,
    bool clearFailure = false,
    Failure? partialFailure,
    bool clearPartialFailure = false,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
    Failure? writeRecoveryFailure,
    bool clearWriteRecoveryFailure = false,
    String? feedbackMessage,
    int? actionTick,
  }) => PrincipalApprovalsState(
    status: status ?? this.status,
    isVicePrincipal: isVicePrincipal ?? this.isVicePrincipal,
    month: month ?? this.month,
    enabledModules: enabledModules ?? this.enabledModules,
    moduleGateConfigured: moduleGateConfigured ?? this.moduleGateConfigured,
    principalSegment: principalSegment ?? this.principalSegment,
    vpSegment: vpSegment ?? this.vpSegment,
    payrolls: payrolls ?? this.payrolls,
    operatingExpenses: operatingExpenses ?? this.operatingExpenses,
    refunds: refunds ?? this.refunds,
    accountingPeriod: clearAccountingPeriod ? null : (accountingPeriod ?? this.accountingPeriod),
    staffLeaves: staffLeaves ?? this.staffLeaves,
    timekeepingCorrections: timekeepingCorrections ?? this.timekeepingCorrections,
    menus: menus ?? this.menus,
    kitchenRequests: kitchenRequests ?? this.kitchenRequests,
    procurementRequests: procurementRequests ?? this.procurementRequests,
    studentLeaves: studentLeaves ?? this.studentLeaves,
    parentFeedbacks: parentFeedbacks ?? this.parentFeedbacks,
    profileChanges: profileChanges ?? this.profileChanges,
    failure: clearFailure ? null : (failure ?? this.failure),
    partialFailure: clearPartialFailure ? null : (partialFailure ?? this.partialFailure),
    lastUpdated: lastUpdated ?? this.lastUpdated,
    submitStatus: submitStatus ?? this.submitStatus,
    submitFailure: clearSubmitFailure ? null : (submitFailure ?? this.submitFailure),
    writeRecoveryFailure: clearWriteRecoveryFailure ? null : (writeRecoveryFailure ?? this.writeRecoveryFailure),
    feedbackMessage: feedbackMessage ?? this.feedbackMessage,
    actionTick: actionTick ?? this.actionTick,
  );

  @override
  List<Object?> get props => [
    status,
    isVicePrincipal,
    month,
    enabledModules,
    moduleGateConfigured,
    principalSegment,
    vpSegment,
    payrolls,
    operatingExpenses,
    refunds,
    accountingPeriod,
    staffLeaves,
    timekeepingCorrections,
    menus,
    kitchenRequests,
    procurementRequests,
    studentLeaves,
    parentFeedbacks,
    profileChanges,
    failure,
    partialFailure,
    lastUpdated,
    submitStatus,
    submitFailure,
    writeRecoveryFailure,
    feedbackMessage,
    actionTick,
  ];
}
