import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';

/// Mở bottom sheet ghi nhận cân nặng – chiều cao theo tháng (có kiểm tra BMI 5–80 và bước Xem trước).
Future<bool> showStudentGrowthSheet(
  BuildContext context, {
  required StudentDetail detail,
  required StudentDetailBloc bloc,
}) async {
  bloc.add(const StudentDetailMutationCleared());
  final saved = await showAppBottomSheet<bool>(
    context,
    builder: (_) => BlocProvider<StudentDetailBloc>.value(
      value: bloc,
      child: _StudentGrowthSheet(detail: detail),
    ),
  );
  bloc.add(const StudentDetailMutationCleared());
  return saved ?? false;
}

class _StudentGrowthSheet extends StatefulWidget {
  const _StudentGrowthSheet({required this.detail});

  final StudentDetail detail;

  @override
  State<_StudentGrowthSheet> createState() => _StudentGrowthSheetState();
}

class _StudentGrowthSheetState extends State<_StudentGrowthSheet> {
  static final RegExp _monthRe = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  late final String _initialMonth = _currentYearMonth();
  late final TextEditingController _monthCtrl = TextEditingController(text: _initialMonth);
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  bool _previewing = false;
  UpsertGrowthRecordInput? _validatedDraft;
  double? _previewBmi;
  String? _localError;

  static String _currentYearMonth() {
    final now = SchoolTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    for (final c in [_monthCtrl, _weightCtrl, _heightCtrl, _noteCtrl]) {
      c.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (mounted) {
      setState(() {
        if (_localError != null) _localError = null;
      });
    }
  }

  @override
  void dispose() {
    for (final c in [_monthCtrl, _weightCtrl, _heightCtrl, _noteCtrl]) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  bool get _isDirty =>
      _monthCtrl.text.trim() != _initialMonth ||
      _weightCtrl.text.trim().isNotEmpty ||
      _heightCtrl.text.trim().isNotEmpty ||
      _noteCtrl.text.trim().isNotEmpty;

  static double? _parseDecimal(String raw) => double.tryParse(raw.trim().replaceAll(',', '.'));

  Future<void> _pickMonth(BuildContext context) async {
    final now = SchoolTime.now();
    final currentText = _monthCtrl.text.trim();
    final initial = _monthRe.hasMatch(currentText)
        ? (DateTime.tryParse('$currentText-01') ?? DateTime(now.year, now.month))
        : DateTime(now.year, now.month);
    final picked = await pickAppDate(
      context,
      initial: initial,
      first: DateTime(now.year - 6, 1, 1),
      last: DateTime(now.year, now.month, 28),
    );
    if (picked != null && mounted) {
      _monthCtrl.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}';
    }
  }

  void _goToPreview(BuildContext context) {
    final l10n = context.l10n;
    final month = _monthCtrl.text.trim();
    final now = SchoolTime.now();
    final maxMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final bd = widget.detail.summary.birthDate;
    final localBd = bd == null ? null : (bd.isUtc ? SchoolTime.toSchool(bd) : bd);
    final minMonth = localBd != null
        ? '${localBd.year}-${localBd.month.toString().padLeft(2, '0')}'
        : '${now.year - 12}-01';
    final weight = _parseDecimal(_weightCtrl.text);
    final height = _parseDecimal(_heightCtrl.text);
    if (!_monthRe.hasMatch(month) ||
        month.compareTo(maxMonth) > 0 ||
        month.compareTo(minMonth) < 0 ||
        weight == null ||
        !weight.isFinite ||
        weight < 1 ||
        weight > 120 ||
        height == null ||
        !height.isFinite ||
        height < 30 ||
        height > 200) {
      setState(() => _localError = l10n.rdClsGrowthInvalidInput);
      return;
    }
    final heightM = height / 100.0;
    final bmi = double.parse((weight / (heightM * heightM)).toStringAsFixed(1));
    if (!bmi.isFinite || bmi < 5 || bmi > 80) {
      setState(() => _localError = l10n.rdClsGrowthInvalidInput);
      return;
    }

    context.read<StudentDetailBloc>().add(const StudentDetailMutationCleared());
    setState(() {
      _validatedDraft = UpsertGrowthRecordInput(
        month: month,
        weightKg: double.parse(weight.toStringAsFixed(1)),
        heightCm: double.parse(height.toStringAsFixed(1)),
        note: _noteCtrl.text.trim(),
      );
      _previewBmi = bmi;
      _localError = null;
      _previewing = true;
    });
  }

  Future<void> _handleClose(BuildContext context, bool formLocked) async {
    if (formLocked) return;
    if (_isDirty) {
      final l10n = context.l10n;
      final discard = await showAppConfirmDialog(
        context,
        title: l10n.commonDiscardTitle,
        message: l10n.commonDiscardMessage,
        confirmLabel: l10n.commonDiscard,
        destructive: true,
      );
      if (!discard || !context.mounted) return;
    }
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocConsumer<StudentDetailBloc, StudentDetailState>(
      listenWhen: (a, b) => a.mutationStatus != b.mutationStatus || (a.hasUnknownMutation && !b.hasUnknownMutation),
      listener: (context, state) {
        if (state.mutationStatus == SubmitStatus.success) {
          Navigator.of(context).pop(true);
          return;
        }
        final draft = _validatedDraft;
        if (draft != null && state.detail != null && !state.hasUnknownMutation) {
          final committed = state.detail!.growthRecords.any(
            (g) =>
                g.month.trim() == draft.month.trim() &&
                g.weightKg != null &&
                (g.weightKg! - draft.weightKg).abs() < 0.05 &&
                g.heightCm != null &&
                (g.heightCm! - draft.heightCm).abs() < 0.05,
          );
          if (committed) {
            Navigator.of(context).pop(true);
          } else if (_previewing) {
            setState(() => _previewing = false);
          }
        }
      },
      builder: (context, state) {
        final submitting = state.mutationStatus == SubmitStatus.submitting;
        final hasUnknownWrite = state.hasUnknownMutation;
        final formLocked = submitting || hasUnknownWrite;
        final serverError =
            !hasUnknownWrite && state.mutationStatus == SubmitStatus.failure && state.mutationFailure != null
            ? failureMessage(l10n, state.mutationFailure!)
            : null;
        final errorMsg = _localError ?? serverError;

        return PopScope(
          canPop: !_previewing && !_isDirty && !formLocked,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || formLocked) return;
            if (_previewing) {
              setState(() => _previewing = false);
              return;
            }
            _handleClose(context, formLocked);
          },
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.94,
              builder: (context, scrollController) => SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compactHeight = constraints.maxHeight < 280;
                    final header = Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _previewing ? l10n.rdClsGrowthPreviewTitle : l10n.rdClsGrowthSheetTitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  widget.detail.summary.fullName,
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.commonClose,
                            onPressed: formLocked ? null : () => _handleClose(context, formLocked),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    );
                    final bodyChildren = <Widget>[
                      if (hasUnknownWrite) ...[
                        AppUnknownWriteState(
                          title: l10n.acctUnknownWriteTitle,
                          message: l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => context.read<StudentDetailBloc>().add(
                            StudentDetailRefreshed(
                              attendanceEnabled: readTenantModuleEnabled(context, TenantModules.attendance),
                              nutritionEnabled: readTenantModuleEnabled(context, TenantModules.nutrition),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (errorMsg != null) ...[
                        AppInlineErrorText(message: errorMsg),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (_previewing && _validatedDraft != null)
                        _buildPreviewCard(context, _validatedDraft!, _previewBmi!)
                      else
                        _buildFormFields(context, formLocked),
                    ];
                    final footer = Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                      child: _previewing
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppButton(
                                  label: l10n.commonSave,
                                  icon: Icons.check_rounded,
                                  loading: submitting,
                                  onPressed: formLocked || _validatedDraft == null
                                      ? null
                                      : () => context.read<StudentDetailBloc>().add(
                                          StudentGrowthUpsertSubmitted(_validatedDraft!),
                                        ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                AppButton(
                                  label: l10n.commonBack,
                                  icon: Icons.arrow_back_rounded,
                                  variant: AppButtonVariant.outlined,
                                  onPressed: formLocked ? null : () => setState(() => _previewing = false),
                                ),
                              ],
                            )
                          : AppButton(
                              label: l10n.dailyCarePreview,
                              icon: Icons.visibility_outlined,
                              onPressed: formLocked ? null : () => _goToPreview(context),
                            ),
                    );
                    if (compactHeight) {
                      return SingleChildScrollView(
                        controller: scrollController,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            header,
                            const Divider(height: 1),
                            Padding(
                              padding: AppSpacing.page,
                              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: bodyChildren),
                            ),
                            footer,
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        header,
                        const Divider(height: 1),
                        Expanded(
                          child: ListView(
                            controller: scrollController,
                            padding: AppSpacing.page,
                            children: bodyChildren,
                          ),
                        ),
                        footer,
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormFields(BuildContext context, bool submitting) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.rdClsGrowthMonthLabel,
                controller: _monthCtrl,
                hint: '2026-12',
                prefixIcon: Icons.calendar_month_outlined,
                enabled: !submitting,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: l10n.rdClsGrowthMonthLabel,
              constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
              onPressed: submitting ? null : () => _pickMonth(context),
              icon: const Icon(Icons.date_range_rounded),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.rdClsGrowthWeightLabel,
          controller: _weightCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: Icons.monitor_weight_outlined,
          enabled: !submitting,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.rdClsGrowthHeightLabel,
          controller: _heightCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          prefixIcon: Icons.height_rounded,
          enabled: !submitting,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.rdClsGrowthNoteLabel} (${l10n.commonOptional})',
          controller: _noteCtrl,
          prefixIcon: Icons.sticky_note_2_outlined,
          maxLines: 3,
          counterOnFocus: true,
          maxLength: 500,
          enabled: !submitting,
        ),
      ],
    );
  }

  Widget _buildPreviewCard(BuildContext context, UpsertGrowthRecordInput draft, double bmi) {
    final l10n = context.l10n;
    return AppCard(
      padding: AppSpacing.card,
      child: Column(
        children: [
          InfoRow(
            icon: Icons.person_outline_rounded,
            label: l10n.rdProfReqFieldFullName,
            value: widget.detail.summary.fullName,
          ),
          InfoRow(icon: Icons.calendar_month_outlined, label: l10n.rdClsGrowthMonthLabel, value: draft.month),
          InfoRow(
            icon: Icons.monitor_weight_outlined,
            label: l10n.healthWeightLabel,
            value: l10n.healthKgValue(draft.weightKg.toStringAsFixed(1)),
          ),
          InfoRow(
            icon: Icons.height_rounded,
            label: l10n.healthHeightLabel,
            value: l10n.healthCmValue(draft.heightCm.toStringAsFixed(1)),
          ),
          InfoRow(icon: Icons.analytics_outlined, label: 'BMI', value: bmi.toStringAsFixed(1)),
          if (draft.note.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.rdClsGrowthNoteLabel, value: draft.note),
        ],
      ),
    );
  }
}
