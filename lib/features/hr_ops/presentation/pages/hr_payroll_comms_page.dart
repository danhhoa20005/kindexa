import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../bloc/hr_payroll_comms_bloc.dart';
import '../widgets/hr_audit_tab.dart';
import '../widgets/hr_internal_comms_tab.dart';
import '../widgets/hr_payroll_tab.dart';
import '../widgets/hr_shared_widgets.dart';

/// Tab 4 (`/hr/payroll`) — Bảng lương nháp, Bảng công, Thông báo nội bộ & Nhật ký kiểm toán HR.
class HrPayrollCommsPage extends StatelessWidget {
  const HrPayrollCommsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final hrEnabled = isTenantModuleEnabled(context, TenantModules.hr);
    final timekeepingEnabled = isTenantModuleEnabled(context, TenantModules.timekeeping);
    return BlocProvider(
      create: (_) =>
          sl<HrPayrollCommsBloc>()
            ..add(HrPayrollCommsStarted(hrEnabled: hrEnabled, timekeepingEnabled: timekeepingEnabled)),
      child: const HrPayrollCommsView(),
    );
  }
}

/// Nội dung màn Tab 4 Lương & Nội bộ (tách riêng cho widget test).
class HrPayrollCommsView extends StatelessWidget {
  const HrPayrollCommsView({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final l10n = context.l10n;

    return BlocListener<HrPayrollCommsBloc, HrPayrollCommsState>(
      listenWhen: (p, c) => p.actionMessage != c.actionMessage || p.actionFailure != c.actionFailure,
      listener: (context, state) {
        if (state.actionMessage != null || state.actionFailure != null) {
          showHrFeedbackToast(context, message: state.actionMessage, failure: state.actionFailure);
          bloc.add(const HrPayrollCommsFeedbackCleared());
        }
      },
      child: Scaffold(
        body: Column(
          children: [
            HnManagementTopBar(title: l10n.hrOpsTimesheetTopTitle, showBrandLogo: false),
            Expanded(
              child: BlocBuilder<HrPayrollCommsBloc, HrPayrollCommsState>(
                builder: (context, state) {
                  return AsyncContent(
                    status: state.status,
                    failure: state.failure,
                    onRetry: () => bloc.add(HrPayrollCommsStarted(month: state.month)),
                    onRefresh: () async {
                      bloc.add(const HrPayrollCommsRefreshed());
                      await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                    },
                    builder: (context) => _PayrollCommsBody(state: state),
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

class _PayrollCommsBody extends StatelessWidget {
  const _PayrollCommsBody({required this.state});

  final HrPayrollCommsState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrPayrollCommsBloc>();
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final hrEnabled = isTenantModuleEnabled(context, TenantModules.hr);
    final activeSegment = !hrEnabled && state.segment != HrPayrollCommsSegment.payroll
        ? HrPayrollCommsSegment.payroll
        : state.segment;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HnPageHeading(compact: true, title: l10n.hrOpsTimesheetTitle),
              if (hrEnabled)
                HnSegmentedTabs<HrPayrollCommsSegment>(
                  selected: activeSegment,
                  onChanged: (seg) => bloc.add(HrPayrollCommsSegmentChanged(seg)),
                  options: [
                    HnSegmentOption(value: HrPayrollCommsSegment.payroll, label: l10n.hrOpsTimesheetTab),
                    HnSegmentOption(value: HrPayrollCommsSegment.internal, label: l10n.hrOpsSegInternal),
                    HnSegmentOption(value: HrPayrollCommsSegment.audit, label: l10n.hrOpsSegAudit),
                  ],
                ),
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
                    onPressed: () => bloc.add(const HrPayrollCommsRefreshed()),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              LucianSectionSwitcher(
                sectionKey: ValueKey<HrPayrollCommsSegment>(activeSegment),
                child: switch (activeSegment) {
                  HrPayrollCommsSegment.payroll => HrPayrollTab(state: state),
                  HrPayrollCommsSegment.internal => TenantModuleGate(
                    module: TenantModules.hr,
                    child: HrInternalCommsTab(state: state),
                  ),
                  HrPayrollCommsSegment.audit => TenantModuleGate(
                    module: TenantModules.hr,
                    child: HrAuditTab(state: state),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
