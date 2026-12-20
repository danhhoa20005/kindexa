import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_invoice_detail_bloc.dart';
import 'accountant_invoice_detail_sections.dart';
import 'accountant_student_tuition_sheet.dart';
import 'accounting_status_helpers.dart';

/// Bottom sheet Chi tiết hóa đơn hợp nhất (`AC04`):
/// - Định danh bé/lớp kèm lối mở `AC03` ("Hồ sơ học phí bé")
/// - Chi tiết khoản thu, nhật ký điều chỉnh từ máy chủ, lịch sử thanh toán chạm mở biên lai
/// - Chỉ hiển thị thao tác hợp quyền (`Thu học phí`, `Điều chỉnh khoản phí`) — KHÔNG có nút hủy hóa đơn.
Future<void> showAccountantInvoiceDetailSheet(
  BuildContext context, {
  required AccountantInvoice invoice,
  required bool isPeriodClosed,
  bool canMutate = true,
  VoidCallback? onCollect,
  VoidCallback? onAdjust,
  ValueChanged<InvoicePaymentRecord>? onOpenReceipt,
  ValueChanged<AccountantInvoice>? onSelectHistoryInvoice,
  AccountantInvoiceDetailBloc? detailBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => detailBloc != null
        ? BlocProvider.value(
            value: detailBloc..add(AccountantInvoiceDetailLoaded(invoice.id)),
            child: _InvoiceDetailBody(
              invoice: invoice,
              isPeriodClosed: isPeriodClosed,
              canMutate: canMutate,
              onCollect: onCollect,
              onAdjust: onAdjust,
              onOpenReceipt: onOpenReceipt,
              onSelectHistoryInvoice: onSelectHistoryInvoice,
              detailBloc: detailBloc,
            ),
          )
        : BlocProvider(
            create: (_) => sl<AccountantInvoiceDetailBloc>()..add(AccountantInvoiceDetailLoaded(invoice.id)),
            child: _InvoiceDetailBody(
              invoice: invoice,
              isPeriodClosed: isPeriodClosed,
              canMutate: canMutate,
              onCollect: onCollect,
              onAdjust: onAdjust,
              onOpenReceipt: onOpenReceipt,
              onSelectHistoryInvoice: onSelectHistoryInvoice,
            ),
          ),
  );
}

class _InvoiceDetailBody extends StatelessWidget {
  const _InvoiceDetailBody({
    required this.invoice,
    required this.isPeriodClosed,
    this.canMutate = true,
    this.onCollect,
    this.onAdjust,
    this.onOpenReceipt,
    this.onSelectHistoryInvoice,
    this.detailBloc,
  });

  final AccountantInvoice invoice;
  final bool isPeriodClosed;
  final bool canMutate;
  final VoidCallback? onCollect;
  final VoidCallback? onAdjust;
  final ValueChanged<InvoicePaymentRecord>? onOpenReceipt;
  final ValueChanged<AccountantInvoice>? onSelectHistoryInvoice;
  final AccountantInvoiceDetailBloc? detailBloc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final statusPres = StatusPresentation.invoice(context, invoice.status);
    final overdue = invoice.isOverdue();

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCardHeader(
              title: Text(
                invoice.studentName,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                l10n.acctClassPeriodSubtitle(invoice.className, invoice.period),
                style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
              ),
              trailing: Wrap(
                spacing: AppSpacing.xxs,
                children: [
                  statusPres.chip(dense: true),
                  if (overdue) AppStatusChip(dense: true, label: l10n.acctOverdueChip, tone: StatusTone.danger),
                ],
              ),
            ),
            if (invoice.studentId.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: AppButton(
                  label: l10n.acctStudentTuitionTitle,
                  icon: Icons.person_search_outlined,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: () {
                    final nav = Navigator.of(context);
                    final parentCtx = nav.context;
                    nav.pop();
                    showAccountantStudentTuitionSheet(
                      parentCtx,
                      studentId: invoice.studentId,
                      studentName: invoice.studentName,
                      className: invoice.className,
                      bloc: detailBloc,
                      onSelectInvoice: (selected) {
                        if (onSelectHistoryInvoice != null) {
                          onSelectHistoryInvoice!(selected);
                          return;
                        }
                        final sameInvoice = selected.id == invoice.id;
                        final samePeriod = selected.period == invoice.period;
                        showAccountantInvoiceDetailSheet(
                          parentCtx,
                          invoice: selected,
                          isPeriodClosed: samePeriod ? isPeriodClosed : true,
                          canMutate: canMutate,
                          onCollect: sameInvoice ? onCollect : null,
                          onAdjust: sameInvoice ? onAdjust : null,
                          onOpenReceipt: sameInvoice ? onOpenReceipt : null,
                          detailBloc: detailBloc,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            AccountantInvoiceBreakdownCard(invoice: invoice),
            const SizedBox(height: AppSpacing.sm),
            _InvoiceServerHistorySection(invoiceId: invoice.id, onOpenReceipt: onOpenReceipt),
            if (invoice.canCollect || invoice.canAdjust) ...[
              const SizedBox(height: AppSpacing.md),
              if (invoice.canCollect && onCollect != null)
                AppButton(
                  label: isPeriodClosed ? l10n.acctCollectTuitionClosed : l10n.acctCollectTuition,
                  icon: Icons.payments_outlined,
                  onPressed: (isPeriodClosed || !canMutate)
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onCollect!();
                        },
                ),
              if (invoice.canCollect && onCollect != null && invoice.canAdjust && onAdjust != null)
                const SizedBox(height: AppSpacing.xs),
              if (invoice.canAdjust && onAdjust != null)
                AppButton(
                  label: isPeriodClosed ? l10n.acctAdjustFeeClosed : l10n.acctAdjustFee,
                  icon: Icons.tune_rounded,
                  variant: AppButtonVariant.outlined,
                  onPressed: (isPeriodClosed || !canMutate)
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onAdjust!();
                        },
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InvoiceServerHistorySection extends StatelessWidget {
  const _InvoiceServerHistorySection({required this.invoiceId, this.onOpenReceipt});

  final String invoiceId;
  final ValueChanged<InvoicePaymentRecord>? onOpenReceipt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantInvoiceDetailBloc, AccountantInvoiceDetailState>(
      builder: (context, state) {
        if (state.detailStatus == LoadStatus.loading || state.detailStatus == LoadStatus.initial) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: AppSkeleton(itemCount: 2, showAvatar: false),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.acctAdjustmentLogCount(state.adjustments.length), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (state.adjustmentsFailure != null)
              AppNoticeBanner(
                tone: StatusTone.warning,
                message: l10n.acctAdjustmentLoadFail(failureMessage(l10n, state.adjustmentsFailure!)),
                actionLabel: l10n.acctRetry,
                onAction: () =>
                    context.read<AccountantInvoiceDetailBloc>().add(AccountantInvoiceDetailLoaded(invoiceId)),
              )
            else if (state.adjustments.isEmpty)
              Text(l10n.acctNoAdjustmentsYet, style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted))
            else
              for (final adj in state.adjustments) ...[
                AccountantInvoiceAdjustmentRow(record: adj),
                const SizedBox(height: AppSpacing.xs),
              ],
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.acctPaymentsAndReceiptsCount(state.payments.length), style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            if (state.paymentsFailure != null)
              AppNoticeBanner(
                tone: StatusTone.warning,
                message: l10n.acctPaymentsLoadFail(failureMessage(l10n, state.paymentsFailure!)),
                actionLabel: l10n.acctRetry,
                onAction: () =>
                    context.read<AccountantInvoiceDetailBloc>().add(AccountantInvoiceDetailLoaded(invoiceId)),
              )
            else if (state.payments.isEmpty)
              Text(l10n.acctNoPaymentsYet, style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted))
            else
              for (final pay in state.payments) ...[
                AppCard(
                  onTap: onOpenReceipt == null
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          onOpenReceipt!(pay);
                        },
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: AppCardHeader(
                    title: Text(
                      pay.receiptNumber.isEmpty ? l10n.acctReceiptFallbackTitle : pay.receiptNumber,
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${Formatters.dateTime(pay.paidAt)} · ${AccountingStatusHelpers.paymentMethodLabel(pay.method)}'
                      '${pay.txnRef.isNotEmpty ? l10n.acctTxnRefShort(pay.txnRef) : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.money(pay.amount),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: semantic.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (onOpenReceipt != null)
                          Text(
                            l10n.acctViewReceipt,
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
          ],
        );
      },
    );
  }
}
