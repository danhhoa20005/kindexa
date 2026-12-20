import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_quick_report_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Báo cáo nhanh (`AC12`), mở từ `AC01` Tổng quan và `AC09` Sổ quỹ:
/// - So sánh 3 tháng gần nhất (`GET /reports/accounting-summary`, `/reports/finance`)
/// - Kho báo cáo định kỳ đã lưu (`GET /reports` & `GET /reports/:id`)
/// - Ghi rõ mốc "Cập nhật lúc" và phạm vi Web cho xuất Excel / đối chiếu chuyên sâu.
Future<void> showAccountantQuickReportSheet(
  BuildContext context, {
  required AccountingMonth month,
  AccountantQuickReportBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantQuickReportLoaded(month)),
            child: _QuickReportBody(month: month),
          )
        : BlocProvider(
            create: (_) => sl<AccountantQuickReportBloc>()..add(AccountantQuickReportLoaded(month)),
            child: _QuickReportBody(month: month),
          ),
  );
}

class _QuickReportBody extends StatelessWidget {
  const _QuickReportBody({required this.month});

  final AccountingMonth month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantQuickReportBloc, AccountantQuickReportState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCardHeader(
                  title: Text(
                    l10n.acctQuickReportTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    l10n.acctQuickReportSubtitleMonth(month.displayLabel),
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                ),
                if (state.lastUpdated != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  LastUpdatedLabel(time: state.lastUpdated),
                ],
                const SizedBox(height: AppSpacing.xs),
                AppNoticeBanner(tone: StatusTone.info, message: l10n.acctQuickReportInfoBanner),
                const SizedBox(height: AppSpacing.sm),
                if (state.status == LoadStatus.loading || state.status == LoadStatus.initial)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: AppSkeleton(itemCount: 3, showAvatar: false),
                  )
                else if (state.status == LoadStatus.failure && state.failure != null)
                  AppErrorState(
                    failure: state.failure!,
                    onRetry: () => context.read<AccountantQuickReportBloc>().add(AccountantQuickReportLoaded(month)),
                  )
                else ...[
                  Text(l10n.acctCompareLast3Months, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  for (final entry in state.comparisons) ...[
                    _MonthlyComparisonCard(entry: entry),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.acctSavedReportsHeader(state.savedReports.length), style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  if (state.savedReportsFailure != null)
                    AppNoticeBanner(
                      tone: StatusTone.warning,
                      message: l10n.acctSavedReportsLoadFail(failureMessage(l10n, state.savedReportsFailure!)),
                      actionLabel: l10n.acctRetry,
                      onAction: () => context.read<AccountantQuickReportBloc>().add(AccountantQuickReportLoaded(month)),
                    )
                  else if (state.savedReports.isEmpty)
                    AppEmptyState(
                      title: l10n.acctSavedReportsEmptyTitle,
                      message: l10n.acctSavedReportsEmptyMsg,
                      icon: Icons.bar_chart_outlined,
                    )
                  else
                    for (final report in state.savedReports) ...[
                      _SavedReportRow(
                        report: report,
                        selected: state.selectedReport?.id == report.id,
                        onTap: () =>
                            context.read<AccountantQuickReportBloc>().add(AccountantSavedReportDetailLoaded(report.id)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  if (state.detailStatus == LoadStatus.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: AppSkeleton(itemCount: 1, showAvatar: false),
                    )
                  else if (state.detailStatus == LoadStatus.failure && state.detailFailure != null)
                    AppNoticeBanner(
                      tone: StatusTone.warning,
                      message: l10n.acctReportDetailLoadFail(failureMessage(l10n, state.detailFailure!)),
                    )
                  else if (state.selectedReport != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SavedReportDetailCard(report: state.selectedReport!),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthlyComparisonCard extends StatelessWidget {
  const _MonthlyComparisonCard({required this.entry});

  final MonthlyComparisonEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final s = entry.summary;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(entry.month.displayLabel, style: theme.textTheme.titleSmall),
            trailing: s == null
                ? AppStatusChip(dense: true, label: l10n.acctNotLoaded, tone: StatusTone.warning)
                : AppStatusChip(
                    dense: true,
                    label: s.recordedNet >= 0 ? l10n.acctNetPositive : l10n.acctNetNegative,
                    tone: s.recordedNet >= 0 ? StatusTone.success : StatusTone.warning,
                  ),
          ),
          if (s == null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Text(
                entry.failure != null ? failureMessage(l10n, entry.failure!) : l10n.acctMonthDataLoadFailed,
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
            )
          else ...[
            const SizedBox(height: AppSpacing.xs),
            MoneyRow(
              label: l10n.acctBarTuitionFull,
              value: Formatters.money(s.tuitionIncome),
              valueColor: semantic.success,
            ),
            MoneyRow(
              label: l10n.acctKpiTotalOutflow,
              value: Formatters.money(s.totalOutflow),
              valueColor: semantic.danger,
            ),
            MoneyRow(label: l10n.acctNetDifference, value: Formatters.money(s.recordedNet), emphasize: true),
            if (s.overdue > 0)
              MoneyRow(
                label: l10n.acctOverdueTuitionLabel,
                value: Formatters.money(s.overdue),
                valueColor: semantic.danger,
              ),
          ],
        ],
      ),
    );
  }
}

class _SavedReportRow extends StatelessWidget {
  const _SavedReportRow({required this.report, required this.selected, required this.onTap});

  final SavedPeriodicReport report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return AppCard(
      onTap: onTap,
      color: selected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25) : null,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          '${AccountingStatusHelpers.reportTypeLabel(report.reportType)} · ${report.periodValue}',
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${AccountingStatusHelpers.reportPeriodLabel(report.period)} · ${report.generatedByName} · ${Formatters.dateTime(report.generatedAt)}',
          style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
        ),
        trailing: AppStatusChip(
          dense: true,
          label: report.status == 'published' ? l10n.acctStatusPublished : l10n.acctStatusDraft,
          tone: report.status == 'published' ? StatusTone.success : StatusTone.neutral,
        ),
      ),
    );
  }
}

class _SavedReportDetailCard extends StatelessWidget {
  const _SavedReportDetailCard({required this.report});

  final SavedPeriodicReport report;

  String _formatValue(BuildContext context, Object? raw) {
    final l10n = context.l10n;
    if (raw == null) return '—';
    if (raw is int) return '$raw';
    if (raw is double) return raw.toStringAsFixed(1);
    if (raw is bool) return raw ? l10n.acctYes : l10n.acctNo;
    if (raw is List) return l10n.acctCountItems(raw.length);
    if (raw is Map) return l10n.acctCountFields(raw.length);
    return raw.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scalarEntries = report.data.entries.take(10).toList(growable: false);
    return AppCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.acctReportDetailTitle(AccountingStatusHelpers.reportTypeLabel(report.reportType), report.periodValue),
            style: theme.textTheme.titleSmall,
          ),
          const Divider(height: AppSpacing.md),
          InfoRow(icon: Icons.person_outline_rounded, label: l10n.acctCreatedBy, value: report.generatedByName),
          InfoRow(
            icon: Icons.schedule_rounded,
            label: l10n.acctSavedAt,
            value: Formatters.dateTime(report.generatedAt),
          ),
          if (report.note.isNotEmpty) InfoRow(icon: Icons.notes_rounded, label: l10n.acctNoteLabel, value: report.note),
          if (scalarEntries.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            for (final entry in scalarEntries) MoneyRow(label: entry.key, value: _formatValue(context, entry.value)),
          ],
        ],
      ),
    );
  }
}
