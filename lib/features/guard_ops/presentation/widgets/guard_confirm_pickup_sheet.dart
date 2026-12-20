import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_picker_photo_card.dart';

/// Bottom sheet xác nhận giao trẻ theo lịch đón đã đăng ký (`PATCH /pickups/:id/confirm`).
///
/// SECURITY (`pickupController.js:764-766`):
/// Khóa nút xác nhận cho đến khi bảo vệ tích đủ:
/// - `identityVerified` (bắt buộc luôn luôn)
/// - `photoCompared` (bắt buộc khi người đón có `photoURL`)
/// - `vehicleCompared` (bắt buộc khi người đón có `vehiclePlate`)
Future<void> showGuardConfirmPickupSheet(
  BuildContext context, {
  required GuardGatePickupBloc bloc,
  required GuardPickupRecord record,
  bool isStudentAbsent = false,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
      bloc: bloc,
      builder: (context, state) => _ConfirmPickupSheetBody(
        bloc: bloc,
        record: record,
        isStudentAbsent: isStudentAbsent,
        canWrite: state.canMutate() && state.dateKey == record.pickupDate,
      ),
    ),
  );
}

class _ConfirmPickupSheetBody extends StatefulWidget {
  const _ConfirmPickupSheetBody({
    required this.bloc,
    required this.record,
    required this.isStudentAbsent,
    required this.canWrite,
  });

  final GuardGatePickupBloc bloc;
  final GuardPickupRecord record;
  final bool isStudentAbsent;
  final bool canWrite;

  @override
  State<_ConfirmPickupSheetBody> createState() => _ConfirmPickupSheetBodyState();
}

class _ConfirmPickupSheetBodyState extends State<_ConfirmPickupSheetBody> {
  final _noteCtrl = TextEditingController();
  bool _identityVerified = false;
  bool _photoCompared = false;
  bool _vehicleCompared = false;
  bool _forceAbsent = false;

  bool get _requiresPhoto => widget.record.picker.requiresPhotoComparison;
  bool get _requiresVehicle => widget.record.picker.requiresVehicleComparison;

  bool get _canSubmit =>
      widget.canWrite &&
      _identityVerified &&
      (!_requiresPhoto || _photoCompared) &&
      (!_requiresVehicle || _vehicleCompared);

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picker = widget.record.picker;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardConfirmPickupTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            widget.record.className.isEmpty
                ? l10n.guardChildLabel(widget.record.studentName)
                : l10n.guardChildWithClass(widget.record.studentName, widget.record.className),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          _PickerSummaryBox(picker: picker, isOtp: widget.record.isOtp),
          const SizedBox(height: AppSpacing.sm),
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            icon: Icons.badge_outlined,
            title: l10n.guardConfirmMandatoryAlertTitle,
            message: l10n.guardConfirmMandatoryAlertMsg,
          ),
          const SizedBox(height: AppSpacing.xs),
          ListTileTheme(
            data: const ListTileThemeData(horizontalTitleGap: AppSpacing.xxs, minLeadingWidth: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _identityVerified,
                  onChanged: (v) => setState(() => _identityVerified = v ?? false),
                  title: Text(l10n.guardConfirmIdentityCheck, style: theme.textTheme.bodyMedium),
                ),
                if (_requiresPhoto) ...[
                  const SizedBox(height: AppSpacing.xs),
                  GuardPickerPhotoCard(photoUrl: picker.photoUrl, pickerName: picker.fullName),
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _photoCompared,
                    onChanged: (v) => setState(() => _photoCompared = v ?? false),
                    title: Text(l10n.guardPhotoComparedCheckbox, style: theme.textTheme.bodyMedium),
                  ),
                ],
                if (_requiresVehicle)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _vehicleCompared,
                    onChanged: (v) => setState(() => _vehicleCompared = v ?? false),
                    title: Text(l10n.guardConfirmVehicleCheck(picker.vehiclePlate), style: theme.textTheme.bodyMedium),
                  ),
                if (widget.isStudentAbsent)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _forceAbsent,
                    onChanged: (v) => setState(() => _forceAbsent = v ?? false),
                    title: Text(l10n.guardConfirmAbsentOverride, style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardHandoverNoteOptional, controller: _noteCtrl, maxLength: 500, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(
            label: l10n.guardConfirmPickupSubmitBtn,
            icon: Icons.verified_user_rounded,
            onPressed: !_canSubmit
                ? null
                : () {
                    widget.bloc.add(
                      GuardGatePickupConfirmed(
                        expectedDateKey: widget.record.pickupDate,
                        pickupId: widget.record.id,
                        identityVerified: _identityVerified,
                        requiresPhoto: _requiresPhoto,
                        photoCompared: _photoCompared,
                        requiresVehicle: _requiresVehicle,
                        vehicleCompared: _vehicleCompared,
                        confirmationNote: _noteCtrl.text,
                        forceAbsentHandover: _forceAbsent,
                      ),
                    );
                    Navigator.of(context).pop();
                  },
          ),
        ],
      ),
    );
  }
}

class _PickerSummaryBox extends StatefulWidget {
  const _PickerSummaryBox({required this.picker, required this.isOtp});

  final GuardPickupPicker picker;
  final bool isOtp;

  @override
  State<_PickerSummaryBox> createState() => _PickerSummaryBoxState();
}

class _PickerSummaryBoxState extends State<_PickerSummaryBox> {
  bool _phoneRevealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final picker = widget.picker;
    final vehicleInfo =
        '${picker.vehicleType.isEmpty ? l10n.guardVehicleShortFallback : picker.vehicleType} · ${picker.vehiclePlate}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: AppRadius.input,
        border: Border.all(color: context.tactile.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(picker.fullName, style: theme.textTheme.titleSmall),
              if (picker.relationship.isNotEmpty)
                AppStatusChip(label: picker.relationship, tone: StatusTone.info, dense: true),
              if (widget.isOtp) AppStatusChip(label: l10n.guardOtpProxyChip, tone: StatusTone.warning, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (picker.phone.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.guardPhonePrefix(PrivacyMask.phone(picker.phone, revealed: _phoneRevealed)),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                PrivacyRevealButton(
                  revealed: _phoneRevealed,
                  onToggle: () => setState(() => _phoneRevealed = !_phoneRevealed),
                  onAutoHide: () => setState(() => _phoneRevealed = false),
                  showLabel: l10n.privacyShowSensitive,
                  hideLabel: l10n.privacyHideSensitive,
                  compact: true,
                ),
              ],
            ),
          if (picker.identityCardLast4.isNotEmpty)
            Text(l10n.guardConfirmIdLast4Line(picker.identityCardLast4), style: theme.textTheme.bodySmall),
          if (picker.vehiclePlate.isNotEmpty)
            Text(l10n.guardVehicleInfoLine(vehicleInfo), style: theme.textTheme.bodySmall),
          if (picker.requiresPhotoComparison)
            Text(
              l10n.guardPickerHasPhotoHint,
              style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.info),
            ),
        ],
      ),
    );
  }
}
