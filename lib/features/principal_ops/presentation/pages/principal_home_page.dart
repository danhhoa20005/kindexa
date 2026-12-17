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
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/principal_dashboard_entities.dart';
import '../bloc/principal_dashboard_bloc.dart';
import '../widgets/internal_directive_sheet.dart';
import '../widgets/principal_alerts_sheet.dart';
import '../widgets/principal_attendance_drilldown_sheet.dart';
import '../widgets/principal_dashboard_sections.dart';
import '../widgets/principal_finance_drilldown_sheet.dart';
import '../widgets/principal_home_hero_widgets.dart';
import '../widgets/principal_hr_drilldown_sheet.dart';
import '../widgets/principal_kitchen_drilldown_sheet.dart';
import '../widgets/principal_kpi_widgets.dart';
import '../widgets/principal_sync_scope.dart';

/// Tab 1 (`/principal/home`) — Bảng điều khiển Tổng quan Ban Giám hiệu (`PR01`).
class PrincipalHomePage extends StatelessWidget {
  const PrincipalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrincipalDashboardBloc>()..add(const PrincipalDashboardLoaded()),
      child: const _PrincipalHomeSyncedBody(),
    );
  }
}

class _PrincipalHomeSyncedBody extends StatefulWidget {
  const _PrincipalHomeSyncedBody();

  @override
  State<_PrincipalHomeSyncedBody> createState() => _PrincipalHomeSyncedBodyState();
}

class _PrincipalHomeSyncedBodyState extends State<_PrincipalHomeSyncedBody> {
  int _lastObservedRevision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rev = PrincipalSyncScope.watchRevision(context);
    if (rev != _lastObservedRevision) {
      final hadInitial = _lastObservedRevision != 0 || rev > 0;
      _lastObservedRevision = rev;
      if (hadInitial) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            context.read<PrincipalDashboardBloc>().add(const PrincipalDashboardRefreshed());
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => const PrincipalHomeView();
}

/// Phần hiển thị chính tách khỏi DI để kiểm thử widget độc lập cho cả 2 chế độ `principal` & `vice_principal`.
class PrincipalHomeView extends StatelessWidget {
  const PrincipalHomeView({super.key});

  AuthUser? _readUser(BuildContext context) {
    try {
      return context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _confirmResolveEmergency(BuildContext context, String emergencyId) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.prinResolveEmergencyTitle,
      message: l10n.prinResolveEmergencyMessage,
      confirmLabel: l10n.authOnboardingContinue,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final note = await showAppReasonDialog(
      context,
      title: l10n.prinResolveEmergencyReasonTitle,
      label: l10n.prinResolutionNoteRequiredLabel,
      confirmLabel: l10n.prinConfirmEndEmergency,
    );
    if (note != null && note.trim().isNotEmpty && context.mounted) {
      context.read<PrincipalDashboardBloc>().add(EmergencyModeResolved(id: emergencyId, resolutionNote: note.trim()));
    }
  }

  void _openAlerts(BuildContext context, PrincipalDashboardState state, {required bool isVp}) {
    final bloc = context.read<PrincipalDashboardBloc>();
    showPrincipalOperationalAlertsSheet(
      context,
      isVicePrincipal: isVp,
      alerts: state.alerts,
      alertsFailure: state.alertsFailure,
      onRetry: () => bloc.add(const PrincipalDashboardRefreshed()),
      onOpenApprovals: () => context.go(AppPaths.principalApprovals),
      onOpenAttendance: () => showPrincipalAttendanceDrilldownSheet(context, initialSummary: state.summary),
      onOpenHr: () => showPrincipalHrDrilldownSheet(context, date: state.summary?.today),
      onOpenKitchen: () => showPrincipalKitchenDrilldownSheet(context, initialSummary: state.summary),
      onIncidentMutated: () => bloc.add(const PrincipalDashboardRefreshed()),
    );
  }

  int _pendingApprovalsCount(PrincipalDashboardState state, bool isVicePrincipal) {
    final counters = isVicePrincipal
        ? (state.summary?.academicCareApprovals ?? const <ApprovalCounterItem>[])
        : (state.summary?.executiveApprovals ?? const <ApprovalCounterItem>[]);
    if (counters.isNotEmpty) return counters.fold<int>(0, (sum, item) => sum + item.count);
    final work = state.workCounts;
    if (work != null) return isVicePrincipal ? work.totalVicePrincipal : work.totalExecutive;
    final hr = state.summary?.hr;
    if (hr == null) return 0;
    return hr.pendingLeaveCount + (isVicePrincipal ? 0 : (hr.payrollPendingCount ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = _readUser(context);
    final hrInternalEnabled = isTenantModuleEnabled(context, TenantModules.hr);
    final notificationUnread = watchNotificationUnreadCount(context);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocConsumer<PrincipalDashboardBloc, PrincipalDashboardState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<PrincipalDashboardBloc>();
        final isVp = (user?.isVicePrincipal ?? false) || (state.summary?.isVicePrincipalMode ?? false);
        final actorName = state.summary?.actorName.isNotEmpty == true
            ? state.summary!.actorName
            : (user?.displayName ?? l10n.prinRoleSchoolBoard);
        final pendingTotal = _pendingApprovalsCount(state, isVp);
        final summary = state.summary;
        final headingSubtitle = isVp
            ? l10n.prinVpWorkspaceSubtitle
            : '$actorName · ${summary?.campus.isNotEmpty == true ? summary!.campus : l10n.authBrandShort}'
                  '${summary?.today.isNotEmpty == true ? ' · ${Formatters.dateKeyDisplay(summary!.today)}' : ''}';

        void openAttendance() => showPrincipalAttendanceDrilldownSheet(context, initialSummary: summary);
        void openHr() => showPrincipalHrDrilldownSheet(context, date: summary?.today);
        void openFinance() => showPrincipalFinanceDrilldownSheet(context, isVicePrincipal: isVp, month: state.month);
        void openKitchen() => showPrincipalKitchenDrilldownSheet(context, initialSummary: summary);

        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                actions: [
                  if (isTenantModuleEnabled(context, TenantModules.notifications))
                    LucianBellButton(
                      unreadCount: notificationUnread,
                      tooltip: l10n.prinSystemNotifications,
                      semanticLabel: l10n.prinSystemNotifications,
                      onTap: () async {
                        await context.push(NotificationsPaths.forRole(UserRole.principal));
                        if (context.mounted) refreshUnreadBadges(context);
                      },
                    ),
                  if (isTenantModuleEnabled(context, TenantModules.reports))
                    HnTopBarIconButton(
                      icon: Icons.assignment_ind_outlined,
                      tooltip: l10n.prinQuickAssignTasks,
                      onTap: () => context.push(StaffTasksPaths.forRole(UserRole.principal)),
                    ),
                  if (hrInternalEnabled)
                    HnTopBarIconButton(
                      icon: Icons.campaign_outlined,
                      tooltip: l10n.prinSendInternalDirective,
                      onTap: () => showInternalDirectiveSheet(context, bloc: bloc),
                    ),
                ],
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => bloc.add(const PrincipalDashboardLoaded()),
                  onRefresh: () async {
                    refreshUnreadBadges(context);
                    bloc.add(const PrincipalDashboardRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            HnPageHeading(
                              compact: true,
                              title: isVp ? l10n.prinVpHomeTitle : l10n.prinHomeTitle,
                              subtitle: headingSubtitle,
                            ),
                            if (state.month.isNotEmpty) ...[
                              PrincipalMonthSelector(
                                month: state.month,
                                onChanged: (m) => bloc.add(PrincipalDashboardLoaded(month: m)),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (state.activeEmergency != null && state.activeEmergency!.isActive) ...[
                              EmergencyActiveBanner(
                                emergency: state.activeEmergency!,
                                busy: state.submitStatus == SubmitStatus.submitting,
                                onResolve: () => _confirmResolveEmergency(context, state.activeEmergency!.id),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (state.summaryFailure != null) ...[
                              AppNoticeBanner(
                                tone: StatusTone.warning,
                                title: l10n.prinHomePartialSummaryError,
                                message: failureMessage(l10n, state.summaryFailure!),
                                actionLabel: l10n.commonRetry,
                                onAction: () => bloc.add(const PrincipalDashboardRefreshed()),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (state.alerts != null) ...[
                              PrincipalUrgentRollingBanner(
                                alerts: state.alerts!,
                                isVicePrincipal: isVp,
                                onOpenApprovals: () => _openAlerts(context, state, isVp: isVp),
                                onOpenOperations: () => _openAlerts(context, state, isVp: isVp),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
                            if (summary != null) ...[
                              PrincipalHomeHeroCard(summary: summary, isVicePrincipal: isVp, onTap: openAttendance),
                              const SizedBox(height: AppSpacing.sm),
                              PrincipalHomeStatStrip(
                                summary: summary,
                                isVicePrincipal: isVp,
                                pendingTotal: pendingTotal,
                                onOpenAttendance: openAttendance,
                                onOpenApprovals: () => context.go(AppPaths.principalApprovals),
                                onOpenFinance: openFinance,
                                onOpenKitchen: openKitchen,
                              ),
                            ],
                            PrincipalApprovalsAndAlertsSection(
                              isVicePrincipal: isVp,
                              summary: summary,
                              workCounts: state.workCounts,
                              alerts: state.alerts,
                              workFailure: state.workFailure,
                              alertsFailure: state.alertsFailure,
                              onRetry: () => bloc.add(const PrincipalDashboardRefreshed()),
                              onOpenApprovals: () => context.go(AppPaths.principalApprovals),
                              onOpenOperations: () => context.go(AppPaths.principalOperations),
                              onOpenAlertsSheet: () => _openAlerts(context, state, isVp: isVp),
                            ),
                            AppSectionHeader(title: l10n.prinQuickActionsHeader, topPadding: AppSpacing.sm),
                            PrincipalQuickActionsRow(
                              showInternalDirective: hrInternalEnabled,
                              onOpenTasks: () => context.push(StaffTasksPaths.forRole(UserRole.principal)),
                              onOpenClassAnnouncements: () => context.push(AnnouncementsPaths.principalList),
                              onOpenNotifications: () => context.push(NotificationsPaths.forRole(UserRole.principal)),
                              onSendDirective: () => showInternalDirectiveSheet(context, bloc: bloc),
                            ),
                            if (summary != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              HnCollapsibleSection(
                                key: const ValueKey('principal_kpi_collapsible'),
                                icon: Icons.analytics_outlined,
                                title: l10n.mobileDetailAnalyticsTitle,
                                subtitle: l10n.mobileDetailAnalyticsSub,
                                child: ExecutiveKpiOverviewSection(
                                  summary: summary,
                                  isVicePrincipal: isVp,
                                  onOpenAttendance: openAttendance,
                                  onOpenHr: openHr,
                                  onOpenFinance: isVp ? null : openFinance,
                                  onOpenKitchen: openKitchen,
                                ),
                              ),
                            ],
                            if (state.lastUpdated != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              LastUpdatedLabel(time: state.lastUpdated),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
