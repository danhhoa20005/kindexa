import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../domain/entities/accounting_detail_entities.dart';
import '../../domain/entities/expense_payroll_entities.dart';
import '../bloc/accountant_expenses_bloc.dart';
import '../widgets/accountant_expense_detail_sheet.dart';
import '../widgets/accountant_pending_tx_sheet.dart';
import '../widgets/accountant_tx_detail_sheet.dart';
import '../widgets/accounting_disburse_sheets.dart';
import '../widgets/accounting_shared_widgets.dart';
import '../widgets/accounting_write_recovery_banner.dart';
import '../widgets/expenses_tabs.dart';
import '../widgets/operating_expense_sheets.dart';
import '../widgets/payroll_action_sheets.dart';
import '../widgets/payroll_tab.dart';
import '../widgets/purchase_expense_sheet.dart';

/// Tab 3 (`/accountant/expenses`) — Quản lý Bảng lương, Chi mua sắm và Chi vận hành (`AC07`–`AC08`).
class AccountantExpensesPayrollPage extends StatelessWidget {
  const AccountantExpensesPayrollPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountantExpensesBloc>()..add(const AccountantExpensesStarted()),
      child: const AccountantExpensesPayrollView(),
    );
  }
}

/// Nội dung màn Chi phí & Bảng lương (tách riêng khỏi DI để thuận tiện widget test).
class AccountantExpensesPayrollView extends StatelessWidget {
  const AccountantExpensesPayrollView({super.key});

  Future<void> _confirmMarkReviewed(BuildContext context, PayrollRecord record) async {
    final bloc = context.read<AccountantExpensesBloc>();
    if (!bloc.state.canMutate) {
      await showPendingExpenseWriteSheet<void>(context, bloc: bloc);
      return;
    }
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.acctSubmitForPrincipalTitle,
      message: l10n.acctSubmitForPrincipalMsg(record.employeeName, record.month, record.year),
      confirmLabel: l10n.acctSubmitForApproval,
      icon: Icons.send_outlined,
    );
    if (ok && context.mounted) {
      bloc.add(AccountantPayrollMarkedReviewed(record.id));
    }
  }

  Widget? _buildSegmentMeter(BuildContext context, AccountantExpensesState state) {
    final l10n = context.l10n;
    final sem = context.semantic;
    if (state.segment == ExpensesSegment.payroll) {
      final list = state.payrollSummary?.payrolls ?? const <PayrollRecord>[];
      if (list.isEmpty) return null;
      final draft = list.where((e) => e.status == 'draft').length;
      final reviewed = list.where((e) => e.status == 'reviewed').length;
      final confirmed = list.where((e) => e.status == 'confirmed').length;
      final paid = list.where((e) => e.status == 'paid').length;
      return LucianSegmentedMeter(
        title: l10n.acctPayrollProgressTitle,
        summaryText: l10n.acctPayslipsCount(list.length),
        segments: [
          LucianMeterSegment(label: l10n.acctMeterPaid, value: paid.toDouble(), valueText: '$paid', color: sem.success),
          LucianMeterSegment(
            label: l10n.acctMeterAwaitingPay,
            value: confirmed.toDouble(),
            valueText: '$confirmed',
            color: sem.info,
          ),
          LucianMeterSegment(
            label: l10n.acctMeterAwaitingPrincipal,
            value: reviewed.toDouble(),
            valueText: '$reviewed',
            color: sem.warning,
          ),
          LucianMeterSegment(
            label: l10n.acctMeterDraft,
            value: draft.toDouble(),
            valueText: '$draft',
            color: sem.neutral,
            isRemainder: true,
          ),
        ],
      );
    }

    final purchaseTotal = state.purchaseExpenses?.total ?? 0;
    final operatingTotal = state.operatingExpenses?.total ?? 0;
    if (purchaseTotal <= 0 && operatingTotal <= 0) return null;
    return LucianSegmentedMeter(
      title: l10n.acctExpenseBreakdownTitle,
      summaryText: Formatters.money(purchaseTotal + operatingTotal),
      segments: [
        LucianMeterSegment(
          label: l10n.acctProcurementLabel,
          value: purchaseTotal.toDouble(),
          valueText: Formatters.money(purchaseTotal),
          color: sem.info,
        ),
        LucianMeterSegment(
          label: l10n.acctOperatingLabel,
          value: operatingTotal.toDouble(),
          valueText: Formatters.money(operatingTotal),
          color: sem.warning,
          isRemainder: true,
        ),
      ],
    );
  }

  Future<void> _openAdjustPayroll(BuildContext context, PayrollRecord record) async {
    final bloc = context.read<AccountantExpensesBloc>();
    if (!bloc.state.canMutate) {
      await showPendingExpenseWriteSheet<void>(context, bloc: bloc);
      return;
    }
    final input = await showPayrollAdjustSheet(context, record: record);
    if (input != null && context.mounted) {
      bloc.add(AccountantPayrollAdjusted(input));
    }
  }

  Future<void> _openPayPayroll(BuildContext context, PayrollRecord record) async {
    final bloc = context.read<AccountantExpensesBloc>();
    if (!bloc.state.canMutate) {
      await showPendingExpenseWriteSheet<void>(context, bloc: bloc);
      return;
    }
    final input = await showPayrollPaySheet(context, record: record);
    if (input != null && context.mounted) {
      bloc.add(AccountantPayrollMarkedPaid(input));
    }
  }

  Future<void> _confirmGeneratePayroll(BuildContext context) async {
    final bloc = context.read<AccountantExpensesBloc>();
    if (!bloc.state.canMutate) {
      await showPendingExpenseWriteSheet<void>(context, bloc: bloc);
      return;
    }
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.acctGeneratePayrollConfirmTitle(bloc.state.month.displayLabel),
      message: l10n.acctGeneratePayrollConfirmMsg,
      confirmLabel: l10n.acctGeneratePayrollBtn,
      icon: Icons.calculate_outlined,
    );
    if (ok && context.mounted) {
      bloc.add(const AccountantPayrollGenerated());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantExpensesBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(
            title: l10n.acctExpensesPayrollPageTitle,
            showBrandLogo: false,
            actions: [
              HnTopBarIconButton(
                icon: Icons.pending_actions_rounded,
                tooltip: l10n.acctPendingTxTitle,
                onTap: () => showAccountantPendingTransactionsSheet(context, month: bloc.state.month),
              ),
            ],
          ),
          Expanded(
            child: BlocConsumer<AccountantExpensesBloc, AccountantExpensesState>(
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
                final meter = _buildSegmentMeter(context, state);
                return AsyncContent(
                  status: (state.pendingWrite != null || state.restoredPendingMarker != null)
                      ? LoadStatus.success
                      : state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantExpensesStarted(month: state.month)),
                  onRefresh: () async {
                    bloc.add(const AccountantExpensesRefreshed());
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
                              onReload: () => bloc.add(const AccountantExpensesRefreshed()),
                            ),
                          if (state.pendingWrite != null || state.restoredPendingMarker != null) ...[
                            PendingExpenseWriteCard(bloc: bloc, state: state),
                            const SizedBox(height: AppSpacing.sm),
                          ],
                          AccountingMonthSwitcher(
                            month: state.month,
                            periodInfo: state.periodInfo,
                            onChanged: (m) => bloc.add(AccountantExpensesMonthChanged(m)),
                          ),
                          if (state.periodInfo?.isClosed ?? false)
                            PeriodClosedBanner(monthLabel: state.month.displayLabel),
                          if (state.partialFailure != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppNoticeBanner(
                              tone: StatusTone.warning,
                              title: l10n.acctPartialData,
                              message: failureMessage(l10n, state.partialFailure!),
                              actionLabel: l10n.acctRetry,
                              onAction: () => bloc.add(const AccountantExpensesRefreshed()),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.acctPayslipsStatLabel,
                                value: '${state.payrollSummary?.totalEmployees ?? 0}',
                                accentColor: sem.success,
                              ),
                              HnStatItem(
                                label: l10n.acctPurchaseOrdersStatLabel,
                                value: '${state.expenseOrders.length}',
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.acctExpenseRequestsStatLabel,
                                value: '${state.operatingRequests.length}',
                                accentColor: sem.warning,
                              ),
                            ],
                          ),
                          if (meter != null) ...[const SizedBox(height: AppSpacing.sm), meter],
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<ExpensesSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(AccountantExpensesSegmentChanged(seg)),
                            options: [
                              HnSegmentOption(value: ExpensesSegment.payroll, label: l10n.acctPayrollLabel),
                              HnSegmentOption(value: ExpensesSegment.purchase, label: l10n.acctPurchaseExpensesLabel),
                              HnSegmentOption(value: ExpensesSegment.operating, label: l10n.acctOperatingExpensesLabel),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          LucianSectionSwitcher(
                            sectionKey: ValueKey<ExpensesSegment>(state.segment),
                            child: switch (state.segment) {
                              ExpensesSegment.payroll => PayrollTab(
                                state: state,
                                onToggleReveal: () => bloc.add(const AccountantSalaryRevealToggled()),
                                onAutoHide: () => bloc.add(const AccountantSalaryHidden()),
                                onGeneratePayroll: () => _confirmGeneratePayroll(context),
                                onOpenSalaryConfigs: () => showAccountantSalaryConfigsSheet(context, bloc: bloc),
                                onAdjustPayroll: (record) => _openAdjustPayroll(context, record),
                                onMarkReviewed: (record) => _confirmMarkReviewed(context, record),
                                onMarkPaid: (record) => _openPayPayroll(context, record),
                                onTapPayroll: (record) => showAccountantPayrollDetailSheet(
                                  context,
                                  record: record,
                                  salaryRevealed: state.salaryRevealed,
                                  isPeriodClosed: state.isPeriodClosed,
                                  onAdjust: () => _openAdjustPayroll(context, record),
                                  onMarkReviewed: () => _confirmMarkReviewed(context, record),
                                  onMarkPaid: () => _openPayPayroll(context, record),
                                ),
                              ),
                              ExpensesSegment.purchase => PurchaseExpensesTab(
                                state: state,
                                onRecordPurchaseExpense: (order) =>
                                    showRecordPurchaseExpenseSheet(context, order: order, bloc: bloc),
                                onTapPurchaseExpense: (record) =>
                                    showAccountantPurchaseExpenseDetailSheet(context, record: record),
                                onTapOrder: (order) => showAccountantTransactionDetailSheet(
                                  context,
                                  item: AccountantTransactionItem(
                                    id: 'po:${order.id}',
                                    kind: AccountantTxKind.purchaseOrder,
                                    title: l10n.acctPoDeliveredWaitingTitle,
                                    counterparty: order.supplierName,
                                    amount: order.remainingAmount,
                                    statusCode: order.status,
                                    code: order.orderCode,
                                    date: order.orderDate,
                                    purchaseOrder: order,
                                  ),
                                  isPeriodClosed: state.isPeriodClosed,
                                  primaryActionLabel: l10n.acctRecordPurchaseExpense,
                                  onPrimaryAction: () =>
                                      showRecordPurchaseExpenseSheet(context, order: order, bloc: bloc),
                                ),
                              ),
                              ExpensesSegment.operating => OperatingExpensesTab(
                                state: state,
                                onCreateRequest: () async {
                                  final input = await showCreateOperatingRequestSheet(context, bloc: bloc);
                                  if (input != null && context.mounted) {
                                    bloc.add(AccountantOperatingRequestCreated(input));
                                  }
                                },
                                onDisburseRequest: (req) =>
                                    showRecordOperatingExpenseSheet(context, request: req, bloc: bloc),
                                onTapOperatingExpense: (record) =>
                                    showAccountantOperatingExpenseDetailSheet(context, record: record),
                                onTapOperatingRequest: (req) => showAccountantTransactionDetailSheet(
                                  context,
                                  item: AccountantTransactionItem(
                                    id: 'op:${req.id}',
                                    kind: AccountantTxKind.operatingRequest,
                                    title: l10n.acctOperatingRequestTitle,
                                    counterparty: req.payee,
                                    amount: req.amount,
                                    statusCode: req.status,
                                    note: req.description,
                                    date: req.paidAt ?? req.reviewedAt ?? req.createdAt,
                                    operatingRequest: req,
                                  ),
                                  isPeriodClosed: state.isPeriodClosed,
                                  primaryActionLabel: req.canDisburse ? l10n.acctDisburseApprovedAction : null,
                                  onPrimaryAction: req.canDisburse
                                      ? () => showRecordOperatingExpenseSheet(context, request: req, bloc: bloc)
                                      : null,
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
