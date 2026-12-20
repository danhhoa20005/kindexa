import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import '../widgets/guard_arrival_tab.dart';
import '../widgets/guard_pickup_roster_tab.dart';
import '../widgets/guard_qr_otp_tab.dart';
import '../widgets/guard_security_access_gate.dart';

/// Tab 2 (`/guard/gate`) — **Cổng đón trẻ, QR & OTP**.
class GuardGatePickupPage extends StatelessWidget {
  const GuardGatePickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (isNonSecuritySupportStaffOf(context)) {
      final l10n = context.l10n;
      return GuardSecurityLockedScaffold(
        title: l10n.guardGatePickupTitle,
        featureDescription: l10n.guardGatePickupLockedDesc,
      );
    }
    return BlocProvider(
      create: (_) => sl<GuardGatePickupBloc>()..add(const GuardGateStarted()),
      child: const GuardGatePickupView(),
    );
  }
}

class GuardGatePickupView extends StatefulWidget {
  const GuardGatePickupView({super.key, this.clock});

  final DateTime Function()? clock;

  @override
  State<GuardGatePickupView> createState() => _GuardGatePickupViewState();
}

class _GuardGatePickupViewState extends State<GuardGatePickupView> with WidgetsBindingObserver {
  Timer? _dayTimer;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleDayCheck();
  }

  void _scheduleDayCheck() {
    _dayTimer?.cancel();
    final now = SchoolTime.now(_now());
    final elapsed = Duration(hours: now.hour, minutes: now.minute, seconds: now.second);
    _dayTimer = Timer(const Duration(days: 1) - elapsed, _checkDay);
  }

  void _checkDay() {
    if (!mounted) return;
    context.read<GuardGatePickupBloc>().add(const GuardGateClockChecked());
    _scheduleDayCheck();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkDay();
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isNonSecuritySupportStaffOf(context)) {
      return GuardSecurityLockedScaffold(
        title: l10n.guardGatePickupTitle,
        featureDescription: l10n.guardGatePickupLockedDesc,
      );
    }
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return BlocListener<GuardGatePickupBloc, GuardGatePickupState>(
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
        body: BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
          builder: (context, state) {
            final readOnlyRoster = !state.canMutate();
            final readOnlyGate = !state.canMutateGate();
            final canAckUnknown =
                state.pendingWriteReadSucceeded ||
                state.pendingWrite == null ||
                state.pendingWrite?.kind == GuardPendingWriteKind.otp ||
                (state.pendingWrite?.classroomId.isEmpty ?? false);
            return Column(
              children: [
                HnManagementTopBar(title: l10n.guardGatePickupTitle, showBrandLogo: false),
                AppResponsiveFrame(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                    child: HnSegmentedTabs<GuardGateSegment>(
                      selected: state.segment,
                      onChanged: (seg) => context.read<GuardGatePickupBloc>().add(GuardGateSegmentChanged(seg)),
                      options: [
                        HnSegmentOption(value: GuardGateSegment.classroomRoster, label: l10n.guardGateRosterTab),
                        HnSegmentOption(value: GuardGateSegment.gateArrival, label: l10n.guardGateArrivalTab),
                        HnSegmentOption(value: GuardGateSegment.qrAndOtp, label: l10n.guardGateQrOtpTab),
                      ],
                    ),
                  ),
                ),
                if (state.unknownOutcome || (state.isReadOnlyDate() && state.dateKey.isNotEmpty))
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.36),
                    child: SingleChildScrollView(
                      child: AppResponsiveFrame(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (state.unknownOutcome)
                              Padding(
                                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    AppNoticeBanner(
                                      tone: StatusTone.warning,
                                      icon: Icons.help_outline_rounded,
                                      title: l10n.guardUnknownOutcomeTitle,
                                      message: state.pendingWrite?.kind == GuardPendingWriteKind.otp
                                          ? l10n.guardUnknownOtpOutcomeHint
                                          : state.unknownOutcomeMessage ?? l10n.guardUnknownOutcomeFallback,
                                      actionLabel: state.pendingWrite?.kind == GuardPendingWriteKind.otp
                                          ? l10n.acctConfirmLedgerReconciled
                                          : l10n.guardReloadStatusBtn,
                                      onAction: () => context.read<GuardGatePickupBloc>().add(
                                        state.pendingWrite?.kind == GuardPendingWriteKind.otp
                                            ? const GuardGatePendingWriteAcknowledged()
                                            : const GuardGateRefreshed(),
                                      ),
                                    ),
                                    if (canAckUnknown && state.pendingWrite?.kind != GuardPendingWriteKind.otp)
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton.icon(
                                          onPressed: () => context.read<GuardGatePickupBloc>().add(
                                            const GuardGatePendingWriteAcknowledged(),
                                          ),
                                          icon: const Icon(Icons.fact_check_outlined, size: 16),
                                          label: Text(l10n.acctConfirmLedgerReconciled),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            if (state.isReadOnlyDate() && state.dateKey.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                                child: AppNoticeBanner(
                                  tone: StatusTone.warning,
                                  title: l10n.guardReadOnlyChip,
                                  message: l10n.rdPickupPastDateReadOnly,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    showLastUpdated: true,
                    onRetry: () => context.read<GuardGatePickupBloc>().add(const GuardGateStarted()),
                    onRefresh: () async {
                      final bloc = context.read<GuardGatePickupBloc>()..add(const GuardGateRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (_) => AppResponsiveFrame(
                      child: LucianSectionSwitcher(
                        sectionKey: ValueKey<GuardGateSegment>(state.segment),
                        child: switch (state.segment) {
                          GuardGateSegment.classroomRoster => GuardPickupRosterTab(
                            state: state,
                            readOnly: readOnlyRoster,
                          ),
                          GuardGateSegment.gateArrival => GuardArrivalTab(state: state, readOnly: readOnlyGate),
                          GuardGateSegment.qrAndOtp => GuardQrOtpTab(state: state, readOnly: readOnlyGate),
                        },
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
