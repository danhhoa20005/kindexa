import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_bell_button.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../bloc/hr_directory_bloc.dart';
import '../bloc/hr_today_ops_bloc.dart';
import '../widgets/hr_accounts_tab.dart';
import '../widgets/hr_employees_tab.dart';
import '../widgets/hr_home_overview_section.dart';
import '../widgets/hr_home_triage_card.dart';
import '../widgets/hr_shared_widgets.dart';

/// Tab 1 (`/hr/home`) — Trung tâm điều hành HR, Hồ sơ nhân sự & Tài khoản nội bộ (`HR01`).
class HrHomePage extends StatelessWidget {
  const HrHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<HrDirectoryBloc>()..add(const HrDirectoryStarted())),
        BlocProvider(create: (_) => sl<HrTodayOpsBloc>()..add(const HrTodayOpsStarted())),
      ],
      child: const HrHomeView(),
    );
  }
}

/// Nội dung màn Tab 1 Nhân sự (tách riêng để thuận tiện widget test).
class HrHomeView extends StatelessWidget {
  const HrHomeView({super.key, this.currentUserIdOverride});

  final String? currentUserIdOverride;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrDirectoryBloc>();
    final l10n = context.l10n;
    final todayOpsBloc = _maybeTodayOpsBloc(context);
    final currentUserId = currentUserIdOverride ?? readCurrentUserId(context);
    final notificationUnread = watchNotificationUnreadCount(context);

    final body = Scaffold(
      body: Column(
        children: [
          HnManagementTopBar(
            actions: [
              if (isTenantModuleEnabled(context, TenantModules.notifications))
                LucianBellButton(
                  unreadCount: notificationUnread,
                  tooltip: l10n.hrOpsNotifications,
                  semanticLabel: l10n.hrOpsNotificationsSemantic,
                  onTap: () async {
                    await context.push(NotificationsPaths.forRole(UserRole.hr));
                    if (context.mounted) refreshUnreadBadges(context);
                  },
                ),
              if (isTenantModuleEnabled(context, TenantModules.timekeeping))
                HnTopBarIconButton(
                  icon: Icons.fingerprint_rounded,
                  tooltip: l10n.hrOpsPersonalAttendance,
                  onTap: () => context.push(StaffTimekeepingPaths.timekeepingFor(UserRole.hr)),
                ),
              if (isTenantModuleEnabled(context, TenantModules.reports))
                HnTopBarIconButton(
                  icon: Icons.assignment_outlined,
                  tooltip: l10n.hrOpsBoardTasks,
                  onTap: () => context.push(StaffTasksPaths.forRole(UserRole.hr)),
                ),
              const HnRoleAccountButton(role: UserRole.hr),
            ],
          ),
          Expanded(
            child: BlocBuilder<HrDirectoryBloc, HrDirectoryState>(
              builder: (context, state) {
                return AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () {
                    bloc.add(const HrDirectoryStarted());
                    todayOpsBloc?.add(const HrTodayOpsStarted());
                  },
                  onRefresh: () async {
                    refreshUnreadBadges(context);
                    bloc.add(const HrDirectoryRefreshed());
                    todayOpsBloc?.add(const HrTodayOpsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) =>
                      _HrDirectoryBody(state: state, currentUserId: currentUserId, todayOpsBloc: todayOpsBloc),
                );
              },
            ),
          ),
        ],
      ),
    );

    final withDirListener = BlocListener<HrDirectoryBloc, HrDirectoryState>(
      listenWhen: (prev, curr) => prev.actionMessage != curr.actionMessage || prev.actionFailure != curr.actionFailure,
      listener: (context, state) {
        if (state.actionMessage != null || state.actionFailure != null) {
          showHrFeedbackToast(context, message: state.actionMessage, failure: state.actionFailure);
          bloc.add(const HrDirectoryFeedbackCleared());
        }
      },
      child: body,
    );

    if (todayOpsBloc == null) return withDirListener;
    return BlocListener<HrTodayOpsBloc, HrTodayOpsState>(
      bloc: todayOpsBloc,
      listenWhen: (p, c) => p.actionMessage != c.actionMessage || p.actionFailure != c.actionFailure,
      listener: (context, opsState) {
        if (opsState.actionMessage != null || opsState.actionFailure != null) {
          showHrFeedbackToast(context, message: opsState.actionMessage, failure: opsState.actionFailure);
          todayOpsBloc.add(const HrTodayOpsFeedbackCleared());
        }
      },
      child: withDirListener,
    );
  }

  HrTodayOpsBloc? _maybeTodayOpsBloc(BuildContext context) {
    try {
      return context.read<HrTodayOpsBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class _HrDirectoryBody extends StatelessWidget {
  const _HrDirectoryBody({required this.state, required this.currentUserId, this.todayOpsBloc});

  final HrDirectoryState state;
  final String? currentUserId;
  final HrTodayOpsBloc? todayOpsBloc;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrDirectoryBloc>();
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(compact: true, title: l10n.hrOpsHomeTitle),
              HrHomeHeroStrip(state: state),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(child: LastUpdatedLabel(time: state.lastUpdated)),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: PrivacyRevealButton(
                      revealed: state.privacyRevealed,
                      onToggle: () => bloc.add(const HrDirectoryPrivacyToggled()),
                      onAutoHide: () => bloc.add(const HrDirectoryPrivacyHidden()),
                      showLabel: l10n.privacyShowSensitive,
                      hideLabel: l10n.privacyHideSensitive,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (todayOpsBloc != null)
                BlocBuilder<HrTodayOpsBloc, HrTodayOpsState>(
                  bloc: todayOpsBloc,
                  builder: (context, opsState) => HrTodayTriageCard(
                    state: state,
                    todayOpsState: opsState,
                    onCreateReplacement: (draft) => todayOpsBloc!.add(
                      HrTodayOpsReplacementCreated(
                        date: opsState.snapshot?.dateKey ?? '',
                        kind: draft.kind,
                        absentEmployeeId: draft.absentEmployeeId,
                        replacementEmployeeId: draft.replacementEmployeeId,
                        classroomId: draft.classroomId,
                        shiftId: draft.shiftId,
                        note: draft.note,
                      ),
                    ),
                  ),
                )
              else
                HrTodayTriageCard(state: state),
              const SizedBox(height: AppSpacing.sm),
              if (state.partialFailure != null) ...[
                AppNoticeBanner(
                  tone: StatusTone.warning,
                  message: failureMessage(l10n, state.partialFailure!),
                  actionLabel: l10n.commonRetry,
                  onAction: () => bloc.add(const HrDirectoryRefreshed()),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (isTenantModuleEnabled(context, TenantModules.accounts)) ...[
                HnSegmentedTabs<HrDirectorySegment>(
                  selected: state.segment,
                  onChanged: (seg) => bloc.add(HrDirectorySegmentChanged(seg)),
                  options: [
                    HnSegmentOption(
                      value: HrDirectorySegment.employees,
                      label: l10n.hrOpsSegEmployees,
                      icon: Icons.badge_outlined,
                    ),
                    HnSegmentOption(
                      value: HrDirectorySegment.accounts,
                      label: l10n.hrOpsSegAccounts,
                      icon: Icons.manage_accounts_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              LucianSectionSwitcher(
                sectionKey: ValueKey<HrDirectorySegment>(state.segment),
                child:
                    (state.segment == HrDirectorySegment.employees ||
                        !isTenantModuleEnabled(context, TenantModules.accounts))
                    ? HrEmployeesTab(state: state, currentUserId: currentUserId)
                    : HrAccountsTab(state: state, currentUserId: currentUserId),
              ),
              const SizedBox(height: AppSpacing.sm),
              HnCollapsibleSection(
                key: const ValueKey('hr_analytics_collapsible'),
                icon: Icons.bar_chart_rounded,
                title: l10n.mobileDetailAnalyticsTitle,
                subtitle: l10n.mobileDetailAnalyticsSub,
                child: HrHomeAnalyticsSection(state: state),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
