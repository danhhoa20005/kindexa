import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import '../widgets/accountant_invoice_detail_sheet.dart';
import '../widgets/accountant_tx_detail_sheet.dart';
import '../widgets/accounting_shared_widgets.dart';
import '../widgets/accounting_write_recovery_banner.dart';
import '../widgets/tuition_bulk_sheet.dart';
import '../widgets/tuition_debts_schedules_tab.dart';
import '../widgets/tuition_fee_schedule_sheet.dart';
import '../widgets/tuition_invoices_tab.dart';
import '../widgets/tuition_payment_sheets.dart';
import '../widgets/tuition_receipt_sheet.dart';
import '../widgets/tuition_refund_sheets.dart';
import '../widgets/tuition_refunds_tab.dart';

/// Tab 2 (`/accountant/tuition`) — Quản lý Học phí, Thu tiền, Công nợ, Biểu phí & Hoàn phí (`AC02`–`AC04`).
class AccountantTuitionPage extends StatelessWidget {
  const AccountantTuitionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountantTuitionBloc>()..add(const AccountantTuitionStarted()),
      child: const AccountantTuitionView(),
    );
  }
}

/// Nội dung màn hình Học phí & Thu tiền (tách riêng khỏi DI để thuận tiện widget test).
class AccountantTuitionView extends StatefulWidget {
  const AccountantTuitionView({super.key});

  @override
  State<AccountantTuitionView> createState() => _AccountantTuitionViewState();
}

class _AccountantTuitionViewState extends State<AccountantTuitionView> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Mở `AC04` Chi tiết hóa đơn hợp nhất (tích hợp đường dẫn `AC03`, nhật ký điều chỉnh, lịch sử thu và thao tác hợp quyền).
  Future<void> _openInvoiceDetail(BuildContext context, AccountantTuitionState state, AccountantInvoice inv) async {
    final bloc = context.read<AccountantTuitionBloc>();
    final samePeriod = inv.period.isEmpty || inv.period == state.month.periodKey;
    final effectiveClosed = state.isPeriodClosed || !samePeriod;
    await showAccountantInvoiceDetailSheet(
      context,
      invoice: inv,
      isPeriodClosed: effectiveClosed,
      canMutate: state.canMutate,
      onSelectHistoryInvoice: (selected) {
        if (context.mounted) {
          _openInvoiceDetail(context, bloc.state, selected);
        }
      },
      onCollect: () async {
        final input = await showRecordPaymentSheet(context, invoice: inv, bloc: bloc);
        if (input != null && context.mounted) bloc.add(AccountantTuitionPaymentRecorded(input));
      },
      onAdjust: () async {
        final input = await showAdjustInvoiceSheet(context, invoice: inv);
        if (input != null && context.mounted) bloc.add(AccountantTuitionAdjusted(input));
      },
      onOpenReceipt: (payment) async {
        bloc.add(AccountantTuitionReceiptLoaded(payment.id));
        await showInvoiceReceiptSheet(context, bloc: bloc, invoice: inv);
      },
    );
  }

  Future<void> _handleRemindDebts(BuildContext context, AccountantTuitionState state, bool overdueOnly) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: overdueOnly ? l10n.acctRemindOverdueTitle : l10n.acctRemindDebtTitle,
      message: overdueOnly
          ? l10n.acctRemindOverdueMsg(state.month.periodKey)
          : l10n.acctRemindAllDebtMsg(state.month.periodKey),
      confirmLabel: l10n.acctSendNotification,
      icon: Icons.notifications_active_outlined,
    );
    if (ok && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionDebtReminded(overdueOnly: overdueOnly));
    }
  }

  Future<void> _handleSaveSchedule(
    BuildContext context,
    AccountantTuitionState state,
    FeeScheduleEntry? initial,
  ) async {
    final input = await showFeeScheduleSheet(
      context,
      month: state.month,
      classrooms: state.classrooms,
      initial: initial,
    );
    if (input != null && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionFeeScheduleSaved(input));
    }
  }

  Future<void> _handleDeleteSchedule(BuildContext context, FeeScheduleEntry schedule) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.acctDeleteFeeScheduleTitle,
      message: l10n.acctDeleteFeeScheduleMsg(schedule.scopeLabel, schedule.period),
      confirmLabel: l10n.acctDeleteFeeScheduleConfirm,
      destructive: true,
    );
    if (ok && context.mounted) {
      context.read<AccountantTuitionBloc>().add(AccountantTuitionFeeScheduleDeleted(schedule.id));
    }
  }

  Future<void> _handlePayRefund(BuildContext context, TuitionRefundEntry refund) async {
    final bloc = context.read<AccountantTuitionBloc>();
    final input = await showPayRefundSheet(context, refund: refund, bloc: bloc);
    if (input != null && context.mounted) {
      bloc.add(AccountantTuitionRefundPaid(input));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantTuitionBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(title: l10n.acctTuitionPageTitle, showBrandLogo: false),
          Expanded(
            child: BlocConsumer<AccountantTuitionBloc, AccountantTuitionState>(
              listenWhen: (a, b) =>
                  (b.submitStatus == SubmitStatus.success &&
                      b.feedbackMessage != null &&
                      a.feedbackMessage != b.feedbackMessage) ||
                  (b.submitStatus == SubmitStatus.failure &&
                      b.submitFailure != null &&
                      a.submitFailure != b.submitFailure),
              listener: (context, state) {
                if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
                  showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
                } else if (state.submitFailure != null && !isAccountingWriteRecoveryFailure(state.submitFailure)) {
                  showLucianPopupToast(
                    context,
                    message: failureMessage(l10n, state.submitFailure!),
                    tone: LucianToastTone.error,
                  );
                }
              },
              builder: (context, state) {
                return AsyncContent(
                  // Keep the frozen payment and its recovery actions reachable
                  // even when refreshing unrelated dashboard data has failed.
                  status:
                      (state.pendingPayment != null ||
                          state.pendingRefund != null ||
                          state.restoredPendingMarker != null)
                      ? LoadStatus.success
                      : state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantTuitionStarted(month: state.month)),
                  onRefresh: () async {
                    bloc.add(const AccountantTuitionRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs + 2, gutter, AppSpacing.xl),
                        children: [
                          if (state.writeRecoveryFailure != null)
                            AccountingWriteRecoveryBanner(
                              failure: state.writeRecoveryFailure,
                              onReload: () => bloc.add(const AccountantTuitionRefreshed()),
                            ),
                          if (state.pendingPayment != null ||
                              state.pendingRefund != null ||
                              state.restoredPendingMarker != null) ...[
                            PendingTuitionPaymentCard(bloc: bloc, state: state),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          AccountingMonthSwitcher(
                            month: state.month,
                            periodInfo: state.periodInfo,
                            onChanged: (m) => bloc.add(AccountantTuitionMonthChanged(m)),
                          ),
                          if (state.periodInfo?.isClosed ?? false)
                            PeriodClosedBanner(monthLabel: state.month.displayLabel),
                          if (state.partialFailure != null || state.failure != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppNoticeBanner(
                              tone: StatusTone.warning,
                              title: l10n.acctPartialData,
                              message: failureMessage(l10n, state.partialFailure ?? state.failure!),
                              actionLabel: l10n.acctRetry,
                              onAction: () => bloc.add(const AccountantTuitionRefreshed()),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.acctInvoicesLabel,
                                value: '${state.invoiceTotal > 0 ? state.invoiceTotal : state.invoices.length}',
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.acctUnpaidDebtLabel,
                                value: '${state.debtReport?.totalInvoices ?? 0}',
                                accentColor: (state.debtReport?.totalInvoices ?? 0) > 0 ? sem.danger : sem.success,
                              ),
                              HnStatItem(
                                label: l10n.acctRefundLabel,
                                value: '${state.refundRequests.length}',
                                accentColor: sem.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<TuitionSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(AccountantTuitionSegmentChanged(seg)),
                            options: [
                              HnSegmentOption(value: TuitionSegment.invoices, label: l10n.acctInvoicesLabel),
                              HnSegmentOption(value: TuitionSegment.debtsSchedules, label: l10n.acctDebtsAndFeesTab),
                              HnSegmentOption(value: TuitionSegment.refunds, label: l10n.acctRefundLabel),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          LucianSectionSwitcher(
                            sectionKey: ValueKey<TuitionSegment>(state.segment),
                            child: switch (state.segment) {
                              TuitionSegment.invoices => TuitionInvoicesTab(
                                state: state,
                                searchController: _searchCtrl,
                                onClassroomChanged: (id) => bloc.add(AccountantTuitionClassroomChanged(id)),
                                onStatusChanged: (st) => bloc.add(AccountantTuitionStatusFilterChanged(st)),
                                onSearchChanged: (q) => bloc.add(AccountantTuitionSearchChanged(q)),
                                onClearFilters: () {
                                  _searchCtrl.clear();
                                  bloc.add(const AccountantTuitionRefreshed(clearFilters: true));
                                },
                                onOpenBulkCreate: () => showBulkTuitionSheet(
                                  context,
                                  bloc: bloc,
                                  month: state.month,
                                  classrooms: state.classrooms,
                                ),
                                onOpenInvoiceActions: (inv) => _openInvoiceDetail(context, state, inv),
                                onLoadMoreInvoices: () =>
                                    bloc.add(const AccountantTuitionRefreshed(loadMoreInvoices: true)),
                              ),
                              TuitionSegment.debtsSchedules => TuitionDebtsSchedulesTab(
                                state: state,
                                onRemindDebts: (overdueOnly) => _handleRemindDebts(context, state, overdueOnly),
                                onAddOrEditSchedule: (sched) => _handleSaveSchedule(context, state, sched),
                                onDeleteSchedule: (sched) => _handleDeleteSchedule(context, sched),
                                onCollectDebt: (inv) => _openInvoiceDetail(context, state, inv),
                              ),
                              TuitionSegment.refunds => TuitionRefundsTab(
                                state: state,
                                onCreateRefund: () async {
                                  final input = await showCreateRefundSheet(
                                    context,
                                    refundableInvoices: state.refundableInvoices,
                                  );
                                  if (input != null && context.mounted) bloc.add(AccountantTuitionRefundCreated(input));
                                },
                                onPayRefund: (refund) => _handlePayRefund(context, refund),
                                onTapRefund: (refund) => showAccountantTransactionDetailSheet(
                                  context,
                                  item: transactionItemFromRefund(refund),
                                  isPeriodClosed: state.isPeriodClosed,
                                  primaryActionLabel: refund.canPay ? l10n.acctPayRefundAction : null,
                                  onPrimaryAction: refund.canPay ? () => _handlePayRefund(context, refund) : null,
                                ),
                              ),
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
