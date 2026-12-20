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
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';

/// Mở bottom sheet ghi nhận mũi tiêm chủng cho bé (có bước Xem trước xác nhận rõ tên bé).
Future<bool> showStudentVaccinationSheet(
  BuildContext context, {
  required StudentDetail detail,
  required StudentDetailBloc bloc,
}) async {
  bloc.add(const StudentDetailMutationCleared());
  final saved = await showAppBottomSheet<bool>(
    context,
    builder: (_) => BlocProvider<StudentDetailBloc>.value(
      value: bloc,
      child: _StudentVaccinationSheet(detail: detail),
    ),
  );
  bloc.add(const StudentDetailMutationCleared());
  return saved ?? false;
}

class _StudentVaccinationSheet extends StatefulWidget {
  const _StudentVaccinationSheet({required this.detail});

  final StudentDetail detail;

  @override
  State<_StudentVaccinationSheet> createState() => _StudentVaccinationSheetState();
}

class _StudentVaccinationSheetState extends State<_StudentVaccinationSheet> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _doseCtrl = TextEditingController(text: '1');
  final TextEditingController _facilityCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  late final DateTime _initialVaccinatedDate = _today();
  late DateTime? _vaccinatedDate = _initialVaccinatedDate;
  String _status = 'completed';
  bool _previewing = false;
  CreateVaccinationInput? _validatedDraft;
  String? _localError;

  static DateTime _today() {
    final now = SchoolTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    for (final c in [_nameCtrl, _doseCtrl, _facilityCtrl, _noteCtrl]) {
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
    for (final c in [_nameCtrl, _doseCtrl, _facilityCtrl, _noteCtrl]) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  bool get _isDirty =>
      _nameCtrl.text.trim().isNotEmpty ||
      _doseCtrl.text.trim() != '1' ||
      _facilityCtrl.text.trim().isNotEmpty ||
      _noteCtrl.text.trim().isNotEmpty ||
      _status != 'completed' ||
      _vaccinatedDate != _initialVaccinatedDate;

  DateTime? get _birthDay {
    final bd = widget.detail.summary.birthDate;
    if (bd == null) return null;
    final s = bd.isUtc ? SchoolTime.toSchool(bd) : bd;
    return DateTime(s.year, s.month, s.day);
  }

  Future<void> _pickVaccinatedDate(BuildContext context) async {
    final today = _today();
    final minDate = _birthDay ?? DateTime(today.year - 12, 1, 1);
    final maxDate = DateTime(today.year + 2, 12, 31);
    final current = _vaccinatedDate ?? today;
    final clampedInitial = current.isBefore(minDate) ? minDate : (current.isAfter(maxDate) ? maxDate : current);
    final picked = await pickAppDate(context, initial: clampedInitial, first: minDate, last: maxDate);
    if (picked != null && mounted) {
      setState(() {
        _vaccinatedDate = DateTime(picked.year, picked.month, picked.day);
        _localError = null;
      });
    }
  }

  void _goToPreview(BuildContext context) {
    final l10n = context.l10n;
    final vaccineName = _nameCtrl.text.trim();
    final dose = int.tryParse(_doseCtrl.text.trim());
    final date = _vaccinatedDate;
    final bd = _birthDay;
    final today = _today();
    if (vaccineName.isEmpty ||
        vaccineName.length > 150 ||
        dose == null ||
        dose < 1 ||
        dose > 20 ||
        date == null ||
        (bd != null && date.isBefore(bd)) ||
        (_status == 'completed' && date.isAfter(today))) {
      setState(() => _localError = l10n.rdClsVaxInvalidInput);
      return;
    }

    context.read<StudentDetailBloc>().add(const StudentDetailMutationCleared());
    setState(() {
      _validatedDraft = CreateVaccinationInput(
        vaccineName: vaccineName,
        doseNumber: dose,
        vaccinatedDateIso: SchoolTime.dateKey(date),
        status: _status,
        facility: _facilityCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
      );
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

  String _statusLabel(AppLocalizations l10n, String raw) => switch (raw) {
    'scheduled' => l10n.rdHealthVaxStatusScheduled,
    'missed' => l10n.rdHealthVaxStatusMissed,
    _ => l10n.rdHealthVaxStatusCompleted,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final studentName = widget.detail.summary.fullName;

    return BlocConsumer<StudentDetailBloc, StudentDetailState>(
      listenWhen: (a, b) => a.mutationStatus != b.mutationStatus || (a.hasUnknownMutation && !b.hasUnknownMutation),
      listener: (context, state) {
        if (state.mutationStatus == SubmitStatus.success) {
          Navigator.of(context).pop(true);
          return;
        }
        final draft = _validatedDraft;
        if (draft != null && state.detail != null && !state.hasUnknownMutation) {
          final targetName = draft.vaccineName.trim().toLowerCase();
          final committed = state.detail!.vaccinations.any(
            (v) =>
                v.name.trim().toLowerCase() == targetName &&
                (v.doseNumber ?? 1) == draft.doseNumber &&
                (draft.vaccinatedDateIso == null ||
                    (v.date != null && SchoolTime.dateKey(v.date!) == draft.vaccinatedDateIso)),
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
              initialChildSize: 0.82,
              minChildSize: 0.55,
              maxChildSize: 0.95,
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
                                  _previewing ? l10n.rdClsVaxPreviewTitle(studentName) : l10n.rdClsVaxSheetTitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (!_previewing)
                                  Text(
                                    studentName,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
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
                        _buildPreviewCard(context, _validatedDraft!)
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
                                          StudentVaccinationAddSubmitted(_validatedDraft!),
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
    final theme = Theme.of(context);
    final statuses = [
      ('completed', l10n.rdHealthVaxStatusCompleted),
      ('scheduled', l10n.rdHealthVaxStatusScheduled),
      ('missed', l10n.rdHealthVaxStatusMissed),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.rdClsVaxNameLabel,
          controller: _nameCtrl,
          prefixIcon: Icons.vaccines_outlined,
          counterOnFocus: true,
          maxLength: 150,
          enabled: !submitting,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.rdClsVaxDoseLabel,
          controller: _doseCtrl,
          keyboardType: TextInputType.number,
          prefixIcon: Icons.format_list_numbered_rounded,
          maxLength: 2,
          counterOnFocus: true,
          enabled: !submitting,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.rdClsVaxDateLabel, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xxs),
        AppButton(
          label: _vaccinatedDate == null ? l10n.commonNotSelected : Formatters.date(_vaccinatedDate),
          icon: Icons.event_outlined,
          variant: AppButtonVariant.outlined,
          onPressed: submitting ? null : () => _pickVaccinatedDate(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.rdClsVaxStatusLabel, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (code, label) in statuses)
              AppFilterChip(
                label: label,
                selected: _status == code,
                onSelected: submitting ? (_) {} : (_) => setState(() => _status = code),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.rdClsVaxFacilityLabel} (${l10n.commonOptional})',
          controller: _facilityCtrl,
          prefixIcon: Icons.local_hospital_outlined,
          counterOnFocus: true,
          maxLength: 150,
          enabled: !submitting,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.commonNote} (${l10n.commonOptional})',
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

  Widget _buildPreviewCard(BuildContext context, CreateVaccinationInput draft) {
    final l10n = context.l10n;
    final iso = draft.vaccinatedDateIso;
    final date = iso == null ? null : SchoolTime.parseDateKey(iso);
    return AppCard(
      padding: AppSpacing.card,
      child: Column(
        children: [
          InfoRow(
            icon: Icons.person_outline_rounded,
            label: l10n.rdProfReqFieldFullName,
            value: widget.detail.summary.fullName,
          ),
          InfoRow(icon: Icons.vaccines_outlined, label: l10n.rdClsVaxNameLabel, value: draft.vaccineName),
          InfoRow(
            icon: Icons.format_list_numbered_rounded,
            label: l10n.rdClsVaxDoseLabel,
            value: l10n.healthVaccinationDose(draft.doseNumber),
          ),
          InfoRow(icon: Icons.event_outlined, label: l10n.rdClsVaxDateLabel, value: Formatters.date(date)),
          InfoRow(
            icon: Icons.verified_outlined,
            label: l10n.rdClsVaxStatusLabel,
            value: _statusLabel(l10n, draft.status),
          ),
          if (draft.facility.isNotEmpty)
            InfoRow(icon: Icons.local_hospital_outlined, label: l10n.rdClsVaxFacilityLabel, value: draft.facility),
          if (draft.note.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: draft.note),
        ],
      ),
    );
  }
}
