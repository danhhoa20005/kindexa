import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';
import 'accounting_status_helpers.dart';

/// Phân mục 3 của Tab Học phí: Quản lý yêu cầu hoàn học phí và chi trả khoản đã duyệt.
class TuitionRefundsTab extends StatelessWidget {
  const TuitionRefundsTab({
    super.key,
    required this.state,
    required this.onCreateRefund,
    required this.onPayRefund,
    this.onTapRefund,
  });

  final AccountantTuitionState state;
  final VoidCallback onCreateRefund;
  final ValueChanged<TuitionRefundEntry> onPayRefund;
  final ValueChanged<TuitionRefundEntry>? onTapRefund;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isClosed = state.isPeriodClosed;
    final canMutate = state.canMutate;
    final canCreate = state.refundableInvoices.isNotEmpty && !isClosed && canMutate;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.acctRefundRequestsCount(state.refundRequests.length),
                style: theme.textTheme.titleMedium,
              ),
            ),
            AppButton(
              label: l10n.acctCreateRequestBtn,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: canCreate ? onCreateRefund : null,
            ),
          ],
        ),
        if (!canCreate) ...[
          const SizedBox(height: AppSpacing.xs),
          AppNoticeBanner(tone: StatusTone.info, message: l10n.acctRefundEligibleHint),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (state.refundRequests.isEmpty)
          AppEmptyState(
            title: l10n.acctNoRefundRequestsTitle,
            message: l10n.acctNoRefundRequestsMsg,
            icon: Icons.currency_exchange_rounded,
          )
        else
          for (final refund in state.refundRequests) ...[
            _RefundCard(
              refund: refund,
              isPeriodClosed: isClosed,
              canMutate: canMutate,
              semantic: semantic,
              onPay: () => onPayRefund(refund),
              onTap: onTapRefund == null ? null : () => onTapRefund!(refund),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _RefundCard extends StatelessWidget {
  const _RefundCard({
    required this.refund,
    required this.isPeriodClosed,
    this.canMutate = true,
    required this.semantic,
    required this.onPay,
    this.onTap,
  });

  final TuitionRefundEntry refund;
  final bool isPeriodClosed;
  final bool canMutate;
  final SemanticColors semantic;
  final VoidCallback onPay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (label, tone, icon) = AccountingStatusHelpers.requestStatus(refund.status);
    // SECURITY: Nút chi trả CHỈ bật khi Ban Giám hiệu đã phê duyệt (`approved`), kỳ đang mở và không kẹt đối soát.
    final canPayNow = refund.canPay && !isPeriodClosed && canMutate;

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              refund.studentName.isEmpty ? l10n.acctInvoiceNumberHash(refund.invoiceId) : refund.studentName,
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              '${refund.className}${refund.period.isNotEmpty ? l10n.acctPeriodPrefixDot(refund.period) : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: label, tone: tone, icon: icon),
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyRow(
            label: l10n.acctRefundAmountLabel,
            value: Formatters.money(refund.amount),
            emphasize: true,
            valueColor: semantic.danger,
          ),
          Text(l10n.acctReasonWithText(refund.reason), style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${l10n.acctRequestedByPrefix(refund.requestedByName)}'
            '${refund.reviewedByName.isNotEmpty ? l10n.acctApprovedBySuffix(refund.reviewedByName) : ''}',
            style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
          ),
          if (refund.reviewNote.isNotEmpty)
            Text(
              l10n.acctReviewNoteWithText(refund.reviewNote),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          if (refund.status == 'approved') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: isPeriodClosed ? l10n.acctPeriodClosedChip : l10n.acctPayRefundAction,
              icon: Icons.payments_outlined,
              onPressed: canPayNow ? onPay : null,
            ),
          ],
        ],
      ),
    );
  }
}
