import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../l10n/gen/pure_l10n.dart';

/// Định dạng khoảng giờ ngủ hợp lệ thành `"HH:mm – HH:mm (X giờ Y phút)"` (hoặc EN tương ứng).
///
/// Trả `null` khi giờ thức dậy không lớn hơn giờ bắt đầu ngủ (`end <= start`).
String? formatSleepDuration(TimeOfDay start, TimeOfDay end, [String? locale]) {
  final startMinutes = start.hour * 60 + start.minute;
  final endMinutes = end.hour * 60 + end.minute;
  final diff = endMinutes - startMinutes;
  if (diff <= 0) return null;
  final hours = diff ~/ 60;
  final mins = diff % 60;
  return '${_hhmm(start)} – ${_hhmm(end)} (${PureL10n.pCoreHoursMinutes(hours, mins, locale)})';
}

String _hhmm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Các khung giờ ngủ trưa mầm non phổ biến để cô giáo chạm chọn nhanh 1 lần (vẫn chỉnh lẻ từng phút được).
const List<(TimeOfDay, TimeOfDay)> _kCommonNapPresets = [
  (TimeOfDay(hour: 11, minute: 30), TimeOfDay(hour: 13, minute: 45)),
  (TimeOfDay(hour: 12, minute: 0), TimeOfDay(hour: 14, minute: 0)),
  (TimeOfDay(hour: 12, minute: 0), TimeOfDay(hour: 14, minute: 15)),
];

/// Mở bottom sheet chọn giờ bắt đầu ngủ & giờ thức dậy (T17).
///
/// Không bao giờ tự điền sẵn giờ giả; chỉ trả chuỗi đã định dạng khi người dùng
/// chủ động chọn (qua chip khung giờ hoặc đồng hồ) cả 2 mốc thời gian và `end > start`.
Future<String?> showSleepTimeRangeSheet(BuildContext context) {
  return showLucianBottomSheet<String>(context, expandable: false, builder: (_) => const _SleepTimeRangeSheet());
}

class _SleepTimeRangeSheet extends StatefulWidget {
  const _SleepTimeRangeSheet();

  @override
  State<_SleepTimeRangeSheet> createState() => _SleepTimeRangeSheetState();
}

class _SleepTimeRangeSheetState extends State<_SleepTimeRangeSheet> {
  TimeOfDay? _start;
  TimeOfDay? _end;
  String? _error;

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _start ?? const TimeOfDay(hour: 12, minute: 0),
      helpText: context.l10n.dailyCareSleepPickStartHelp,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      _validate();
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _end ?? const TimeOfDay(hour: 14, minute: 0),
      helpText: context.l10n.dailyCareSleepPickEndHelp,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _end = picked;
      _validate();
    });
  }

  void _selectPreset(TimeOfDay start, TimeOfDay end) {
    setState(() {
      _start = start;
      _end = end;
      _error = null;
    });
  }

  void _validate() {
    if (_start == null || _end == null) {
      _error = null;
      return;
    }
    _error = formatSleepDuration(_start!, _end!, context.l10n.localeName) == null
        ? context.l10n.dailyCareSleepEndBeforeStartError
        : null;
  }

  void _apply() {
    final l10n = context.l10n;
    if (_start == null || _end == null) {
      setState(() => _error = l10n.dailyCareSleepBothRequiredError);
      return;
    }
    final formatted = formatSleepDuration(_start!, _end!, l10n.localeName);
    if (formatted == null) {
      setState(() => _error = l10n.dailyCareSleepEndBeforeStartError);
      return;
    }
    Navigator.of(context).pop(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sleepTone = context.activityColors.sleep;
    final formatted = (_start != null && _end != null) ? formatSleepDuration(_start!, _end!, l10n.localeName) : null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: sleepTone.container, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.bedtime_outlined, size: 19, color: sleepTone.foreground),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dailyCareSleepSheetTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        l10n.dailyCareSleepSheetSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.dailyCareSleepQuickRangesLabel,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final (presetStart, presetEnd) in _kCommonNapPresets)
                  ChoiceChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text('${_hhmm(presetStart)} – ${_hhmm(presetEnd)}'),
                    selected: _start == presetStart && _end == presetEnd,
                    onSelected: (_) => _selectPreset(presetStart, presetEnd),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _TimeSlotTile(
                    label: l10n.dailyCareSleepStartLabel,
                    value: _start == null ? l10n.commonNotSelected : _hhmm(_start!),
                    selected: _start != null,
                    icon: Icons.bedtime_outlined,
                    onTap: _pickStart,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _TimeSlotTile(
                    label: l10n.dailyCareSleepEndLabel,
                    value: _end == null ? l10n.commonNotSelected : _hhmm(_end!),
                    selected: _end != null,
                    icon: Icons.wb_sunny_outlined,
                    onTap: _pickEnd,
                  ),
                ),
              ],
            ),
            if (formatted != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: sleepTone.container.withValues(alpha: 0.65),
                  borderRadius: AppRadius.input,
                ),
                child: Text(
                  formatted,
                  style: theme.textTheme.titleSmall?.copyWith(color: sleepTone.foreground, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.commonCancel,
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: l10n.dailyCareSleepInsertAction,
                    icon: Icons.check_rounded,
                    onPressed: _apply,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSlotTile extends StatelessWidget {
  const _TimeSlotTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sleepTone = context.activityColors.sleep;
    return AppCard(
      onTap: onTap,
      borderColor: selected ? sleepTone.foreground.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: sleepTone.foreground),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: AppReadableText(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: selected ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
