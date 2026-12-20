import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/principal_reports_bloc.dart';
import '../widgets/principal_kpi_widgets.dart';
import '../widgets/principal_report_detail_sheet.dart';
import '../widgets/reports_academic_section.dart';
import '../widgets/reports_executive_section.dart';

/// Tab 4 (`/principal/reports`) — Báo cáo điều hành phân tách Hiệu trưởng / Phó Hiệu trưởng (`PR05` & `PR13`).
class PrincipalReportsPage extends StatelessWidget {
  const PrincipalReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isVp = _isVicePrincipal(context);
    return BlocProvider(
      create: (_) => sl<PrincipalReportsBloc>()..add(ReportsStarted(isVicePrincipal: isVp)),
      child: PrincipalReportsView(isVicePrincipal: isVp),
    );
  }

  static bool _isVicePrincipal(BuildContext context) {
    try {
      return context.read<AuthBloc>().state.session?.user.isVicePrincipal ?? false;
    } on ProviderNotFoundException {
      return false;
    }
  }
}

class PrincipalReportsView extends StatelessWidget {
  const PrincipalReportsView({super.key, required this.isVicePrincipal});

  final bool isVicePrincipal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final execSegments = [
      (ExecutiveReportSegment.finance, l10n.prinTabFinance),
      (ExecutiveReportSegment.quality, l10n.prinReportTabQuality),
      (ExecutiveReportSegment.absence, l10n.prinReportTabAbsence),
      (ExecutiveReportSegment.servings, l10n.prinReportTabServings),
      (ExecutiveReportSegment.securityAudit, l10n.prinReportTabSecurityHr),
    ];

    return BlocBuilder<PrincipalReportsBloc, PrincipalReportsState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalReportsBloc>();
        return Scaffold(
          body: Column(
            children: [
              HnManagementTopBar(
                title: isVicePrincipal ? l10n.prinVpReportsBarTitle : l10n.prinReportsBarTitle,
                showBrandLogo: false,
              ),
              Expanded(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => bloc.add(ReportsStarted(isVicePrincipal: isVicePrincipal, month: state.month)),
                  onRefresh: () async {
                    bloc.add(const ReportsRefreshed());
                    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                  },
                  builder: (_) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xxs, gutter, AppSpacing.xl),
                        children: [
                          HnPageHeading(
                            compact: true,
                            title: isVicePrincipal ? l10n.prinVpReportsTitle : l10n.prinReportsTitle,
                            trailing: AppButton(
                              label: l10n.prinSavedReportsBtn,
                              icon: Icons.folder_copy_outlined,
                              variant: AppButtonVariant.outlined,
                              expand: false,
                              onPressed: () =>
                                  showPrincipalSavedReportsSheet(context, isVicePrincipal: isVicePrincipal),
                            ),
                          ),
                          if (!state.isDailyServingsActive)
                            PrincipalMonthSelector(
                              month: state.month,
                              onChanged: (m) => bloc.add(ReportsMonthChanged(m)),
                            )
                          else
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AppStatusChip(
                                label: l10n.prinMealDateChip(Formatters.dateKeyDisplay(SchoolTime.todayKey())),
                                tone: StatusTone.info,
                                icon: Icons.today_rounded,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.sm),
                          if (isVicePrincipal)
                            HnSegmentedTabs<VicePrincipalReportSegment>(
                              selected: state.vpSegment,
                              onChanged: (seg) => bloc.add(VpReportSegmentChanged(seg)),
                              options: [
                                HnSegmentOption(
                                  value: VicePrincipalReportSegment.quality,
                                  label: l10n.prinReportTabQuality,
                                ),
                                HnSegmentOption(
                                  value: VicePrincipalReportSegment.absence,
                                  label: l10n.prinReportTabAbsence,
                                ),
                                HnSegmentOption(
                                  value: VicePrincipalReportSegment.servings,
                                  label: l10n.prinReportTabServings,
                                ),
                              ],
                            )
                          else
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  for (final (seg, label) in execSegments) ...[
                                    AppFilterChip(
                                      label: label,
                                      selected: state.executiveSegment == seg,
                                      onSelected: (_) => bloc.add(ExecutiveReportSegmentChanged(seg)),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                  ],
                                ],
                              ),
                            ),
                          if (state.partialFailure != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            AppNoticeBanner(
                              tone: StatusTone.warning,
                              title: l10n.prinReportsPartialError,
                              message: failureMessage(l10n, state.partialFailure!),
                              actionLabel: l10n.commonRetry,
                              onAction: () => bloc.add(const ReportsRefreshed()),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          LucianSectionSwitcher(
                            sectionKey: ValueKey<Object>(isVicePrincipal ? state.vpSegment : state.executiveSegment),
                            child: _buildContent(state),
                          ),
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(PrincipalReportsState state) {
    if (isVicePrincipal) {
      return switch (state.vpSegment) {
        VicePrincipalReportSegment.quality => ReportsClassQualitySection(report: state.classQuality),
        VicePrincipalReportSegment.absence => ReportsAbsenceSection(report: state.absenceReport),
        VicePrincipalReportSegment.servings => ReportsDailyServingsSection(report: state.dailyServings),
      };
    }
    return switch (state.executiveSegment) {
      ExecutiveReportSegment.finance => ReportsAccountingFinanceSection(
        accounting: state.accountingSummary,
        finance: state.financeReport,
      ),
      ExecutiveReportSegment.quality => ReportsClassQualitySection(report: state.classQuality),
      ExecutiveReportSegment.absence => ReportsAbsenceSection(report: state.absenceReport),
      ExecutiveReportSegment.servings => ReportsDailyServingsSection(report: state.dailyServings),
      ExecutiveReportSegment.securityAudit => ReportsSecurityAuditSection(
        guardReport: state.guardReport,
        hrAudit: state.hrAudit,
      ),
    };
  }
}
