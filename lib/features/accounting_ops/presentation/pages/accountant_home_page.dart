import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/accountant_overview_bloc.dart';
import '../widgets/accountant_home_shortcuts.dart';
import '../widgets/accountant_overview_sections.dart';
import '../widgets/accounting_shared_widgets.dart';

/// Tab 1 (`/accountant/home`) — Tổng quan tài chính theo tháng dành cho Kế toán (`AC01`).
class AccountantHomePage extends StatelessWidget {
  const AccountantHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AccountantOverviewBloc>()..add(const AccountantOverviewStarted()),
      child: const AccountantHomeView(),
    );
  }
}

/// Nội dung màn Tổng quan tài chính (tách riêng để thuận tiện widget test).
class AccountantHomeView extends StatelessWidget {
  const AccountantHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantOverviewBloc>();
    final l10n = context.l10n;
    final notificationUnread = watchNotificationUnreadCount(context);
    return Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(
            actions: [
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                LucianBellButton(
                  unreadCount: notificationUnread,
                  tooltip: l10n.acctNotifications,
                  semanticLabel: l10n.acctFinanceNotificationsSemantic,
                  onTap: () async {
                    await context.push(NotificationsPaths.forRole(UserRole.accountant));
                    if (context.mounted) refreshUnreadBadges(context);
                  },
                ),
              if (isTenantModuleEnabled(context, TenantModules.reports))
                HnTopBarIconButton(
                  icon: Icons.assignment_outlined,
                  tooltip: l10n.acctBoardTasksTitle,
                  onTap: () => context.push(StaffTasksPaths.forRole(UserRole.accountant)),
                ),
              const HnRoleAccountButton(role: UserRole.accountant),
            ],
          ),
          Expanded(
            child: BlocBuilder<AccountantOverviewBloc, AccountantOverviewState>(
              builder: (context, state) {
                return AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(AccountantOverviewStarted(month: state.month)),
                  onRefresh: () async {
                    refreshUnreadBadges(context);
                    bloc.add(const AccountantOverviewRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => _OverviewBody(state: state),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({required this.state});

  final AccountantOverviewState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AccountantOverviewBloc>();
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final finance = state.financeReport;

    final totalBilled = state.resolvedTotalBilled;
    final totalPaid = state.resolvedTotalPaid;
    final totalRemaining = state.resolvedTotalRemaining;
    final totalOutflow = state.resolvedTotalOutflow;
    final heroTitleColor = isDark ? AppPalette.sunGlow : context.semantic.warning;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(compact: true, title: l10n.acctHomeTitle),
              AccountingMonthSwitcher(
                month: state.month,
                periodInfo: state.periodInfo,
                onChanged: (m) => bloc.add(AccountantOverviewMonthChanged(m)),
              ),
              if (state.periodInfo?.isClosed ?? false) PeriodClosedBanner(monthLabel: state.month.displayLabel),
              AccountantPartialFailureBanner(
                state: state,
                onRetry: () => bloc.add(const AccountantOverviewRefreshed()),
              ),
              const SizedBox(height: AppSpacing.sm),
              HnStatusHeroCard(
                tone: HnHeroTone.warm,
                eyebrow: l10n.acctHeroCollectedEyebrow,
                headline: totalPaid == null ? l10n.acctNotLoaded : Formatters.money(totalPaid),
                headlineWidget: LucianRollingMetric(
                  value: totalPaid == null ? l10n.acctNotLoaded : Formatters.money(totalPaid),
                  maxLines: 3,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(color: heroTitleColor),
                ),
                progress: finance != null && finance.totalInvoices > 0 && state.financeReportFailure == null
                    ? finance.paidCount / finance.totalInvoices
                    : null,
                subtitle: finance != null
                    ? l10n.acctHeroInvoiceSummary(finance.paidCount, finance.totalInvoices, finance.partialCount)
                    : (state.financeReportFailure != null
                          ? l10n.acctHeroFinanceReportFailed(state.month.periodKey)
                          : l10n.acctHeroDefaultSubtitle),
                badge: AppStatusChip(
                  dense: true,
                  label: l10n.acctPeriodBadge(state.month.periodKey),
                  tone: StatusTone.warning,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AccountantTriageStrip(
                state: state,
                onFindTuition: () => context.go(AppPaths.accountantTuition),
                onOpenCommitments: () => context.go(AppPaths.accountantExpenses),
              ),
              const SizedBox(height: AppSpacing.sm),
              FinanceKpiGrid(
                items: [
                  FinanceKpiItem(
                    label: l10n.acctKpiTotalBilled,
                    value: totalBilled == null ? l10n.acctNotLoaded : Formatters.money(totalBilled),
                    icon: Icons.receipt_long_outlined,
                    tone: totalBilled == null ? StatusTone.warning : StatusTone.primary,
                  ),
                  FinanceKpiItem(
                    label: l10n.acctKpiTuitionCollected,
                    value: totalPaid == null ? l10n.acctNotLoaded : Formatters.money(totalPaid),
                    icon: Icons.check_circle_outline_rounded,
                    tone: totalPaid == null ? StatusTone.warning : StatusTone.success,
                  ),
                  FinanceKpiItem(
                    label: l10n.acctKpiRemainingDebt,
                    value: totalRemaining == null ? l10n.acctNotLoaded : Formatters.money(totalRemaining),
                    icon: Icons.account_balance_wallet_outlined,
                    tone: totalRemaining == null
                        ? StatusTone.warning
                        : (totalRemaining > 0 ? StatusTone.danger : StatusTone.neutral),
                  ),
                  FinanceKpiItem(
                    label: l10n.acctKpiTotalOutflow,
                    value: totalOutflow == null ? l10n.acctNotLoaded : Formatters.money(totalOutflow),
                    icon: Icons.payments_outlined,
                    tone: StatusTone.warning,
                  ),
                ],
              ),
              AccountantHomeQuickSections(month: state.month),
              const SizedBox(height: AppSpacing.sm),
              HnCollapsibleSection(
                key: const ValueKey('accountant_analytics_collapsible'),
                icon: Icons.insert_chart_outlined_rounded,
                title: l10n.mobileDetailAnalyticsTitle,
                subtitle: l10n.mobileDetailAnalyticsSub,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AccountantCashflowChartsSection(state: state),
                    if (finance != null && finance.byClass.isNotEmpty) ...[
                      AppSectionHeader(title: l10n.acctSectionClassCollection),
                      AccountantClassCollectionCard(byClass: finance.byClass),
                    ],
                    AppSectionHeader(title: l10n.acctSectionCommitments),
                    AccountantCommitmentsCard(state: state),
                  ],
                ),
              ),
              if (state.lastUpdated != null) ...[
                const SizedBox(height: AppSpacing.sm),
                LastUpdatedLabel(time: state.lastUpdated),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
