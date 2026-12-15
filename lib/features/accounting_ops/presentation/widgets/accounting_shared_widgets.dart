import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../domain/entities/accounting_period.dart';

/// Thanh chọn kỳ kế toán (`< Tháng MM/YYYY >`) theo chuẩn [HnContextSelectorCard] kèm trạng thái mở/khóa kỳ.
class AccountingMonthSwitcher extends StatelessWidget {
  const AccountingMonthSwitcher({super.key, required this.month, required this.onChanged, this.periodInfo});

  final AccountingMonth month;
  final ValueChanged<AccountingMonth> onChanged;
  final AccountingPeriodInfo? periodInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isClosed = periodInfo?.isClosed ?? false;
    final (cBg, cFg) = AppStatusChip.toneColors(context, isClosed ? StatusTone.warning : StatusTone.primary);
    final compact = MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(1) >= 1.35;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnContextSelectorCard(
          leading: compact
              ? const SizedBox.shrink()
              : Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: cBg, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.calendar_month_rounded, size: 20, color: cFg),
                ),
          title: month.displayLabel,
          subtitle: l10n.acctPeriodBadge(month.periodKey),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l10n.acctPreviousMonth,
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                onPressed: () => onChanged(month.previous()),
                icon: Icon(Icons.chevron_left_rounded, color: scheme.onSurface),
              ),
              IconButton(
                tooltip: l10n.acctNextMonth,
                constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                onPressed: () => onChanged(month.next()),
                icon: Icon(Icons.chevron_right_rounded, color: scheme.onSurface),
              ),
            ],
          ),
        ),
        if (periodInfo != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: Alignment.centerLeft,
            child: AppStatusChip(
              dense: true,
              label: isClosed
                  ? l10n.acctPeriodClosedChip
                  : (periodInfo!.isOpen ? l10n.acctPeriodOpenChip : l10n.statusUnknown),
              tone: isClosed ? StatusTone.danger : (periodInfo!.isOpen ? StatusTone.success : StatusTone.warning),
              icon: isClosed
                  ? Icons.lock_outline_rounded
                  : (periodInfo!.isOpen ? Icons.lock_open_rounded : Icons.help_outline_rounded),
            ),
          ),
        ],
      ],
    );
  }
}

/// Biểu ngữ cảnh báo rõ khi kỳ kế toán đã khóa dùng **Lucian #072** ([LucianInlineAlert]).
class PeriodClosedBanner extends StatelessWidget {
  const PeriodClosedBanner({super.key, required this.monthLabel});

  final String monthLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: LucianInlineAlert(
        tone: LucianAlertTone.warning,
        icon: Icons.lock_outline_rounded,
        title: l10n.acctPeriodClosedChip,
        message: l10n.acctPeriodClosedBannerMsg(monthLabel),
      ),
    );
  }
}

/// Dữ liệu 1 ô chỉ số tài chính trên lưới KPI.
class FinanceKpiItem {
  const FinanceKpiItem({
    required this.label,
    required this.value,
    required this.icon,
    this.tone = StatusTone.primary,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final StatusTone tone;
  final VoidCallback? onTap;
}

/// Lưới thẻ KPI tài chính đồng đều chiều cao chuẩn Facebook Insights (2 cột bằng phẳng qua [HnCardGrid],
/// tự chuyển 1 cột trên màn hẹp `<= 350dp` hoặc chữ lớn `>= 135%` thay vì co chữ bằng `FittedBox`)
/// kết hợp cuộn số **Lucian #098** ([LucianRollingMetric]).
class FinanceKpiGrid extends StatelessWidget {
  const FinanceKpiGrid({super.key, required this.items});

  final List<FinanceKpiItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return HnCardGrid(
      columns: 2,
      compactColumns: 1,
      compactWidth: 350,
      compactTextScale: 1.35,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      expandLastOrphan: true,
      children: [for (final item in items) _FinanceKpiCard(item: item)],
    );
  }
}

class _FinanceKpiCard extends StatelessWidget {
  const _FinanceKpiCard({required this.item});

  final FinanceKpiItem item;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, item.tone);
    final theme = Theme.of(context);
    return AppCard(
      onTap: item.onTap,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      semanticLabel: '${item.label}: ${item.value}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
                child: Icon(item.icon, color: fg, size: AppSizes.iconSm + 2),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppReadableText(
                  item.label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  preferSingleLine: true,
                  minSingleLineScale: 0.88,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          LucianRollingMetric(
            value: item.value,
            maxLines: 2,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hàng tóm tắt một dòng nhãn - số tiền thẳng hàng tabular numerals.
class MoneyRow extends StatelessWidget {
  const MoneyRow({super.key, required this.label, required this.value, this.emphasize = false, this.valueColor});

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = emphasize
        ? theme.textTheme.titleSmall
        : theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final amountStyle = (emphasize ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)?.copyWith(
      fontWeight: emphasize ? FontWeight.w800 : FontWeight.w700,
      color: valueColor ?? (emphasize ? theme.colorScheme.primary : theme.colorScheme.onSurface),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stack =
              MediaQuery.textScalerOf(context).scale(1) >= 1.35 ||
              (constraints.hasBoundedWidth && constraints.maxWidth < 300);
          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: labelStyle),
                const SizedBox(height: 2),
                Text(value, style: amountStyle),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: Text(label, style: labelStyle)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(value, style: amountStyle, textAlign: TextAlign.end),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Thẻ lối tắt điều hướng nhanh (Thông báo / Nhiệm vụ Ban Giám hiệu).
class AccountingShortcutCard extends StatelessWidget {
  const AccountingShortcutCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.tone = StatusTone.primary,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, tone);
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: bg, borderRadius: AppRadius.input),
            child: Icon(icon, color: fg, size: AppSizes.icon),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                AppReadableText(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.muted),
                  preferSingleLine: false,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.semantic.muted),
        ],
      ),
    );
  }
}
