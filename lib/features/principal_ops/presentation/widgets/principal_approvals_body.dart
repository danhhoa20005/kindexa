import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../bloc/principal_approvals_bloc.dart';
import 'approval_action_dialogs.dart';
import 'approval_finance_section.dart';
import 'approval_hr_section.dart';
import 'approval_kitchen_section.dart';
import 'approval_vice_principal_section.dart';
import 'principal_approvals_recovery_and_filter.dart';

/// Nội dung từng phân mục của Trung tâm Phê duyệt (`PR02`) kèm lọc tìm kiếm & lọc danh mục con.
class PrincipalApprovalsBody extends StatelessWidget {
  const PrincipalApprovalsBody({
    super.key,
    required this.isVicePrincipal,
    required this.currentUserId,
    required this.currentEmployeeCode,
    required this.state,
    required this.busy,
    required this.query,
    required this.subFilter,
    required this.onClearSearch,
  });

  final bool isVicePrincipal;
  final String currentUserId;
  final String currentEmployeeCode;
  final PrincipalApprovalsState state;
  final bool busy;
  final String query;
  final String subFilter;
  final VoidCallback onClearSearch;

  Widget _emptySearch(BuildContext context) {
    final l10n = context.l10n;
    return AppFilterEmptyState(
      title: l10n.prinNoMatchingRecordsTitle,
      message: l10n.prinNoMatchingRecordsMsg,
      clearLabel: l10n.prinClearFilters,
      onClearFilter: onClearSearch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = query.trim().isNotEmpty;
    if (isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalApprovalSegment.menus => _buildVpMenus(context, hasQuery),
        VicePrincipalApprovalSegment.leaves => _buildVpLeaves(context, hasQuery),
        VicePrincipalApprovalSegment.parents => _buildVpParents(context, hasQuery),
      };
    }
    return switch (state.principalSegment) {
      PrincipalApprovalSegment.finance => _buildFinance(context, hasQuery),
      PrincipalApprovalSegment.hr => _buildHr(context, hasQuery),
      PrincipalApprovalSegment.kitchen => _buildKitchen(context, hasQuery),
    };
  }

  Widget _buildVpMenus(BuildContext context, bool hasQuery) {
    final menus = PrincipalApprovalsFilter.menus(state.menus, query);
    final pendingVpProc = state.procurementRequests.where((e) => e.status == 'pending').toList(growable: false);
    final procurements = PrincipalApprovalsFilter.procurements(pendingVpProc, query);
    if (hasQuery && menus.isEmpty && procurements.isEmpty) return _emptySearch(context);
    return ApprovalKitchenProcurementSection(
      currentUserId: currentUserId,
      busy: busy,
      menus: menus,
      procurementRequests: procurements,
      showRequests: procurements.isNotEmpty || state.procurementRequests.isNotEmpty,
      categoryFilter: subFilter,
      onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
      onReviewProcurementRequest: (item, ok) => ApprovalActionDialogs.reviewProcurementReq(context, item, ok),
    );
  }

  Widget _buildVpLeaves(BuildContext context, bool hasQuery) {
    final staffLeaves = PrincipalApprovalsFilter.staffLeaves(state.staffLeaves, query);
    final studentLeaves = PrincipalApprovalsFilter.studentLeaves(state.studentLeaves, query);
    if (hasQuery && staffLeaves.isEmpty && studentLeaves.isEmpty) return _emptySearch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subFilter == 'all' || subFilter == 'leave')
          ApprovalHrSection(
            currentUserId: currentUserId,
            busy: busy,
            staffLeaves: staffLeaves,
            corrections: const [],
            showCorrections: false,
            onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
          ),
        if (subFilter == 'all' || subFilter == 'student')
          StudentLeaveListSection(
            items: studentLeaves,
            busy: busy,
            onReview: (item, ok) => ApprovalActionDialogs.reviewVpStudentLeave(context, item, ok),
          ),
      ],
    );
  }

  Widget _buildVpParents(BuildContext context, bool hasQuery) {
    final feedbacks = PrincipalApprovalsFilter.parentFeedbacks(state.parentFeedbacks, query);
    final profiles = PrincipalApprovalsFilter.profileChanges(state.profileChanges, query);
    if (hasQuery && feedbacks.isEmpty && profiles.isEmpty) return _emptySearch(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (subFilter == 'all' || subFilter == 'feedback')
          ParentFeedbackListSection(
            items: feedbacks,
            busy: busy,
            onRespond: (item) => ApprovalActionDialogs.respondVpFeedback(context, item),
          ),
        if (subFilter == 'all' || subFilter == 'profile')
          ProfileChangeListSection(
            items: profiles,
            busy: busy,
            onReview: (item, ok) => ApprovalActionDialogs.reviewVpProfile(context, item, ok),
          ),
      ],
    );
  }

  Widget _buildFinance(BuildContext context, bool hasQuery) {
    final payrolls = PrincipalApprovalsFilter.payrolls(state.payrolls, query);
    final expenses = PrincipalApprovalsFilter.expenses(state.operatingExpenses, query);
    final refunds = PrincipalApprovalsFilter.refunds(state.refunds, query);
    if (hasQuery && payrolls.isEmpty && expenses.isEmpty && refunds.isEmpty) return _emptySearch(context);
    return ApprovalFinanceSection(
      month: state.month,
      currentUserId: currentUserId,
      currentEmployeeCode: currentEmployeeCode,
      busy: busy,
      payrolls: payrolls,
      operatingExpenses: expenses,
      refunds: refunds,
      periodInfo: state.accountingPeriod,
      categoryFilter: subFilter,
      onMonthChanged: (m) => context.read<PrincipalApprovalsBloc>().add(ApprovalsMonthChanged(m)),
      onTogglePeriod: (close) => ApprovalActionDialogs.togglePeriod(context, close),
      onConfirmPayroll: (item) => ApprovalActionDialogs.confirmPayroll(context, item),
      onReopenPayroll: (item) => ApprovalActionDialogs.reopenPayroll(context, item),
      onReviewExpense: (item, ok) => ApprovalActionDialogs.reviewExpense(context, item, ok),
      onReviewRefund: (item, ok) => ApprovalActionDialogs.reviewRefund(context, item, ok),
    );
  }

  Widget _buildHr(BuildContext context, bool hasQuery) {
    final leaves = PrincipalApprovalsFilter.staffLeaves(state.staffLeaves, query);
    final corrections = PrincipalApprovalsFilter.corrections(state.timekeepingCorrections, query);
    if (hasQuery && leaves.isEmpty && corrections.isEmpty) return _emptySearch(context);
    return ApprovalHrSection(
      currentUserId: currentUserId,
      busy: busy,
      staffLeaves: leaves,
      corrections: corrections,
      categoryFilter: subFilter,
      onReviewLeave: (item, ok) => ApprovalActionDialogs.reviewStaffLeave(context, item, ok),
      onReviewCorrection: (item, ok) => ApprovalActionDialogs.reviewCorrection(context, item, ok),
    );
  }

  Widget _buildKitchen(BuildContext context, bool hasQuery) {
    final menus = PrincipalApprovalsFilter.menus(state.menus, query);
    final kitchenReqs = PrincipalApprovalsFilter.kitchenRequests(state.kitchenRequests, query);
    final procurements = PrincipalApprovalsFilter.procurements(state.procurementRequests, query);
    if (hasQuery && menus.isEmpty && kitchenReqs.isEmpty && procurements.isEmpty) return _emptySearch(context);
    return ApprovalKitchenProcurementSection(
      currentUserId: currentUserId,
      busy: busy,
      menus: menus,
      kitchenRequests: kitchenReqs,
      procurementRequests: procurements,
      categoryFilter: subFilter,
      onReviewMenu: (item, ok) => ApprovalActionDialogs.reviewMenu(context, item, ok),
      onReviewKitchenRequest: (item, ok) => ApprovalActionDialogs.reviewKitchenReq(context, item, ok),
      onReviewProcurementRequest: (item, ok) => ApprovalActionDialogs.reviewProcurementReq(context, item, ok),
    );
  }
}
