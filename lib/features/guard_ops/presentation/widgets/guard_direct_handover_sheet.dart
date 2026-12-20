import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_picker_photo_card.dart';

/// Bottom sheet bàn giao trả trẻ trực tiếp (`POST /pickups/direct-handover`) với đối chiếu bắt buộc.
Future<void> showGuardDirectHandoverSheet(
  BuildContext context, {
  required GuardGatePickupBloc bloc,
  required GuardPickupRosterItem item,
  String defaultOtpId = '',
}) {
  final expectedDateKey = bloc.state.dateKey;
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocBuilder<GuardGatePickupBloc, GuardGatePickupState>(
      bloc: bloc,
      builder: (context, state) => _DirectHandoverSheetBody(
        bloc: bloc,
        item: item,
        defaultOtpId: defaultOtpId,
        expectedDateKey: expectedDateKey,
        canWrite: state.canMutate() && state.dateKey == expectedDateKey,
      ),
    ),
  );
}

class _DirectHandoverSheetBody extends StatefulWidget {
  const _DirectHandoverSheetBody({
    required this.bloc,
    required this.item,
    required this.defaultOtpId,
    required this.expectedDateKey,
    required this.canWrite,
  });

  final GuardGatePickupBloc bloc;
  final GuardPickupRosterItem item;
  final String defaultOtpId;
  final String expectedDateKey;
  final bool canWrite;

  @override
  State<_DirectHandoverSheetBody> createState() => _DirectHandoverSheetBodyState();
}

class _DirectHandoverSheetBodyState extends State<_DirectHandoverSheetBody> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _relationCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  late String _selectedKey;
  bool _manualMode = false;
  bool _identityVerified = false;
  bool _photoCompared = false;
  bool _vehicleCompared = false;
  bool _forceAbsent = false;

  @override
  void initState() {
    super.initState();
    _otpCtrl.text = widget.defaultOtpId;
    if (widget.item.pickerOptions.isNotEmpty) {
      _selectedKey = widget.item.pickerOptions.first.key;
    } else {
      _selectedKey = '';
      _manualMode = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _relationCtrl.dispose();
    _otpCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  GuardPickerOption? get _selectedOption {
    if (_manualMode) return null;
    for (final opt in widget.item.pickerOptions) {
      if (opt.key == _selectedKey) return opt;
    }
    return null;
  }

  bool get _requiresPhoto => _selectedOption?.requiresPhotoComparison ?? false;
  bool get _requiresVehicle => _selectedOption?.requiresVehicleComparison ?? false;
  bool get _hasValidPicker => _manualMode ? _nameCtrl.text.trim().length >= 2 : _selectedOption != null;

  bool get _canSubmit =>
      widget.canWrite &&
      _hasValidPicker &&
      _identityVerified &&
      (!_requiresPhoto || _photoCompared) &&
      (!_requiresVehicle || _vehicleCompared);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selected = _selectedOption;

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
          Text(l10n.guardDirectHandoverTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.guardChildWithClass(widget.item.fullName, widget.item.className),
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (widget.item.pickerOptions.isNotEmpty) ...[
            Text(l10n.guardSelectRegisteredPicker, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final opt in widget.item.pickerOptions)
                  ChoiceChip(
                    label: Text('${opt.fullName}${opt.relationship.isEmpty ? '' : ' (${opt.relationship})'}'),
                    selected: !_manualMode && _selectedKey == opt.key,
                    onSelected: (_) => setState(() {
                      _manualMode = false;
                      _selectedKey = opt.key;
                      _photoCompared = false;
                      _vehicleCompared = false;
                    }),
                  ),
                ChoiceChip(
                  label: Text(l10n.guardEnterOtherPicker),
                  selected: _manualMode,
                  onSelected: (_) => setState(() {
                    _manualMode = true;
                    _photoCompared = false;
                    _vehicleCompared = false;
                  }),
                ),
              ],
            ),
          ],
          if (_manualMode) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.gpp_maybe_outlined,
              title: l10n.guardUnregisteredPickerTitle,
              message: l10n.guardUnregisteredPickerMsg,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.guardPickerNameRequiredField,
              controller: _nameCtrl,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(label: l10n.guardPhoneLabel, controller: _phoneCtrl, keyboardType: TextInputType.phone),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.guardPickerRelationField,
              controller: _relationCtrl,
              hint: l10n.guardPickerRelationHint,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardVerifiedOtpIdField, controller: _otpCtrl),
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
                  title: Text(l10n.guardDirectIdentityCheck, style: theme.textTheme.bodyMedium),
                ),
                if (_requiresPhoto && selected != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  GuardPickerPhotoCard(photoUrl: selected.photoUrl, pickerName: selected.fullName),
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
                    title: Text(
                      l10n.guardDirectVehicleCheck(selected?.vehiclePlate ?? ''),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                if (widget.item.isAbsent)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _forceAbsent,
                    onChanged: (v) => setState(() => _forceAbsent = v ?? false),
                    title: Text(l10n.guardDirectAbsentOverride, style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardHandoverNoteField, controller: _noteCtrl, maxLength: 500, maxLines: 2),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.guardDirectHandoverSubmitBtn,
            icon: Icons.how_to_reg_rounded,
            onPressed: !_canSubmit
                ? null
                : () {
                    widget.bloc.add(
                      GuardGateDirectHandoverSubmitted(
                        expectedDateKey: widget.expectedDateKey,
                        studentId: widget.item.studentId,
                        studentName: widget.item.fullName,
                        identityVerified: _identityVerified,
                        requiresPhoto: _requiresPhoto,
                        photoCompared: _photoCompared,
                        requiresVehicle: _requiresVehicle,
                        vehicleCompared: _vehicleCompared,
                        pickerKey: _manualMode ? '' : (selected?.key ?? ''),
                        pickerId: _manualMode ? '' : (selected?.pickerId ?? ''),
                        pickerFullName: _manualMode ? _nameCtrl.text : (selected?.fullName ?? ''),
                        pickerPhone: _manualMode ? _phoneCtrl.text : (selected?.phone ?? ''),
                        pickerRelationship: _manualMode ? _relationCtrl.text : (selected?.relationship ?? ''),
                        otpId: _otpCtrl.text,
                        note: _noteCtrl.text,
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
