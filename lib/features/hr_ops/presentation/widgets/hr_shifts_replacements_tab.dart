import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';
import 'hr_shared_widgets.dart';
import 'hr_shift_replacement_sheets.dart';

/// Phân đoạn 2 của Tab 2 — Ca trực (Bếp / Bảo vệ) và Phân công dạy thay dạng **Lucian #044** accordion.
class HrShiftsReplacementsTab extends StatelessWidget {
  const HrShiftsReplacementsTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final l10n = context.l10n;
    final sem = context.semantic;
    final overview = state.overview;
    final shifts = overview?.shifts ?? const <StaffShiftItem>[];
    final replacements = overview?.replacements ?? const <StaffReplacementItem>[];
    final shiftUncovered = shifts.where((s) => s.uncovered).length;
    final uncoveredCount = shiftUncovered > 0 ? shiftUncovered : (overview?.uncoveredShifts ?? 0);
    final busy = state.submitStatus == SubmitStatus.submitting;
    final dateKey = SchoolTime.dateKey(state.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.hrOpsStatShifts,
              value: '${shifts.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.hrOpsUncovered,
              value: '$uncoveredCount',
              accentColor: uncoveredCount > 0 ? sem.danger : sem.success,
            ),
            HnStatItem(label: l10n.hrOpsStatReplacements, value: '${replacements.length}', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.hrOpsCreateShiftBtn,
                icon: Icons.add_alarm_outlined,
                loading: busy,
                onPressed: () => _openCreateShift(context, bloc, dateKey),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: l10n.hrOpsAssignSubBtn,
                icon: Icons.swap_horiz_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => _openCreateReplacement(context, bloc, dateKey),
              ),
            ),
          ],
        ),
        AppSectionHeader(title: l10n.hrOpsActiveShiftsHeader),
        if (shifts.isEmpty)
          AppEmptyState(
            icon: Icons.schedule_outlined,
            title: l10n.hrOpsShiftsEmptyTitle,
            message: l10n.hrOpsShiftsEmptyMsg,
          )
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final shift in shifts)
                LucianAccordionItem(
                  title: '${shift.name} · ${shift.startTime}–${shift.endTime}',
                  subtitle: '${shift.employeeName} (${HrHierarchyGuard.roleLabel(shift.role)})',
                  trailingBadge: AppStatusChip(
                    label: shift.uncovered ? l10n.hrOpsUncovered : l10n.hrOpsOnDuty,
                    tone: shift.uncovered ? StatusTone.danger : StatusTone.success,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HrInfoLine(
                        icon: Icons.date_range_outlined,
                        label: l10n.hrOpsEffectivePeriodLabel,
                        value:
                            '${Formatters.dateKeyDisplay(shift.validFrom)} → '
                            '${Formatters.dateKeyDisplay(shift.validUntil)}',
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: () => _confirmCancelShift(context, bloc, shift),
                        icon: const Icon(Icons.cancel_outlined, size: 16),
                        label: Text(l10n.hrOpsEndShiftBtn),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        AppSectionHeader(title: l10n.hrOpsReplacementsHeader),
        if (replacements.isEmpty)
          AppEmptyState(icon: Icons.swap_horiz_rounded, title: l10n.hrOpsReplacementsEmptyTitle)
        else
          LucianAccordion(
            initialOpenIndex: 0,
            items: [
              for (final rep in replacements)
                LucianAccordionItem(
                  title: rep.kind == 'classroom'
                      ? l10n.hrOpsClassTitlePrefix(rep.classroomName)
                      : l10n.hrOpsShiftTitlePrefix(rep.shiftName),
                  subtitle: l10n.hrOpsSubCoversAbsent(rep.replacementEmployeeName, rep.absentEmployeeName),
                  trailingBadge: AppStatusChip(
                    label: rep.kind == 'classroom' ? l10n.hrOpsSubKindClassroom : l10n.hrOpsSubKindShift,
                    tone: StatusTone.info,
                    dense: true,
                  ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HrInfoLine(
                        icon: Icons.event_outlined,
                        label: l10n.hrOpsDateLabel,
                        value: Formatters.dateKeyDisplay(rep.date),
                      ),
                      HrInfoLine(
                        icon: Icons.person_off_outlined,
                        label: l10n.hrOpsAbsentStaffLabel,
                        value: rep.absentEmployeeName,
                      ),
                      HrInfoLine(
                        icon: Icons.person_outline,
                        label: l10n.hrOpsReplacementStaffLabel,
                        value: rep.replacementEmployeeName,
                      ),
                      if (rep.note.isNotEmpty)
                        HrInfoLine(icon: Icons.notes_rounded, label: l10n.commonNote, value: rep.note),
                      const SizedBox(height: AppSpacing.xs),
                      TextButton.icon(
                        onPressed: () => _confirmCancelReplacement(context, bloc, rep),
                        icon: const Icon(Icons.delete_outline_rounded, size: 16),
                        label: Text(l10n.hrOpsCancelAssignmentBtn),
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Future<void> _openCreateShift(BuildContext context, HrStaffingBloc bloc, String dateKey) async {
    final shiftEligible = state.activeEmployees
        .where((e) => e.payrollRole == 'chef' || e.payrollRole == 'guard')
        .toList(growable: false);
    final res = await showHrCreateShiftSheet(context, employees: shiftEligible, defaultDate: dateKey);
    if (res != null && context.mounted) {
      bloc.add(
        HrShiftCreated(
          employeeId: res.employeeId,
          name: res.name,
          startTime: res.startTime,
          endTime: res.endTime,
          weekdays: res.weekdays,
          validFrom: res.validFrom,
          validUntil: res.validUntil,
        ),
      );
    }
  }

  Future<void> _openCreateReplacement(BuildContext context, HrStaffingBloc bloc, String dateKey) async {
    final res = await showHrCreateReplacementSheet(
      context,
      date: dateKey,
      employees: state.activeEmployees,
      classrooms: state.overview?.classrooms ?? const [],
      shifts: state.overview?.shifts ?? const [],
    );
    if (res != null && context.mounted) {
      bloc.add(
        HrReplacementCreated(
          date: dateKey,
          kind: res.kind,
          absentEmployeeId: res.absentEmployeeId,
          replacementEmployeeId: res.replacementEmployeeId,
          classroomId: res.classroomId,
          shiftId: res.shiftId,
          note: res.note,
        ),
      );
    }
  }

  Future<void> _confirmCancelShift(BuildContext context, HrStaffingBloc bloc, StaffShiftItem shift) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.hrOpsEndShiftDialogTitle,
      message: l10n.hrOpsEndShiftDialogMsg(shift.name, shift.startTime, shift.endTime, shift.employeeName),
      confirmLabel: l10n.hrOpsEndShiftConfirmBtn,
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(HrShiftCancelled(shift.id));
  }

  Future<void> _confirmCancelReplacement(BuildContext context, HrStaffingBloc bloc, StaffReplacementItem rep) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.hrOpsCancelSubDialogTitle,
      message: l10n.hrOpsCancelSubDialogMsg(rep.replacementEmployeeName, rep.absentEmployeeName, rep.date),
      confirmLabel: l10n.hrOpsCancelAssignmentBtn,
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(HrReplacementCancelled(rep.id));
  }
}
