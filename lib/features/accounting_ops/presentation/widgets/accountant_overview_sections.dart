import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_morph_bar_chart.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../bloc/accountant_overview_bloc.dart';

export 'accountant_overview_cards.dart';

/// Biểu ngữ cảnh báo khi một phần nguồn dữ liệu trên `AC01` chưa tải được (KHÔNG che lỗi thành `0 đ`).
class AccountantPartialFailureBanner extends StatelessWidget {
  const AccountantPartialFailureBanner({super.key, required this.state, required this.onRetry});

  final AccountantOverviewState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (!state.hasPartialFailures) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: AppNoticeBanner(
        tone: StatusTone.warning,
        message: l10n.acctPartialLoadBanner(state.failedSourceLabels.join(', ')),
        actionLabel: l10n.acctRetry,
        onAction: onRetry,
      ),
    );
  }
}

/// Dải phân loại "Cần xử lý" đặt ngay trên lưới KPI giúp Kế toán nhìn thấy ngay nợ quá hạn,
/// cam kết mua sắm chờ xử lý và chạm 1 lần để tìm hóa đơn học phí.
class AccountantTriageStrip extends StatelessWidget {
  const AccountantTriageStrip({super.key, required this.state, required this.onFindTuition, this.onOpenCommitments});

  final AccountantOverviewState state;
  final VoidCallback onFindTuition;
  final VoidCallback? onOpenCommitments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final overdueDebt = state.resolvedOverdueDebt;
    final proc = state.procurement;
    final pendingReqCount = proc?.requestCount;
    final orderedCount = proc?.orderCount;
    final pendingCommitment = proc == null ? null : (proc.pendingEstimate + proc.orderedCommitment);
    final hasUrgent =
        (overdueDebt ?? 0) > 0 || (pendingReqCount ?? 0) > 0 || (orderedCount ?? 0) > 0 || state.hasPartialFailures;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(
              l10n.acctActionRequired,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            trailing: AppStatusChip(
              dense: true,
              label: hasUrgent ? l10n.acctPeriodPriority : l10n.acctStatusStable,
              tone: (overdueDebt ?? 0) > 0 ? StatusTone.danger : (hasUrgent ? StatusTone.warning : StatusTone.success),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(
                dense: true,
                label: overdueDebt == null
                    ? l10n.acctOverdueNotLoaded
                    : l10n.acctOverdueValue(Formatters.money(overdueDebt)),
                tone: overdueDebt == null
                    ? StatusTone.warning
                    : (overdueDebt > 0 ? StatusTone.danger : StatusTone.success),
                icon: Icons.warning_amber_rounded,
              ),
              AppStatusChip(
                dense: true,
                label: pendingCommitment == null
                    ? l10n.acctProcurementNotLoaded
                    : l10n.acctProcurementSummaryChip(
                        pendingReqCount!,
                        orderedCount!,
                        Formatters.money(pendingCommitment),
                      ),
                tone: proc == null || ((pendingReqCount ?? 0) + (orderedCount ?? 0)) > 0
                    ? StatusTone.warning
                    : StatusTone.neutral,
                icon: Icons.shopping_bag_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LayoutBuilder(
            builder: (context, constraints) {
              final tuition = AppButton(
                label: l10n.acctFindTuition,
                icon: Icons.search_rounded,
                onPressed: onFindTuition,
              );
              if (onOpenCommitments == null) return tuition;
              final expenses = AppButton(
                label: l10n.acctQuickTileExpensesPayroll,
                icon: Icons.payments_outlined,
                variant: AppButtonVariant.outlined,
                onPressed: onOpenCommitments,
              );
              if (constraints.maxWidth < 350 || MediaQuery.textScalerOf(context).scale(16) >= 20) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    tuition,
                    const SizedBox(height: AppSpacing.sm),
                    expenses,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: tuition),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(child: expenses),
                ],
              );
            },
          ),
          if ((overdueDebt ?? 0) > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.acctOverduePriorityHint, style: theme.textTheme.bodySmall?.copyWith(color: sem.muted)),
          ],
        ],
      ),
    );
  }
}

/// Khối thanh phân bổ (**Lucian #472**) + biểu đồ cột biến hình (**Lucian #095**) cho Tổng quan Kế toán.
class AccountantCashflowChartsSection extends StatelessWidget {
  const AccountantCashflowChartsSection({super.key, required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final finance = state.financeReport;
    final summary = state.accountingSummary;
    final totalPaid = state.resolvedTotalPaid;
    final totalRemaining = state.resolvedTotalRemaining;
    final totalOutflow = state.resolvedTotalOutflow;
    final chartBars = _buildChartBars(context, finance, summary);

    if (totalPaid == null && totalRemaining == null && totalOutflow == null) {
      return AppNoticeBanner(tone: StatusTone.warning, message: l10n.acctCashflowNotLoaded);
    }

    final safePaid = totalPaid ?? 0;
    final safeRemaining = totalRemaining ?? 0;
    final safeOutflow = totalOutflow ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: l10n.acctCashflowMixTitle,
          summaryText: (totalPaid != null && totalRemaining != null && totalOutflow != null)
              ? Formatters.money(safePaid + safeRemaining + safeOutflow)
              : l10n.acctPartialData,
          segments: [
            LucianMeterSegment(
              label: l10n.acctCollectedShort,
              value: safePaid.toDouble(),
              valueText: totalPaid == null ? l10n.acctNotLoaded : Formatters.money(totalPaid),
              color: sem.success,
            ),
            LucianMeterSegment(
              label: l10n.acctDebtShort,
              value: safeRemaining.toDouble(),
              valueText: totalRemaining == null ? l10n.acctNotLoaded : Formatters.money(totalRemaining),
              color: sem.warning,
            ),
            LucianMeterSegment(
              label: l10n.acctExpensesShort,
              value: safeOutflow.toDouble(),
              valueText: totalOutflow == null ? l10n.acctNotLoaded : Formatters.money(totalOutflow),
              color: sem.danger,
              isRemainder: true,
            ),
          ],
        ),
        if (chartBars.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          LucianMorphBarChart(
            title: finance != null && finance.byClass.isNotEmpty
                ? l10n.acctCollectionByClassChart
                : l10n.acctPeriodCashflowChart,
            summaryValueText: totalPaid == null ? l10n.acctNotLoaded : Formatters.money(totalPaid),
            bars: chartBars,
          ),
        ],
      ],
    );
  }

  List<LucianBarDatum> _buildChartBars(
    BuildContext context,
    FinanceReportSummary? finance,
    AccountingSummaryReport? summary,
  ) {
    final l10n = context.l10n;
    if (finance != null && finance.byClass.isNotEmpty) {
      return [
        for (final cls in finance.byClass.take(7))
          LucianBarDatum(
            shortLabel: cls.className.replaceFirst(l10n.acctClassPrefix, ''),
            fullLabel: cls.className,
            value: cls.paidAmount.toDouble(),
            formattedValue: Formatters.money(cls.paidAmount),
            deltaText: l10n.acctStudentsPaidDelta(cls.paidCount, cls.totalStudents),
          ),
      ];
    }
    if (summary == null) return const [];
    final items = <(String, String, int, bool)>[
      (l10n.acctBarTuitionShort, l10n.acctBarTuitionFull, summary.tuitionIncome, false),
      (l10n.acctProcurementLabel, l10n.acctPurchaseExpensesLabel, summary.purchaseOutflow, true),
      (l10n.acctBarOperatingShort, l10n.acctOperatingExpensesLabel, summary.operatingOutflow, true),
      (l10n.acctBarPayrollShort, l10n.acctBarPayrollFull, summary.payrollOutflow, true),
    ];
    return [
      for (final (shortLabel, fullLabel, value, isDown) in items)
        LucianBarDatum(
          shortLabel: shortLabel,
          fullLabel: fullLabel,
          value: value.toDouble(),
          formattedValue: Formatters.money(value),
          isDown: isDown,
        ),
    ];
  }
}
