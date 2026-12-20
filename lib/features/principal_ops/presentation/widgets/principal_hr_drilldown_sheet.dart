import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../bloc/principal_module_drilldown_bloc.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mở sheet Nhân sự toàn trường chỉ đọc (`PR09`: `GET /hr/staffing` + `GET /timekeeping/daily`).
Future<void> showPrincipalHrDrilldownSheet(
  BuildContext context, {
  String? date,
  bool isVicePrincipal = false,
  PrincipalModuleDrilldownBloc? bloc,
}) async {
  final owned = bloc == null;
  final activeBloc = bloc ?? sl<PrincipalModuleDrilldownBloc>();
  activeBloc.add(HrDrilldownLoaded(date: date, isVicePrincipal: isVicePrincipal));
  await showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<PrincipalModuleDrilldownBloc>.value(
      value: activeBloc,
      child: _HrDrilldownBody(date: date, isVicePrincipal: isVicePrincipal),
    ),
  );
  if (owned) await activeBloc.close();
}

class _HrDrilldownBody extends StatelessWidget {
  const _HrDrilldownBody({this.date, this.isVicePrincipal = false});

  final String? date;
  final bool isVicePrincipal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sem = context.semantic;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return BlocBuilder<PrincipalModuleDrilldownBloc, PrincipalModuleDrilldownState>(
      builder: (context, state) {
        final bloc = context.read<PrincipalModuleDrilldownBloc>();
        final staffing = state.hrStaffing;
        final tk = state.dailyTimekeeping;
        final (dBg, dFg) = AppStatusChip.toneColors(context, StatusTone.danger);
        final (wBg, wFg) = AppStatusChip.toneColors(context, StatusTone.warning);
        final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.prinHrDrilldownTitle,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          if (state.date.isNotEmpty)
                            Text(
                              l10n.prinDateLabel(Formatters.dateKeyDisplay(state.date)),
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                      tooltip: l10n.commonClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  onRetry: () => bloc.add(HrDrilldownLoaded(date: date, isVicePrincipal: isVicePrincipal)),
                  builder: (context) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (state.partialFailure != null) ...[
                          AppNoticeBanner(
                            tone: StatusTone.warning,
                            title: l10n.prinHrPartialError,
                            message: failureMessage(l10n, state.partialFailure!),
                            actionLabel: l10n.commonRetry,
                            onAction: () => bloc.add(HrDrilldownLoaded(date: date, isVicePrincipal: isVicePrincipal)),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        if (tk != null) ...[
                          AppSectionHeader(title: l10n.prinStaffTimekeepingTodayHeader, topPadding: AppSpacing.xs),
                          HnStatStrip(
                            items: [
                              HnStatItem(
                                label: l10n.statusPresent,
                                value: '${tk.checkedInCount}',
                                accentColor: sem.success,
                              ),
                              HnStatItem(label: l10n.statusLate, value: '${tk.lateCount}', accentColor: sem.warning),
                              HnStatItem(
                                label: l10n.prinNotCheckedInShort,
                                value: '${tk.missingCheckInCount}',
                                accentColor: tk.missingCheckInCount > 0 ? sem.danger : sem.success,
                              ),
                            ],
                          ),
                          if (tk.onLeaveCount > 0) ...[
                            const SizedBox(height: AppSpacing.xs),
                            AppCard(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: PrincipalKeyValueRow(
                                label: l10n.prinStaffOnLeaveToday,
                                value: l10n.prinCountPeople(tk.onLeaveCount),
                              ),
                            ),
                          ],
                        ],
                        if (staffing != null) ...[
                          AppSectionHeader(title: l10n.prinShortagesAndDutiesHeader, topPadding: AppSpacing.md),
                          if (staffing.teacherShortages.isEmpty && staffing.uncoveredDuties.isEmpty)
                            PrincipalEmptyQueueCard(message: l10n.prinFullStaffingToday)
                          else
                            HnGroupedCard(
                              children: [
                                for (final s in staffing.teacherShortages)
                                  HnGroupedRow(
                                    title: l10n.prinAlertShortageTitle(s.className),
                                    subtitle: l10n.prinPresentTeachersRatio(s.presentTeachers, s.requiredTeachers),
                                    icon: Icons.person_off_outlined,
                                    tintContainer: dBg,
                                    tintForeground: dFg,
                                    trailing: AppStatusChip(
                                      label: l10n.prinShortageCountChip(s.missingTeachers),
                                      tone: StatusTone.danger,
                                      dense: true,
                                    ),
                                  ),
                                for (final d in staffing.uncoveredDuties)
                                  HnGroupedRow(
                                    title: l10n.prinAlertUncoveredShiftTitle(d.shiftType),
                                    subtitle: '${d.employeeName} · ${d.time}',
                                    icon: Icons.schedule_rounded,
                                    tintContainer: wBg,
                                    tintForeground: wFg,
                                  ),
                              ],
                            ),
                          if (staffing.replacements.isNotEmpty) ...[
                            AppSectionHeader(
                              title: l10n.prinReplacementsHeader(staffing.replacements.length),
                              topPadding: AppSpacing.md,
                            ),
                            HnGroupedCard(
                              children: [
                                for (final r in staffing.replacements)
                                  HnGroupedRow(
                                    title: l10n.prinReplacementTitle(r.replacementEmployeeName, r.absentEmployeeName),
                                    subtitle: [
                                      if (r.className.isNotEmpty) r.className,
                                      if (r.shiftName.isNotEmpty) r.shiftName,
                                    ].join(' · '),
                                    icon: Icons.swap_horiz_rounded,
                                    tintContainer: iBg,
                                    tintForeground: iFg,
                                  ),
                              ],
                            ),
                          ],
                        ],
                        if (tk != null &&
                            tk.rows.any(
                              (r) => (!r.isOnLeave && r.checkInTime == null) || (r.lateMinutes ?? 0) > 0,
                            )) ...[
                          AppSectionHeader(title: l10n.prinTimekeepingExceptionsHeader, topPadding: AppSpacing.md),
                          HnGroupedCard(
                            children: [
                              for (final row in tk.rows.where(
                                (r) => (!r.isOnLeave && r.checkInTime == null) || (r.lateMinutes ?? 0) > 0,
                              ))
                                HnGroupedRow(
                                  title: '${row.employeeName} (${row.employeeCode})',
                                  subtitle: row.shiftTime.isNotEmpty
                                      ? l10n.prinRoleAndShift(
                                          PrincipalApprovalLabels.roleLabel(row.role),
                                          row.shiftTime,
                                        )
                                      : PrincipalApprovalLabels.roleLabel(row.role),
                                  icon: Icons.fingerprint_rounded,
                                  tintContainer: row.checkInTime == null ? dBg : wBg,
                                  tintForeground: row.checkInTime == null ? dFg : wFg,
                                  trailing: AppStatusChip(
                                    label: row.checkInTime == null
                                        ? l10n.prinMissingClockInChip
                                        : l10n.prinLateMinutesChip(row.lateMinutes ?? 0),
                                    tone: row.checkInTime == null ? StatusTone.danger : StatusTone.warning,
                                    dense: true,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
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
}
