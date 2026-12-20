import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_dashboard_bloc.dart';
import '../widgets/guard_emergency_banner.dart';
import '../widgets/guard_home_sections.dart';
import '../widgets/guard_incident_detail_sheet.dart';
import '../widgets/guard_incident_sheet.dart';
import '../widgets/guard_quick_search_sheet.dart';
import '../widgets/guard_support_home_view.dart';
import '../widgets/guard_verification_queue_sheet.dart';
import '../widgets/guard_visitor_delivery_detail_sheet.dart';

/// Tab 1 (`/guard/home`) — **G01 Trực cổng hôm nay**.
///
/// Tự thích ứng theo chức danh (`AuthUser.isNonSecuritySupportStaff`):
/// - Nhân viên hỗ trợ (`nurse`/`cleaner`/`maintenance`/`driver`) hiển thị
///   [GuardSupportHomeView] tinh gọn mà không gọi các API an ninh cổng không cần thiết.
/// - Bảo vệ trực cổng (`security`) hiển thị bảng điều phối trực cổng (KHÔNG có CTA bàn giao trẻ trực tiếp).
class GuardHomePage extends StatelessWidget {
  const GuardHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = _readAuthSnapshot(context);
    if (auth.hasAuthBloc && !auth.isAuthenticated) {
      return const SizedBox.shrink();
    }
    final user = auth.user;
    final isSupportStaff = user?.isNonSecuritySupportStaff ?? false;
    final guardModuleEnabled = !isSupportStaff && isTenantModuleEnabled(context, TenantModules.guard);

    return BlocProvider(
      key: ValueKey('${user?.id}:${user?.position}:$guardModuleEnabled'),
      create: (_) =>
          sl<GuardDashboardBloc>()
            ..add(GuardDashboardLoaded(supportStaffOnly: isSupportStaff, guardModuleEnabled: guardModuleEnabled)),
      child: GuardHomeView(user: user),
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

class GuardHomeView extends StatelessWidget {
  const GuardHomeView({super.key, this.user, this.now});

  final AuthUser? user;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentUser = user;

    if (currentUser != null && currentUser.isNonSecuritySupportStaff) {
      return BlocBuilder<GuardDashboardBloc, GuardDashboardState>(
        builder: (context, state) => GuardSupportHomeView(
          user: currentUser,
          activeEmergency: state.activeEmergency,
          emergencyFailure: state.emergencyFailure,
          onRefresh: () async {
            refreshUnreadBadges(context);
            final bloc = context.read<GuardDashboardBloc>()..add(const GuardDashboardRefreshed());
            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
          },
        ),
      );
    }

    return BlocListener<GuardDashboardBloc, GuardDashboardState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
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
      child: Scaffold(
        body: BlocBuilder<GuardDashboardBloc, GuardDashboardState>(
          builder: (context, state) {
            final notificationUnread = watchNotificationUnreadCount(context);
            return Column(
              children: [
                HnManagementTopBar(
                  actions: [
                    if (isTenantModuleEnabled(context, TenantModules.reports))
                      HnTopBarIconButton(
                        icon: Icons.assignment_outlined,
                        tooltip: l10n.guardBoardTasksTitle,
                        onTap: () => context.push(StaffTasksPaths.forRole(UserRole.guard)),
                      ),
                    if (isTenantModuleEnabled(context, TenantModules.notifications))
                      LucianBellButton(
                        unreadCount: notificationUnread,
                        tooltip: l10n.guardNotifications,
                        semanticLabel: l10n.guardNotifications,
                        onTap: () async {
                          await context.push(NotificationsPaths.forRole(UserRole.guard));
                          if (context.mounted) refreshUnreadBadges(context);
                        },
                      ),
                    const HnRoleAccountButton(role: UserRole.guard),
                  ],
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => context.read<GuardDashboardBloc>().add(const GuardDashboardLoaded()),
                    onRefresh: () async {
                      refreshUnreadBadges(context);
                      final bloc = context.read<GuardDashboardBloc>()..add(const GuardDashboardRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => _SecurityHomeBody(state: state, user: currentUser, now: now),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SecurityHomeBody extends StatelessWidget {
  const _SecurityHomeBody({required this.state, this.user, this.now});

  final GuardDashboardState state;
  final AuthUser? user;
  final DateTime? now;

  Future<void> _confirmVisitorCheckout(
    BuildContext context, {
    required GuardDashboardBloc bloc,
    required GuardVisitor visitor,
  }) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.guardVisitorCheckoutConfirmTitle,
      message: l10n.guardVisitorCheckoutGateConfirmMsg(visitor.fullName),
      confirmLabel: l10n.guardConfirmGateOutBtn,
      icon: Icons.logout_rounded,
    );
    if (ok && context.mounted) {
      bloc.add(GuardDashboardVisitorCheckedOut(visitor.id));
    }
  }

  void _openIncidentDetail(
    BuildContext context, {
    required GuardDashboardBloc bloc,
    required GuardIncident incident,
    required bool busy,
  }) {
    showGuardIncidentDetailSheet(
      context,
      incident: incident,
      busy: busy,
      onUpdateStatus: (nextStatus, note) => bloc.add(
        GuardDashboardIncidentStatusUpdated(
          incidentId: incident.id,
          currentStatus: incident.status,
          nextStatus: nextStatus,
          resolutionNote: note,
        ),
      ),
    );
  }

  void _openVerificationQueue(BuildContext context, {required GuardDashboardBloc bloc, required bool busy}) {
    showGuardVerificationQueueSheet(
      context,
      verificationPickups: state.verificationPickups,
      verificationIncidents: state.verificationIncidents,
      onOpenGate: () => context.go(AppPaths.guardGate),
      onOpenIncident: (inc) => _openIncidentDetail(context, bloc: bloc, incident: inc, busy: busy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardDashboardBloc>();
    final theme = Theme.of(context);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final busy = state.submitStatus == SubmitStatus.submitting;
    final dateDisplay = Formatters.dateKeyDisplay(state.dateKey.isNotEmpty ? state.dateKey : SchoolTime.todayKey(now));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(compact: true, title: l10n.guardHomeTitle(dateDisplay)),
              GuardShiftHeaderBadges(state: state, user: user, now: now),
              const SizedBox(height: AppSpacing.sm),
              if (state.activeEmergency != null && state.activeEmergency!.isActive) ...[
                GuardEmergencyBanner(emergency: state.activeEmergency!),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (state.emergencyFailure != null) ...[
                LucianInlineAlert(
                  tone: LucianAlertTone.warning,
                  title: l10n.commonStaleData,
                  message: failureMessage(l10n, state.emergencyFailure!),
                  action: AppButton(
                    label: l10n.commonRetry,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: () => bloc.add(const GuardDashboardRefreshed()),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              GuardPrimaryActionsBar(
                onQuickSearch: () => showGuardQuickSearchSheet(context),
                onReportIncident: () => showGuardCreateIncidentSheet(
                  context,
                  onSubmit: (params) => bloc.add(GuardDashboardIncidentCreated(params)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              GuardKpiGrid(
                state: state,
                onOpenVerificationQueue: () => _openVerificationQueue(context, bloc: bloc, busy: busy),
              ),
              if (state.openIncidents.isNotEmpty) ...[
                AppSectionHeader(title: l10n.guardHomeOpenIncidentsSection, topPadding: AppSpacing.sm),
                for (final inc in state.openIncidents.take(3)) ...[
                  AppCard(
                    onTap: () => _openIncidentDetail(context, bloc: bloc, incident: inc, busy: busy),
                    semanticLabel: l10n.guardIncidentAtLocationSemantic(inc.location),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: AppCardHeader(
                      title: Text(inc.location, style: theme.textTheme.titleSmall),
                      subtitle: AppReadableText(
                        inc.description,
                        preferSingleLine: false,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: AppStatusChip(
                        label: inc.isHighPriority ? l10n.guardPriorityHigh : l10n.guardStatusOpen,
                        tone: inc.isHighPriority ? StatusTone.danger : StatusTone.warning,
                        dense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
              ],
              AppSectionHeader(title: l10n.guardHomeVisitorsInsideSection, topPadding: AppSpacing.sm),
              GuardInsideVisitorsSection(
                visitors: state.visitorsInside,
                busy: busy,
                onCheckout: (visitor) => _confirmVisitorCheckout(context, bloc: bloc, visitor: visitor),
                onOpenDetail: (visitor) => showGuardVisitorDetailSheet(
                  context,
                  visitor: visitor,
                  busy: busy,
                  onCheckout: () => _confirmVisitorCheckout(context, bloc: bloc, visitor: visitor),
                ),
              ),
              AppSectionHeader(title: l10n.guardHomeLiveScansSection, topPadding: AppSpacing.sm),
              GuardLiveScanStrip(events: state.liveEvents),
              const SizedBox(height: AppSpacing.sm),
              HnCollapsibleSection(
                key: const ValueKey('guard_checklist_collapsible'),
                icon: Icons.fact_check_outlined,
                title: l10n.mobileShiftChecklistTitle,
                child: GuardShiftChecklistCard(state: state),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
