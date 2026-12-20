import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../../domain/entities/kitchen_safety_entities.dart';

/// Bảng rà soát đối chiếu suất ăn theo lớp, tiến độ ATTP 3 bước và biến động kho ngày (`CH10`).
///
/// Dùng cả trong thẻ đối soát cuối ngày, sheet chốt sổ trước khi trượt xác nhận và tab Đối soát của `CH11`.
class ChefReconciliationReviewSection extends StatelessWidget {
  const ChefReconciliationReviewSection({super.key, required this.report});

  final KitchenReconciliationReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final tactile = context.tactile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.skippedUnpublishedClasses > 0) ...[
          Text(
            l10n.kitchRecSkippedClassesHint(report.skippedUnpublishedClasses),
            style: theme.textTheme.bodySmall?.copyWith(color: sem.warning, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (report.warnings.isNotEmpty) ...[
          Text(
            l10n.kitchRecWarningsTitle(report.warnings.length),
            style: theme.textTheme.titleSmall?.copyWith(color: sem.warning, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xxs),
          for (final w in report.warnings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text('• $w', style: theme.textTheme.bodySmall?.copyWith(color: sem.warning)),
            ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (report.rows.isNotEmpty) ...[
          Text(
            l10n.kitchRecTableTitle(report.rows.length),
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: AppRadius.row,
              border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
            ),
            child: Column(
              children: [
                _TableHeaderRow(theme: theme),
                for (final row in report.rows) _VarianceDataRow(row: row),
                _TableTotalsRow(report: report),
              ],
            ),
          ),
        ],
        if (report.safety.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.kitchRecSafetyTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in report.safety)
                AppStatusChip(
                  label:
                      '${l10n.kitchRecSafetyChip(KitchenMealSlot.labelFor(s.mealType), s.ready ? l10n.kitchPass : l10n.kitchIncomplete)}'
                      '${s.allergyConflicts > 0 ? l10n.kitchAllergyConflictSuffix(s.allergyConflicts) : ''}',
                  tone: s.allergyConflicts > 0
                      ? StatusTone.danger
                      : (s.ready ? StatusTone.success : StatusTone.warning),
                  icon: s.ready ? Icons.verified_outlined : Icons.schedule_rounded,
                  dense: true,
                ),
            ],
          ),
        ],
        if (report.stockMovements.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.kitchRecStockTitle(report.stockMovements.length),
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: AppRadius.row,
              border: Border.all(color: tactile.outlineSubtle, width: AppSizes.borderWidth),
            ),
            child: Column(
              children: [
                for (final item in report.stockMovements)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.ingredientName,
                            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          _movementSummary(l10n, item),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: item.spoiled > 0 ? sem.danger : theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _movementSummary(AppLocalizations l10n, ReconciliationStockMovement item) {
    final unit = KitchenIngredient.unitLabel(item.unit);
    final parts = <String>[
      if (item.exported > 0) l10n.kitchMoveExport(_fmtNum(item.exported), unit),
      if (item.returned > 0) l10n.kitchMoveReturn(_fmtNum(item.returned), unit),
      if (item.spoiled > 0) l10n.kitchMoveSpoil(_fmtNum(item.spoiled), unit),
      if (item.adjusted != 0) l10n.kitchMoveAdjust(_fmtNum(item.adjusted), unit),
    ];
    return parts.isEmpty ? '0 $unit' : parts.join(' · ');
  }

  static String _fmtNum(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2);
}

class _TableHeaderRow extends StatelessWidget {
  const _TableHeaderRow({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(l10n.kitchColClass, style: style)),
          Expanded(
            child: Text(l10n.kitchColPlan, style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text(l10n.kitchColCook, style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text(l10n.kitchColDeliver, style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text(l10n.kitchColReceive, style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _VarianceDataRow extends StatelessWidget {
  const _VarianceDataRow({required this.row});

  final ReconciliationRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final hasDiff = row.hasVariance;
    final timestamps = <String>[
      if (row.cookedAt != null) l10n.kitchTimeCooked(Formatters.time(row.cookedAt)),
      if (row.deliveredAt != null) l10n.kitchTimeDelivered(Formatters.time(row.deliveredAt)),
      if (row.receivedAt != null) l10n.kitchTimeReceived(Formatters.time(row.receivedAt)),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: hasDiff ? sem.warningContainer.withValues(alpha: 0.55) : null,
        border: Border(top: BorderSide(color: context.tactile.outlineSubtle)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(row.className, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Expanded(
                child: Text('${row.planned}', style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ),
              Expanded(
                child: Text(
                  '${row.cooked ?? '—'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: hasDiff ? FontWeight.w700 : FontWeight.w500,
                    color: hasDiff ? sem.warning : null,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text(
                  '${row.delivered ?? '—'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: hasDiff ? FontWeight.w700 : FontWeight.w500,
                    color: hasDiff ? sem.warning : null,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: Text('${row.received ?? '—'}', style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ),
            ],
          ),
          if (timestamps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                timestamps.join(' · '),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          for (final note in row.notes)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '• ${note.actionLabel}: ${note.note}',
                style: theme.textTheme.labelSmall?.copyWith(color: sem.warning, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}

class _TableTotalsRow extends StatelessWidget {
  const _TableTotalsRow({required this.report});

  final KitchenReconciliationReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: Border(top: BorderSide(color: context.tactile.outlineSubtle)),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(10)),
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(l10n.kitchTotal, style: style)),
          Expanded(
            child: Text('${report.totalPlanned}', style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text('${report.totalCooked}', style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text('${report.totalDelivered}', style: style, textAlign: TextAlign.center),
          ),
          Expanded(
            child: Text('${report.totalReceived}', style: style, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
