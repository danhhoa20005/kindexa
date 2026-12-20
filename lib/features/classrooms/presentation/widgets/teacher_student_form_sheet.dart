import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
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
import '../bloc/teacher_student_form_bloc.dart';

/// Kết quả trả về từ biểu mẫu Thêm / Sửa học sinh của Giáo viên.
typedef TeacherStudentFormOutcome = ({StudentDetail? saved, bool forbidden});

/// Mở bottom sheet Thêm mới (`existingDetail == null`) hoặc Cập nhật (`existingDetail != null`)
/// hồ sơ học sinh theo đúng danh mục trường backend cho phép Giáo viên.
Future<TeacherStudentFormOutcome?> showTeacherStudentFormSheet(
  BuildContext context, {
  String classroomId = '',
  String classroomName = '',
  StudentDetail? existingDetail,
  TeacherStudentFormBloc? bloc,
}) {
  return showAppBottomSheet<TeacherStudentFormOutcome>(
    context,
    builder: (_) => BlocProvider<TeacherStudentFormBloc>(
      create: (_) {
        final instance = bloc ?? sl<TeacherStudentFormBloc>();
        if (existingDetail != null) {
          instance.add(TeacherStudentFormEditStarted(existingDetail));
        } else {
          instance.add(TeacherStudentFormCreateStarted(classroomId: classroomId, classroomName: classroomName));
        }
        return instance;
      },
      child: _TeacherStudentFormSheet(
        classroomId: classroomId,
        classroomName: classroomName,
        existingDetail: existingDetail,
      ),
    ),
  );
}

class _TeacherStudentFormSheet extends StatefulWidget {
  const _TeacherStudentFormSheet({required this.classroomId, required this.classroomName, this.existingDetail});

  final String classroomId;
  final String classroomName;
  final StudentDetail? existingDetail;

  @override
  State<_TeacherStudentFormSheet> createState() => _TeacherStudentFormSheetState();
}

class _TeacherStudentFormSheetState extends State<_TeacherStudentFormSheet> {
  late final TextEditingController _fullName = TextEditingController();
  late final TextEditingController _studentCode = TextEditingController();
  late final TextEditingController _bhyt = TextEditingController(
    text: widget.existingDetail?.healthInsuranceCode ?? '',
  );
  late final TextEditingController _address = TextEditingController();
  late final TextEditingController _nationality = TextEditingController();
  late final TextEditingController _birthPlace = TextEditingController();
  late final TextEditingController _notes = TextEditingController(text: widget.existingDetail?.notes ?? '');
  late final TextEditingController _parentName = TextEditingController();
  late final TextEditingController _parentPhone = TextEditingController();

  DateTime? _birthDate;
  String _gender = 'male';
  late String _bloodType = _initialBloodType(widget.existingDetail?.bloodType ?? '');
  String _ethnicity = '';
  late String _parentRelation = PreschoolEnums.pickerRelations.first;
  bool _attemptedPreview = false;
  String? _selectedCandidateId;

  static String _initialBloodType(String raw) {
    final normalized = raw.trim().toUpperCase();
    return PreschoolEnums.bloodTypes.contains(normalized) ? normalized : '';
  }

  @override
  void initState() {
    super.initState();
    for (final ctrl in _allControllers) {
      ctrl.addListener(_onFormChanged);
    }
  }

  List<TextEditingController> get _allControllers => [
    _fullName,
    _studentCode,
    _bhyt,
    _address,
    _nationality,
    _birthPlace,
    _notes,
    _parentName,
    _parentPhone,
  ];

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final ctrl in _allControllers) {
      ctrl
        ..removeListener(_onFormChanged)
        ..dispose();
    }
    super.dispose();
  }

  bool get _isCreate => widget.existingDetail == null;

  bool get _isDirty {
    if (_isCreate) {
      return _fullName.text.trim().isNotEmpty ||
          _birthDate != null ||
          _studentCode.text.trim().isNotEmpty ||
          _bhyt.text.trim().isNotEmpty ||
          _bloodType.isNotEmpty ||
          _address.text.trim().isNotEmpty ||
          _nationality.text.trim().isNotEmpty ||
          _ethnicity.isNotEmpty ||
          _birthPlace.text.trim().isNotEmpty ||
          _notes.text.trim().isNotEmpty ||
          _parentName.text.trim().isNotEmpty ||
          _parentPhone.text.trim().isNotEmpty;
    }
    final detail = widget.existingDetail!;
    return _bhyt.text.trim() != detail.healthInsuranceCode.trim() ||
        _bloodType != _initialBloodType(detail.bloodType) ||
        _notes.text.trim() != detail.notes.trim();
  }

  Future<void> _handleClose(BuildContext context, TeacherStudentFormState state) async {
    if (state.isSubmitting || state.isReconciling || state.hasUnknownWrite) return;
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
    Navigator.of(context).pop((saved: null, forbidden: state.forbidden));
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    final now = SchoolTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = _birthDate ?? DateTime(today.year - 3, today.month, today.day);
    final picked = await pickAppDate(
      context,
      initial: initial.isAfter(today) ? today : initial,
      first: DateTime(today.year - 12, 1, 1),
      last: today,
    );
    if (picked != null && mounted) setState(() => _birthDate = picked);
  }

  void _requestPreview(BuildContext context) {
    setState(() => _attemptedPreview = true);
    final bloc = context.read<TeacherStudentFormBloc>();
    if (_isCreate) {
      final pName = _parentName.text.trim();
      final pPhone = _parentPhone.text.trim();
      final parents = pName.isEmpty
          ? const <StudentParentContact>[]
          : [StudentParentContact(fullName: pName, phone: pPhone, relationship: _parentRelation, isPrimary: true)];
      bloc.add(
        TeacherStudentFormCreatePreviewRequested(
          input: CreateStudentInput(
            classroomId: widget.classroomId,
            fullName: _fullName.text,
            birthDateIso: _birthDate == null ? '' : SchoolTime.dateKey(_birthDate!),
            gender: _gender,
            studentCode: _studentCode.text,
            healthInsuranceCode: _bhyt.text,
            bloodType: _bloodType,
            address: _address.text,
            nationality: _nationality.text,
            ethnicity: _ethnicity,
            birthPlace: _birthPlace.text,
            notes: _notes.text,
            parents: parents,
          ),
          hasParentPhoneWithoutName: pName.isEmpty && pPhone.isNotEmpty,
        ),
      );
    } else {
      bloc.add(
        TeacherStudentFormEditPreviewRequested(
          UpdateStudentTeacherInput(healthInsuranceCode: _bhyt.text, bloodType: _bloodType, notes: _notes.text),
        ),
      );
    }
  }

  String _validationText(AppLocalizations l10n, TeacherStudentValidationError err) {
    return switch (err) {
      TeacherStudentValidationError.missingRequired => l10n.commonRequiredField,
      TeacherStudentValidationError.invalidBirthDate => l10n.errorValidation,
      TeacherStudentValidationError.invalidParentContact => l10n.errorValidation,
      TeacherStudentValidationError.invalidBloodType => l10n.errorValidation,
      TeacherStudentValidationError.fieldTooLong => l10n.errorValidation,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return BlocConsumer<TeacherStudentFormBloc, TeacherStudentFormState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success && state.savedDetail != null) {
          Navigator.of(context).pop((saved: state.savedDetail, forbidden: false));
        }
      },
      builder: (context, state) {
        final isPreview = state.step == TeacherStudentFormStep.preview;
        final headerTitle = isPreview
            ? l10n.rdClsStudentFormPreviewTitle
            : (_isCreate ? l10n.rdClsStudentFormAddTitle : l10n.rdClsStudentFormEditTitle);
        final subtitle = _isCreate ? widget.classroomName : (widget.existingDetail?.summary.fullName ?? '');
        final hasUnknownWrite = state.hasUnknownWrite;
        final busyClose = state.isSubmitting || state.isReconciling;
        final lockClose = busyClose || hasUnknownWrite;
        final inlineError = state.validationError != null
            ? _validationText(l10n, state.validationError!)
            : (!hasUnknownWrite && state.submitStatus == SubmitStatus.failure && state.submitFailure != null
                  ? failureMessage(l10n, state.submitFailure!)
                  : null);

        return PopScope(
          canPop: !isPreview && !_isDirty && !lockClose,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop || lockClose) return;
            if (isPreview) {
              context.read<TeacherStudentFormBloc>().add(const TeacherStudentFormBackToEditRequested());
              return;
            }
            _handleClose(context, state);
          },
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.86,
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
                                Text(headerTitle, style: theme.textTheme.titleMedium),
                                if (subtitle.isNotEmpty)
                                  Text(
                                    subtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.commonClose,
                            onPressed: lockClose ? null : () => _handleClose(context, state),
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
                          onReconcile: state.isReconciling
                              ? () {}
                              : () => context.read<TeacherStudentFormBloc>().add(
                                  const TeacherStudentFormReconcileRequested(),
                                ),
                        ),
                        if (state.isReconciling) ...[
                          const SizedBox(height: AppSpacing.xs),
                          const LinearProgressIndicator(minHeight: 3),
                        ],
                        if (state.reconcileCandidates.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _buildReconcileCandidatesCard(context, state),
                        ],
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (inlineError != null) ...[
                        AppInlineErrorText(message: inlineError),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (isPreview)
                        _buildPreviewContent(context, state)
                      else if (_isCreate)
                        _buildCreateFields(context, state)
                      else
                        _buildEditFields(context, state),
                    ];
                    final footer = Padding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
                      child: isPreview ? _buildPreviewActions(context, state) : _buildEditAction(context, state),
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

  Widget _buildEditAction(BuildContext context, TeacherStudentFormState state) {
    return AppButton(
      label: context.l10n.dailyCarePreview,
      icon: Icons.visibility_outlined,
      onPressed: state.isWriteLocked ? null : () => _requestPreview(context),
    );
  }

  Widget _buildPreviewActions(BuildContext context, TeacherStudentFormState state) {
    final l10n = context.l10n;
    final bloc = context.read<TeacherStudentFormBloc>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: l10n.commonSave,
          icon: Icons.check_rounded,
          loading: state.isSubmitting,
          onPressed: state.isWriteLocked || state.forbidden
              ? null
              : () => bloc.add(const TeacherStudentFormSubmitted()),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          label: l10n.commonBack,
          icon: Icons.arrow_back_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: state.isWriteLocked ? null : () => bloc.add(const TeacherStudentFormBackToEditRequested()),
        ),
      ],
    );
  }

  Widget _buildReconcileCandidatesCard(BuildContext context, TeacherStudentFormState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<TeacherStudentFormBloc>();
    final candidates = state.reconcileCandidates;
    final selected = candidates.firstWhere((c) => c.id == _selectedCandidateId, orElse: () => candidates.first);

    return AppCard(
      padding: AppSpacing.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.clsReconcileCandidatesTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.clsReconcileCandidatesBody, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final candidate in candidates)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppCard(
                onTap: candidates.length > 1 && !state.isReconciling
                    ? () => setState(() => _selectedCandidateId = candidate.id)
                    : null,
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      candidate.id == selected.id ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                      size: AppSizes.iconSm,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(candidate.fullName, style: theme.textTheme.titleSmall),
                          Text(
                            [
                              if (candidate.studentCode.isNotEmpty)
                                '${l10n.classroomsStudentCode}: ${candidate.studentCode}',
                              if (candidate.birthDate != null) Formatters.date(candidate.birthDate),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.clsReconcileConfirmExistingBtn,
            icon: Icons.check_circle_outline_rounded,
            loading: state.isReconciling,
            onPressed: state.isReconciling
                ? null
                : () => bloc.add(TeacherStudentFormReconcileCandidateConfirmed(selected)),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            label: l10n.clsReconcileConfirmDistinctBtn,
            icon: Icons.person_add_alt_1_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: state.isReconciling
                ? null
                : () => bloc.add(const TeacherStudentFormReconcileDistinctConfirmed()),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateFields(BuildContext context, TeacherStudentFormState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final enabled = !state.isWriteLocked;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.rdProfReqFieldFullName,
          controller: _fullName,
          prefixIcon: Icons.person_outline_rounded,
          counterOnFocus: true,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          enabled: enabled,
          errorText: _attemptedPreview && _fullName.text.trim().isEmpty ? l10n.commonRequiredField : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.classroomsBirthDate, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xxs),
        AppButton(
          label: _birthDate == null ? l10n.commonNotSelected : Formatters.date(_birthDate),
          icon: Icons.cake_outlined,
          variant: AppButtonVariant.outlined,
          onPressed: enabled ? () => _pickBirthDate(context) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.classroomsGender, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: l10n.classroomsGenderMale,
              selected: _gender == 'male',
              onSelected: enabled ? (_) => setState(() => _gender = 'male') : (_) {},
            ),
            AppFilterChip(
              label: l10n.classroomsGenderFemale,
              selected: _gender == 'female',
              onSelected: enabled ? (_) => setState(() => _gender = 'female') : (_) {},
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.classroomsStudentCode} (${l10n.commonOptional})',
          controller: _studentCode,
          prefixIcon: Icons.badge_outlined,
          counterOnFocus: true,
          maxLength: 40,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.rdClsHealthInsuranceLabel} (${l10n.commonOptional})',
          controller: _bhyt,
          prefixIcon: Icons.medical_information_outlined,
          counterOnFocus: true,
          maxLength: 30,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildBloodTypeDropdown(context, enabled: enabled),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.classroomsAddress} (${l10n.commonOptional})',
          controller: _address,
          prefixIcon: Icons.home_outlined,
          maxLines: 2,
          counterOnFocus: true,
          maxLength: 500,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.profileReqFieldNationality} (${l10n.commonOptional})',
          controller: _nationality,
          prefixIcon: Icons.public_outlined,
          counterOnFocus: true,
          maxLength: 80,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _ethnicity,
          decoration: InputDecoration(
            labelText: '${l10n.profileReqFieldEthnicity} (${l10n.commonOptional})',
            prefixIcon: const Icon(Icons.diversity_3_outlined),
          ),
          items: [
            DropdownMenuItem<String>(value: '', child: Text(l10n.commonNotSelected)),
            for (final eth in PreschoolEnums.ethnicities)
              DropdownMenuItem<String>(value: eth, child: Text(PreschoolEnums.ethnicityLabel(eth, locale))),
          ],
          onChanged: enabled ? (v) => setState(() => _ethnicity = v ?? '') : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.profileReqFieldBirthPlace} (${l10n.commonOptional})',
          controller: _birthPlace,
          prefixIcon: Icons.location_on_outlined,
          counterOnFocus: true,
          maxLength: 120,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: '${l10n.commonNote} (${l10n.commonOptional})',
          controller: _notes,
          prefixIcon: Icons.sticky_note_2_outlined,
          maxLines: 3,
          counterOnFocus: true,
          maxLength: 2000,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.md),
        Text('${l10n.rdClsParentContactsSection} (${l10n.commonOptional})', style: theme.textTheme.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          label: l10n.profileReqEmergencyName,
          controller: _parentName,
          prefixIcon: Icons.family_restroom_outlined,
          counterOnFocus: true,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          enabled: enabled,
          errorText:
              (_attemptedPreview || state.validationError == TeacherStudentValidationError.invalidParentContact) &&
                  _parentName.text.trim().isEmpty &&
                  _parentPhone.text.trim().isNotEmpty
              ? l10n.commonRequiredField
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.healthEmergencyPhone,
          controller: _parentPhone,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          counterOnFocus: true,
          maxLength: 16,
          enabled: enabled,
          errorText:
              (_attemptedPreview || state.validationError == TeacherStudentValidationError.invalidParentContact) &&
                  _parentName.text.trim().isNotEmpty &&
                  !TeacherStudentFormBloc.isValidVietnamPhone(_parentPhone.text)
              ? (_parentPhone.text.trim().isEmpty ? l10n.commonRequiredField : l10n.errorValidation)
              : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          initialValue: _parentRelation,
          decoration: InputDecoration(
            labelText: l10n.profileReqPickerRelation,
            prefixIcon: const Icon(Icons.supervisor_account_outlined),
          ),
          items: [
            for (final rel in PreschoolEnums.pickerRelations)
              DropdownMenuItem<String>(value: rel, child: Text(PreschoolEnums.pickerRelationLabel(rel, locale))),
          ],
          onChanged: enabled ? (v) => setState(() => _parentRelation = v ?? _parentRelation) : null,
        ),
      ],
    );
  }

  Widget _buildEditFields(BuildContext context, TeacherStudentFormState state) {
    final l10n = context.l10n;
    final enabled = !state.isWriteLocked;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.rdClsHealthInsuranceLabel,
          controller: _bhyt,
          prefixIcon: Icons.medical_information_outlined,
          counterOnFocus: true,
          maxLength: 30,
          enabled: enabled,
        ),
        const SizedBox(height: AppSpacing.sm),
        _buildBloodTypeDropdown(context, enabled: enabled),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.commonNote,
          controller: _notes,
          prefixIcon: Icons.sticky_note_2_outlined,
          maxLines: 4,
          counterOnFocus: true,
          maxLength: 2000,
          enabled: enabled,
        ),
      ],
    );
  }

  Widget _buildBloodTypeDropdown(BuildContext context, {required bool enabled}) {
    final l10n = context.l10n;
    return DropdownButtonFormField<String>(
      isExpanded: true,
      itemHeight: null,
      initialValue: _bloodType,
      decoration: InputDecoration(
        labelText: l10n.rdClsBloodTypeLabel,
        prefixIcon: const Icon(Icons.bloodtype_outlined),
      ),
      items: [
        DropdownMenuItem<String>(value: '', child: Text(l10n.profileReqBloodTypeUnset)),
        for (final bt in PreschoolEnums.bloodTypes) DropdownMenuItem<String>(value: bt, child: Text(bt)),
      ],
      onChanged: enabled ? (v) => setState(() => _bloodType = v ?? '') : null,
    );
  }

  Widget _buildPreviewContent(BuildContext context, TeacherStudentFormState state) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final na = l10n.commonNotAvailable;
    if (_isCreate) {
      final d = state.createDraft!;
      final bd = SchoolTime.parseDateKey(d.birthDateIso);
      final genderText = d.gender == 'female' ? l10n.classroomsGenderFemale : l10n.classroomsGenderMale;
      final parent = d.parents.isEmpty ? null : d.parents.first;
      return AppCard(
        padding: AppSpacing.card,
        child: Column(
          children: [
            if (widget.classroomName.isNotEmpty)
              InfoRow(icon: Icons.groups_outlined, label: l10n.classroomsClassName, value: widget.classroomName),
            InfoRow(icon: Icons.person_outline_rounded, label: l10n.rdProfReqFieldFullName, value: d.fullName.trim()),
            InfoRow(icon: Icons.cake_outlined, label: l10n.classroomsBirthDate, value: Formatters.date(bd)),
            InfoRow(icon: Icons.wc_outlined, label: l10n.classroomsGender, value: genderText),
            if (d.studentCode.trim().isNotEmpty)
              InfoRow(icon: Icons.badge_outlined, label: l10n.classroomsStudentCode, value: d.studentCode.trim()),
            InfoRow(
              icon: Icons.medical_information_outlined,
              label: l10n.rdClsHealthInsuranceLabel,
              value: d.healthInsuranceCode.trim().isEmpty ? na : d.healthInsuranceCode.trim(),
            ),
            InfoRow(
              icon: Icons.bloodtype_outlined,
              label: l10n.rdClsBloodTypeLabel,
              value: d.bloodType.trim().isEmpty ? na : d.bloodType.trim(),
            ),
            if (d.address.trim().isNotEmpty)
              InfoRow(icon: Icons.home_outlined, label: l10n.classroomsAddress, value: d.address.trim()),
            if (d.nationality.trim().isNotEmpty)
              InfoRow(icon: Icons.public_outlined, label: l10n.profileReqFieldNationality, value: d.nationality.trim()),
            if (d.ethnicity.trim().isNotEmpty)
              InfoRow(
                icon: Icons.diversity_3_outlined,
                label: l10n.profileReqFieldEthnicity,
                value: PreschoolEnums.ethnicityLabel(d.ethnicity.trim(), locale),
              ),
            if (d.birthPlace.trim().isNotEmpty)
              InfoRow(
                icon: Icons.location_on_outlined,
                label: l10n.profileReqFieldBirthPlace,
                value: d.birthPlace.trim(),
              ),
            if (d.notes.trim().isNotEmpty)
              InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: d.notes.trim()),
            if (parent != null)
              InfoRow(
                icon: Icons.family_restroom_outlined,
                label: l10n.rdClsParentContactsSection,
                value: [
                  parent.fullName,
                  if (parent.relationship.isNotEmpty) PreschoolEnums.pickerRelationLabel(parent.relationship, locale),
                  if (parent.phone.isNotEmpty) parent.phone,
                ].join(' · '),
              ),
          ],
        ),
      );
    }

    final e = state.editDraft!;
    return AppCard(
      padding: AppSpacing.card,
      child: Column(
        children: [
          InfoRow(
            icon: Icons.medical_information_outlined,
            label: l10n.rdClsHealthInsuranceLabel,
            value: (e.healthInsuranceCode ?? '').trim().isEmpty ? na : e.healthInsuranceCode!.trim(),
          ),
          InfoRow(
            icon: Icons.bloodtype_outlined,
            label: l10n.rdClsBloodTypeLabel,
            value: (e.bloodType ?? '').trim().isEmpty ? na : e.bloodType!.trim(),
          ),
          InfoRow(
            icon: Icons.sticky_note_2_outlined,
            label: l10n.commonNote,
            value: (e.notes ?? '').trim().isEmpty ? na : e.notes!.trim(),
          ),
        ],
      ),
    );
  }
}
