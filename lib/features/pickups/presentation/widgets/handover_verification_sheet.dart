import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/teacher_pickup_bloc.dart';
import 'handover_verification_widgets.dart';
import 'pickup_record_card.dart';
import 'teacher_pickup_otp_sheet.dart';

/// Mở bottom sheet xác minh danh tính trước khi bàn giao trẻ cho người đón.
///
/// SECURITY: nút xác nhận bị vô hiệu hóa cho tới khi giáo viên tích BẮT BUỘC
/// "Đã đối chiếu danh tính người đón" và thỏa các đối chiếu bắt buộc của lịch.
Future<TeacherHandoverRequest?> showHandoverVerificationSheet(
  BuildContext context, {
  required PickupRosterItem item,
  VoidCallback? onVerifyOtp,
}) {
  return showAppBottomSheet<TeacherHandoverRequest>(
    context,
    builder: (ctx) => HandoverVerificationSheet(
      item: item,
      onVerifyOtp: onVerifyOtp == null
          ? null
          : () {
              Navigator.of(ctx).pop();
              onVerifyOtp();
            },
    ),
  );
}

/// Nội dung bottom sheet xác minh bàn giao trẻ (public để kiểm thử độc lập).
class HandoverVerificationSheet extends StatefulWidget {
  const HandoverVerificationSheet({super.key, required this.item, this.onVerifyOtp});

  final PickupRosterItem item;
  final VoidCallback? onVerifyOtp;

  @override
  State<HandoverVerificationSheet> createState() => _HandoverVerificationSheetState();
}

class _HandoverVerificationSheetState extends State<HandoverVerificationSheet> {
  static const _scheduledSelection = '__scheduled__';

  late String? _selectedValue;
  bool _identityVerified = false;
  bool _photoCompared = false;
  bool _vehicleCompared = false;
  bool _skipAfternoonSnack = false;
  bool _showNoteField = false;
  bool _noteOverLimit = false;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item.hasActiveSchedule) {
      _selectedValue = _scheduledSelection;
    } else if (widget.item.pickerOptions.isNotEmpty) {
      _selectedValue = widget.item.pickerOptions.first.key;
    } else {
      _selectedValue = null;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _usingScheduled => _selectedValue == _scheduledSelection && widget.item.hasActiveSchedule;

  PickupOption? get _selectedOption {
    if (_usingScheduled || _selectedValue == null) return null;
    for (final opt in widget.item.pickerOptions) {
      if (opt.key == _selectedValue) return opt;
    }
    return null;
  }

  String? get _activePhotoUrl => _usingScheduled ? widget.item.scheduledPickup?.picker.photoUrl : null;

  bool get _activeHasPhoto => _usingScheduled && (widget.item.scheduledPickup?.picker.hasPhoto ?? false);

  bool get _photoRequired => _activeHasPhoto;

  bool get _vehicleRequired =>
      _usingScheduled && (widget.item.scheduledPickup?.picker.vehiclePlate.trim().isNotEmpty ?? false);

  bool get _canConfirm {
    if (!_identityVerified) return false;
    if (_selectedValue == null) return false;
    if (_photoRequired && !_photoCompared) return false;
    if (_vehicleRequired && !_vehicleCompared) return false;
    if (_noteController.text.trim().length > kPickupNoteMaxLength) return false;
    return true;
  }

  void _onSelectionChanged(String? value) {
    if (value == _selectedValue) return;
    setState(() {
      _selectedValue = value;
      _identityVerified = false;
      _photoCompared = false;
      _vehicleCompared = false;
    });
  }

  void _submit() {
    if (!_canConfirm) return;
    final scheduled = widget.item.scheduledPickup;
    final option = _selectedOption;
    final request = _usingScheduled && scheduled != null
        ? TeacherHandoverRequest(
            studentId: widget.item.studentId,
            studentName: widget.item.fullName,
            identityVerified: _identityVerified,
            scheduledPickupId: scheduled.id,
            pickerId: scheduled.picker.pickerId,
            confirmationNote: _noteController.text.trim(),
            photoCompared: _activeHasPhoto && _photoCompared,
            vehicleCompared: _vehicleRequired && _vehicleCompared,
            skipAfternoonSnack: _skipAfternoonSnack,
          )
        : TeacherHandoverRequest(
            studentId: widget.item.studentId,
            studentName: widget.item.fullName,
            identityVerified: _identityVerified,
            pickerId: option?.pickerId ?? '',
            pickerKey: option?.key ?? '',
            confirmationNote: _noteController.text.trim(),
            photoCompared: false,
            vehicleCompared: false,
            skipAfternoonSnack: _skipAfternoonSnack,
          );
    Navigator.of(context).pop(request);
  }

  Future<void> _handleVerifyOtp() async {
    if (widget.onVerifyOtp != null) {
      widget.onVerifyOtp!();
      return;
    }
    await showTeacherPickupOtpSheet(context, preselected: widget.item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final scheduled = widget.item.scheduledPickup;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HandoverSheetHeader(item: widget.item),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.item.isAbsent) ...[const HandoverAbsentBanner(), const SizedBox(height: AppSpacing.xs)],
                    RadioGroup<String>(
                      groupValue: _selectedValue,
                      onChanged: _onSelectionChanged,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (widget.item.hasActiveSchedule && scheduled != null) ...[
                            Text(
                              l10n.pickupsScheduledOptionLabel,
                              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            HandoverPickerOptionCard(
                              value: _scheduledSelection,
                              selected: _usingScheduled,
                              title: scheduled.picker.fullName,
                              subtitle: [
                                if (scheduled.picker.relationship.isNotEmpty)
                                  PreschoolEnums.pickerRelationLabel(
                                    formatPickerRelationLabel(scheduled.picker.relationship, 'vi'),
                                    locale,
                                  ),
                                if (scheduled.picker.phone.isNotEmpty) scheduled.picker.phone,
                                if (scheduled.expectedPickupTime.isNotEmpty) scheduled.expectedPickupTime,
                              ].join(' · '),
                              extra: scheduled.picker.hasVehicle
                                  ? l10n.pickupsVehicleInfo(
                                      [
                                        if (scheduled.picker.vehicleType.trim().isNotEmpty)
                                          formatPickerVehicleLabel(scheduled.picker.vehicleType, locale),
                                        scheduled.picker.vehiclePlate,
                                      ].where((e) => e.trim().isNotEmpty).join(' - '),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          if (!widget.item.hasActiveSchedule) ...[
                            if (widget.item.pickerOptions.isEmpty)
                              Text(
                                l10n.pickupsNoPickerOptions,
                                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                              )
                            else
                              for (final opt in widget.item.pickerOptions.take(2))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs + 2),
                                  child: HandoverPickerOptionCard(
                                    value: opt.key,
                                    selected: _selectedValue == opt.key,
                                    title: opt.fullName,
                                    subtitle: [
                                      if (opt.relationship.isNotEmpty)
                                        PreschoolEnums.pickerRelationLabel(
                                          formatPickerRelationLabel(opt.relationship, 'vi'),
                                          locale,
                                        ),
                                      if (opt.phone.isNotEmpty) opt.phone,
                                    ].join(' · '),
                                  ),
                                ),
                          ],
                          if (_selectedValue != null && (_activePhotoUrl?.trim().isNotEmpty ?? false)) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            HandoverPickerPhotoCard(
                              photoUrl: _activePhotoUrl,
                              onPhotoRetry: () {
                                if (_photoCompared) setState(() => _photoCompared = false);
                              },
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          ListTileTheme(
                            data: const ListTileThemeData(horizontalTitleGap: AppSpacing.xxs, minLeadingWidth: 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Material(
                                  color: _identityVerified
                                      ? semantic.successContainer.withValues(alpha: 0.55)
                                      : scheme.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppRadius.input,
                                    side: BorderSide(
                                      color: _identityVerified ? semantic.success : scheme.outlineVariant,
                                      width: _identityVerified ? 2 : 1.5,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: CheckboxListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: 2),
                                    controlAffinity: ListTileControlAffinity.leading,
                                    value: _identityVerified,
                                    onChanged: (v) => setState(() => _identityVerified = v ?? false),
                                    secondary: Icon(
                                      Icons.badge_outlined,
                                      size: 20,
                                      color: _identityVerified ? semantic.success : scheme.onSurfaceVariant,
                                    ),
                                    title: Text(
                                      l10n.pickupsVerifyIdentityLabel,
                                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                                    ),
                                  ),
                                ),
                                if (_activeHasPhoto) ...[
                                  const SizedBox(height: AppSpacing.xxs + 2),
                                  Material(
                                    color: _photoCompared
                                        ? semantic.successContainer.withValues(alpha: 0.55)
                                        : scheme.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadius.input,
                                      side: BorderSide(
                                        color: _photoCompared ? semantic.success : scheme.outlineVariant,
                                        width: _photoCompared ? 2 : 1.2,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: CheckboxListTile(
                                      dense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                                      controlAffinity: ListTileControlAffinity.leading,
                                      value: _photoCompared,
                                      onChanged: (v) => setState(() => _photoCompared = v ?? false),
                                      secondary: Icon(
                                        Icons.photo_camera_front_outlined,
                                        size: 20,
                                        color: _photoCompared ? semantic.success : scheme.onSurfaceVariant,
                                      ),
                                      title: Text(
                                        l10n.pickupsPhotoComparedLabel,
                                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                                if (_vehicleRequired) ...[
                                  const SizedBox(height: AppSpacing.xxs + 2),
                                  Material(
                                    color: _vehicleCompared
                                        ? semantic.successContainer.withValues(alpha: 0.55)
                                        : scheme.surface,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadius.input,
                                      side: BorderSide(
                                        color: _vehicleCompared ? semantic.success : scheme.outlineVariant,
                                        width: _vehicleCompared ? 2 : 1.2,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: CheckboxListTile(
                                      dense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                                      controlAffinity: ListTileControlAffinity.leading,
                                      value: _vehicleCompared,
                                      onChanged: (v) => setState(() => _vehicleCompared = v ?? false),
                                      secondary: Icon(
                                        Icons.directions_car_outlined,
                                        size: 20,
                                        color: _vehicleCompared ? semantic.success : scheme.onSurfaceVariant,
                                      ),
                                      title: Text(
                                        l10n.pickupsVehicleComparedLabel,
                                        style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if ((widget.item.hasActiveSchedule && widget.item.pickerOptions.isNotEmpty) ||
                              (!widget.item.hasActiveSchedule && widget.item.pickerOptions.length > 2)) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.pickupsOtherPickersLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            for (final opt
                                in (widget.item.hasActiveSchedule
                                    ? widget.item.pickerOptions
                                    : widget.item.pickerOptions.skip(2)))
                              Padding(
                                padding: const EdgeInsets.only(bottom: AppSpacing.xxs + 2),
                                child: HandoverPickerOptionCard(
                                  value: opt.key,
                                  selected: _selectedValue == opt.key,
                                  title: opt.fullName,
                                  subtitle: [
                                    if (opt.relationship.isNotEmpty)
                                      PreschoolEnums.pickerRelationLabel(
                                        formatPickerRelationLabel(opt.relationship, 'vi'),
                                        locale,
                                      ),
                                    if (opt.phone.isNotEmpty) opt.phone,
                                  ].join(' · '),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    if (_showNoteField || _noteController.text.isNotEmpty) ...[
                      AppTextField(
                        label: l10n.commonNote,
                        controller: _noteController,
                        maxLines: 1,
                        counterOnFocus: true,
                        maxLength: kPickupNoteMaxLength,
                        onChanged: (v) {
                          final over = v.trim().length > kPickupNoteMaxLength;
                          if (over != _noteOverLimit) {
                            setState(() => _noteOverLimit = over);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                    ],
                    Wrap(
                      spacing: AppSpacing.xxs,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (!_usingScheduled)
                          AppFilterChip(
                            key: const ValueKey('handover_skip_afternoon_snack_chip'),
                            compact: true,
                            icon: Icons.no_meals_outlined,
                            label: l10n.ptUpHandoverSkipSnackTitle,
                            selected: _skipAfternoonSnack,
                            onSelected: (v) => setState(() => _skipAfternoonSnack = v),
                          ),
                        if (!_showNoteField && _noteController.text.isEmpty)
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                              minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                            ),
                            onPressed: () => setState(() => _showNoteField = true),
                            icon: const Icon(Icons.edit_note_rounded, size: 18),
                            label: Text(l10n.commonNote),
                          ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                            minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                          ),
                          onPressed: _handleVerifyOtp,
                          icon: const Icon(Icons.pin_outlined, size: 18),
                          label: Text(l10n.rdPickupVerifyOtpBtn),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: AppButton(
                label: l10n.pickupsConfirmHandoverButton,
                icon: Icons.verified_outlined,
                onPressed: _canConfirm ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
