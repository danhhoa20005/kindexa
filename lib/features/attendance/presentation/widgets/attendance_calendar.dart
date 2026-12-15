import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/attendance_entities.dart';

/// Lịch tháng (thứ Hai đầu tuần). Ô có bản ghi hiển thị màu + icon + ký hiệu
/// chữ để không phụ thuộc màu (WCAG 1.4.1); Semantics đọc ngày + trạng thái.
/// Khi lưới không đủ chỗ cho chữ hoặc vùng chạm 48dp, chọn ngày qua danh sách.
class AttendanceCalendar extends StatelessWidget {
  const AttendanceCalendar({
    super.key,
    required this.month,
    required this.byDateKey,
    required this.todayKey,
    this.selectedDateKey,
    this.onDayTap,
  });

  final DateTime month;
  final Map<String, AttendanceRecord> byDateKey;
  final String todayKey;
  final String? selectedDateKey;
  final ValueChanged<DateTime>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final cellSize = _requiredCellSize(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = (constraints.maxWidth - AppSpacing.xxs * 6) / 7;
        if (cellWidth < cellSize.width) {
          if (onDayTap == null) {
            return _AttendanceDateList(
              month: month,
              byDateKey: byDateKey,
              todayKey: todayKey,
              selectedDateKey: selectedDateKey,
            );
          }
          final selected = SchoolTime.parseDateKey(selectedDateKey) ?? SchoolTime.parseDateKey(todayKey);
          final displayed = selected != null && selected.year == month.year && selected.month == month.month
              ? selected
              : DateTime(month.year, month.month);
          return AppButton(
            key: const ValueKey<String>('attendance.chooseDay'),
            label: '${context.l10n.ptUpCareFilterPickDate} · ${Formatters.date(displayed)}',
            icon: Icons.calendar_month_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: () => _pickDay(context),
          );
        }
        return _grid(context, cellWidth / cellSize.height);
      },
    );
  }

  Size _requiredCellSize(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    Size measure(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: locale,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final date = measure('31', theme.textTheme.labelMedium);
    var width = date.width;
    var headingHeight = 0.0;
    for (var i = 0; i < 7; i++) {
      final heading = measure(
        DateFormat.E(locale.languageCode).format(DateTime(2024, 1, 1 + i)),
        theme.textTheme.labelSmall,
      );
      width = math.max(width, heading.width);
      headingHeight = math.max(headingHeight, heading.height);
    }
    var statusHeight = 0.0;
    for (final status in AttendanceStatus.values) {
      final size = measure(_short(context, status), theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700));
      width = math.max(width, size.width);
      statusHeight = math.max(statusHeight, size.height);
    }
    final height = math.max(headingHeight, date.height + 14 + statusHeight);
    const cellInsets = AppSpacing.xs + AppSizes.borderWidth * 2;
    return Size(math.max(AppSizes.minTouch, width + cellInsets), math.max(AppSizes.minTouch, height + cellInsets));
  }

  Future<void> _pickDay(BuildContext context) async {
    final day = await showLucianBottomSheet<DateTime>(
      context,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat.yMMMM(Localizations.localeOf(sheetContext).languageCode).format(month),
                      style: Theme.of(sheetContext).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: sheetContext.l10n.commonClose,
                    constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: _AttendanceDateList(
                month: month,
                byDateKey: byDateKey,
                todayKey: todayKey,
                selectedDateKey: selectedDateKey,
                onSelected: (day) => Navigator.of(sheetContext).pop(day),
              ),
            ),
          ],
        ),
      ),
    );
    if (day != null && context.mounted) onDayTap?.call(day);
  }

  Widget _grid(BuildContext context, double cellAspectRatio) {
    final locale = Localizations.localeOf(context).languageCode;
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = first.weekday - 1;
    final cells = <Widget>[
      // 2024-01-01 là thứ Hai ⇒ tạo nhãn thứ theo locale.
      for (var i = 0; i < 7; i++)
        ExcludeSemantics(
          child: Center(
            child: Text(
              DateFormat.E(locale).format(DateTime(2024, 1, 1 + i)),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ),
      for (var i = 0; i < leading; i++) const SizedBox.shrink(),
      for (var d = 1; d <= daysInMonth; d++) _cell(context, DateTime(month.year, month.month, d)),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.xxs,
      crossAxisSpacing: AppSpacing.xxs,
      childAspectRatio: cellAspectRatio,
      children: cells,
    );
  }

  static (Color, Color) _resolveCellColors(
    BuildContext context, {
    required StatusPresentation? presentation,
    required bool isFuture,
    required bool isSunday,
  }) {
    if (presentation != null) {
      return AppStatusChip.toneColors(context, presentation.tone);
    }
    final scheme = Theme.of(context).colorScheme;
    if (isFuture) {
      return (Colors.transparent, scheme.onSurfaceVariant);
    }
    if (isSunday) {
      return (scheme.surfaceContainerHighest.withValues(alpha: 0.45), scheme.onSurfaceVariant);
    }
    return (scheme.surfaceContainerLowest, scheme.onSurface);
  }

  static Color? _resolveCellBorderColor(
    ColorScheme scheme, {
    required bool isSelected,
    required bool isToday,
    required bool isUnrecordedSchoolDay,
  }) {
    if (isSelected) return scheme.secondary;
    if (isToday) return scheme.primary;
    if (isUnrecordedSchoolDay) return scheme.outline;
    return null;
  }

  Widget _cell(BuildContext context, DateTime day) {
    final theme = Theme.of(context);
    final key = SchoolTime.dateKey(day);
    final record = byDateKey[key];
    final isFuture = key.compareTo(todayKey) > 0;
    final isSunday = day.weekday == DateTime.sunday;
    final presentation = record == null ? null : StatusPresentation.attendance(context, record.rawStatus);
    final (bg, fg) = _resolveCellColors(context, presentation: presentation, isFuture: isFuture, isSunday: isSunday);
    final isToday = key == todayKey;
    final isSelected = key == selectedDateKey;
    final borderColor = _resolveCellBorderColor(
      theme.colorScheme,
      isSelected: isSelected,
      isToday: isToday,
      isUnrecordedSchoolDay: presentation == null && !isFuture && !isSunday,
    );
    final statusLabel = _attendanceDayStatusLabel(context, day: day, todayKey: todayKey, presentation: presentation);
    final cell = Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: borderColor != null ? Border.all(color: borderColor, width: isSelected || isToday ? 2 : 1) : null,
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${day.day}', style: theme.textTheme.labelMedium?.copyWith(color: fg)),
              if (presentation != null) ...[
                Icon(presentation.icon, size: 14, color: fg),
                Text(
                  _short(context, record!.status),
                  style: theme.textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
                ),
              ] else if (!isFuture && !isSunday)
                Icon(Icons.remove_rounded, size: 12, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      label: '${Formatters.date(day)}: $statusLabel',
      button: onDayTap != null,
      enabled: onDayTap != null,
      selected: isSelected,
      onTap: onDayTap == null ? null : () => onDayTap!(day),
      excludeSemantics: true,
      child: onDayTap == null
          ? cell
          : Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                onTap: () => onDayTap!(day),
                child: cell,
              ),
            ),
    );
  }

  static String _short(BuildContext context, AttendanceStatus? status) {
    final l10n = context.l10n;
    return switch (status) {
      AttendanceStatus.present || AttendanceStatus.late => l10n.attendanceShortPresent,
      AttendanceStatus.absent || AttendanceStatus.absentPermission => l10n.attendanceShortAbsent,
      null => '?',
    };
  }
}

String _attendanceDayStatusLabel(
  BuildContext context, {
  required DateTime day,
  required String todayKey,
  StatusPresentation? presentation,
}) {
  if (presentation != null) return presentation.label;
  final l10n = context.l10n;
  if (SchoolTime.dateKey(day).compareTo(todayKey) > 0) return l10n.ptUpAttFutureDay;
  return day.weekday == DateTime.sunday ? l10n.ptUpAttWeekendDay : l10n.statusNotRecorded;
}

class _AttendanceDateList extends StatelessWidget {
  const _AttendanceDateList({
    required this.month,
    required this.byDateKey,
    required this.todayKey,
    required this.selectedDateKey,
    this.onSelected,
  });

  final DateTime month;
  final Map<String, AttendanceRecord> byDateKey;
  final String todayKey;
  final String? selectedDateKey;
  final ValueChanged<DateTime>? onSelected;

  @override
  Widget build(BuildContext context) => ListView.builder(
    key: const ValueKey<String>('attendance.dayList'),
    shrinkWrap: onSelected == null,
    physics: onSelected == null ? const NeverScrollableScrollPhysics() : null,
    padding: const EdgeInsets.all(AppSpacing.sm),
    itemCount: DateTime(month.year, month.month + 1, 0).day,
    itemBuilder: (context, index) {
      final day = DateTime(month.year, month.month, index + 1);
      final key = SchoolTime.dateKey(day);
      final record = byDateKey[key];
      final presentation = record == null ? null : StatusPresentation.attendance(context, record.rawStatus);
      final status = _attendanceDayStatusLabel(context, day: day, todayKey: todayKey, presentation: presentation);
      return _AttendanceDayChoice(
        day: day,
        status: status,
        selected: key == selectedDateKey,
        onTap: onSelected == null ? null : () => onSelected!(day),
      );
    },
  );
}

class _AttendanceDayChoice extends StatelessWidget {
  const _AttendanceDayChoice({required this.day, required this.status, required this.selected, required this.onTap});

  final DateTime day;
  final String status;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '${Formatters.date(day)}: $status',
      button: onTap != null,
      enabled: onTap != null,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? theme.colorScheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Formatters.weekdayDate(day, Localizations.localeOf(context).languageCode),
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(status, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(Icons.check_rounded, color: theme.colorScheme.onSecondaryContainer),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chú thích ký hiệu lịch.
class AttendanceLegend extends StatelessWidget {
  const AttendanceLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [('present', l10n.attendanceShortPresent), ('absent', l10n.attendanceShortAbsent)];
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final (raw, short) in entries)
          Builder(
            builder: (context) {
              final p = StatusPresentation.attendance(context, raw);
              return AppStatusChip(label: '$short · ${p.label}', tone: p.tone, icon: p.icon, dense: true);
            },
          ),
        AppStatusChip(
          label: l10n.commonNotRecordedShort,
          tone: StatusTone.neutral,
          icon: Icons.remove_circle_outline_rounded,
          dense: true,
        ),
      ],
    );
  }
}

/// Mở bottom sheet gọn xem chi tiết điểm danh của một ngày được chọn trên lịch (P09).
Future<void> showAttendanceDayDetailSheet(
  BuildContext context, {
  required DateTime day,
  required AttendanceRecord? record,
  String? todayKey,
  VoidCallback? onOpenSameDayCare,
}) {
  final locale = Localizations.localeOf(context).languageCode;
  final l10n = context.l10n;
  final theme = Theme.of(context);
  final effectiveTodayKey = todayKey ?? SchoolTime.todayKey();
  final key = SchoolTime.dateKey(day);
  final isFuture = key.compareTo(effectiveTodayKey) > 0;
  final isSunday = day.weekday == DateTime.sunday;
  final unrecordedChipLabel = isFuture
      ? l10n.ptUpAttFutureDay
      : (isSunday ? l10n.ptUpAttWeekendDay : l10n.commonNotRecordedShort);
  final unrecordedBodyText = isFuture
      ? l10n.ptUpAttFutureDay
      : (isSunday ? l10n.ptUpAttWeekendDay : l10n.attendanceNoRecordForDay);
  return showLucianBottomSheet<void>(
    context,
    expandable: false,
    builder: (ctx) {
      final pres = record == null ? null : StatusPresentation.attendance(ctx, record.rawStatus);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  Text(
                    Formatters.weekdayDate(day, locale),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (pres != null)
                    pres.chip(dense: true)
                  else
                    AppStatusChip(label: unrecordedChipLabel, tone: StatusTone.neutral, dense: true),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (record == null)
                Text(
                  unrecordedBodyText,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              else ...[
                if (record.checkInTime != null)
                  InfoRow(
                    icon: Icons.login_rounded,
                    label: l10n.attendanceCheckIn,
                    value: Formatters.time(record.checkInTime, locale),
                  ),
                if (record.checkOutTime != null)
                  InfoRow(
                    icon: Icons.logout_rounded,
                    label: l10n.attendanceCheckOut,
                    value: Formatters.time(record.checkOutTime, locale),
                  ),
                if (record.pickerName.isNotEmpty)
                  InfoRow(icon: Icons.person_pin_outlined, label: l10n.attendancePicker, value: record.pickerName),
                if (record.note.isNotEmpty)
                  InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: record.note),
                if (record.recordedByName.isNotEmpty)
                  InfoRow(icon: Icons.badge_outlined, label: l10n.attendanceRecordedBy, value: record.recordedByName),
                if (record.checkInTime == null &&
                    record.checkOutTime == null &&
                    record.pickerName.isEmpty &&
                    record.note.isEmpty &&
                    record.recordedByName.isEmpty)
                  Text(
                    pres?.label ?? l10n.statusNotRecorded,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
              const SizedBox(height: AppSpacing.md),
              if (!isFuture && onOpenSameDayCare != null) ...[
                AppButton(
                  label: l10n.ptUpAttOpenSameDayCare,
                  icon: Icons.menu_book_outlined,
                  variant: AppButtonVariant.outlined,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onOpenSameDayCare();
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              AppButton(
                label: l10n.commonClose,
                variant: AppButtonVariant.tonal,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
