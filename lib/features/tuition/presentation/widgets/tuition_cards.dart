import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_entities.dart';

/// Nhãn hình thức thanh toán theo enum backend (`cash | bank_transfer | ewallet`).
String paymentMethodLabel(BuildContext context, String method) {
  final l10n = context.l10n;
  return switch (method) {
    'cash' => l10n.tuitionMethodCash,
    'bank_transfer' => l10n.tuitionMethodBankTransfer,
    'ewallet' => l10n.tuitionMethodEwallet,
    _ => l10n.tuitionMethodOther,
  };
}

/// Nhãn loại điều chỉnh học phí (`discount | surcharge | refund`).
StatusPresentation adjustmentPresentation(BuildContext context, String type) {
  final l10n = context.l10n;
  return switch (type) {
    'discount' => StatusPresentation(l10n.tuitionAdjustmentDiscount, StatusTone.success, Icons.remove_circle_outline),
    'surcharge' => StatusPresentation(l10n.tuitionAdjustmentSurcharge, StatusTone.warning, Icons.add_circle_outline),
    'refund' => StatusPresentation(l10n.tuitionAdjustmentRefund, StatusTone.info, Icons.undo_rounded),
    _ => StatusPresentation(l10n.statusUnknown, StatusTone.neutral, Icons.help_outline),
  };
}

/// Thẻ tổng hợp số tiền còn phải đóng (CHỈ ĐỌC — không có nút thanh toán).
class TuitionSummaryCard extends StatelessWidget {
  const TuitionSummaryCard({super.key, required this.totalRemaining, required this.unpaidCount});

  final int totalRemaining;
  final int unpaidCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final hasDue = totalRemaining > 0 && unpaidCount > 0;

    return AppCard(
      color: scheme.primaryContainer,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.tuitionSummaryDueLabel,
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  Formatters.money(totalRemaining, locale),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    height: 34 / 26,
                    color: scheme.onPrimaryContainer,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (hasDue) ...[
                  Text(
                    l10n.tuitionSummaryUnpaidCount(unpaidCount),
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: l10n.ptFastCopyAmount,
                    icon: Icons.copy_rounded,
                    variant: AppButtonVariant.tonal,
                    expand: false,
                    onPressed: () async {
                      try {
                        await Clipboard.setData(ClipboardData(text: '$totalRemaining'));
                      } on Object {
                        return;
                      }
                      if (!context.mounted) return;
                      final formatted = Formatters.money(totalRemaining, locale);
                      ScaffoldMessenger.maybeOf(context)
                        ?..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(l10n.ptFastCopiedAmount(formatted))));
                    },
                  ),
                ] else
                  AppStatusChip(
                    label: l10n.tuitionSummaryAllPaid,
                    tone: StatusTone.success,
                    icon: Icons.check_circle_outline,
                    dense: true,
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.tuitionReadOnlyNotice,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer.withValues(alpha: 0.88)),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const ExcludeSemantics(
            child: AppSvg(asset: AppAssets.featureTuition, size: 44, fallbackIcon: Icons.receipt_long_rounded),
          ),
        ],
      ),
    );
  }
}

/// Nhóm chip trạng thái hóa đơn, kèm nhãn `Quá hạn` khi còn dư nợ và quá hạn đóng.
class TuitionStatusChips extends StatelessWidget {
  const TuitionStatusChips({super.key, required this.invoice, this.now, this.alignment = WrapAlignment.start});

  final TuitionInvoice invoice;
  final DateTime? now;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: AppSpacing.xxs,
      runSpacing: AppSpacing.xxs,
      alignment: alignment,
      children: [
        StatusPresentation.invoice(context, invoice.status).chip(dense: true),
        if (invoice.isOverdue(now))
          AppStatusChip(
            label: l10n.tuitionStatusOverdue,
            tone: StatusTone.danger,
            icon: Icons.warning_amber_rounded,
            dense: true,
          ),
      ],
    );
  }
}

/// Thẻ một hóa đơn học phí trong danh sách (`/parent/tuition`).
class TuitionInvoiceCard extends StatelessWidget {
  const TuitionInvoiceCard({super.key, required this.invoice, required this.onTap, this.now});

  final TuitionInvoice invoice;
  final VoidCallback onTap;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.tuitionPeriod(Formatters.period(invoice.period)), style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          TuitionStatusChips(invoice: invoice, now: now),
          const SizedBox(height: AppSpacing.sm),
          InfoRow(
            icon: Icons.payments_outlined,
            label: l10n.tuitionTotalAmount,
            value: Formatters.money(invoice.totalAmount, locale),
          ),
          InfoRow(
            icon: Icons.check_circle_outline,
            label: l10n.tuitionPaidAmount,
            value: Formatters.money(invoice.paidAmount, locale),
          ),
          InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.tuitionRemainingAmount,
            value: Formatters.money(invoice.remainingAmount, locale),
          ),
          if (invoice.dueDate != null)
            InfoRow(
              icon: Icons.event_outlined,
              label: l10n.tuitionDueDate,
              value: Formatters.date(invoice.dueDate, locale),
            ),
        ],
      ),
    );
  }
}
