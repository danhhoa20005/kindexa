import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_approval_card.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/principal_approval_entities.dart';
import 'approval_finance_cards.dart';
import 'principal_approval_card_wrapper.dart';
import 'principal_approval_detail_helpers.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Khối quản lý đóng / mở kỳ kế toán tháng và phê duyệt tài chính + bảng lương (chỉ Hiệu trưởng).
///
/// SECURITY (HN-R11): Mức lương thực lĩnh từng nhân sự mặc định được che bằng [PrivacyMask]
/// và tự ẩn lại khi rời foreground hoặc hết timeout.
class ApprovalFinanceSection extends StatefulWidget {
  const ApprovalFinanceSection({
    super.key,
    required this.month,
    required this.currentUserId,
    required this.currentEmployeeCode,
    required this.busy,
    required this.payrolls,
    required this.operatingExpenses,
    required this.refunds,
    this.periodInfo,
    required this.onMonthChanged,
    required this.onTogglePeriod,
    required this.onConfirmPayroll,
    required this.onReopenPayroll,
    required this.onReviewExpense,
    required this.onReviewRefund,
    this.categoryFilter = 'all',
  });

  final String month;
  final String currentUserId;
  final String currentEmployeeCode;
  final bool busy;
  final List<PayrollApprovalItem> payrolls;
  final List<OperatingExpenseApprovalItem> operatingExpenses;
  final List<RefundApprovalItem> refunds;
  final AccountingPeriodInfo? periodInfo;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<bool> onTogglePeriod;
  final ValueChanged<PayrollApprovalItem> onConfirmPayroll;
  final ValueChanged<PayrollApprovalItem> onReopenPayroll;
  final void Function(OperatingExpenseApprovalItem item, bool approve) onReviewExpense;
  final void Function(RefundApprovalItem item, bool approve) onReviewRefund;
  final String categoryFilter;

  @override
  State<ApprovalFinanceSection> createState() => _ApprovalFinanceSectionState();
}

class _ApprovalFinanceSectionState extends State<ApprovalFinanceSection> {
  bool _salaryRevealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pendingPayrolls = widget.payrolls.where((p) => p.status == 'reviewed' || p.status == 'confirmed').toList();
    final pendingExpenses = widget.operatingExpenses.where((e) => e.status == 'pending').toList();
    final pendingRefunds = widget.refunds.where((r) => r.status == 'pending').toList();
    final filter = widget.categoryFilter;
    final showPayroll = filter == 'all' || filter == 'payroll';
    final showExpense = filter == 'all' || filter == 'expense';
    final showRefund = filter == 'all' || filter == 'refund';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrincipalMonthSelector(month: widget.month, onChanged: widget.onMonthChanged),
        const SizedBox(height: AppSpacing.sm),
        if (widget.periodInfo != null && filter == 'all')
          _AccountingPeriodCard(info: widget.periodInfo!, busy: widget.busy, onToggle: widget.onTogglePeriod),
        if (showPayroll) ...[
          Row(
            children: [
              Expanded(
                child: AppSectionHeader(
                  title: l10n.prinMonthlyPayrollHeader(pendingPayrolls.length),
                  topPadding: AppSpacing.md,
                ),
              ),
              if (pendingPayrolls.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: PrivacyRevealButton(
                    revealed: _salaryRevealed,
                    onToggle: () => setState(() => _salaryRevealed = !_salaryRevealed),
                    onAutoHide: () => setState(() => _salaryRevealed = false),
                    showLabel: l10n.prinShowSalaryShort,
                    hideLabel: l10n.prinHideSalaryShort,
                  ),
                ),
            ],
          ),
          if (pendingPayrolls.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyPayrollQueue)
          else
            for (final item in pendingPayrolls) ...[
              _PayrollCard(
                item: item,
                revealed: _salaryRevealed,
                isSelf: item.isOwnPayroll(
                  currentUserId: widget.currentUserId,
                  currentEmployeeCode: widget.currentEmployeeCode,
                ),
                busy: widget.busy,
                onConfirm: () => widget.onConfirmPayroll(item),
                onReopen: () => widget.onReopenPayroll(item),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showExpense) ...[
          AppSectionHeader(title: l10n.prinOperatingExpenseHeader(pendingExpenses.length), topPadding: AppSpacing.md),
          if (pendingExpenses.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyExpenseQueue)
          else
            for (final item in pendingExpenses) ...[
              ExpenseApprovalCard(
                item: item,
                isSelf: item.isSelfRequested(widget.currentUserId),
                busy: widget.busy,
                onApprove: () => widget.onReviewExpense(item, true),
                onReject: () => widget.onReviewExpense(item, false),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        if (showRefund) ...[
          AppSectionHeader(title: l10n.prinRefundRequestHeader(pendingRefunds.length), topPadding: AppSpacing.md),
          if (pendingRefunds.isEmpty)
            PrincipalEmptyQueueCard(message: l10n.prinEmptyRefundQueue)
          else
            for (final item in pendingRefunds) ...[
              RefundApprovalCard(
                item: item,
                isSelf: item.isSelfRequested(widget.currentUserId),
                busy: widget.busy,
                onApprove: () => widget.onReviewRefund(item, true),
                onReject: () => widget.onReviewRefund(item, false),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
      ],
    );
  }
}

class _AccountingPeriodCard extends StatelessWidget {
  const _AccountingPeriodCard({required this.info, required this.busy, required this.onToggle});

  final AccountingPeriodInfo info;
  final bool busy;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              l10n.prinAccountingPeriodLabel(Formatters.period(info.month)),
              style: theme.textTheme.titleSmall,
            ),
            subtitle: info.lastActorName.isNotEmpty
                ? Text(
                    l10n.prinPeriodLastUpdated(info.lastActorName, info.revision),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  )
                : null,
            trailing: AppStatusChip(
              label: info.isClosed
                  ? l10n.prinPeriodClosedChip
                  : (info.isOpen ? l10n.prinPeriodOpenChip : l10n.statusUnknown),
              tone: info.isClosed ? StatusTone.success : (info.isOpen ? StatusTone.info : StatusTone.warning),
              dense: true,
            ),
          ),
          if (info.sourceChanged) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.sync_problem_rounded,
              title: l10n.prinSourceChangedTitle,
              message: l10n.prinSourceChangedMessage,
            ),
          ],
          if (info.isOpen || info.isClosed) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: info.isClosed ? l10n.prinReopenPeriodTitle : l10n.prinCloseMonthPeriodBtn,
              icon: info.isClosed ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
              variant: info.isClosed ? AppButtonVariant.outlined : AppButtonVariant.primary,
              expand: false,
              onPressed: busy ? null : () => onToggle(!info.isClosed),
            ),
          ],
        ],
      ),
    );
  }
}

class _PayrollCard extends StatelessWidget {
  const _PayrollCard({
    required this.item,
    required this.revealed,
    required this.isSelf,
    required this.busy,
    required this.onConfirm,
    required this.onReopen,
  });

  final PayrollApprovalItem item;
  final bool revealed;
  final bool isSelf;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isReviewed = item.status == 'reviewed';
    final dept = item.departmentName.isEmpty ? item.payrollRole : item.departmentName;
    final subtitle = l10n.prinPayrollWorkdaysSubtitle(dept, item.formattedActualWorkDays, item.standardWorkDays);
    final maskedSalary = PrivacyMask.money(item.netSalary, revealed: revealed);

    if (isReviewed) {
      return PrincipalApprovalCardWrapper(
        onTapDetail: () => PrincipalApprovalDetailSheets.payroll(
          context,
          item: item,
          isSelf: isSelf,
          busy: busy,
          onConfirm: onConfirm,
          onReopen: onReopen,
        ),
        child: LucianApprovalCard(
          title: '${item.employeeName} (${item.employeeCode})',
          subtitle: subtitle,
          highlightText: l10n.prinNetSalaryHighlight(maskedSalary),
          icon: Icons.payments_outlined,
          phase: LucianApprovalPhase.pending,
          approveLabel: l10n.prinApprovePayrollBtn,
          onApprove: (busy || isSelf) ? null : onConfirm,
          metaChip: AppStatusChip(
            label: isSelf ? l10n.prinSelfCreatedTag : PrincipalApprovalLabels.payrollStatus(item.status),
            tone: isSelf ? StatusTone.danger : StatusTone.warning,
            dense: true,
          ),
          footerNote: isSelf ? l10n.prinNoSelfApprovePayrollShort : null,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrincipalApprovalCardWrapper(
          onTapDetail: () => PrincipalApprovalDetailSheets.payroll(
            context,
            item: item,
            isSelf: isSelf,
            busy: busy,
            onConfirm: onConfirm,
            onReopen: onReopen,
          ),
          child: LucianApprovalCard(
            title: '${item.employeeName} (${item.employeeCode})',
            subtitle: subtitle,
            highlightText: l10n.prinNetSalaryHighlight(maskedSalary),
            icon: Icons.payments_outlined,
            phase: LucianApprovalPhase.approved,
            statusLabel: PrincipalApprovalLabels.payrollStatus(item.status),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: busy ? null : onReopen,
            icon: const Icon(Icons.replay_rounded, size: 17),
            label: Text(l10n.prinReopenPayslipBtn),
          ),
        ),
      ],
    );
  }
}
