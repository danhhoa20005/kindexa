import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';

import 'pickup_record_card.dart';

/// Mở bottom sheet rà soát thông tin đón trả trước khi gửi đăng ký (P06).
///
/// Trả `true` chỉ khi phụ huynh xác nhận gửi sau khi kiểm tra tên bé, người đón và thời gian.
Future<bool> showPickupReviewSheet(
  BuildContext context, {
  required String childName,
  required AuthorizedPicker picker,
  required String pickupDate,
  String? expectedPickupTime,
  String note = '',
}) async {
  final ok = await showLucianBottomSheet<bool>(
    context,
    expandable: false,
    builder: (ctx) => _PickupReviewSheet(
      childName: childName,
      picker: picker,
      pickupDate: pickupDate,
      expectedPickupTime: expectedPickupTime,
      note: note,
    ),
  );
  return ok ?? false;
}

class _PickupReviewSheet extends StatelessWidget {
  const _PickupReviewSheet({
    required this.childName,
    required this.picker,
    required this.pickupDate,
    this.expectedPickupTime,
    this.note = '',
  });

  final String childName;
  final AuthorizedPicker picker;
  final String pickupDate;
  final String? expectedPickupTime;
  final String note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final date = SchoolTime.parseDateKey(pickupDate);
    final relation = PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(picker.relationship, 'vi'), locale);
    final pickerDetail = [picker.fullName, if (relation.isNotEmpty) relation].join(' · ');

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.pickupsReviewTitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.pickupsReviewSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InfoRow(icon: Icons.child_care_outlined, label: l10n.pickupsReviewStudentLabel, value: childName),
                  InfoRow(icon: Icons.person_outline_rounded, label: l10n.pickupsPickerLabel, value: pickerDetail),
                  if (picker.phone.isNotEmpty)
                    InfoRow(
                      icon: Icons.phone_outlined,
                      label: l10n.pickupsReviewPhoneLabel,
                      value: PrivacyMask.phone(picker.phone, revealed: false),
                    ),
                  InfoRow(
                    icon: Icons.event_outlined,
                    label: l10n.pickupsDateLabel,
                    value: date != null ? Formatters.date(date) : pickupDate,
                  ),
                  InfoRow(
                    icon: Icons.schedule_outlined,
                    label: l10n.pickupsExpectedTimeLabel,
                    value: (expectedPickupTime != null && expectedPickupTime!.isNotEmpty)
                        ? expectedPickupTime!
                        : l10n.pickupsReviewTimeUnspecified,
                  ),
                  if (note.trim().isNotEmpty)
                    InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.pickupsNoteLabel, value: note.trim()),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(1) >= 1.35) ...[
              AppButton(
                label: l10n.commonConfirmSend,
                icon: Icons.check_rounded,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppButton(
                label: l10n.commonEdit,
                variant: AppButtonVariant.outlined,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.commonEdit,
                      variant: AppButtonVariant.outlined,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: l10n.commonConfirmSend,
                      icon: Icons.check_rounded,
                      onPressed: () => Navigator.of(context).pop(true),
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
