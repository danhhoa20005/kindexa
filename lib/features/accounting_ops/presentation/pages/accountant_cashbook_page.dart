import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/accountant_cashbook_bloc.dart';
import '../widgets/accountant_alerts_sheet.dart';
import '../widgets/accountant_pending_tx_sheet.dart';
import '../widgets/accountant_quick_report_sheet.dart';
import '../widgets/accountant_tx_detail_sheet.dart';
import '../widgets/accounting_shared_widgets.dart';
import '../widgets/accounting_write_recovery_banner.dart';
import '../widgets/cashbook_views.dart';
import '../widgets/reconciliation_sheet.dart';

/// Tab 4 (`/accountant/cashbook`) — Sổ quỹ, Đối soát quỹ cuối ngày & Nhật ký kiểm toán lương (`AC09`, `AC11`).
class AccountantCashbookPage extends StatelessWidget {
  const AccountantCashbookPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = _readAuthSnapshot(context);
    if (auth.hasAuthBloc && !auth.isAuthenticated) {
      return const SizedBox.shrink();
    }
    final canReadPayrollAudit = !auth.hasAuthBloc || auth.user?.role != UserRole.accountant;
    return BlocProvider(
      create: (_) =>
          sl<AccountantCashbookBloc>()..add(AccountantCashbookStarted(includePayrollAudit: canReadPayrollAudit)),
      child: const AccountantCashbookView(),
    );
  }

  static ({bool hasAuthBloc, bool isAuthenticated, AuthUser? user}) _readAuthSnapshot(BuildContext context) {
    try {
      return context.select<AuthBloc, ({bool hasAuthBloc, bool isAuthenticated, AuthUser? user})>(
        (b) => (hasAuthBloc: true, isAuthenticated: b.state.session != null, user: b.state.session?.user),
      );
    } on ProviderNotFoundException {
      return (hasAuthBloc: false, isAuthenticated: false, user: null);
    }
  }
}

/// Nội dung màn Sổ quỹ & Đối soát (tách riêng khỏi DI để thuận tiện widget test).
class AccountantCashbookView extends StatelessWidget {
  const AccountantCashbookView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantCashbookBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(title: l10n.acctCashbookPageTitle, showBrandLogo: false),
          Expanded(
            child: BlocConsumer<AccountantCashbookBloc, AccountantCashbookState>(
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
                final daily = state.cashbook?.daily ?? const [];
                final todayKey = SchoolTime.todayKey();
                final activeDays = daily
                    .where((d) => d.totals.count > 0 || d.reconciliation != null || d.workDate == todayKey)
                    .toList();
                final reconciledCount = activeDays.where((d) => d.reconciliation != null).length;

                return AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantCashbookStarted(month: state.month)),
                  onRefresh: () async {
                    bloc.add(const AccountantCashbookRefreshed());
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
                              onReload: () => bloc.add(const AccountantCashbookRefreshed()),
                            ),
                          AccountingMonthSwitcher(
                            month: state.month,
                            periodInfo: state.periodInfo,
                            onChanged: (m) => bloc.add(AccountantCashbookMonthChanged(m)),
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
                              onAction: () => bloc.add(const AccountantCashbookRefreshed()),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.acctEntriesStatLabel,
                                value: '${state.cashbook?.totalEntries ?? 0}',
                                accentColor: sem.info,
                              ),
                              HnStatItem(
                                label: l10n.acctReconciliationStatLabel,
                                value: '$reconciledCount/${activeDays.length}',
                                accentColor: reconciledCount == activeDays.length ? sem.success : sem.warning,
                              ),
                              HnStatItem(
                                label: l10n.acctAuditLogStatLabel,
                                value:
                                    '${state.payrollAuditAvailable ? (state.auditTotal > 0 ? state.auditTotal : state.auditLogs.length) : (state.periodInfo?.history.length ?? 0)}',
                                accentColor: Theme.of(context).colorScheme.primary,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                AppButton(
                                  label: l10n.acctPendingTxButton,
                                  icon: Icons.pending_actions_rounded,
                                  variant: AppButtonVariant.tonal,
                                  expand: false,
                                  onPressed: () => showAccountantPendingTransactionsSheet(context, month: state.month),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                AppButton(
                                  label: l10n.acctAlertsTitle,
                                  icon: Icons.warning_amber_rounded,
                                  variant: AppButtonVariant.outlined,
                                  expand: false,
                                  onPressed: () => showAccountantFinancialAlertsSheet(context, month: state.month),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                AppButton(
                                  label: l10n.acctQuickReportTitle,
                                  icon: Icons.bar_chart_rounded,
                                  variant: AppButtonVariant.outlined,
                                  expand: false,
                                  onPressed: () => showAccountantQuickReportSheet(context, month: state.month),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<CashbookSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(AccountantCashbookSegmentChanged(seg)),
                            options: [
                              HnSegmentOption(value: CashbookSegment.ledger, label: l10n.acctCashbookReconTab),
                              HnSegmentOption(value: CashbookSegment.audit, label: l10n.acctPayrollAuditTab),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          LucianSectionSwitcher(
                            sectionKey: ValueKey<CashbookSegment>(state.segment),
                            child: switch (state.segment) {
                              CashbookSegment.ledger => CashbookLedgerView(
                                state: state,
                                onReconcileDay: (day) async {
                                  final input = await showDailyReconciliationSheet(context, day: day);
                                  if (input != null && context.mounted) bloc.add(AccountantReconciliationSaved(input));
                                },
                                onTapEntry: (entry) => showAccountantTransactionDetailSheet(
                                  context,
                                  item: transactionItemFromCashbook(entry),
                                  isPeriodClosed: state.isPeriodClosed,
                                ),
                                onLoadMoreEntries: () => bloc.add(const AccountantCashbookMoreEntriesLoaded()),
                              ),
                              CashbookSegment.audit => PayrollAuditTrailView(
                                logs: state.auditLogs,
                                periodInfo: state.periodInfo,
                                payrollAuditAvailable: state.payrollAuditAvailable,
                                totalCount: state.auditTotal,
                                hasMore: state.hasMoreAudit,
                                loadingMore: state.loadingMoreAudit,
                                onLoadMore: () => bloc.add(const AccountantAuditMoreLoaded()),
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
