import 'package:flutter/material.dart';

import '../../../../core/bloc/load_status.dart';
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
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import '../bloc/accountant_cashbook_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';
import 'reconciliation_history_sheet.dart';

export 'cashbook_audit_view.dart';

/// Giao diện Sổ quỹ & Đối soát quỹ cuối ngày cho Tab 4 (`AC09`) kết hợp **Lucian #072, #472, #044**.
class CashbookLedgerView extends StatelessWidget {
  const CashbookLedgerView({
    super.key,
    required this.state,
    required this.onReconcileDay,
    this.onTapEntry,
    this.onLoadMoreEntries,
  });

  final AccountantCashbookState state;
  final ValueChanged<CashbookDaySummary> onReconcileDay;
  final ValueChanged<CashbookLedgerEntry>? onTapEntry;
  final VoidCallback? onLoadMoreEntries;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final overall = state.cashbook?.overall ?? CashMethodTotals.empty;
    final summary = state.summary;
    final daily = state.cashbook?.daily ?? const <CashbookDaySummary>[];
    final entries = state.cashbook?.entries ?? const <CashbookLedgerEntry>[];
    final isClosed = state.isPeriodClosed;
    final todayKey = SchoolTime.todayKey();
    final activeDays = daily
        .where((d) => d.totals.count > 0 || d.reconciliation != null || d.workDate == todayKey)
        .toList(growable: false);
    final issueCount = entries.where((e) => e.issue.isNotEmpty).length;
    final unreconciledCount = activeDays.where((d) => d.reconciliation == null).length;
    final (sBg, sFg) = AppStatusChip.toneColors(context, StatusTone.success);
    final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (issueCount > 0 || unreconciledCount > 0) ...[
          LucianInlineAlert(
            tone: issueCount > 0 ? LucianAlertTone.danger : LucianAlertTone.warning,
            icon: Icons.fact_check_outlined,
            title: issueCount > 0
                ? l10n.acctCashbookIssuesAlertTitle(issueCount)
                : l10n.acctUnreconciledDaysAlertTitle(unreconciledCount),
            message: l10n.acctCashbookVerifyAlertMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        LucianSegmentedMeter(
          title: l10n.acctCashflowDistributionTitle,
          summaryText: Formatters.money(overall.totalIn + overall.totalOut),
          subtitle: l10n.acctNetDiffColon(Formatters.money(summary?.recordedNet ?? overall.netTotal)),
          segments: [
            LucianMeterSegment(
              label: l10n.acctTotalInflowLabel,
              value: overall.totalIn.toDouble(),
              valueText: Formatters.money(overall.totalIn),
              color: semantic.success,
            ),
            LucianMeterSegment(
              label: l10n.acctTotalOutflowLabel,
              value: overall.totalOut.toDouble(),
              valueText: Formatters.money(overall.totalOut),
              color: semantic.danger,
              isRemainder: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LucianAccordion(
          initialOpenIndex: 0,
          items: [
            LucianAccordionItem(
              title: l10n.acctInOutByChannelTitle,
              subtitle: state.month.displayLabel,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MoneyRow(
                    label: l10n.acctPeriodTotalInflow,
                    value: Formatters.money(overall.totalIn),
                    valueColor: semantic.success,
                  ),
                  MoneyRow(
                    label: l10n.acctPeriodTotalOutflow,
                    value: Formatters.money(overall.totalOut),
                    valueColor: semantic.danger,
                  ),
                  MoneyRow(
                    label: l10n.acctPeriodEndingNet,
                    value: Formatters.money(summary?.recordedNet ?? overall.netTotal),
                    emphasize: true,
                  ),
                  const Divider(height: AppSpacing.md),
                  MoneyRow(
                    label: l10n.acctCashInOutLabel,
                    value: '${Formatters.money(overall.cashIn)} / ${Formatters.money(overall.cashOut)}',
                  ),
                  MoneyRow(
                    label: l10n.acctBankInOutLabel,
                    value: '${Formatters.money(overall.bankIn)} / ${Formatters.money(overall.bankOut)}',
                  ),
                  if (overall.walletIn > 0 || overall.walletOut > 0)
                    MoneyRow(
                      label: l10n.acctWalletInOutLabel,
                      value: '${Formatters.money(overall.walletIn)} / ${Formatters.money(overall.walletOut)}',
                    ),
                ],
              ),
            ),
            if (activeDays.isNotEmpty)
              LucianAccordionItem(
                title: l10n.acctDailyReconCountTitle(activeDays.length),
                subtitle: unreconciledCount > 0
                    ? l10n.acctDaysUnreconciledCount(unreconciledCount)
                    : l10n.acctAllActiveDaysReconciled,
                trailingBadge: AppStatusChip(
                  dense: true,
                  label: unreconciledCount > 0 ? l10n.acctPendingCountShort(unreconciledCount) : l10n.acctCompleteShort,
                  tone: unreconciledCount > 0 ? StatusTone.warning : StatusTone.success,
                ),
                body: Column(
                  children: [
                    for (var i = 0; i < activeDays.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      _DailyReconciliationRow(
                        day: activeDays[i],
                        isPeriodClosed:
                            isClosed ||
                            state.submitStatus == SubmitStatus.submitting ||
                            state.writeRecoveryFailure != null,
                        onReconcile: () => onReconcileDay(activeDays[i]),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
        AppSectionHeader(title: l10n.acctCashbookEntriesCount(state.cashbook?.totalEntries ?? entries.length)),
        if (entries.isEmpty)
          AppEmptyState(
            title: l10n.acctNoCashbookEntriesTitle,
            message: l10n.acctNoCashbookEntriesMsg,
            icon: Icons.account_balance_wallet_outlined,
          )
        else ...[
          HnGroupedCard(
            children: [
              for (final entry in entries)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HnGroupedRow(
                      title: entry.party,
                      subtitle:
                          '${AccountingStatusHelpers.cashbookSourceLabel(entry.source)} · ${AccountingStatusHelpers.paymentMethodLabel(entry.method)} · ${Formatters.dateTime(entry.paidAt)}'
                          '${entry.documentNumber.isNotEmpty ? l10n.acctDocShort(entry.documentNumber) : ''}',
                      icon: entry.isInflow ? Icons.south_west_rounded : Icons.north_east_rounded,
                      tintContainer: entry.isInflow ? sBg : dBg,
                      tintForeground: entry.isInflow ? sFg : dFg,
                      showChevron: onTapEntry != null,
                      onTap: onTapEntry == null ? null : () => onTapEntry!(entry),
                      trailing: Text(
                        '${entry.isInflow ? '+' : '-'}${Formatters.money(entry.amount)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: entry.isInflow ? semantic.success : semantic.danger,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (entry.issue.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs, left: AppSpacing.touch),
                        child: AppStatusChip(dense: true, label: entry.issue, tone: StatusTone.warning),
                      ),
                  ],
                ),
            ],
          ),
          if (state.hasMoreEntries || state.loadingMoreEntries) ...[
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.acctShowingCashbookPage(
                        entries.length,
                        state.cashbook?.totalEntries ?? entries.length,
                        state.cashbookPage,
                        state.cashbookTotalPages,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppButton(
                    label: l10n.acctLoadMore,
                    icon: Icons.expand_more_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: state.loadingMoreEntries,
                    onPressed: state.loadingMoreEntries ? null : onLoadMoreEntries,
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _DailyReconciliationRow extends StatelessWidget {
  const _DailyReconciliationRow({required this.day, required this.isPeriodClosed, required this.onReconcile});

  final CashbookDaySummary day;
  final bool isPeriodClosed;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final (label, tone, icon) = AccountingStatusHelpers.reconciliationStatus(day.reconciliationStatus);
    final canEdit = !isPeriodClosed && day.workDate.compareTo(SchoolTime.todayKey()) <= 0;
    final recon = day.reconciliation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCardHeader(
          title: Text(l10n.acctDayTitle(Formatters.dateKeyDisplay(day.workDate)), style: theme.textTheme.titleSmall),
          subtitle: Text(
            l10n.acctDaySummarySubtitle(
              day.totals.count,
              Formatters.money(day.totals.totalIn),
              Formatters.money(day.totals.totalOut),
            ),
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
        ),
        if (recon != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text(
              l10n.acctReconEvidenceLine(recon.evidenceReference, recon.recordedByName, recon.revision),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            if (recon != null && recon.history.isNotEmpty)
              AppButton(
                label: l10n.acctHistoryCountBtn(recon.history.length),
                icon: Icons.history_rounded,
                variant: AppButtonVariant.tonal,
                expand: false,
                onPressed: () => showReconciliationHistorySheet(context, day: day, history: recon.history),
              ),
            AppButton(
              label: recon == null ? l10n.acctReconcileCashBtn : l10n.acctUpdateReconBtn,
              icon: Icons.fact_check_outlined,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: canEdit ? onReconcile : null,
            ),
          ],
        ),
      ],
    );
  }
}
