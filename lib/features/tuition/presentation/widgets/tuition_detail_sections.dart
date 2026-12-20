import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_detail_bloc.dart';
import 'tuition_cards.dart';
import 'tuition_receipt_sheet.dart';

/// Các phần nội dung chi tiết của màn hình học phí (bảng kê, lịch sử thanh toán, điều chỉnh).
class TuitionBreakdownCard extends StatelessWidget {
  const TuitionBreakdownCard({super.key, required this.invoice});

  final TuitionInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.tuitionPeriod(Formatters.period(invoice.period)), style: theme.textTheme.titleLarge),
            subtitle: invoice.studentName.isNotEmpty || invoice.className.isNotEmpty
                ? Text(
                    [invoice.studentName, invoice.className].where((s) => s.isNotEmpty).join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  )
                : null,
            trailing: TuitionStatusChips(invoice: invoice),
          ),
          const Divider(height: AppSpacing.lg),
          Text(l10n.tuitionBreakdownTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(
            icon: Icons.school_outlined,
            label: l10n.tuitionBaseFee,
            value: Formatters.money(invoice.tuitionBase, locale),
          ),
          if (invoice.mealFee > 0)
            InfoRow(
              icon: Icons.restaurant_outlined,
              label: l10n.tuitionMealFee,
              value: Formatters.money(invoice.mealFee, locale),
            ),
          if (invoice.busFee > 0)
            InfoRow(
              icon: Icons.directions_bus_outlined,
              label: l10n.tuitionBusFee,
              value: Formatters.money(invoice.busFee, locale),
            ),
          if (invoice.extraFee > 0)
            InfoRow(
              icon: Icons.add_box_outlined,
              label: l10n.tuitionExtraFee,
              value: Formatters.money(invoice.extraFee, locale),
            ),
          for (final item in invoice.additionalItems)
            InfoRow(icon: Icons.list_alt_outlined, label: item.name, value: Formatters.money(item.amount, locale)),
          if (invoice.discount > 0)
            InfoRow(
              icon: Icons.discount_outlined,
              label: l10n.tuitionDiscount,
              value: '-${Formatters.money(invoice.discount, locale)}',
            ),
          const Divider(height: AppSpacing.lg),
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
          if (invoice.remainingAmount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            InfoRow(
              icon: Icons.description_outlined,
              label: l10n.tuitionTransferMemoLabel,
              value: invoice.transferMemo,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppButton(
                  label: l10n.ptFastCopyAmount,
                  icon: Icons.copy_rounded,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () async {
                    try {
                      await Clipboard.setData(ClipboardData(text: '${invoice.remainingAmount}'));
                    } on Object {
                      return;
                    }
                    if (!context.mounted) return;
                    final formatted = Formatters.money(invoice.remainingAmount, locale);
                    ScaffoldMessenger.maybeOf(context)
                      ?..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.ptFastCopiedAmount(formatted))));
                  },
                ),
                AppButton(
                  label: l10n.tuitionCopyTransferMemo,
                  icon: Icons.assignment_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: () async {
                    final memo = invoice.transferMemo;
                    try {
                      await Clipboard.setData(ClipboardData(text: memo));
                    } on Object {
                      return;
                    }
                    if (!context.mounted) return;
                    ScaffoldMessenger.maybeOf(context)
                      ?..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(content: Text(l10n.tuitionCopiedTransferMemo(memo))));
                  },
                ),
              ],
            ),
          ],
          if (invoice.dueDate != null)
            InfoRow(
              icon: Icons.event_outlined,
              label: l10n.tuitionDueDate,
              value: Formatters.date(invoice.dueDate, locale),
            ),
          if (invoice.note.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text(invoice.note, style: theme.textTheme.bodySmall),
          ],
          if (invoice.cancelReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(invoice.cancelReason, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
        ],
      ),
    );
  }
}

/// Danh sách các lần thanh toán của một hóa đơn học phí (chạm để mở biên lai).
class TuitionPaymentsSection extends StatelessWidget {
  const TuitionPaymentsSection({super.key, required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return switch (state.paymentsStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      LoadStatus.failure when state.paymentsFailure != null => AppCard(
        child: AppErrorState(
          failure: state.paymentsFailure!,
          compact: true,
          onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        ),
      ),
      LoadStatus.empty => AppCard(
        child: Text(
          l10n.tuitionPaymentsEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
      _ => Column(
        children: [
          for (var i = 0; i < state.payments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            AppCard(
              onTap: () =>
                  showTuitionReceiptSheet(context, paymentId: state.payments[i].id, expectedInvoiceId: state.invoiceId),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(Formatters.money(state.payments[i].amount, locale), style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          [
                            if (state.payments[i].receiptNumber.isNotEmpty) state.payments[i].receiptNumber,
                            paymentMethodLabel(context, state.payments[i].method),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          Formatters.dateTime(state.payments[i].paidAt, locale),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.tuitionTapToViewReceipt,
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.receipt_outlined, color: theme.colorScheme.primary),
                ],
              ),
            ),
          ],
        ],
      ),
    };
  }
}

/// Danh sách các khoản điều chỉnh (miễn giảm / phụ thu / hoàn tiền) của hóa đơn.
class TuitionAdjustmentsSection extends StatelessWidget {
  const TuitionAdjustmentsSection({super.key, required this.state});

  final TuitionDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return switch (state.adjustmentsStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
      LoadStatus.failure when state.adjustmentsFailure != null => AppCard(
        child: AppErrorState(
          failure: state.adjustmentsFailure!,
          compact: true,
          onRetry: () => context.read<TuitionDetailBloc>().add(const TuitionDetailRefreshed()),
        ),
      ),
      LoadStatus.empty => AppCard(
        child: Text(
          l10n.tuitionAdjustmentsEmpty,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
      _ => Column(
        children: [
          for (var i = 0; i < state.adjustments.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCardHeader(
                    title: adjustmentPresentation(context, state.adjustments[i].type).chip(dense: true),
                    trailing: Text(
                      Formatters.money(state.adjustments[i].amount, locale),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (state.adjustments[i].reason.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(state.adjustments[i].reason, style: theme.textTheme.bodyMedium),
                  ],
                  if (state.adjustments[i].createdAt != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      Formatters.dateTime(state.adjustments[i].createdAt, locale),
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    };
  }
}
