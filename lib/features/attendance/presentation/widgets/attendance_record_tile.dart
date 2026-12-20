import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';

/// Thẻ chi tiết một ngày điểm danh: ngày, trạng thái (chip icon + chữ), giờ
/// đến/về, phương thức quẹt thẻ RFID / cắt bữa xế, người đón, ghi chú, người ghi.
class AttendanceRecordTile extends StatelessWidget {
  const AttendanceRecordTile({super.key, required this.record});

  final AttendanceRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final date = SchoolTime.parseDateKey(record.dateKey);
    final presentation = StatusPresentation.attendance(context, record.rawStatus);
    final method = record.attendanceMethod.trim().toLowerCase();
    final isRfid = method == 'card' || method == 'rfid';
    final isDevice = method == 'biometric' || method == 'device';
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(
                date == null ? record.dateKey : Formatters.weekdayDate(date, locale),
                style: theme.textTheme.titleSmall,
              ),
              Wrap(
                spacing: AppSpacing.xxs,
                runSpacing: AppSpacing.xxs,
                children: [
                  if (isRfid)
                    AppStatusChip(
                      label: l10n.ptUpRfidCheckInBadge,
                      tone: StatusTone.info,
                      icon: Icons.contactless_rounded,
                      dense: true,
                    )
                  else if (isDevice)
                    AppStatusChip(
                      label: l10n.ptUpDeviceCheckInBadge,
                      tone: StatusTone.info,
                      icon: Icons.sensors_rounded,
                      dense: true,
                    ),
                  if (record.skipAfternoonSnack)
                    AppStatusChip(
                      label: l10n.ptUpSkipAfternoonSnackBadge,
                      tone: StatusTone.warning,
                      icon: Icons.no_meals_outlined,
                      dense: true,
                    ),
                  presentation.chip(dense: true),
                ],
              ),
            ],
          ),
          if (record.checkInTime != null)
            InfoRow(
              icon: Icons.login_rounded,
              label: l10n.attendanceCheckIn,
              value: Formatters.time(record.checkInTime),
            ),
          if (record.checkOutTime != null)
            InfoRow(
              icon: Icons.logout_rounded,
              label: l10n.attendanceCheckOut,
              value: Formatters.time(record.checkOutTime),
            ),
          if (record.pickerName.isNotEmpty)
            InfoRow(icon: Icons.person_pin_outlined, label: l10n.attendancePicker, value: record.pickerName),
          if (record.note.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: record.note),
          if (record.recordedByName.isNotEmpty)
            InfoRow(icon: Icons.badge_outlined, label: l10n.attendanceRecordedBy, value: record.recordedByName),
        ],
      ),
    );
  }
}
