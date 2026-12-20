import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet xem lịch sử thanh toán (`GET /finance/payment/invoice/:id`) và chi tiết biên lai (`GET /finance/receipt/:paymentId`).
Future<void> showInvoiceReceiptSheet(
  BuildContext context, {
  required AccountantTuitionBloc bloc,
  required AccountantInvoice invoice,
}) {
  bloc.add(AccountantTuitionPaymentsLoaded(invoice.id));
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _InvoiceReceiptSheetBody(invoice: invoice),
    ),
  );
}

class _InvoiceReceiptSheetBody extends StatelessWidget {
  const _InvoiceReceiptSheetBody({required this.invoice});

  final AccountantInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantTuitionBloc, AccountantTuitionState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.acctPaymentsAndReceiptsTitle, style: theme.textTheme.titleMedium),
                Text(
                  l10n.acctStudentClassPeriodSubtitle(invoice.studentName, invoice.className, invoice.period),
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.paymentsStatus == LoadStatus.loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: AppSkeleton(itemCount: 2, showAvatar: false),
                  )
                else if (state.invoicePayments.isEmpty)
                  AppEmptyState(
                    title: l10n.acctNoPaymentsTitle,
                    message: l10n.acctInvoiceNoPaymentsMsg,
                    icon: Icons.receipt_outlined,
                  )
                else ...[
                  for (final pay in state.invoicePayments) ...[
                    AppCard(
                      onTap: () => context.read<AccountantTuitionBloc>().add(AccountantTuitionReceiptLoaded(pay.id)),
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppCardHeader(
                            title: Text(
                              pay.receiptNumber.isEmpty ? l10n.acctReceiptFallbackTitle : pay.receiptNumber,
                              style: theme.textTheme.titleSmall,
                            ),
                            subtitle: Text(
                              '${Formatters.dateTime(pay.paidAt)} · ${AccountingStatusHelpers.paymentMethodLabel(pay.method)}',
                              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                            ),
                            trailing: Text(
                              Formatters.money(pay.amount),
                              style: theme.textTheme.titleSmall?.copyWith(color: semantic.success),
                            ),
                          ),
                          if (pay.txnRef.isNotEmpty)
                            Text(
                              l10n.acctTxnCodeLine(pay.txnRef),
                              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                            ),
                          Text(
                            l10n.acctTapToViewReceiptDetail,
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
                if (state.receiptStatus == LoadStatus.loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: AppSkeleton(itemCount: 1, showAvatar: false),
                  )
                else if (state.selectedReceipt != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  _ReceiptDetailCard(receipt: state.selectedReceipt!),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ReceiptDetailCard extends StatelessWidget {
  const _ReceiptDetailCard({required this.receipt});

  final InvoiceReceiptDetail receipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      color: theme.colorScheme.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.acctReceiptHeaderTitle, style: theme.textTheme.titleSmall),
          const Divider(height: AppSpacing.md),
          InfoRow(
            icon: Icons.confirmation_number_outlined,
            label: l10n.acctReceiptNumberLabel,
            value: receipt.receiptNumber,
          ),
          InfoRow(icon: Icons.schedule_rounded, label: l10n.acctTimeLabel, value: Formatters.dateTime(receipt.paidAt)),
          InfoRow(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.acctPaymentTypeLabel,
            value: AccountingStatusHelpers.paymentMethodLabel(receipt.method),
          ),
          if (receipt.txnRef.isNotEmpty)
            InfoRow(icon: Icons.tag_rounded, label: l10n.acctTxnIdLabel, value: receipt.txnRef),
          const Divider(height: AppSpacing.md),
          MoneyRow(label: l10n.acctTuitionBaseLabel, value: Formatters.money(receipt.tuitionBase)),
          MoneyRow(label: l10n.acctMealFeeLabel, value: Formatters.money(receipt.mealFee)),
          if (receipt.busFee > 0) MoneyRow(label: l10n.acctBusFeeShortLabel, value: Formatters.money(receipt.busFee)),
          if (receipt.extraFee > 0) MoneyRow(label: l10n.acctSurchargeLabel, value: Formatters.money(receipt.extraFee)),
          for (final item in receipt.additionalItems) MoneyRow(label: item.name, value: Formatters.money(item.amount)),
          if (receipt.discount > 0)
            MoneyRow(label: l10n.acctDeductionDiscountLabel, value: '-${Formatters.money(receipt.discount)}'),
          const Divider(height: AppSpacing.md),
          MoneyRow(label: l10n.acctThisPaymentAmount, value: Formatters.money(receipt.amount), emphasize: true),
          MoneyRow(
            label: l10n.acctCumulativePaidTotal,
            value: '${Formatters.money(receipt.paidAmount)} / ${Formatters.money(receipt.totalAmount)}',
          ),
        ],
      ),
    );
  }
}
