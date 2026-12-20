import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../bloc/guard_logs_bloc.dart';
import '../widgets/guard_deliveries_tab.dart';
import '../widgets/guard_gate_log_sheet.dart';
import '../widgets/guard_security_access_gate.dart';
import '../widgets/guard_visitors_tab.dart';

/// Tab 3 (`/guard/logs`) — **Khách ra vào & Giao nhận hàng NCC**.
class GuardVisitorsDeliveriesPage extends StatelessWidget {
  const GuardVisitorsDeliveriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isNonSecuritySupportStaffOf(context)) {
      final l10n = context.l10n;
      return GuardSecurityLockedScaffold(title: l10n.guardLogsTitle, featureDescription: l10n.guardLogsLockedDesc);
    }
    return BlocProvider(
      create: (_) => sl<GuardLogsBloc>()..add(const GuardLogsLoaded()),
      child: const GuardVisitorsDeliveriesView(),
    );
  }
}

class GuardVisitorsDeliveriesView extends StatelessWidget {
  const GuardVisitorsDeliveriesView({super.key, this.now});

  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isNonSecuritySupportStaffOf(context)) {
      return GuardSecurityLockedScaffold(title: l10n.guardLogsTitle, featureDescription: l10n.guardLogsLockedDesc);
    }
    final todayKey = SchoolTime.todayKey(now);
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<GuardLogsBloc, GuardLogsState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.feedbackMessage != null) {
          showLucianPopupToast(context, message: state.feedbackMessage!, tone: LucianToastTone.success);
        } else if (state.submitStatus == SubmitStatus.failure && state.submitFailure != null && !state.unknownOutcome) {
          showLucianPopupToast(
            context,
            message: failureMessage(l10n, state.submitFailure!),
            tone: LucianToastTone.error,
          );
        }
      },
      child: Scaffold(
        body: BlocBuilder<GuardLogsBloc, GuardLogsState>(
          builder: (context, state) {
            final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? SchoolTime.now(now);
            final isToday = state.dateKey.isEmpty || state.dateKey == todayKey;

            return Column(
              children: [
                HnManagementTopBar(
                  title: l10n.guardLogsTitle,
                  showBrandLogo: false,
                  actions: [
                    HnTopBarIconButton(
                      icon: Icons.history_rounded,
                      tooltip: l10n.guardGateLogTitle,
                      semanticLabel: l10n.guardGateLogTitle,
                      onTap: () => showGuardGateLogSheet(context, initialDateKey: state.dateKey),
                    ),
                  ],
                ),
                AppResponsiveFrame(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppDateSelector(
                          date: selectedDate,
                          onChanged: (d) =>
                              context.read<GuardLogsBloc>().add(GuardLogsLoaded(dateKey: SchoolTime.dateKey(d))),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        HnSegmentedTabs<GuardLogsSegment>(
                          selected: state.segment,
                          onChanged: (seg) => context.read<GuardLogsBloc>().add(GuardLogsSegmentChanged(seg)),
                          options: [
                            HnSegmentOption(value: GuardLogsSegment.visitors, label: l10n.guardLogsVisitorsTab),
                            HnSegmentOption(value: GuardLogsSegment.deliveries, label: l10n.guardLogsDeliveriesTab),
                          ],
                        ),
                        if (state.unknownOutcome) ...[
                          const SizedBox(height: AppSpacing.xs),
                          AppUnknownWriteState(
                            title: l10n.guardUnknownOutcomeTitle,
                            message: l10n.guardUnknownOutcomeFallback,
                            reconcileLabel: l10n.guardReloadStatusBtn,
                            onReconcile: () => context.read<GuardLogsBloc>().add(const GuardLogsRefreshed()),
                          ),
                        ],
                        if (state.partialFailure != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          LucianInlineAlert(
                            tone: LucianAlertTone.warning,
                            title: l10n.commonStaleData,
                            message: failureMessage(l10n, state.partialFailure!),
                            action: AppButton(
                              label: l10n.commonRetry,
                              variant: AppButtonVariant.outlined,
                              expand: false,
                              onPressed: () => context.read<GuardLogsBloc>().add(const GuardLogsRefreshed()),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => context.read<GuardLogsBloc>().add(GuardLogsLoaded(dateKey: state.dateKey)),
                    onRefresh: () async {
                      final bloc = context.read<GuardLogsBloc>()..add(const GuardLogsRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => AppResponsiveFrame(
                      child: LucianSectionSwitcher(
                        sectionKey: ValueKey<GuardLogsSegment>(state.segment),
                        child: state.segment == GuardLogsSegment.visitors
                            ? GuardVisitorsTab(state: state, isToday: isToday)
                            : GuardDeliveriesTab(state: state, isToday: isToday),
                      ),
                    ),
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
