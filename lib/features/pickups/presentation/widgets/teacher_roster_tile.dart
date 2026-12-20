import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/pickup_entities.dart';
import 'pickup_record_card.dart';

/// Một hàng học sinh trên danh sách bàn giao trả trẻ của giáo viên.
///
/// Bố cục 2 tầng tinh gọn trên điện thoại:
/// - Tầng 1 dành trọn chiều ngang cho Avatar + Họ tên đầy đủ của bé (không bị ép rớt từng chữ xuống dòng) + nút Nhắn nhanh.
/// - Tầng 2 hiển thị rõ người đón dự kiến / ủy quyền bên trái và nút `Bàn giao` ngang hàng bên phải.
/// - Ở màn rất hẹp (`< 285dp`) hoặc chữ lớn (`>= 1.35x`), nút `Bàn giao` tự trải rộng toàn chiều ngang.
class TeacherRosterTile extends StatelessWidget {
  const TeacherRosterTile({
    super.key,
    required this.item,
    required this.busy,
    required this.allowUndo,
    required this.onHandover,
    required this.onUndo,
    this.readOnly = false,
    this.locked = false,
    this.onVerifyOtp,
    this.onMessageParent,
  });

  final PickupRosterItem item;
  final bool busy;
  final bool allowUndo;
  final VoidCallback onHandover;
  final VoidCallback onUndo;
  final bool readOnly;
  final bool locked;
  final VoidCallback? onVerifyOtp;
  final VoidCallback? onMessageParent;

  String? _authorizedPickersSummary(String locale) {
    if (item.departed || item.hasActiveSchedule || item.pickerOptions.isEmpty) return null;
    final labels = <String>[];
    for (final opt in item.pickerOptions.take(2)) {
      final name = opt.fullName.trim();
      if (name.isEmpty) continue;
      final rel = opt.relationship.trim().isEmpty
          ? ''
          : PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(opt.relationship, 'vi'), locale);
      labels.add(PreschoolEnums.pickerNameWithRelation(name, rel));
    }
    if (labels.isEmpty) return null;
    final extraCount = item.pickerOptions.length - labels.length;
    final joined = labels.join(' · ');
    return extraCount > 0 ? '$joined +$extraCount' : joined;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final attendance = StatusPresentation.attendance(context, item.attendanceStatus);
    final scheduled = item.scheduledPickup;
    final departedRel = PreschoolEnums.pickerRelationLabel(
      formatPickerRelationLabel(item.departedRelationship, 'vi'),
      locale,
    );
    final scheduledRel = scheduled == null
        ? ''
        : PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(scheduled.picker.relationship, 'vi'), locale);
    final scheduledBase = (!item.departed && item.hasActiveSchedule && scheduled != null)
        ? [
            scheduled.picker.fullName.trim(),
            if (scheduledRel.isNotEmpty) '($scheduledRel)',
          ].where((e) => e.isNotEmpty).join(' ')
        : null;
    final scheduledTime = (!item.departed && item.hasActiveSchedule && scheduled != null)
        ? scheduled.expectedPickupTime.trim()
        : '';
    final defaultPickersLine = _authorizedPickersSummary(locale);
    final departedWho = [
      item.departedPickerName.trim(),
      if (departedRel.isNotEmpty) '($departedRel)',
    ].where((e) => e.isNotEmpty).join(' ');
    final subtitleParts = <String>[
      if (item.departed && departedWho.isNotEmpty) departedWho,
      if (item.departed && item.departedAt != null) Formatters.time(item.departedAt, locale),
    ];
    final subtitle = subtitleParts.isEmpty ? null : subtitleParts.join(' · ');
    final badges = <Widget>[
      if (!item.isPresent && !item.departed) attendance.chip(dense: true),
      if (item.departed) StatusPresentation.request(context, 'confirmed').chip(dense: true),
    ];
    final disabled = busy || locked;
    final canHandoverStudent = !readOnly && !item.departed;
    final cardOnTap = (canHandoverStudent && !item.isAbsent && !disabled) ? onHandover : null;
    final canQuickOtp = canHandoverStudent && onVerifyOtp != null;
    final showUndoRow = !readOnly && item.departed && allowUndo;
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final hasArrived = item.isPresent || item.departed;
    final Color cardColor = hasArrived
        ? Color.lerp(
            scheme.surface,
            semantic.successContainer,
            item.departed ? (isDark ? 0.44 : 0.64) : (isDark ? 0.20 : 0.30),
          )!
        : Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.32 : 0.46)!;
    final Color cardBorderColor = hasArrived ? semantic.success : semantic.danger;

    Widget buildPickerAndStatusInfo() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (subtitle != null)
            Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          if (scheduledBase != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.event_available_rounded, size: 15, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    scheduledBase,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (scheduledTime.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    scheduledTime,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            )
          else if (defaultPickersLine != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.family_restroom_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    defaultPickersLine,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            )
          else if (badges.isEmpty && canHandoverStudent)
            Text(
              l10n.pickupsFilterWaiting,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          if (badges.isNotEmpty) ...[
            if (subtitle != null || scheduledBase != null || defaultPickersLine != null)
              const SizedBox(height: AppSpacing.xxs),
            Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
          ],
        ],
      );
    }

    final hasInfoDetails = subtitle != null || scheduledBase != null || defaultPickersLine != null || badges.isNotEmpty;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = constraints.maxWidth < 285 || textScale >= 1.35;
        final primaryHandoverBtn = canHandoverStudent
            ? AppButton(
                label: l10n.pickupsHandoverAction,
                icon: Icons.how_to_reg_rounded,
                variant: item.isAbsent
                    ? AppButtonVariant.outlined
                    : (item.hasActiveSchedule ? AppButtonVariant.primary : AppButtonVariant.tonal),
                expand: stacked,
                onPressed: disabled ? null : onHandover,
              )
            : null;
        final undoRow = showUndoRow
            ? Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AppButton(
                    label: l10n.pickupsUndoAction,
                    icon: Icons.undo_rounded,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: disabled ? null : onUndo,
                  ),
                ),
              )
            : null;

        return AppCard(
          color: cardColor,
          borderColor: cardBorderColor,
          onTap: cardOnTap,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppAvatar(name: item.fullName, size: 36),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      item.fullName,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  if (!stacked && (onMessageParent != null || canQuickOtp)) ...[
                    if (onMessageParent != null)
                      IconButton(
                        tooltip: l10n.classroomsMessageParent,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        onPressed: disabled ? null : onMessageParent,
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                      ),
                    if (canQuickOtp)
                      IconButton(
                        tooltip: l10n.rdPickupVerifyOtpBtn,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                        onPressed: disabled ? null : onVerifyOtp,
                        icon: const Icon(Icons.pin_outlined),
                      ),
                  ],
                ],
              ),
              if (!stacked && (hasInfoDetails || primaryHandoverBtn != null)) ...[
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: buildPickerAndStatusInfo()),
                    if (primaryHandoverBtn != null) ...[const SizedBox(width: AppSpacing.xs), primaryHandoverBtn],
                  ],
                ),
              ],
              if (stacked && hasInfoDetails) ...[const SizedBox(height: AppSpacing.xxs), buildPickerAndStatusInfo()],
              if (stacked && primaryHandoverBtn != null) ...[const SizedBox(height: AppSpacing.xs), primaryHandoverBtn],
              if (stacked && (canQuickOtp || onMessageParent != null)) ...[
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    if (onMessageParent != null)
                      TextButton.icon(
                        onPressed: disabled ? null : onMessageParent,
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: AppSizes.iconSm),
                        label: Text(l10n.classroomsMessageParent),
                      ),
                    if (canQuickOtp)
                      TextButton.icon(
                        onPressed: disabled ? null : onVerifyOtp,
                        icon: const Icon(Icons.pin_outlined, size: AppSizes.iconSm),
                        label: Text(l10n.rdPickupVerifyOtpBtn),
                      ),
                  ],
                ),
              ],
              ?undoRow,
            ],
          ),
        );
      },
    );
  }
}
