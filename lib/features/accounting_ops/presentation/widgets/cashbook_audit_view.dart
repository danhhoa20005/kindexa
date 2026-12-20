import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/accounting_period.dart';
import '../../domain/entities/cashbook_audit_entities.dart';
import 'accounting_status_helpers.dart';

/// Nhật ký kiểm toán lương (`GET /hr/audit?category=payroll`) và lịch sử chốt/mở kỳ kế toán (`AC11`).
class PayrollAuditTrailView extends StatelessWidget {
  const PayrollAuditTrailView({
    super.key,
    required this.logs,
    this.periodInfo,
    this.payrollAuditAvailable = true,
    this.totalCount = 0,
    this.hasMore = false,
    this.loadingMore = false,
    this.onLoadMore,
  });

  final List<PayrollAuditLogEntry> logs;
  final AccountingPeriodInfo? periodInfo;
  final bool payrollAuditAvailable;
  final int totalCount;
  final bool hasMore;
  final bool loadingMore;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final periodHistory = periodInfo?.history ?? const <PeriodHistoryItem>[];
    final resolvedTotal = totalCount > logs.length ? totalCount : logs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianInlineAlert(
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          title: l10n.acctAuditBannerTitle,
          message: l10n.acctAuditBannerMsg,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppNoticeBanner(tone: StatusTone.info, message: l10n.acctAuditMobileScopeMsg),
        if (periodHistory.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.acctPeriodHistoryCount(periodHistory.length), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final item in periodHistory)
                _periodHistoryAccordionItem(context, item, theme: theme, semantic: semantic),
            ],
          ),
        ],
        if (payrollAuditAvailable) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.acctPayrollAuditCount(resolvedTotal), style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          if (logs.isEmpty)
            AppEmptyState(
              title: l10n.acctNoPayrollAuditTitle,
              message: l10n.acctNoPayrollAuditMsg,
              icon: Icons.history_rounded,
            )
          else ...[
            LucianAccordion(
              initialOpenIndex: 0,
              items: [
                for (final log in logs)
                  LucianAccordionItem(
                    title: log.action,
                    subtitle:
                        '${log.actorName} (${AccountingStatusHelpers.actorRoleLabel(log.actorRole)}) · '
                        '${Formatters.dateTime(log.occurredAt)}',
                    trailingBadge: AppStatusChip(
                      dense: true,
                      label: AccountingStatusHelpers.auditOperationLabel(log.operation),
                      tone: log.operation.toLowerCase().trim() == 'blocked' ? StatusTone.danger : StatusTone.info,
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (log.reason.isNotEmpty)
                          Text(l10n.acctNoteWithText(log.reason), style: theme.textTheme.bodyMedium),
                        if (log.changes.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            l10n.acctChangedFieldsLine(log.changes.join(', ')),
                            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
            if (hasMore || loadingMore) ...[
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.acctShowingRecordsCount(logs.length, resolvedTotal),
                        style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppButton(
                      label: l10n.acctLoadMore,
                      icon: Icons.expand_more_rounded,
                      variant: AppButtonVariant.outlined,
                      expand: false,
                      loading: loadingMore,
                      onPressed: loadingMore ? null : onLoadMore,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ],
    );
  }

  LucianAccordionItem _periodHistoryAccordionItem(
    BuildContext context,
    PeriodHistoryItem item, {
    required ThemeData theme,
    required SemanticColors semantic,
  }) {
    final l10n = context.l10n;
    final (label, tone) = AccountingStatusHelpers.periodActionLabel(item.action);
    return LucianAccordionItem(
      title: l10n.acctActionWithRevision(label, item.revision),
      subtitle: '${item.actorName} · ${Formatters.dateTime(item.at)}',
      trailingBadge: AppStatusChip(dense: true, label: label, tone: tone),
      body: Text(
        item.reason.isEmpty ? l10n.acctNoAdditionalNote : l10n.acctReasonWithText(item.reason),
        style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
      ),
    );
  }
}
