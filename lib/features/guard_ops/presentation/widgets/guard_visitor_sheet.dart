import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_logs_bloc.dart';

/// Bottom sheet ghi nhận khách vào trường (`POST /guard/visitors`).
Future<void> showGuardCreateVisitorSheet(BuildContext context, {required GuardLogsBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateVisitorSheetBody(bloc: bloc));
}

class _CreateVisitorSheetBody extends StatefulWidget {
  const _CreateVisitorSheetBody({required this.bloc});

  final GuardLogsBloc bloc;

  @override
  State<_CreateVisitorSheetBody> createState() => _CreateVisitorSheetBodyState();
}

class _CreateVisitorSheetBodyState extends State<_CreateVisitorSheetBody> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _hostCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _id4Ctrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _badgeCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _error;
  bool _submitted = false;
  bool _awaitingSubmit = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _orgCtrl.dispose();
    _purposeCtrl.dispose();
    _hostCtrl.dispose();
    _areaCtrl.dispose();
    _id4Ctrl.dispose();
    _plateCtrl.dispose();
    _badgeCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _clearErrorOnEdit(String _) {
    if (_error != null || _submitted) {
      setState(() => _error = null);
    }
  }

  void _submit() {
    if (_awaitingSubmit || widget.bloc.state.unknownOutcome) return;
    final l10n = context.l10n;
    if (_nameCtrl.text.trim().isEmpty || _purposeCtrl.text.trim().isEmpty || _hostCtrl.text.trim().isEmpty) {
      setState(() {
        _submitted = true;
        _error = l10n.guardVisitorValidationRequired;
      });
      return;
    }
    final id4 = _id4Ctrl.text.trim();
    if (id4.isNotEmpty && !RegExp(r'^\d{4}$').hasMatch(id4)) {
      setState(() {
        _submitted = true;
        _error = l10n.guardVisitorValidationId4;
      });
      return;
    }
    setState(() {
      _submitted = false;
      _error = null;
      _awaitingSubmit = true;
    });
    widget.bloc.add(
      GuardVisitorCreated(
        CreateGuardVisitorParams(
          fullName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          organization: _orgCtrl.text,
          purpose: _purposeCtrl.text,
          hostName: _hostCtrl.text,
          allowedArea: _areaCtrl.text,
          identityLast4: id4,
          vehiclePlate: _plateCtrl.text,
          badgeNumber: _badgeCtrl.text,
          note: _noteCtrl.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocConsumer<GuardLogsBloc, GuardLogsState>(
      bloc: widget.bloc,
      listenWhen: (a, b) => _awaitingSubmit && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSubmit = false;
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          if (state.unknownOutcome) {
            setState(() {
              _awaitingSubmit = false;
              _error = null;
            });
            return;
          }
          final fail = state.submitFailure;
          final msg = fail != null ? failureMessage(l10n, fail) : l10n.errorServer;
          final codeSuffix = (fail?.code != null && fail!.code!.isNotEmpty) ? ' [${fail.code}]' : '';
          setState(() {
            _awaitingSubmit = false;
            _error = '$msg$codeSuffix';
          });
        }
      },
      builder: (context, state) {
        final busy = _awaitingSubmit && state.submitStatus == SubmitStatus.submitting;
        final locked = state.unknownOutcome;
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
              Text(l10n.guardCreateVisitorTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              if (locked) ...[
                AppUnknownWriteState(
                  title: l10n.guardUnknownOutcomeTitle,
                  message: l10n.guardUnknownOutcomeFallback,
                  reconcileLabel: l10n.guardReloadStatusBtn,
                  onReconcile: () {
                    widget.bloc.add(const GuardLogsRefreshed());
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              AppTextField(
                label: l10n.guardVisitorNameField,
                controller: _nameCtrl,
                enabled: !busy,
                errorText: _submitted && _nameCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardVisitorPurposeField,
                controller: _purposeCtrl,
                enabled: !busy,
                errorText: _submitted && _purposeCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardVisitorHostField,
                controller: _hostCtrl,
                enabled: !busy,
                errorText: _submitted && _hostCtrl.text.trim().isEmpty ? l10n.commonRequiredField : null,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardPhoneLabel,
                controller: _phoneCtrl,
                enabled: !busy,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.guardOrgField, controller: _orgCtrl, enabled: !busy),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.guardAllowedAreaField, controller: _areaCtrl, enabled: !busy),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardIdLast4ShortField,
                controller: _id4Ctrl,
                enabled: !busy,
                keyboardType: TextInputType.number,
                maxLength: 4,
                onChanged: _clearErrorOnEdit,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardVehiclePlateLabel,
                controller: _plateCtrl,
                enabled: !busy,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(
                label: l10n.guardBadgeNumberField,
                controller: _badgeCtrl,
                enabled: !busy,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.commonNote, controller: _noteCtrl, enabled: !busy, maxLength: 500, maxLines: 2),
              if (_error != null) ...[const SizedBox(height: AppSpacing.xs), AppInlineErrorText(message: _error!)],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.guardSaveVisitorBtn,
                icon: Icons.person_add_alt_1_rounded,
                loading: busy,
                onPressed: (busy || locked) ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
