import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/principal_approvals_bloc.dart';
import '../widgets/principal_approvals_body.dart';
import '../widgets/principal_approvals_recovery_and_filter.dart';
import '../widgets/principal_decision_history_sheet.dart';
import '../widgets/principal_sync_scope.dart';

/// Tab 2 (`/principal/approvals`) — Trung tâm Phê duyệt hợp nhất cho Hiệu trưởng & Phó Hiệu trưởng (`PR02`).
class PrincipalApprovalsPage extends StatelessWidget {
  const PrincipalApprovalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = maybeAuthBloc(context);
    final session = authBloc?.state.session;
    final user = session?.user;
    final tenant = session?.tenant;
    final isVp = user?.isVicePrincipal ?? false;
    final initialModules = tenant != null ? tenant.enabledModules.toSet() : const <String>{};
    final initialGate = tenant?.moduleGateConfigured ?? false;

    return BlocProvider(
      create: (_) => sl<PrincipalApprovalsBloc>()
        ..add(
          ApprovalsStarted(isVicePrincipal: isVp, enabledModules: initialModules, moduleGateConfigured: initialGate),
        ),
      child: PrincipalApprovalsView(
        isVicePrincipal: isVp,
        currentUserId: user?.id ?? '',
        currentEmployeeCode: user?.employeeCode ?? '',
      ),
    );
  }

  /// Trả `AuthBloc` nếu có trong ngữ cảnh hiện tại; trả `null` trong các widget test dựng cô lập.
  static AuthBloc? maybeAuthBloc(BuildContext context) {
    try {
      return context.read<AuthBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }
}

class PrincipalApprovalsView extends StatefulWidget {
  const PrincipalApprovalsView({
    super.key,
    required this.isVicePrincipal,
    required this.currentUserId,
    this.currentEmployeeCode = '',
  });

  final bool isVicePrincipal;
  final String currentUserId;
  final String currentEmployeeCode;

  @override
  State<PrincipalApprovalsView> createState() => _PrincipalApprovalsViewState();
}

class _PrincipalApprovalsViewState extends State<PrincipalApprovalsView> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _subFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _subFilter = 'all';
    });
  }

  String _badgeLabel(String base, int count) => count > 0 ? '$base ($count)' : base;

  static bool _didTenantModulesChange(AuthState prev, AuthState curr) {
    final currTenant = curr.session?.tenant;
    if (currTenant == null) return false;
    final prevTenant = prev.session?.tenant;
    if (prevTenant == null) return true;
    if (prevTenant.moduleGateConfigured != currTenant.moduleGateConfigured) return true;
    final prevSet = prevTenant.enabledModules.toSet();
    final currSet = currTenant.enabledModules.toSet();
    return prevSet.length != currSet.length || !prevSet.containsAll(currSet);
  }

  Widget _buildSegmentTabs(BuildContext context, PrincipalApprovalsState state) {
    final l10n = context.l10n;
    final bloc = context.read<PrincipalApprovalsBloc>();
    if (widget.isVicePrincipal) {
      final vpLeavesCount = state.staffLeaves.length + state.studentLeaves.where((e) => e.status == 'pending').length;
      final vpParentsCount =
          state.parentFeedbacks.where((e) => e.status != 'closed').length +
          state.profileChanges.where((e) => e.status == 'pending').length;
      final options = [
        for (final seg in state.allowedVpSegments)
          switch (seg) {
            VicePrincipalApprovalSegment.menus => HnSegmentOption(
              value: VicePrincipalApprovalSegment.menus,
              label: _badgeLabel(l10n.prinTabMenus, state.menus.length),
            ),
            VicePrincipalApprovalSegment.leaves => HnSegmentOption(
              value: VicePrincipalApprovalSegment.leaves,
              label: _badgeLabel(l10n.prinTabLeaves, vpLeavesCount),
            ),
            VicePrincipalApprovalSegment.parents => HnSegmentOption(
              value: VicePrincipalApprovalSegment.parents,
              label: _badgeLabel(l10n.prinTabParentsStudents, vpParentsCount),
            ),
          },
      ];
      return HnSegmentedTabs<VicePrincipalApprovalSegment>(
        selected: state.vpSegment,
        onChanged: (seg) {
          setState(() => _subFilter = 'all');
          bloc.add(VicePrincipalSegmentChanged(seg));
        },
        options: options,
      );
    }

    final financeCount =
        state.payrolls.where((p) => p.status == 'reviewed').length +
        state.operatingExpenses.where((e) => e.status == 'pending').length +
        state.refunds.where((r) => r.status == 'pending').length;
    final hrCount = state.staffLeaves.length + state.timekeepingCorrections.length;
    final kitchenCount = state.menus.length + state.kitchenRequests.length + state.procurementRequests.length;
    final options = [
      for (final seg in state.allowedPrincipalSegments)
        switch (seg) {
          PrincipalApprovalSegment.finance => HnSegmentOption(
            value: PrincipalApprovalSegment.finance,
            label: _badgeLabel(l10n.prinTabFinance, financeCount),
          ),
          PrincipalApprovalSegment.hr => HnSegmentOption(
            value: PrincipalApprovalSegment.hr,
            label: _badgeLabel(l10n.prinTabHr, hrCount),
          ),
          PrincipalApprovalSegment.kitchen => HnSegmentOption(
            value: PrincipalApprovalSegment.kitchen,
            label: _badgeLabel(l10n.prinTabKitchenProcurement, kitchenCount),
          ),
        },
    ];
    return HnSegmentedTabs<PrincipalApprovalSegment>(
      selected: state.principalSegment,
      onChanged: (seg) {
        setState(() => _subFilter = 'all');
        bloc.add(PrincipalSegmentChanged(seg));
      },
      options: options,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isVp = widget.isVicePrincipal;
    final hasAuthBloc = PrincipalApprovalsPage.maybeAuthBloc(context) != null;

    final consumer = BlocConsumer<PrincipalApprovalsBloc, PrincipalApprovalsState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          PrincipalSyncScope.notifyMutated(context);
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure &&
            state.submitFailure != null &&
            !isPrincipalWriteRecoveryFailure(state.submitFailure)) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      builder: (context, state) {
        if (state.hasNoEnabledSegments) {
          return ModuleUnavailableView(title: isVp ? l10n.prinVpApprovalsBarTitle : l10n.prinApprovalsBarTitle);
        }

        final bloc = context.read<PrincipalApprovalsBloc>();
        final busy = state.submitStatus == SubmitStatus.submitting || state.writeRecoveryFailure != null;

        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                title: isVp ? l10n.prinVpApprovalsBarTitle : l10n.prinApprovalsBarTitle,
                showBrandLogo: false,
                actions: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    ),
                    onPressed: () => showPrincipalDecisionHistorySheet(context, isVicePrincipal: isVp),
                    icon: const Icon(Icons.history_rounded, size: 18),
                    label: Text(l10n.prinDecisionHistoryBtn, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              Expanded(
                child: NestedScrollView(
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xs),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (state.writeRecoveryFailure != null)
                                  PrincipalWriteRecoveryBanner(
                                    failure: state.writeRecoveryFailure,
                                    onReload: () => bloc.add(const ApprovalsRefreshed()),
                                  ),
                                HnPageHeading(
                                  compact: true,
                                  title: isVp ? l10n.prinVpApprovalsTitle : l10n.prinApprovalsTitle,
                                ),
                                PrincipalApprovalsStatStrip(isVicePrincipal: isVp, state: state),
                                const SizedBox(height: AppSpacing.sm),
                                _buildSegmentTabs(context, state),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  body: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => bloc.add(
                      ApprovalsStarted(
                        isVicePrincipal: isVp,
                        month: state.month,
                        enabledModules: state.enabledModules,
                        moduleGateConfigured: state.moduleGateConfigured,
                      ),
                    ),
                    onRefresh: () async {
                      bloc.add(const ApprovalsRefreshed());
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
                              PrincipalApprovalsSubFilterBar(
                                isVicePrincipal: isVp,
                                state: state,
                                selected: _subFilter,
                                onChanged: (next) => setState(() => _subFilter = next),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              AppSearchBar(
                                controller: _searchCtrl,
                                hint: l10n.prinApprovalsSearchHint,
                                onChanged: (q) => setState(() => _query = q),
                              ),
                              if (state.partialFailure != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                AppNoticeBanner(
                                  tone: StatusTone.warning,
                                  title: l10n.prinApprovalQueueLoadError,
                                  message: failureMessage(l10n, state.partialFailure!),
                                  actionLabel: l10n.commonRetry,
                                  onAction: () => bloc.add(const ApprovalsRefreshed()),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.sm),
                              LucianSectionSwitcher(
                                sectionKey: ValueKey<Object>(isVp ? state.vpSegment : state.principalSegment),
                                child: PrincipalApprovalsBody(
                                  isVicePrincipal: isVp,
                                  currentUserId: widget.currentUserId,
                                  currentEmployeeCode: widget.currentEmployeeCode,
                                  state: state,
                                  busy: busy,
                                  query: _query,
                                  subFilter: _subFilter,
                                  onClearSearch: _clearSearch,
                                ),
                              ),
                            ],
                          ),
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

    if (!hasAuthBloc) return consumer;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: _didTenantModulesChange,
      listener: (context, authState) {
        final tenant = authState.session?.tenant;
        if (tenant == null) return;
        context.read<PrincipalApprovalsBloc>().add(
          ApprovalsModulesChanged(
            enabledModules: tenant.enabledModules.toSet(),
            moduleGateConfigured: tenant.moduleGateConfigured,
          ),
        );
      },
      child: consumer,
    );
  }
}
