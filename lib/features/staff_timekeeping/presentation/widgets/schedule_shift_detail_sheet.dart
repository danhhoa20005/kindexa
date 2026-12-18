import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';

/// Mở bottom sheet chi tiết ca làm / lớp phụ trách / dạy thay / nhiệm vụ trực (STT 80.3).
Future<void> showScheduleShiftDetailSheet(
  BuildContext context, {
  required DateTime date,
  StaffingClassroom? classroom,
  StaffingShift? shift,
  StaffingReplacement? replacement,
  StaffingDuty? duty,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) =>
        _ScheduleShiftDetailSheet(date: date, classroom: classroom, shift: shift, replacement: replacement, duty: duty),
  );
}

class _ScheduleShiftDetailSheet extends StatelessWidget {
  const _ScheduleShiftDetailSheet({required this.date, this.classroom, this.shift, this.replacement, this.duty});

  final DateTime date;
  final StaffingClassroom? classroom;
  final StaffingShift? shift;
  final StaffingReplacement? replacement;
  final StaffingDuty? duty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isSubstitute = (classroom?.isCovering ?? false) || replacement != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.rdTkScheduleShiftDetailTitle, style: theme.textTheme.titleMedium)),
                AppStatusChip(
                  label: isSubstitute ? l10n.rdTkScheduleSubBadge : l10n.rdTkScheduleMainBadge,
                  tone: isSubstitute ? StatusTone.info : StatusTone.primary,
                  icon: isSubstitute ? Icons.swap_horiz_rounded : Icons.event_available_outlined,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              Formatters.weekdayDate(date, locale),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (classroom != null) ...[
                    Text(classroom!.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    InfoRow(
                      icon: Icons.groups_2_outlined,
                      label: l10n.timekeepingClassroomsSection,
                      value: '${classroom!.presentTeachers}/${classroom!.requiredTeachers}',
                    ),
                    if (classroom!.schoolYear.isNotEmpty)
                      InfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: l10n.timekeepingCorrectionDate,
                        value: classroom!.schoolYear,
                      ),
                    if (classroom!.assignedNames.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(classroom!.assignedNames.join(', '), style: theme.textTheme.bodyMedium),
                    ],
                  ],
                  if (shift != null) ...[
                    Text(shift!.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.timekeepingShiftsSection,
                      value: '${shift!.startTime} – ${shift!.endTime}',
                    ),
                    if (shift!.validFrom.isNotEmpty && shift!.validUntil.isNotEmpty)
                      InfoRow(
                        icon: Icons.date_range_outlined,
                        label: l10n.timekeepingCorrectionDate,
                        value:
                            '${Formatters.dateKeyDisplay(shift!.validFrom)} → ${Formatters.dateKeyDisplay(shift!.validUntil)}',
                      ),
                  ],
                  if (replacement != null) ...[
                    Text(
                      replacement!.targetName.isEmpty
                          ? Formatters.dateKeyDisplay(replacement!.date)
                          : replacement!.targetName,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (replacement!.absentEmployeeName.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.timekeepingReplacingLabel(replacement!.absentEmployeeName),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    if (replacement!.note.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        replacement!.note,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                  if (duty != null) ...[
                    Text(duty!.name, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xs),
                    InfoRow(
                      icon: Icons.schedule_rounded,
                      label: l10n.timekeepingDutiesSection,
                      value: '${duty!.startTime} – ${duty!.endTime}',
                    ),
                    if (duty!.replacementName.isNotEmpty) ...[
                      Text(duty!.replacementName, style: theme.textTheme.bodyMedium),
                      if (duty!.employeeName.isNotEmpty)
                        Text(l10n.timekeepingReplacingLabel(duty!.employeeName), style: theme.textTheme.bodySmall),
                    ] else if (duty!.employeeName.isNotEmpty)
                      Text(duty!.employeeName, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
