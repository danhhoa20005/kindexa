import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';

/// Bottom sheet ghi nhận kiểm thực 3 bước (`PUT /nutrition/safety/:mealType/steps/:step`).
Future<void> showChefSafetyStepSheet(
  BuildContext context, {
  required ChefSafetyInventoryBloc bloc,
  required KitchenMealSlot mealType,
  required int step,
  KitchenFoodInspection? existing,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _SafetyStepBody(bloc: bloc, mealType: mealType, step: step, existing: existing),
  );
}

class _SafetyStepBody extends StatefulWidget {
  const _SafetyStepBody({required this.bloc, required this.mealType, required this.step, this.existing});

  final ChefSafetyInventoryBloc bloc;
  final KitchenMealSlot mealType;
  final int step;
  final KitchenFoodInspection? existing;

  @override
  State<_SafetyStepBody> createState() => _SafetyStepBodyState();
}

class _SafetyStepBodyState extends State<_SafetyStepBody> {
  late final Map<String, bool> _checks = _initialChecks();
  late final TextEditingController _noteCtrl = TextEditingController(text: _initialNote());
  String? _noteError;
  String? _submitError;
  bool _awaitingSubmit = false;

  /// SAFETY (`S-24`): Khi bước kiểm thực chưa có biên bản lưu từ máy chủ, mọi công tắc
  /// điều kiện bắt buộc khởi tạo `false` để người phụ trách bếp chủ động xác nhận từng mục,
  /// tránh chạm nhầm ghi nhận biên bản "Đạt" giả.
  Map<String, bool> _initialChecks() {
    final ex = widget.existing;
    return switch (widget.step) {
      1 => {
        'sourceVerified': ex?.step1?.sourceVerified ?? false,
        'packagingPassed': ex?.step1?.packagingPassed ?? false,
        'sensoryPassed': ex?.step1?.sensoryPassed ?? false,
      },
      2 => {
        'kitchenHygiene': ex?.step2?.kitchenHygiene ?? false,
        'equipmentHygiene': ex?.step2?.equipmentHygiene ?? false,
        'staffHygiene': ex?.step2?.staffHygiene ?? false,
        'rawCookedSeparated': ex?.step2?.rawCookedSeparated ?? false,
        'cookingVerified': ex?.step2?.cookingVerified ?? false,
      },
      _ => {'sensoryPassed': ex?.step3?.sensoryPassed ?? false, 'utensilsHygiene': ex?.step3?.utensilsHygiene ?? false},
    };
  }

  String _initialNote() => switch (widget.step) {
    1 => widget.existing?.step1?.note ?? '',
    2 => widget.existing?.step2?.note ?? '',
    _ => widget.existing?.step3?.note ?? '',
  };

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  static List<(String, String)> _fieldsForStep(AppLocalizations l10n, int step) => switch (step) {
    1 => [
      ('sourceVerified', l10n.kitchCheckS1Source),
      ('packagingPassed', l10n.kitchCheckS1Packaging),
      ('sensoryPassed', l10n.kitchCheckS1Sensory),
    ],
    2 => [
      ('kitchenHygiene', l10n.kitchCheckS2Kitchen),
      ('equipmentHygiene', l10n.kitchCheckS2Equipment),
      ('staffHygiene', l10n.kitchCheckS2Staff),
      ('rawCookedSeparated', l10n.kitchCheckS2Separated),
      ('cookingVerified', l10n.kitchCheckS2Cooking),
    ],
    _ => [('sensoryPassed', l10n.kitchCheckS3Sensory), ('utensilsHygiene', l10n.kitchCheckS3Utensils)],
  };

  static String _stepTitle(AppLocalizations l10n, int step) => switch (step) {
    1 => l10n.kitchStep1FullTitle,
    2 => l10n.kitchStep2FullTitle,
    _ => l10n.kitchStep3FullTitle,
  };

  void _submit() {
    if (_awaitingSubmit || widget.bloc.state.hasUnknownWrite) return;
    final passed = _checks.values.every((v) => v);
    final note = _noteCtrl.text.trim();
    if (!passed && note.isEmpty) {
      setState(() => _noteError = context.l10n.kitchErrSafetyFailedNoteReq);
      return;
    }
    setState(() {
      _awaitingSubmit = true;
      _submitError = null;
    });
    widget.bloc.add(
      ChefSafetyStepSubmitted(
        mealType: widget.mealType,
        step: widget.step,
        checks: Map<String, Object?>.from(_checks),
        note: note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fields = _fieldsForStep(l10n, widget.step);
    final passed = _checks.values.every((v) => v);

    return BlocConsumer<ChefSafetyInventoryBloc, ChefSafetyInventoryState>(
      bloc: widget.bloc,
      listenWhen: (a, b) => _awaitingSubmit && a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          _awaitingSubmit = false;
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _awaitingSubmit = false;
            _submitError = state.submitFailure != null ? failureMessage(l10n, state.submitFailure!) : l10n.errorNetwork;
          });
        }
      },
      builder: (context, state) {
        final busy = (_awaitingSubmit && state.submitStatus == SubmitStatus.submitting) || state.hasUnknownWrite;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${_stepTitle(l10n, widget.step)} · ${widget.mealType.label}', style: theme.textTheme.titleLarge),
              if (widget.step == 3) ...[
                const SizedBox(height: AppSpacing.xs),
                LucianInlineAlert(
                  tone: LucianAlertTone.info,
                  title: l10n.kitchStep3SampleReqTitle,
                  message: l10n.kitchStep3SampleReqMsg,
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              for (final (key, label) in fields)
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(label, style: theme.textTheme.bodyMedium),
                  value: _checks[key] ?? false,
                  onChanged: busy
                      ? null
                      : (v) => setState(() {
                          _checks[key] = v;
                          _noteError = null;
                          _submitError = null;
                        }),
                ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: passed ? l10n.kitchFieldSafetyNoteOptional : l10n.kitchFieldSafetyNoteRequired,
                controller: _noteCtrl,
                maxLines: 2,
                maxLength: 500,
                enabled: !busy,
                errorText: _noteError,
                onChanged: (_) => setState(() {
                  _noteError = null;
                  _submitError = null;
                }),
              ),
              if (_submitError != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(_submitError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: AppSpacing.md),
              LucianMorphActionButton(
                label: l10n.kitchBtnConfirmStepPass(widget.step),
                icon: Icons.verified_outlined,
                phase: busy && passed ? LucianActionButtonPhase.busy : LucianActionButtonPhase.idle,
                onPressed: passed && !busy ? _submit : null,
              ),
              if (!passed) ...[
                const SizedBox(height: AppSpacing.xs),
                AppButton(
                  label: l10n.kitchBtnRecordHeld,
                  icon: Icons.pause_circle_outline_rounded,
                  variant: AppButtonVariant.danger,
                  loading: busy,
                  onPressed: busy ? null : _submit,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
