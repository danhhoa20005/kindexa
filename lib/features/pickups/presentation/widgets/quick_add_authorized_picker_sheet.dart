import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/pickup_entities.dart';
import '../bloc/parent_pickup_bloc.dart';
import 'pickup_record_card.dart';

/// Mở bottom sheet cho phụ huynh đăng ký nhanh người đón ủy quyền (`POST /pickups` `save_authorized_pickers`).
///
/// Khi truyền [bloc], sheet giữ nguyên thông tin đã gõ nếu lưu thất bại và chỉ đóng khi máy chủ xác nhận thành công.
Future<AuthorizedPickerDraftItem?> showQuickAddAuthorizedPickerSheet(BuildContext context, {ParentPickupBloc? bloc}) {
  return showAppBottomSheet<AuthorizedPickerDraftItem>(
    context,
    showCloseButton: true,
    builder: (_) => QuickAddAuthorizedPickerSheet(bloc: bloc),
  );
}

class QuickAddAuthorizedPickerSheet extends StatefulWidget {
  const QuickAddAuthorizedPickerSheet({super.key, this.bloc});

  final ParentPickupBloc? bloc;

  @override
  State<QuickAddAuthorizedPickerSheet> createState() => _QuickAddAuthorizedPickerSheetState();
}

class _QuickAddAuthorizedPickerSheetState extends State<QuickAddAuthorizedPickerSheet> {
  static final _idCardPattern = RegExp(r'^(\d{4}|\d{9}|\d{12})$');

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _idCardCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  late String _relationship = PreschoolEnums.defaultPickerRelation;
  String? _nameError;
  String? _phoneError;
  String? _idCardError;
  bool _submittedInSheet = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _idCardCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');
    final idCard = _idCardCtrl.text.replaceAll(RegExp(r'\s+'), '').trim();
    final plate = _plateCtrl.text.trim().toUpperCase();

    final nameErr = (name.isEmpty || name.length > 120) ? l10n.ptUpPickerErrNameRequired : null;
    final missingContactAndId = phone.isEmpty && idCard.isEmpty;
    final phoneErr = missingContactAndId
        ? l10n.ptUpPickerErrContactOrIdRequired
        : ((phone.isNotEmpty && (phoneDigits.length < 8 || phoneDigits.length > 15))
              ? l10n.ptUpPickerErrPhoneInvalid
              : null);
    final idErr = (idCard.isNotEmpty && !_idCardPattern.hasMatch(idCard)) ? l10n.ptUpPickerErrIdCardInvalid : null;

    if (nameErr != null || phoneErr != null || idErr != null) {
      setState(() {
        _nameError = nameErr;
        _phoneError = phoneErr;
        _idCardError = idErr;
      });
      return;
    }

    final draft = AuthorizedPickerDraftItem(
      fullName: name,
      phone: phone,
      relationship: _relationship,
      identityCard: idCard.isEmpty ? null : idCard,
      vehiclePlate: plate,
    );
    final bloc = widget.bloc;
    if (bloc == null) {
      Navigator.of(context).pop(draft);
      return;
    }
    setState(() => _submittedInSheet = true);
    bloc.add(ParentPickupAuthorizedPickerAdded(draft));
  }

  Widget _buildBody(BuildContext context, {ParentPickupState? state}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final relations = PreschoolEnums.pickerRelations;
    final submitting = _submittedInSheet && state?.pickerSaveStatus == SubmitStatus.submitting;
    final hasUnknown =
        _submittedInSheet &&
        state?.pickerSaveStatus == SubmitStatus.failure &&
        ParentPickupState.isUnknownWriteFailure(state?.pickerSaveFailure);
    final locked = submitting || hasUnknown;
    final inlineFailure = (_submittedInSheet && state?.pickerSaveStatus == SubmitStatus.failure && !hasUnknown)
        ? state?.pickerSaveFailure
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.person_add_alt_1_rounded, size: 22, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.ptUpQuickAddPickerTitle,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.ptUpQuickAddPickerSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            if (hasUnknown && widget.bloc != null) ...[
              AppUnknownWriteState(
                title: l10n.acctUnknownWriteTitle,
                message: l10n.acctUnknownWriteFallback,
                reconcileLabel: l10n.attendanceReloadStatus,
                onReconcile: () => widget.bloc!.add(const ParentPickupRefreshed()),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            AppTextField(
              label: '${l10n.ptUpPickerFullNameField} *',
              controller: _nameCtrl,
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              textInputAction: TextInputAction.next,
              errorText: _nameError,
              enabled: !locked,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              initialValue: relations.contains(_relationship) ? _relationship : relations.first,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.ptUpPickerRelationField,
                prefixIcon: const Icon(Icons.family_restroom_outlined),
              ),
              items: [
                for (final rel in relations)
                  DropdownMenuItem(value: rel, child: Text(PreschoolEnums.pickerRelationLabel(rel, locale))),
              ],
              onChanged: locked
                  ? null
                  : (v) {
                      if (v != null) setState(() => _relationship = v);
                    },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.ptUpPickerPhoneField,
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.phone_outlined,
              errorText: _phoneError,
              enabled: !locked,
              onChanged: (_) {
                if (_phoneError != null) setState(() => _phoneError = null);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.ptUpPickerIdCardField,
              controller: _idCardCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              prefixIcon: Icons.badge_outlined,
              errorText: _idCardError,
              enabled: !locked,
              onChanged: (_) {
                if (_idCardError != null) setState(() => _idCardError = null);
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              label: l10n.ptUpPickerVehiclePlateField,
              controller: _plateCtrl,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!locked) _submit();
              },
              prefixIcon: Icons.directions_car_outlined,
              enabled: !locked,
            ),
            if (inlineFailure != null) ...[
              const SizedBox(height: AppSpacing.xs),
              AppInlineErrorText(message: pickupFailureMessage(l10n, inlineFailure)),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.ptUpPickerSubmitBtn,
              icon: Icons.verified_user_outlined,
              loading: submitting,
              onPressed: locked ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = widget.bloc;
    if (bloc == null) return _buildBody(context);
    return BlocConsumer<ParentPickupBloc, ParentPickupState>(
      bloc: bloc,
      listenWhen: (a, b) => a.pickerSaveStatus != b.pickerSaveStatus || a.authorizedPickers != b.authorizedPickers,
      listener: (ctx, state) {
        if (!_submittedInSheet) return;
        if (state.pickerSaveStatus == SubmitStatus.success) {
          Navigator.of(ctx).pop();
          return;
        }
        if (state.pickerSaveStatus == SubmitStatus.idle) {
          final targetName = _nameCtrl.text.trim().toLowerCase();
          final existsOnServer =
              targetName.isNotEmpty &&
              state.authorizedPickers.any((p) => p.fullName.trim().toLowerCase() == targetName);
          if (existsOnServer) {
            Navigator.of(ctx).pop();
          }
        }
      },
      builder: (ctx, state) => _buildBody(ctx, state: state),
    );
  }
}
