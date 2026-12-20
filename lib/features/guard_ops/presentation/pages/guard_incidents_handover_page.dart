import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/guard_safety_bloc.dart';
import '../widgets/guard_emergency_banner.dart';
import '../widgets/guard_gate_log_sheet.dart';
import '../widgets/guard_handovers_tab.dart';
import '../widgets/guard_incidents_tab.dart';
import '../widgets/guard_safety_sheets.dart';
import '../widgets/guard_security_access_gate.dart';

/// Tab 4 (`/guard/safety`) — **Sự cố an ninh, Bàn giao ca & Chế độ khẩn cấp**.
class GuardIncidentsHandoverPage extends StatelessWidget {
  const GuardIncidentsHandoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isNonSecuritySupportStaffOf(context)) {
      final l10n = context.l10n;
      return GuardSecurityLockedScaffold(title: l10n.guardSafetyTitle, featureDescription: l10n.guardSafetyLockedDesc);
    }
    final userId = _readUserId(context);
    return BlocProvider(
      create: (_) => sl<GuardSafetyBloc>()..add(const GuardSafetyLoaded()),
      child: GuardIncidentsHandoverView(currentUserId: userId),
    );
  }

  static String _readUserId(BuildContext context) {
    try {
      return context.select<AuthBloc, String>((b) => b.state.session?.user.id ?? '');
    } on ProviderNotFoundException {
      return '';
    }
  }
}

class GuardIncidentsHandoverView extends StatelessWidget {
  const GuardIncidentsHandoverView({super.key, this.currentUserId = ''});

  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isNonSecuritySupportStaffOf(context)) {
      return GuardSecurityLockedScaffold(title: l10n.guardSafetyTitle, featureDescription: l10n.guardSafetyLockedDesc);
    }
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<GuardSafetyBloc, GuardSafetyState>(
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
        body: BlocBuilder<GuardSafetyBloc, GuardSafetyState>(
          builder: (context, state) {
            return Column(
              children: [
                HnManagementTopBar(
                  title: l10n.guardSafetyTitle,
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
                    child: HnSegmentedTabs<GuardSafetySegment>(
                      selected: state.segment,
                      onChanged: (seg) => context.read<GuardSafetyBloc>().add(GuardSafetySegmentChanged(seg)),
                      options: [
                        HnSegmentOption(value: GuardSafetySegment.incidents, label: l10n.guardSafetyIncidentsTab),
                        HnSegmentOption(value: GuardSafetySegment.handovers, label: l10n.guardSafetyHandoversTab),
                      ],
                    ),
                  ),
                ),
                if (state.unknownOutcome)
                  AppResponsiveFrame(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                      child: AppNoticeBanner(
                        tone: StatusTone.warning,
                        icon: Icons.help_outline_rounded,
                        title: l10n.guardUnknownOutcomeTitle,
                        message: l10n.guardUnknownOutcomeFallback,
                        actionLabel: l10n.guardReloadStatusBtn,
                        onAction: () => context.read<GuardSafetyBloc>().add(const GuardSafetyRefreshed()),
                      ),
                    ),
                  ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => context.read<GuardSafetyBloc>().add(const GuardSafetyLoaded()),
                    onRefresh: () async {
                      final bloc = context.read<GuardSafetyBloc>()..add(const GuardSafetyRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (state.activeEmergency != null && state.activeEmergency!.isActive)
                                GuardEmergencyBanner(
                                  emergency: state.activeEmergency!,
                                  busy: state.isSubmitting || state.unknownOutcome,
                                  onResolve: () => showGuardEmergencyResolveSheet(
                                    context,
                                    bloc: context.read<GuardSafetyBloc>(),
                                    emergency: state.activeEmergency!,
                                  ),
                                )
                              else
                                _EmergencyPanicCard(
                                  busy: state.isSubmitting || state.unknownOutcome,
                                  onActivate: () =>
                                      showGuardEmergencyActivateSheet(context, bloc: context.read<GuardSafetyBloc>()),
                                ),
                              if (state.emergencyFailure != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                LucianInlineAlert(
                                  tone: LucianAlertTone.warning,
                                  title: l10n.commonStaleData,
                                  message: failureMessage(l10n, state.emergencyFailure!),
                                  action: AppButton(
                                    label: l10n.commonRetry,
                                    variant: AppButtonVariant.outlined,
                                    expand: false,
                                    onPressed: () => context.read<GuardSafetyBloc>().add(const GuardSafetyRefreshed()),
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              LucianSectionSwitcher(
                                sectionKey: ValueKey<GuardSafetySegment>(state.segment),
                                child: state.segment == GuardSafetySegment.incidents
                                    ? GuardIncidentsTab(state: state)
                                    : GuardHandoversTab(state: state, currentUserId: currentUserId),
                              ),
                            ],
                          ),
                        ),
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

class _EmergencyPanicCard extends StatelessWidget {
  const _EmergencyPanicCard({required this.busy, required this.onActivate});

  final bool busy;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.emergency_rounded,
      title: l10n.guardEmergencyCardTitle,
      message: '$kGuardOnSiteEmergencyNotice\n${l10n.guardEmergencyCardDesc}',
      action: AppButton(
        label: l10n.guardEmergencyActivateBtn,
        icon: Icons.warning_amber_rounded,
        variant: AppButtonVariant.danger,
        loading: busy,
        onPressed: busy ? null : onActivate,
      ),
    );
  }
}
