import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../core/widgets/lucian_slide_confirm.dart';
import '../../domain/entities/guard_dashboard_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_safety_bloc.dart';

/// Bottom sheet tạo biên bản bàn giao ca trực (`POST /guard/handovers`).
Future<void> showGuardCreateHandoverSheet(
  BuildContext context, {
  required GuardSafetyBloc bloc,
  required List<GuardReceiver> receivers,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _CreateHandoverSheetBody(bloc: bloc, receivers: receivers),
  );
}

/// Bottom sheet tiếp nhận bàn giao ca trực dùng **Lucian #462** trượt xác nhận an toàn.
Future<void> showGuardAcceptHandoverSheet(
  BuildContext context, {
  required GuardSafetyBloc bloc,
  required GuardShiftHandover handover,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _AcceptHandoverSheetBody(bloc: bloc, handover: handover),
  );
}

class _CreateHandoverSheetBody extends StatefulWidget {
  const _CreateHandoverSheetBody({required this.bloc, required this.receivers});

  final GuardSafetyBloc bloc;
  final List<GuardReceiver> receivers;

  @override
  State<_CreateHandoverSheetBody> createState() => _CreateHandoverSheetBodyState();
}

class _CreateHandoverSheetBodyState extends State<_CreateHandoverSheetBody> {
  final _keysCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  GuardShiftName _shift = GuardShiftName.morning;
  String _receiverId = '';

  @override
  void initState() {
    super.initState();
    if (widget.receivers.isNotEmpty) _receiverId = widget.receivers.first.id;
  }

  @override
  void dispose() {
    _keysCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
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
          Text(l10n.guardCreateHandoverTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<GuardShiftName>(
            initialValue: _shift,
            decoration: InputDecoration(labelText: l10n.guardShiftField),
            items: [for (final s in GuardShiftName.values) DropdownMenuItem(value: s, child: Text(s.label))],
            onChanged: (v) {
              if (v != null) setState(() => _shift = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          if (widget.receivers.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(l10n.guardNoReceiversMsg),
            )
          else
            DropdownButtonFormField<String>(
              initialValue: widget.receivers.any((r) => r.id == _receiverId) ? _receiverId : widget.receivers.first.id,
              decoration: InputDecoration(labelText: l10n.guardReceiverField),
              items: [
                for (final r in widget.receivers) DropdownMenuItem(value: r.id, child: Text('${r.name} (${r.role})')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _receiverId = v);
              },
            ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardKeysEquipmentField, controller: _keysCtrl, maxLines: 2, maxLength: 1000),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.guardHandoverNoteField, controller: _notesCtrl, maxLines: 3, maxLength: 2000),
          const SizedBox(height: AppSpacing.md),
          LucianMorphActionButton(
            label: l10n.guardSaveSendHandoverBtn,
            icon: Icons.swap_horiz_rounded,
            onPressed: _receiverId.isEmpty
                ? null
                : () {
                    widget.bloc.add(
                      GuardHandoverCreated(
                        CreateGuardHandoverParams(
                          shiftName: _shift,
                          receiverId: _receiverId,
                          keysAndEquipment: _keysCtrl.text,
                          notes: _notesCtrl.text,
                        ),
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

class _AcceptHandoverSheetBody extends StatefulWidget {
  const _AcceptHandoverSheetBody({required this.bloc, required this.handover});

  final GuardSafetyBloc bloc;
  final GuardShiftHandover handover;

  @override
  State<_AcceptHandoverSheetBody> createState() => _AcceptHandoverSheetBodyState();
}

class _AcceptHandoverSheetBodyState extends State<_AcceptHandoverSheetBody> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final handover = widget.handover;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardAcceptHandoverTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            title: l10n.guardAcceptHandoverAlertTitle(handover.handedOverByName),
            message: l10n.guardAcceptHandoverAlertMsg(handover.visitorsRemaining, handover.openIncidents),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.guardAcceptHandoverNoteField, controller: _noteCtrl, maxLines: 2, maxLength: 500),
          const SizedBox(height: AppSpacing.md),
          LucianSlideConfirm(
            label: l10n.guardSlideAcceptHandoverLabel,
            confirmedLabel: l10n.guardSlideAcceptHandoverConfirmed,
            onConfirmed: () {
              widget.bloc.add(GuardHandoverAccepted(handoverId: handover.id, acceptanceNote: _noteCtrl.text.trim()));
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet kích hoạt chế độ khẩn cấp (`POST /guard/emergency-mode`),
/// sử dụng **Lucian #072** cảnh báo nguy hiểm + **Lucian #462** trượt xác nhận đỏ chống chạm nhầm.
Future<void> showGuardEmergencyActivateSheet(BuildContext context, {required GuardSafetyBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _EmergencyActivateSheetBody(bloc: bloc));
}

class _EmergencyActivateSheetBody extends StatefulWidget {
  const _EmergencyActivateSheetBody({required this.bloc});

  final GuardSafetyBloc bloc;

  @override
  State<_EmergencyActivateSheetBody> createState() => _EmergencyActivateSheetBodyState();
}

class _EmergencyActivateSheetBodyState extends State<_EmergencyActivateSheetBody> {
  final _titleCtrl = TextEditingController();
  final _instructionsCtrl = TextEditingController();
  GuardEmergencyLevel _level = GuardEmergencyLevel.security;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit => _titleCtrl.text.trim().isNotEmpty && _instructionsCtrl.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardEmergencyActivateBtn, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.warning_amber_rounded,
            title: l10n.guardEmergencyOnlyBoardTitle,
            message: l10n.guardEmergencyOnlyBoardMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<GuardEmergencyLevel>(
            initialValue: _level,
            decoration: InputDecoration(labelText: l10n.guardEmergencyTypeField),
            items: [for (final lv in GuardEmergencyLevel.values) DropdownMenuItem(value: lv, child: Text(lv.label))],
            onChanged: (v) {
              if (v != null) setState(() => _level = v);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardEmergencyTitleField,
            controller: _titleCtrl,
            maxLength: 160,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            label: l10n.guardEmergencyInstructionsField,
            controller: _instructionsCtrl,
            maxLines: 3,
            maxLength: 2000,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianSlideConfirm(
            label: l10n.guardSlideActivateEmergencyLabel,
            confirmedLabel: l10n.guardSlideActivateEmergencyConfirmed,
            destructive: true,
            enabled: _canSubmit,
            onConfirmed: () {
              if (!_canSubmit) return;
              widget.bloc.add(
                GuardEmergencyActivated(
                  ActivateGuardEmergencyParams(
                    level: _level,
                    title: _titleCtrl.text,
                    instructions: _instructionsCtrl.text,
                  ),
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

/// Bottom sheet kết thúc chế độ khẩn cấp (`PATCH /guard/emergency-mode/:id/resolve`, `c729b285`),
/// yêu cầu ghi chú biên bản xác nhận an toàn tối thiểu 5 ký tự + trượt xác nhận chống chạm nhầm.
Future<void> showGuardEmergencyResolveSheet(
  BuildContext context, {
  required GuardSafetyBloc bloc,
  required GuardEmergencyMode emergency,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _EmergencyResolveSheetBody(bloc: bloc, emergency: emergency),
  );
}

class _EmergencyResolveSheetBody extends StatefulWidget {
  const _EmergencyResolveSheetBody({required this.bloc, required this.emergency});

  final GuardSafetyBloc bloc;
  final GuardEmergencyMode emergency;

  @override
  State<_EmergencyResolveSheetBody> createState() => _EmergencyResolveSheetBodyState();
}

class _EmergencyResolveSheetBodyState extends State<_EmergencyResolveSheetBody> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit => _noteCtrl.text.trim().length >= 5;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final trimmed = _noteCtrl.text.trim();
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.guardResolveEmergencyTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.emergency.title,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.guardResolveEmergencyNoteLabel,
            hint: l10n.guardResolveEmergencyNoteHint,
            controller: _noteCtrl,
            maxLines: 3,
            maxLength: 1000,
            errorText: trimmed.isNotEmpty && trimmed.length < 5 ? l10n.guardResolveEmergencyNoteMinError : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          LucianSlideConfirm(
            label: l10n.guardResolveEmergencyBtn,
            confirmedLabel: l10n.guardResolveEmergencyBtn,
            enabled: _canSubmit,
            onConfirmed: () {
              if (!_canSubmit) return;
              widget.bloc.add(GuardEmergencyResolved(emergencyId: widget.emergency.id, resolutionNote: trimmed));
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
