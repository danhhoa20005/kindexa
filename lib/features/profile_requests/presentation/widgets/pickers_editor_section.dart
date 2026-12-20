import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/profile_change_request.dart';

/// Mục chỉnh sửa danh sách người được phép đón trong form yêu cầu cập nhật hồ sơ.
class PickersEditorSection extends StatelessWidget {
  const PickersEditorSection({super.key, required this.pickers, required this.enabled, required this.onChanged});

  static int _draftSeq = 0;

  final List<EditablePickerInput> pickers;
  final bool enabled;
  final ValueChanged<List<EditablePickerInput>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < pickers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _PickerEditorCard(
              key: pickers[i].id.isNotEmpty
                  ? ValueKey('picker-id-${pickers[i].id}')
                  : ValueKey('picker-local-${pickers[i].localKey.isEmpty ? i : pickers[i].localKey}'),
              index: i,
              picker: pickers[i],
              enabled: enabled,
              onUpdated: (updated) {
                final copy = List<EditablePickerInput>.from(pickers);
                copy[i] = EditablePickerInput(
                  id: updated.id,
                  localKey: pickers[i].localKey,
                  fullName: updated.fullName,
                  phone: updated.phone,
                  relationship: updated.relationship,
                  photoUrl: updated.photoUrl,
                  vehicleType: updated.vehicleType,
                  vehiclePlate: updated.vehiclePlate,
                  isActive: updated.isActive,
                );
                onChanged(copy);
              },
              onRemove: () {
                final copy = List<EditablePickerInput>.from(pickers)..removeAt(i);
                onChanged(copy);
              },
            ),
          ),
        if (pickers.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              l10n.healthPickersEmpty,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        if (pickers.length < ProfileChangeWhitelist.maxPickers)
          AppButton(
            label: l10n.profileReqAddPicker,
            icon: Icons.person_add_alt_1_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: enabled
                ? () => onChanged([...pickers, EditablePickerInput(localKey: 'draft-${++_draftSeq}', fullName: '')])
                : null,
          ),
      ],
    );
  }
}

class _PickerEditorCard extends StatefulWidget {
  const _PickerEditorCard({
    super.key,
    required this.index,
    required this.picker,
    required this.enabled,
    required this.onUpdated,
    required this.onRemove,
  });

  final int index;
  final EditablePickerInput picker;
  final bool enabled;
  final ValueChanged<EditablePickerInput> onUpdated;
  final VoidCallback onRemove;

  @override
  State<_PickerEditorCard> createState() => _PickerEditorCardState();
}

class _PickerEditorCardState extends State<_PickerEditorCard> {
  late final TextEditingController _name = TextEditingController(text: widget.picker.fullName);
  late final TextEditingController _phone = TextEditingController(text: widget.picker.phone);
  late final TextEditingController _relation = TextEditingController(text: widget.picker.relationship);
  late final TextEditingController _vehicleType = TextEditingController(text: widget.picker.vehicleType);
  late final TextEditingController _vehiclePlate = TextEditingController(text: widget.picker.vehiclePlate);

  @override
  void didUpdateWidget(covariant _PickerEditorCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.picker.fullName != widget.picker.fullName && _name.text != widget.picker.fullName) {
      _name.text = widget.picker.fullName;
    }
    if (oldWidget.picker.phone != widget.picker.phone && _phone.text != widget.picker.phone) {
      _phone.text = widget.picker.phone;
    }
    if (oldWidget.picker.relationship != widget.picker.relationship && _relation.text != widget.picker.relationship) {
      _relation.text = widget.picker.relationship;
    }
    if (oldWidget.picker.vehicleType != widget.picker.vehicleType && _vehicleType.text != widget.picker.vehicleType) {
      _vehicleType.text = widget.picker.vehicleType;
    }
    if (oldWidget.picker.vehiclePlate != widget.picker.vehiclePlate &&
        _vehiclePlate.text != widget.picker.vehiclePlate) {
      _vehiclePlate.text = widget.picker.vehiclePlate;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _relation.dispose();
    _vehicleType.dispose();
    _vehiclePlate.dispose();
    super.dispose();
  }

  void _emit() {
    // SECURITY: Giữ nguyên id (_id) và photoUrl của người đón gốc để backend
    // đối chiếu lại CCCD/ảnh gốc khi duyệt yêu cầu cập nhật.
    widget.onUpdated(
      EditablePickerInput(
        id: widget.picker.id,
        fullName: _name.text,
        phone: _phone.text,
        relationship: _relation.text,
        photoUrl: widget.picker.photoUrl,
        vehicleType: _vehicleType.text,
        vehiclePlate: _vehiclePlate.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('#${widget.index + 1}', style: Theme.of(context).textTheme.labelLarge)),
              IconButton(
                tooltip: l10n.profileReqRemovePicker,
                icon: const Icon(Icons.delete_outline),
                onPressed: widget.enabled ? widget.onRemove : null,
              ),
            ],
          ),
          AppTextField(
            label: l10n.profileReqPickerName,
            controller: _name,
            enabled: widget.enabled,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => _emit(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.profileReqPickerPhone,
            controller: _phone,
            enabled: widget.enabled,
            keyboardType: TextInputType.phone,
            onChanged: (_) => _emit(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.profileReqPickerRelation,
            controller: _relation,
            enabled: widget.enabled,
            onChanged: (_) => _emit(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.profileReqPickerVehicleType,
            controller: _vehicleType,
            enabled: widget.enabled,
            counterOnFocus: true,
            maxLength: ProfileChangeWhitelist.maxVehicleTypeLength,
            onChanged: (_) => _emit(),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.profileReqPickerVehiclePlate,
            controller: _vehiclePlate,
            enabled: widget.enabled,
            counterOnFocus: true,
            maxLength: ProfileChangeWhitelist.maxVehiclePlateLength,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => _emit(),
          ),
        ],
      ),
    );
  }
}
