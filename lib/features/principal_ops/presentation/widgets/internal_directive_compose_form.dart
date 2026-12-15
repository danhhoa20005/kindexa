import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Biểu mẫu soạn Thông báo nội bộ / Chỉ đạo trong `InternalDirectiveSheet` (`PR15`).
class InternalDirectiveComposeForm extends StatelessWidget {
  const InternalDirectiveComposeForm({
    super.key,
    required this.categories,
    required this.priorities,
    required this.roles,
    required this.category,
    required this.priority,
    required this.selectedRoles,
    required this.meetingDate,
    required this.meetingTime,
    required this.titleController,
    required this.messageController,
    required this.locationController,
    required this.errorText,
    required this.onCategoryChanged,
    required this.onPriorityChanged,
    required this.onRoleToggled,
    required this.onPickMeetingDate,
    required this.onPickMeetingTime,
    required this.onSubmit,
    this.submitting = false,
  });

  final List<(String, String)> categories;
  final List<(String, String)> priorities;
  final List<(String, String)> roles;
  final String category;
  final String priority;
  final Set<String> selectedRoles;
  final DateTime? meetingDate;
  final TimeOfDay? meetingTime;
  final TextEditingController titleController;
  final TextEditingController messageController;
  final TextEditingController locationController;
  final String? errorText;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onPriorityChanged;
  final void Function(String role, bool checked) onRoleToggled;
  final VoidCallback onPickMeetingDate;
  final VoidCallback onPickMeetingTime;
  final VoidCallback onSubmit;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dateText = meetingDate == null ? l10n.prinSelectMeetingDate : Formatters.date(meetingDate);
    final timeText = meetingTime == null
        ? l10n.prinSelectMeetingTime
        : '${meetingTime!.hour.toString().padLeft(2, '0')}:${meetingTime!.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.prinNoticeTypeLabel, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (key, label) in categories)
              AppFilterChip(label: label, selected: category == key, onSelected: (_) => onCategoryChanged(key)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.prinPriorityLevelLabel, style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (key, label) in priorities)
              AppFilterChip(label: label, selected: priority == key, onSelected: (_) => onPriorityChanged(key)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.prinRecipientDeptsLabel(selectedRoles.length), style: theme.textTheme.labelMedium),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (role, label) in roles)
              AppFilterChip(
                label: label,
                selected: selectedRoles.contains(role),
                onSelected: (checked) => onRoleToggled(role, checked),
              ),
          ],
        ),
        if (category == 'meeting') ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.prinMeetingTimeRequiredLabel,
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: dateText,
                        icon: Icons.calendar_today_outlined,
                        variant: AppButtonVariant.outlined,
                        onPressed: onPickMeetingDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: AppButton(
                        label: timeText,
                        icon: Icons.access_time_rounded,
                        variant: AppButtonVariant.outlined,
                        onPressed: onPickMeetingTime,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppTextField(label: l10n.prinTitleRequiredLabel, controller: titleController, maxLength: 160),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          label: l10n.prinDirectiveContentRequired,
          controller: messageController,
          maxLines: 4,
          maxLength: 2000,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(label: l10n.prinLocationOptionalLabel, controller: locationController, maxLength: 160),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(errorText!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: l10n.prinContinueAndConfirmSend,
          icon: Icons.send_rounded,
          loading: submitting,
          onPressed: submitting ? null : onSubmit,
        ),
      ],
    );
  }
}
