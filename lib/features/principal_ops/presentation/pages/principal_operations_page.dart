import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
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
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/principal_operations_bloc.dart';
import '../widgets/approval_vice_principal_section.dart';
import '../widgets/ops_action_dialogs.dart';
import '../widgets/ops_classes_section.dart';
import '../widgets/ops_classroom_sheets.dart';
import '../widgets/ops_module_drilldown_strip.dart';
import '../widgets/ops_security_section.dart';
import '../widgets/ops_student_sheets.dart';
import '../widgets/principal_sync_scope.dart';

/// Tab 3 (`/principal/operations`) — Điều hành trường: Lớp & HS, Phụ huynh & Hồ sơ, An ninh cổng.
class PrincipalOperationsPage extends StatelessWidget {
  const PrincipalOperationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PrincipalOperationsBloc>()
        ..add(const OperationsStarted())
        ..add(const OpsTeacherContinuityLoaded()),
      child: const PrincipalOperationsView(),
    );
  }
}

class PrincipalOperationsView extends StatefulWidget {
  const PrincipalOperationsView({super.key});

  @override
  State<PrincipalOperationsView> createState() => _PrincipalOperationsViewState();
}

class _PrincipalOperationsViewState extends State<PrincipalOperationsView> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isVicePrincipal(BuildContext context) {
    try {
      return context.read<AuthBloc>().state.session?.user.isVicePrincipal ?? false;
    } on ProviderNotFoundException {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final isVp = _isVicePrincipal(context);

    return BlocConsumer<PrincipalOperationsBloc, PrincipalOperationsState>(
      listenWhen: (a, b) => a.actionTick != b.actionTick,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          PrincipalSyncScope.notifyMutated(context);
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
        final bloc = context.read<PrincipalOperationsBloc>();
        final busy = state.submitStatus == SubmitStatus.submitting;
        return Scaffold(
          floatingActionButton: state.status.hasContent && state.segment == PrincipalOpsSegment.classes
              ? FloatingActionButton.extended(
                  onPressed: busy ? null : () => showCreateClassroomSheet(context, bloc: bloc),
                  isExtended:
                      MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
                  tooltip: l10n.prinCreateClassBtn,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.prinCreateClassBtn),
                )
              : null,
          body: Column(
            children: [
              HnManagementTopBar(title: l10n.prinOpsBarTitle, showBrandLogo: false),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  showLastUpdated: true,
                  onRetry: () => bloc.add(const OperationsStarted()),
                  onRefresh: () async {
                    bloc.add(const OperationsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (context) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          AppSpacing.xxs,
                          gutter,
                          state.segment == PrincipalOpsSegment.classes ? 88 : AppSpacing.xl,
                        ),
                        children: [
                          HnPageHeading(compact: true, title: l10n.prinOpsTitle),
                          _buildSegmentStats(context, state),
                          const SizedBox(height: AppSpacing.sm),
                          HnSegmentedTabs<PrincipalOpsSegment>(
                            selected: state.segment,
                            onChanged: (seg) => bloc.add(OperationsSegmentChanged(seg)),
                            options: [
                              HnSegmentOption(value: PrincipalOpsSegment.classes, label: l10n.prinOpsTabClasses),
                              HnSegmentOption(value: PrincipalOpsSegment.parents, label: l10n.prinOpsTabParents),
                              HnSegmentOption(value: PrincipalOpsSegment.security, label: l10n.prinOpsTabSecurity),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          HnCollapsibleSection(
                            key: const ValueKey('principal_ops_drilldown_collapsible'),
                            icon: Icons.travel_explore_rounded,
                            title: l10n.prinOpsDrilldownHeader,
                            child: OpsModuleDrilldownStrip(
                              isVicePrincipal: isVp,
                              showHeader: false,
                              onIncidentMutated: () => bloc.add(const OperationsRefreshed()),
                            ),
                          ),
                          if (state.partialFailure != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppNoticeBanner(
                              tone: StatusTone.warning,
                              title: l10n.prinHomePartialSummaryError,
                              message: failureMessage(l10n, state.partialFailure!),
                              actionLabel: l10n.commonRetry,
                              onAction: () => bloc.add(const OperationsRefreshed()),
                            ),
                          ],
                          if (state.segment == PrincipalOpsSegment.classes &&
                              state.continuitySummary != null &&
                              state.continuitySummary!.hasAlerts) ...[
                            const SizedBox(height: AppSpacing.sm),
                            LucianInlineAlert(
                              tone: state.continuitySummary!.criticalUnassignedCount > 0
                                  ? LucianAlertTone.danger
                                  : LucianAlertTone.warning,
                              title: l10n.prinContinuityBannerTitle(state.continuitySummary!.alertCount),
                              message: l10n.prinContinuityBannerSub(
                                state.continuitySummary!.criticalUnassignedCount,
                                state.continuitySummary!.absentTeacherClassCount,
                              ),
                              action: AppButton(
                                label: l10n.prinContinuityReconcileAction,
                                icon: Icons.sync_rounded,
                                variant: AppButtonVariant.outlined,
                                expand: false,
                                onPressed: busy ? null : () => bloc.add(const OpsTeacherContinuityReconciled()),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          LucianSectionSwitcher(
                            sectionKey: ValueKey<PrincipalOpsSegment>(state.segment),
                            child: _buildSegment(context, state: state, bloc: bloc, busy: busy),
                          ),
                        ],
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

  Widget _buildSegmentStats(BuildContext context, PrincipalOperationsState state) {
    final l10n = context.l10n;
    final sem = context.semantic;
    return switch (state.segment) {
      PrincipalOpsSegment.classes => HnStatStrip(
        items: [
          HnStatItem(label: l10n.prinStatClassrooms, value: '${state.classrooms.length}', accentColor: sem.success),
          HnStatItem(label: l10n.prinStatStudents, value: '${state.students.length}', accentColor: sem.info),
          HnStatItem(
            label: l10n.prinStatNoHomeroom,
            value: '${state.classrooms.where((c) => c.homeroomTeacherName.isEmpty).length}',
            accentColor: state.classrooms.any((c) => c.homeroomTeacherName.isEmpty) ? sem.warning : sem.success,
          ),
        ],
      ),
      PrincipalOpsSegment.parents => HnStatStrip(
        items: [
          HnStatItem(
            label: l10n.prinStatStudentLeaves,
            value: '${state.studentLeaves.where((e) => e.status == 'pending').length}',
            accentColor: sem.warning,
          ),
          HnStatItem(
            label: l10n.prinStatParentFeedback,
            value: '${state.parentFeedbacks.where((e) => e.status != 'closed').length}',
            accentColor: sem.info,
          ),
          HnStatItem(
            label: l10n.prinStatProfileChanges,
            value: '${state.profileChanges.where((e) => e.status == 'pending').length}',
            accentColor: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
      PrincipalOpsSegment.security => HnStatStrip(
        items: [
          HnStatItem(
            label: l10n.prinStatGateArrived,
            value: '${state.guardDashboard?.arrived ?? 0}/${state.guardDashboard?.enrolled ?? 0}',
            accentColor: sem.success,
          ),
          HnStatItem(
            label: l10n.prinStatVisitorsInside,
            value: '${state.guardDashboard?.visitorsInside ?? 0}',
            accentColor: sem.info,
          ),
          HnStatItem(
            label: l10n.prinStatOpenIncidents,
            value: '${state.incidents.where((i) => i.status != 'closed').length}',
            accentColor: state.incidents.any((i) => i.status != 'closed') ? sem.danger : sem.success,
          ),
        ],
      ),
    };
  }

  Widget _buildSegment(
    BuildContext context, {
    required PrincipalOperationsState state,
    required PrincipalOperationsBloc bloc,
    required bool busy,
  }) => switch (state.segment) {
    PrincipalOpsSegment.classes => OpsClassesSection(
      classrooms: state.classrooms,
      students: state.students,
      selectedClassroomId: state.selectedClassroomId,
      searchQuery: state.searchQuery,
      searchController: _searchCtrl,
      busy: busy,
      onSelectClassroomFilter: (id) =>
          bloc.add(OperationsStudentFilterChanged(classroomId: id, clearClassroom: id == null)),
      onSearchChanged: (q) => bloc.add(OperationsStudentFilterChanged(search: q)),
      onClearStudentFilters: () {
        _searchCtrl.clear();
        bloc.add(const OperationsStudentFilterChanged(clearClassroom: true, search: ''));
      },
      onAssignHomeroom: (cls) =>
          showAssignHomeroomSheet(context, bloc: bloc, classroom: cls, candidates: state.teacherCandidates),
      onChangeStudentStatus: (st) => showChangeStudentStatusSheet(context, bloc: bloc, student: st),
      onTransferStudent: (st) =>
          showTransferStudentSheet(context, bloc: bloc, student: st, classrooms: state.classrooms),
    ),
    PrincipalOpsSegment.parents => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentLeaveListSection(
          items: state.studentLeaves,
          busy: busy,
          onReview: (item, approve) => OpsActionDialogs.reviewStudentLeave(context, item, approve),
        ),
        ParentFeedbackListSection(
          items: state.parentFeedbacks,
          busy: busy,
          onRespond: (item) => OpsActionDialogs.respondFeedback(context, item),
        ),
        ProfileChangeListSection(
          items: state.profileChanges,
          busy: busy,
          onReview: (item, approve) => OpsActionDialogs.reviewProfileChange(context, item, approve),
        ),
      ],
    ),
    PrincipalOpsSegment.security => OpsSecuritySection(
      busy: busy,
      dashboard: state.guardDashboard,
      incidents: state.incidents,
      activeEmergency: state.activeEmergency,
      onAcknowledgeIncident: (item) => bloc.add(SecurityIncidentAcknowledged(item.id)),
      onCloseIncident: (item) => OpsActionDialogs.closeIncident(context, item),
      onResolveEmergency: (em) => OpsActionDialogs.resolveEmergency(context, em),
      onIncidentMutated: () => bloc.add(const OperationsRefreshed()),
    ),
  };
}
