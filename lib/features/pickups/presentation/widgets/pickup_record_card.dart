import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/pickup_entities.dart';

/// Chuẩn hóa mã quan hệ người đón (`'father'`, `'mother'`, ...) sang nhãn bản địa hóa qua [PreschoolEnums.pickerRelationLabel].
String formatPickerRelationLabel(String raw, [String? locale]) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final canonicalVi = switch (trimmed.toLowerCase()) {
    'father' => PureL10n.pEnumPickerFather('vi'),
    'mother' => PureL10n.pEnumPickerMother('vi'),
    'paternal_grandfather' => PureL10n.pEnumPickerPaternalGrandfather('vi'),
    'paternal_grandmother' => PureL10n.pEnumPickerPaternalGrandmother('vi'),
    'maternal_grandfather' => PureL10n.pEnumPickerMaternalGrandfather('vi'),
    'maternal_grandmother' => PureL10n.pEnumPickerMaternalGrandmother('vi'),
    'grandfather' || 'grandparent' => PureL10n.pEnumPickerGrandfather('vi'),
    'grandmother' => PureL10n.pEnumPickerGrandmother('vi'),
    'sibling' || 'brother' || 'sister' => PureL10n.pEnumPickerSibling('vi'),
    'aunt_uncle' || 'aunt' || 'uncle' => PureL10n.pEnumPickerAuntUncle('vi'),
    'guardian' => PureL10n.pEnumPickerGuardian('vi'),
    'relative' => PureL10n.pEnumPickerRelative('vi'),
    'parent' => PureL10n.pEnumPickerParent('vi'),
    'other' => PureL10n.pEnumOther('vi'),
    _ => trimmed,
  };
  return PreschoolEnums.pickerRelationLabel(canonicalVi, locale);
}

/// Chuẩn hóa mã phương tiện đón trả sang nhãn bản địa hóa qua [PreschoolEnums.vehicleTypeLabel].
String formatPickerVehicleLabel(String raw, [String? locale]) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final canonicalVi = switch (trimmed.toLowerCase()) {
    'motorbike' || 'motorcycle' => PureL10n.pEnumVehicleMotorbike('vi'),
    'car' || 'auto' => PureL10n.pEnumVehicleCar('vi'),
    'bike' || 'bicycle' || 'electric_bike' || 'ebike' => PureL10n.pEnumVehicleBikeElectric('vi'),
    'walking' || 'walk' => PureL10n.pEnumVehicleWalking('vi'),
    'other' => PureL10n.pEnumOther('vi'),
    _ => trimmed,
  };
  return PreschoolEnums.vehicleTypeLabel(canonicalVi, locale);
}

/// Quy đổi mã lỗi cục bộ của phân hệ đón trả trẻ sang thông điệp bản địa hóa.
String pickupFailureMessage(AppLocalizations l10n, Failure failure) {
  if (failure is ValidationFailure) {
    return switch (failure.code) {
      'PICKUP_PICKER_REQUIRED' => l10n.pickupsErrorPickerRequired,
      'PICKUP_PAST_DATE' => l10n.pickupsErrorPastDate,
      'PICKUP_INVALID_TIME' => l10n.pickupsErrorInvalidTime,
      'PICKUP_NOTE_TOO_LONG' => l10n.pickupsErrorNoteTooLong,
      'PICKUP_IDENTITY_REQUIRED' => l10n.pickupsErrorIdentityRequired,
      'PICKUP_UNDO_REASON_REQUIRED' => l10n.pickupsErrorUndoReasonRequired,
      'PICKUP_OTP_NAME_REQUIRED' => l10n.pickupsOtpErrorName,
      'PICKUP_OTP_PHONE_INVALID' => l10n.pickupsOtpErrorPhone,
      'PICKUP_OTP_ID_LAST4_INVALID' => l10n.pickupsOtpErrorIdLast4,
      'PICKUP_OTP_CODE_INVALID' => l10n.pickupsOtpErrorCode,
      'PICKUP_OTP_EXPIRED' => l10n.pickupsOtpExpired,
      _ => failureMessage(l10n, failure),
    };
  }
  return failureMessage(l10n, failure);
}

/// Thẻ hiển thị một lịch đón trẻ trên màn phụ huynh.
///
/// SECURITY: TUYỆT ĐỐI không hiển thị QR, OTP hay `pickupCode`.
class PickupRecordCard extends StatelessWidget {
  const PickupRecordCard({
    super.key,
    required this.record,
    this.cancelling = false,
    this.cancelEnabled = true,
    this.onCancel,
  });

  final PickupRecord record;
  final bool cancelling;
  final bool cancelEnabled;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final date = SchoolTime.parseDateKey(record.pickupDate);
    final status = StatusPresentation.request(context, record.status);
    final relationLabel = PreschoolEnums.pickerRelationLabel(
      formatPickerRelationLabel(record.picker.relationship, 'vi'),
      locale,
    );
    final pickerTitle = [
      if (record.picker.fullName.isNotEmpty) record.picker.fullName,
      if (relationLabel.isNotEmpty) '($relationLabel)',
    ].join(' ');
    final dateTimeLabel = [
      Formatters.date(date, locale),
      if (record.expectedPickupTime.isNotEmpty) record.expectedPickupTime,
    ].join(' · ');
    final studentName = record.studentName.trim();
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final Color? cardColor = record.isConfirmed
        ? Color.lerp(scheme.surface, semantic.successContainer, isDark ? 0.42 : 0.60)
        : null;
    final Color? cardBorderColor = record.isConfirmed ? semantic.success.withValues(alpha: isDark ? 0.65 : 0.50) : null;

    return AppCard(
      color: cardColor,
      borderColor: cardBorderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (studentName.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.child_care_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.rdPickupStudentHeader(studentName),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              Text(pickerTitle.isEmpty ? l10n.commonNotAvailable : pickerTitle, style: theme.textTheme.titleSmall),
              Wrap(
                spacing: AppSpacing.xxs,
                runSpacing: AppSpacing.xxs,
                children: [
                  status.chip(dense: true),
                  if (record.isConfirmed && record.authorizationMethod == 'otp')
                    AppStatusChip(
                      label: l10n.ptUpPickupVerifiedOtpBadge,
                      tone: StatusTone.info,
                      icon: Icons.verified_user_outlined,
                      dense: true,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          InfoRow(icon: Icons.event_outlined, label: l10n.pickupsDateLabel, value: dateTimeLabel),
          if (record.picker.phone.isNotEmpty)
            InfoRow(
              icon: Icons.phone_outlined,
              label: l10n.pickupsPickerLabel,
              value: PrivacyMask.phone(record.picker.phone, revealed: false),
            ),
          if (record.note.trim().isNotEmpty)
            InfoRow(icon: Icons.notes_outlined, label: l10n.commonNote, value: record.note.trim()),
          if (record.isConfirmed && record.confirmationNote.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.ptUpPickupHandoverNote(record.confirmationNote.trim()),
              style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          if (record.confirmedByName.isNotEmpty)
            InfoRow(icon: Icons.verified_user_outlined, label: l10n.pickupsConfirmedBy, value: record.confirmedByName),
          if (record.confirmedAt != null)
            InfoRow(
              icon: Icons.schedule_outlined,
              label: l10n.pickupsConfirmedAt,
              value: Formatters.dateTime(record.confirmedAt, locale),
            ),
          if (record.cancellationReason.trim().isNotEmpty)
            InfoRow(
              icon: Icons.cancel_outlined,
              label: l10n.pickupsCancellationReason,
              value: record.cancellationReason.trim(),
            ),
          if (record.isScheduled && onCancel != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.pickupsCancelAction,
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.outlined,
              loading: cancelling,
              onPressed: (!cancelEnabled || cancelling) ? null : onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
