import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../bloc/hr_attendance_bloc.dart';
import '../widgets/hr_biometrics_tab.dart';
import '../widgets/hr_daily_attendance_tab.dart';
import '../widgets/hr_leave_overview_tab.dart';
import '../widgets/hr_shared_widgets.dart';

/// Tab 3 (`/hr/attendance`) — Chấm công toàn trường, Nghỉ phép & Sinh trắc học.
class HrAttendanceBiometricsPage extends StatelessWidget {
  const HrAttendanceBiometricsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HrAttendanceBloc>()..add(const HrAttendanceStarted()),
      child: const HrAttendanceBiometricsView(),
    );
  }
}

/// Nội dung màn Tab 3 Chấm công & Sinh trắc học (tách riêng cho widget test).
class HrAttendanceBiometricsView extends StatelessWidget {
  const HrAttendanceBiometricsView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
    final l10n = context.l10n;

    return BlocListener<HrAttendanceBloc, HrAttendanceState>(
      listenWhen: (p, c) => p.actionMessage != c.actionMessage || p.actionFailure != c.actionFailure,
      listener: (context, state) {
        if (state.actionMessage != null || state.actionFailure != null) {
          showHrFeedbackToast(context, message: state.actionMessage, failure: state.actionFailure);
          bloc.add(const HrAttendanceFeedbackCleared());
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            HnManagementTopBar(title: l10n.hrOpsAttendanceTopTitle, showBrandLogo: false),
            Expanded(
              child: BlocBuilder<HrAttendanceBloc, HrAttendanceState>(
                builder: (context, state) {
                  return AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    onRetry: () => bloc.add(HrAttendanceStarted(date: state.date)),
                    onRefresh: () async {
                      bloc.add(const HrAttendanceRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (context) => _AttendanceBody(state: state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceBody extends StatelessWidget {
  const _AttendanceBody({required this.state});

  final HrAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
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
              HnPageHeading(compact: true, title: l10n.hrOpsAttendanceTitle),
              HnSegmentedTabs<HrAttendanceSegment>(
                selected: state.segment,
                onChanged: (seg) => bloc.add(HrAttendanceSegmentChanged(seg)),
                options: [
                  HnSegmentOption(
                    value: HrAttendanceSegment.daily,
                    label: l10n.hrOpsAttendanceTab,
                    icon: Icons.access_time_rounded,
                  ),
                  HnSegmentOption(
                    value: HrAttendanceSegment.leave,
                    label: l10n.hrOpsLeaveTab,
                    icon: Icons.event_note_outlined,
                  ),
                  HnSegmentOption(
                    value: HrAttendanceSegment.biometrics,
                    label: l10n.hrOpsSegBiometrics,
                    icon: Icons.face_retouching_natural_rounded,
                  ),
                ],
              ),
              if (state.segment != HrAttendanceSegment.biometrics) ...[
                const SizedBox(height: AppSpacing.sm),
                AppDateSelector(date: state.date, onChanged: (d) => bloc.add(HrAttendanceDateChanged(d))),
              ],
              if (state.partialFailure != null) ...[
                const SizedBox(height: AppSpacing.sm),
                LucianInlineAlert(
                  tone: LucianAlertTone.warning,
                  title: l10n.commonStaleData,
                  message: failureMessage(l10n, state.partialFailure!),
                  action: AppButton(
                    label: l10n.commonRetry,
                    icon: Icons.refresh_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: () => bloc.add(const HrAttendanceRefreshed()),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              LucianSectionSwitcher(
                sectionKey: ValueKey<HrAttendanceSegment>(state.segment),
                child: switch (state.segment) {
                  HrAttendanceSegment.daily => HrDailyAttendanceTab(state: state),
                  HrAttendanceSegment.leave => HrLeaveOverviewTab(state: state),
                  HrAttendanceSegment.biometrics => HrBiometricsTab(state: state),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
