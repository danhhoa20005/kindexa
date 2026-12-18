import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Phân mục 2 của Tab Học phí: Công nợ quá hạn (kèm nhắc nợ) & Biểu phí mẫu (**Lucian #044**).
class TuitionDebtsSchedulesTab extends StatelessWidget {
  const TuitionDebtsSchedulesTab({
    super.key,
    required this.state,
    required this.onRemindDebts,
    required this.onAddOrEditSchedule,
    required this.onDeleteSchedule,
    required this.onCollectDebt,
    this.onLoadMoreDebts,
  });

  final AccountantTuitionState state;
  final ValueChanged<bool> onRemindDebts;
  final ValueChanged<FeeScheduleEntry?> onAddOrEditSchedule;
  final ValueChanged<FeeScheduleEntry> onDeleteSchedule;
  final ValueChanged<AccountantInvoice> onCollectDebt;
  final VoidCallback? onLoadMoreDebts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final debts = state.debtReport;
    final isClosed = state.isPeriodClosed || !state.canMutate;
    final busy = state.submitStatus.name == 'submitting';
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
    final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCardHeader(
                title: Text(l10n.acctDebtSummaryPeriod(state.month.periodKey), style: theme.textTheme.titleSmall),
                trailing: AppStatusChip(
                  dense: true,
                  label: l10n.acctInvoicesCountChip(debts?.totalInvoices ?? 0),
                  tone: (debts?.overdueDebt ?? 0) > 0 ? StatusTone.danger : StatusTone.warning,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              MoneyRow(
                label: l10n.acctTotalRemainingDebt,
                value: Formatters.money(debts?.totalDebt ?? 0),
                emphasize: true,
              ),
              MoneyRow(
                label: l10n.acctOfWhichOverdue,
                value: Formatters.money(debts?.overdueDebt ?? 0),
                valueColor: semantic.danger,
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  AppButton(
                    label: l10n.acctRemindAllDebts,
                    icon: Icons.notifications_active_outlined,
                    expand: false,
                    loading: busy,
                    onPressed: (debts == null || debts.totalInvoices == 0 || !state.canMutate)
                        ? null
                        : () => onRemindDebts(false),
                  ),
                  AppButton(
                    label: l10n.acctRemindOverdueOnly,
                    icon: Icons.warning_amber_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: busy,
                    onPressed: (debts == null || debts.overdueDebt == 0 || !state.canMutate)
                        ? null
                        : () => onRemindDebts(true),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.acctDebtListCount(debts?.items.length ?? 0)),
        if (debts == null || debts.items.isEmpty)
          AppEmptyState(
            title: l10n.acctNoDebtPeriodTitle,
            message: l10n.acctNoDebtPeriodMsg,
            icon: Icons.check_circle_outline_rounded,
          )
        else ...[
          HnGroupedCard(
            children: [
              for (final item in debts.items)
                HnGroupedRow(
                  title: item.invoice.studentName,
                  subtitle: l10n.acctDebtRowSubtitle(
                    item.invoice.className,
                    Formatters.date(item.invoice.dueDate),
                    Formatters.money(item.remainingAmount),
                  ),
                  icon: item.overdue ? Icons.warning_amber_rounded : Icons.receipt_long_outlined,
                  tintContainer: item.overdue ? dBg : wBg,
                  tintForeground: item.overdue ? dFg : wFg,
                  trailing: AppStatusChip(
                    dense: true,
                    label: item.overdue ? l10n.acctOverdueChip : l10n.acctUnpaidDebtLabel,
                    tone: item.overdue ? StatusTone.danger : StatusTone.warning,
                  ),
                  showChevron: true,
                  onTap: () => onCollectDebt(item.invoice),
                ),
            ],
          ),
          if (debts.hasMore || state.loadingMoreDebts) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              child: AppButton(
                label: l10n.acctLoadMore,
                icon: Icons.expand_more_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                loading: state.loadingMoreDebts,
                onPressed: state.loadingMoreDebts
                    ? null
                    : (onLoadMoreDebts ??
                          () => context.read<AccountantTuitionBloc>().add(
                            const AccountantTuitionRefreshed(loadMoreDebts: true),
                          )),
              ),
            ),
          ],
        ],
        AppSectionHeader(
          title: l10n.acctFeeSchedulesCount(state.feeSchedules.length),
          actionLabel: isClosed ? null : l10n.acctAddFeeScheduleAction,
          onAction: isClosed ? null : () => onAddOrEditSchedule(null),
        ),
        if (state.feeSchedules.isEmpty) ...[
          AppEmptyState(
            title: l10n.acctNoFeeSchedulePeriodTitle(state.month.periodKey),
            message: l10n.acctNoFeeSchedulePeriodMsg,
            icon: Icons.table_chart_outlined,
            action: isClosed
                ? null
                : AppButton(
                    label: l10n.acctCreateFeeScheduleBtn,
                    icon: Icons.add_rounded,
                    expand: false,
                    onPressed: () => onAddOrEditSchedule(null),
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          LucianAccordion(
            initialOpenIndex: null,
            items: [
              LucianAccordionItem(
                title: l10n.acctFeeScheduleRulesTitle,
                subtitle: l10n.acctFeeScheduleRulesSubtitle,
                body: Text(
                  l10n.acctFeeScheduleRulesBody,
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted, height: 1.45),
                ),
              ),
            ],
          ),
        ] else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final schedule in state.feeSchedules)
                LucianAccordionItem(
                  title: schedule.scopeLabel,
                  subtitle: l10n.acctDefaultDueDate(Formatters.date(schedule.dueDate)),
                  trailingBadge: AppStatusChip(
                    dense: true,
                    label: Formatters.money(schedule.totalAmount),
                    tone: StatusTone.primary,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MoneyRow(label: l10n.acctTuitionBaseLabel, value: Formatters.money(schedule.tuitionBase)),
                      MoneyRow(label: l10n.acctMealFeeLabel, value: Formatters.money(schedule.mealFee)),
                      if (schedule.busFee > 0)
                        MoneyRow(label: l10n.acctBusFeeShortLabel, value: Formatters.money(schedule.busFee)),
                      if (schedule.extraFee > 0)
                        MoneyRow(label: l10n.acctExtraFeeShortLabel, value: Formatters.money(schedule.extraFee)),
                      for (final item in schedule.additionalItems)
                        MoneyRow(label: item.name, value: Formatters.money(item.amount)),
                      if (schedule.discount > 0)
                        MoneyRow(
                          label: l10n.acctDeductionDiscountLabel,
                          value: '-${Formatters.money(schedule.discount)}',
                        ),
                      if (!isClosed) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton.icon(
                              onPressed: () => onAddOrEditSchedule(schedule),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(l10n.acctEdit),
                            ),
                            TextButton.icon(
                              onPressed: () => onDeleteSchedule(schedule),
                              icon: Icon(Icons.delete_outline_rounded, size: 18, color: semantic.danger),
                              label: Text(l10n.acctDelete, style: TextStyle(color: semantic.danger)),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
