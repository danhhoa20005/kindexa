import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/accounting_period.dart';
import '../bloc/accountant_pending_queue_bloc.dart';
import 'accountant_tx_detail_sheet.dart';

/// Bottom sheet Giao dịch cần xử lý (`AC05`) — gom các hàng đợi thực tế chờ Kế toán giải ngân/rà soát:
/// hoàn phí đã duyệt, đơn mua đã giao chưa chi hết, đề xuất vận hành đã duyệt, bảng lương đã xác nhận
/// và bút toán sổ quỹ thiếu chứng từ.
///
/// SECURITY: KHÔNG giả lập đối chiếu ngân hàng tự động và KHÔNG có nút phê duyệt trên vai trò Kế toán.
Future<void> showAccountantPendingTransactionsSheet(
  BuildContext context, {
  required AccountingMonth month,
  AccountantPendingQueueBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantPendingQueueLoaded(month)),
            child: _PendingTransactionsBody(month: month),
          )
        : BlocProvider(
            create: (_) => sl<AccountantPendingQueueBloc>()..add(AccountantPendingQueueLoaded(month)),
            child: _PendingTransactionsBody(month: month),
          ),
  );
}

class _PendingTransactionsBody extends StatefulWidget {
  const _PendingTransactionsBody({required this.month});

  final AccountingMonth month;

  @override
  State<_PendingTransactionsBody> createState() => _PendingTransactionsBodyState();
}

class _PendingTransactionsBodyState extends State<_PendingTransactionsBody> {
  AccountantTxKind? _filter;

  List<(AccountantTxKind?, String)> _filters(BuildContext context) {
    final l10n = context.l10n;
    return [
      (null, l10n.acctFilterAll),
      (AccountantTxKind.refund, l10n.acctRefundLabel),
      (AccountantTxKind.purchaseOrder, l10n.acctProcurementLabel),
      (AccountantTxKind.operatingRequest, l10n.acctOperatingLabel),
      (AccountantTxKind.payroll, l10n.acctBarPayrollShort),
      (AccountantTxKind.cashbookEntry, l10n.acctQuickTileCashbook),
    ];
  }

  String _routeForKind(AccountantTxKind kind) => switch (kind) {
    AccountantTxKind.refund => AppPaths.accountantTuition,
    AccountantTxKind.purchaseOrder ||
    AccountantTxKind.operatingRequest ||
    AccountantTxKind.payroll => AppPaths.accountantExpenses,
    AccountantTxKind.cashbookEntry => AppPaths.accountantCashbook,
  };

  String _actionLabelForKind(BuildContext context, AccountantTxKind kind) {
    final l10n = context.l10n;
    return switch (kind) {
      AccountantTxKind.refund => l10n.acctOpenRefundsAction,
      AccountantTxKind.purchaseOrder => l10n.acctOpenPurchaseAction,
      AccountantTxKind.operatingRequest => l10n.acctOpenOperatingAction,
      AccountantTxKind.payroll => l10n.acctOpenPayrollAction,
      AccountantTxKind.cashbookEntry => l10n.acctOpenCashbookTab,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantPendingQueueBloc, AccountantPendingQueueState>(
      builder: (context, state) {
        final visible = _filter == null
            ? state.transactions
            : state.transactions.where((t) => t.kind == _filter).toList(growable: false);

        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCardHeader(
                  title: Text(
                    l10n.acctPendingTxTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    l10n.acctPendingTxCountSubtitle(widget.month.displayLabel, state.transactions.length),
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppNoticeBanner(tone: StatusTone.info, message: l10n.acctPendingTxInfoBanner),
                if (state.hasPartialFailures) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppNoticeBanner(
                    tone: StatusTone.warning,
                    message: l10n.acctPartialSourcesFail(state.failedSources.join(', ')),
                    actionLabel: l10n.acctRetry,
                    onAction: () =>
                        context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(widget.month)),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (kind, label) in _filters(context)) ...[
                        AppFilterChip(
                          label: label,
                          selected: _filter == kind,
                          onSelected: (_) => setState(() => _filter = kind),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.status == LoadStatus.loading || state.status == LoadStatus.initial)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: AppSkeleton(itemCount: 3, showAvatar: false),
                  )
                else if (state.status == LoadStatus.failure && state.failure != null)
                  AppErrorState(
                    failure: state.failure!,
                    onRetry: () =>
                        context.read<AccountantPendingQueueBloc>().add(AccountantPendingQueueLoaded(widget.month)),
                  )
                else if (visible.isEmpty)
                  AppEmptyState(
                    title: l10n.acctPendingTxEmptyTitle,
                    message: l10n.acctPendingTxEmptyMsg,
                    icon: Icons.task_alt_rounded,
                  )
                else
                  for (final tx in visible) ...[
                    _PendingTxCard(
                      item: tx,
                      onTap: () {
                        final parentCtx = Navigator.of(context).context;
                        showAccountantTransactionDetailSheet(
                          context,
                          item: tx,
                          isPeriodClosed: state.isPeriodClosed,
                          primaryActionLabel: _actionLabelForKind(context, tx.kind),
                          onPrimaryAction: () {
                            Navigator.of(context).pop();
                            GoRouter.maybeOf(parentCtx)?.go(_routeForKind(tx.kind));
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PendingTxCard extends StatelessWidget {
  const _PendingTxCard({required this.item, required this.onTap});

  final AccountantTransactionItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final isPayroll = item.kind == AccountantTxKind.payroll;
    final amountText = isPayroll ? PrivacyMask.money(item.amount, revealed: false) : Formatters.money(item.amount);
    final (badgeLabel, badgeTone) = switch (item.kind) {
      AccountantTxKind.refund => (l10n.acctRefundLabel, StatusTone.danger),
      AccountantTxKind.purchaseOrder => (l10n.acctProcurementLabel, StatusTone.info),
      AccountantTxKind.operatingRequest => (l10n.acctOperatingLabel, StatusTone.warning),
      AccountantTxKind.payroll => (l10n.acctBarPayrollShort, StatusTone.primary),
      AccountantTxKind.cashbookEntry => (l10n.acctNeedsReviewShort, StatusTone.warning),
    };

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(item.title, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${item.counterparty}${item.code.isNotEmpty ? ' · ${item.code}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: AppStatusChip(dense: true, label: badgeLabel, tone: badgeTone),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppReadableText(
                  item.issueWarning.isNotEmpty
                      ? item.issueWarning
                      : (item.note.isNotEmpty ? item.note : l10n.acctTapToViewVoucher),
                  preferSingleLine: false,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: item.issueWarning.isNotEmpty ? semantic.warning : semantic.muted,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                amountText,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: item.isInflow ? semantic.success : semantic.danger,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
