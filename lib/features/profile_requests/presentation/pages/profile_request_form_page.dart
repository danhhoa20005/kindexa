import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/profile_change_request.dart';
import '../bloc/profile_request_form_bloc.dart';
import '../widgets/profile_change_display_helper.dart';
import '../widgets/profile_request_form_fields.dart';

/// Màn hình gửi yêu cầu cập nhật hồ sơ (`/parent/profile-requests/new`).
class ProfileRequestFormPage extends StatelessWidget {
  const ProfileRequestFormPage({super.key, this.focusPickers = false});

  final bool focusPickers;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileRequestFormBloc>(),
      child: ProfileRequestFormView(focusPickers: focusPickers),
    );
  }
}

/// Nội dung biểu mẫu cập nhật hồ sơ (tách riêng cho widget test).
class ProfileRequestFormView extends StatefulWidget {
  const ProfileRequestFormView({super.key, this.focusPickers = false});

  final bool focusPickers;

  @override
  State<ProfileRequestFormView> createState() => _ProfileRequestFormViewState();
}

class _ProfileRequestFormViewState extends State<ProfileRequestFormView> {
  final _fullName = TextEditingController();
  final _address = TextEditingController();
  final _nationality = TextEditingController();
  final _birthPlace = TextEditingController();
  final _healthInsurance = TextEditingController();
  final _allergies = TextEditingController();
  final _disease = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyRelation = TextEditingController();
  String _birthDateIso = '';
  String _gender = '';
  String _bloodType = '';
  String _ethnicity = '';
  String _pendingAllergySeverity = 'moderate';
  List<StudentAllergyItem> _allergyItems = const [];
  List<EditablePickerInput> _pickers = const [];
  String? _prefilledStudentId;
  bool _dirty = false;
  bool _isHydrating = false;
  bool _isPreviewOpen = false;

  List<TextEditingController> get _controllers => [
    _fullName,
    _address,
    _nationality,
    _birthPlace,
    _healthInsurance,
    _allergies,
    _disease,
    _emergencyName,
    _emergencyPhone,
    _emergencyRelation,
  ];

  @override
  void initState() {
    super.initState();
    for (final c in _controllers) {
      c.addListener(_onFieldChanged);
    }
    // NOTE: Kích hoạt prefill một lần trong initState thay vì bên trong BlocBuilder.builder.
    final formBloc = context.read<ProfileRequestFormBloc>();
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    final baseline = formBloc.state.baseline;
    if (baseline != null && (selectedId == null || baseline.summary.id == selectedId)) {
      _applyBaseline(baseline, notifyState: false);
    } else if (formBloc.state.prefillStatus == LoadStatus.initial && selectedId != null) {
      formBloc.add(ProfileRequestFormStarted(selectedId));
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c
        ..removeListener(_onFieldChanged)
        ..dispose();
    }
    super.dispose();
  }

  /// SECURITY/SAFETY: Xóa sạch toàn bộ dữ liệu cũ ngay lập tức khi đổi trẻ để nếu
  /// tải hồ sơ trẻ mới thất bại thì dữ liệu của trẻ trước không bao giờ rò rỉ
  /// hay bị gửi nhầm dưới tên trẻ mới.
  void _resetForChild(String studentId) {
    _clearFormFields();
    context.read<ProfileRequestFormBloc>().add(ProfileRequestFormStarted(studentId));
  }

  void _clearFormFields() {
    _isHydrating = true;
    _prefilledStudentId = null;
    for (final c in _controllers) {
      c.clear();
    }
    _isHydrating = false;
    if (mounted) {
      setState(() {
        _birthDateIso = '';
        _gender = '';
        _bloodType = '';
        _ethnicity = '';
        _pendingAllergySeverity = 'moderate';
        _allergyItems = const [];
        _pickers = const [];
        _dirty = false;
      });
    } else {
      _birthDateIso = '';
      _gender = '';
      _bloodType = '';
      _ethnicity = '';
      _pendingAllergySeverity = 'moderate';
      _allergyItems = const [];
      _pickers = const [];
      _dirty = false;
    }
  }

  void _applyBaseline(StudentDetail detail, {bool notifyState = true}) {
    if (_prefilledStudentId == detail.summary.id) return;
    _prefilledStudentId = detail.summary.id;
    _isHydrating = true;
    _fullName.text = detail.summary.fullName;
    _address.text = detail.address;
    _nationality.text = detail.nationality;
    _birthPlace.text = detail.birthPlace;
    _healthInsurance.text = detail.healthInsuranceCode;
    _allergies.clear();
    _disease.text = baselineDiseaseFieldValue(detail);
    _emergencyName.text = detail.emergencyContactName;
    _emergencyPhone.text = detail.emergencyContactPhone;
    _emergencyRelation.text = detail.emergencyContactRelationship;
    _isHydrating = false;

    final nextBirthDate = detail.summary.birthDate != null ? SchoolTime.dateKey(detail.summary.birthDate!) : '';
    final nextGender = detail.summary.gender.trim().toLowerCase();
    final blood = detail.bloodType.trim().toUpperCase();
    final nextBlood = ProfileChangeWhitelist.validBloodTypes.contains(blood) ? blood : '';
    final nextEthnicity = detail.ethnicity.trim();
    final nextAllergies = detail.resolvedAllergyItems;
    final nextPickers = detail.authorizedPickers
        .where((p) => p.isActive)
        .map(EditablePickerInput.fromEntity)
        .toList(growable: false);
    if (notifyState && mounted) {
      setState(() {
        _birthDateIso = nextBirthDate;
        _gender = nextGender;
        _bloodType = nextBlood;
        _ethnicity = nextEthnicity;
        _pendingAllergySeverity = 'moderate';
        _allergyItems = nextAllergies;
        _pickers = nextPickers;
        _dirty = false;
      });
    } else {
      _birthDateIso = nextBirthDate;
      _gender = nextGender;
      _bloodType = nextBlood;
      _ethnicity = nextEthnicity;
      _pendingAllergySeverity = 'moderate';
      _allergyItems = nextAllergies;
      _pickers = nextPickers;
      _dirty = false;
    }
  }

  ProfileChangeFormInput _buildFormInput() => ProfileChangeFormInput(
    fullName: _fullName.text,
    birthDate: _birthDateIso,
    gender: _gender,
    address: _address.text,
    nationality: _nationality.text,
    ethnicity: _ethnicity,
    birthPlace: _birthPlace.text,
    healthInsuranceCode: _healthInsurance.text,
    bloodType: _bloodType,
    allergiesRaw: _allergies.text,
    pendingAllergySeverity: _pendingAllergySeverity,
    allergyItems: _allergyItems,
    diseaseNote: _disease.text,
    emergencyName: _emergencyName.text,
    emergencyPhone: _emergencyPhone.text,
    emergencyRelationship: _emergencyRelation.text,
    authorizedPickers: _pickers,
  );

  bool _hasUnsavedChanges(StudentDetail? baseline) {
    if (_allergies.text.trim().isNotEmpty) return true;
    return buildProfileChangesDiff(input: _buildFormInput(), baseline: baseline).isNotEmpty;
  }

  void _onFieldChanged() {
    if (_isHydrating || !mounted) return;
    final dirty = _hasUnsavedChanges(context.read<ProfileRequestFormBloc>().state.baseline);
    if (dirty != _dirty) setState(() => _dirty = dirty);
  }

  void _syncDirty() {
    _dirty = _hasUnsavedChanges(context.read<ProfileRequestFormBloc>().state.baseline);
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (!discard || !mounted) return;
    setState(() => _dirty = false);
    _popRoute(false);
  }

  void _popRoute(bool result) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.pop(result);
    } else {
      Navigator.of(context).pop(result);
    }
  }

  String _submitError(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    return switch (failure) {
      ValidationFailure(code: 'NO_CHANGES') => l10n.profileReqNoChangesError,
      ValidationFailure(code: 'INVALID_PICKERS') => l10n.profileReqInvalidPickerError,
      ValidationFailure(code: 'INVALID_FULL_NAME') => l10n.personalProfileErrorFullName,
      ValidationFailure(code: 'INVALID_BIRTH_DATE') => l10n.personalProfileErrorBirthDate,
      _ => failureMessage(l10n, failure),
    };
  }

  Future<void> _handlePreviewAndSubmit(String studentId) async {
    if (_isPreviewOpen) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final formBloc = context.read<ProfileRequestFormBloc>();
    final formState = formBloc.state;
    if (formState.submitStatus == SubmitStatus.submitting ||
        formState.submitStatus == SubmitStatus.success ||
        formState.hasUnknownWrite) {
      return;
    }

    final baseline = formState.studentId == studentId ? formState.baseline : null;
    final trimmedFullName = _fullName.text.trim();
    final baselineHadFullName = baseline?.summary.fullName.trim().isNotEmpty ?? false;
    if ((baselineHadFullName && trimmedFullName.isEmpty) ||
        (trimmedFullName.isNotEmpty &&
            (trimmedFullName.length < 2 || trimmedFullName.length > ProfileChangeWhitelist.maxFullNameLength))) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.personalProfileErrorFullName)));
      return;
    }

    final input = _buildFormInput();
    final invalidPickers =
        input.authorizedPickers.length > ProfileChangeWhitelist.maxPickers ||
        input.authorizedPickers.any(
          (p) =>
              p.fullName.trim().isEmpty ||
              p.vehicleType.trim().length > ProfileChangeWhitelist.maxVehicleTypeLength ||
              p.vehiclePlate.trim().length > ProfileChangeWhitelist.maxVehiclePlateLength,
        );
    final bloodType = input.bloodType.trim().toUpperCase();
    final changes = buildProfileChangesDiff(input: input, baseline: baseline);

    if (invalidPickers || !ProfileChangeWhitelist.validBloodTypes.contains(bloodType) || changes.isEmpty) {
      formBloc.add(ProfileRequestFormSubmitted(studentId: studentId, input: input));
      return;
    }

    final locale = Localizations.localeOf(context).languageCode;
    _isPreviewOpen = true;
    final bool? confirmed;
    try {
      confirmed = await showLucianBottomSheet<bool>(
        context,
        builder: (sheetCtx) => _ProfileRequestPreviewSheet(changes: changes, baseline: baseline, locale: locale),
      );
    } finally {
      _isPreviewOpen = false;
    }
    if (confirmed != true || !mounted) return;
    final activeId = context.read<ChildSelectorBloc>().state.selectedId;
    if (activeId != null && activeId != studentId) return;
    formBloc.add(ProfileRequestFormSubmitted(studentId: studentId, input: input));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocSelector<ProfileRequestFormBloc, ProfileRequestFormState, (SubmitStatus, bool)>(
      selector: (state) => (state.submitStatus, state.hasUnknownWrite),
      builder: (context, submitInfo) {
        final (submitStatus, hasUnknownWrite) = submitInfo;
        final writeLocked = submitStatus == SubmitStatus.submitting || hasUnknownWrite;
        return PopScope(
          canPop: !writeLocked && (!_dirty || submitStatus == SubmitStatus.success),
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !writeLocked) _confirmDiscard();
          },
          child: MultiBlocListener(
            listeners: [
              BlocListener<ChildSelectorBloc, ChildSelectorState>(
                listenWhen: (a, b) => a.selectedId != null && b.selectedId == null,
                listener: (_, _) => _clearFormFields(),
              ),
              BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
                listenWhen: (a, b) => b.baseline != null && a.baseline != b.baseline,
                listener: (context, state) {
                  final activeId = context.read<ChildSelectorBloc>().state.selectedId;
                  final detail = state.baseline;
                  if (detail == null || (activeId != null && detail.summary.id != activeId)) return;
                  _applyBaseline(detail);
                },
              ),
              BlocListener<ProfileRequestFormBloc, ProfileRequestFormState>(
                listenWhen: (a, b) => a.submitStatus != b.submitStatus,
                listener: (context, state) {
                  if (state.submitStatus == SubmitStatus.success) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileReqSubmitSuccess)));
                    _popRoute(true);
                  } else if (state.submitStatus == SubmitStatus.failure &&
                      state.submitFailure != null &&
                      !ProfileRequestFormState.isUnknownWriteFailure(state.submitFailure)) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(_submitError(context, state.submitFailure!))));
                  }
                },
              ),
            ],
            child: Scaffold(
              appBar: AppBar(title: Text(l10n.profileReqCreateTitle)),
              body: SafeArea(
                child: ChildScope(
                  onChanged: (child) => _resetForChild(child.id),
                  builder: (context, child) => BlocBuilder<ProfileRequestFormBloc, ProfileRequestFormState>(
                    builder: (context, state) {
                      final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
                      if (state.prefillStatus == LoadStatus.loading && state.baseline == null) {
                        return AppResponsiveFrame.form(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                            child: const AppSkeleton(),
                          ),
                        );
                      }
                      final hasUnknownWrite = state.hasUnknownWrite;
                      return AppResponsiveFrame.form(
                        child: ProfileRequestFormFields(
                          studentId: child.id,
                          focusPickers: widget.focusPickers,
                          prefillStatus: state.prefillStatus,
                          baseline: state.baseline,
                          busy: state.submitStatus == SubmitStatus.submitting,
                          hasUnknownWrite: hasUnknownWrite,
                          onReconcileUnknownWrite: () => context.read<ProfileRequestFormBloc>().add(
                            ProfileRequestFormReconcileRequested(child.id, input: _buildFormInput()),
                          ),
                          fullNameController: _fullName,
                          birthDateIso: _birthDateIso,
                          gender: _gender,
                          addressController: _address,
                          nationalityController: _nationality,
                          ethnicity: _ethnicity,
                          birthPlaceController: _birthPlace,
                          healthInsuranceController: _healthInsurance,
                          allergiesController: _allergies,
                          diseaseController: _disease,
                          emergencyNameController: _emergencyName,
                          emergencyPhoneController: _emergencyPhone,
                          emergencyRelationController: _emergencyRelation,
                          bloodType: _bloodType,
                          allergyItems: _allergyItems,
                          pickers: _pickers,
                          pendingAllergySeverity: _pendingAllergySeverity,
                          onPendingAllergySeverityChanged: (sev) => setState(() {
                            _pendingAllergySeverity = sev;
                            _syncDirty();
                          }),
                          onBirthDateChanged: (v) => setState(() {
                            _birthDateIso = v;
                            _syncDirty();
                          }),
                          onGenderChanged: (v) => setState(() {
                            _gender = v;
                            _syncDirty();
                          }),
                          onEthnicityChanged: (v) => setState(() {
                            _ethnicity = v;
                            _syncDirty();
                          }),
                          onBloodTypeChanged: (v) => setState(() {
                            _bloodType = v;
                            _syncDirty();
                          }),
                          onAllergiesChanged: (updated) => setState(() {
                            _allergyItems = updated;
                            _syncDirty();
                          }),
                          onPickersChanged: (updated) => setState(() {
                            _pickers = updated;
                            _syncDirty();
                          }),
                          onSubmit: () => _handlePreviewAndSubmit(child.id),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileRequestPreviewSheet extends StatelessWidget {
  const _ProfileRequestPreviewSheet({required this.changes, required this.baseline, required this.locale});

  final Map<String, Object?> changes;
  final StudentDetail? baseline;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final entries = changes.entries.toList(growable: false);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.rdProfReqPreviewTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.rdProfReqPreviewSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        if (i > 0) const Divider(height: AppSpacing.md),
                        Text(
                          ProfileChangeDisplayHelper.fieldLabel(context, entries[i].key),
                          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.rdProfReqCompare(
                            ProfileChangeDisplayHelper.currentValueForField(
                              context,
                              field: entries[i].key,
                              student: baseline,
                              locale: locale,
                            ),
                            ProfileChangeDisplayHelper.proposedValueFromDiffObject(
                              context,
                              field: entries[i].key,
                              rawValue: entries[i].value,
                              locale: locale,
                            ),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.rdProfReqConfirmSubmit,
              icon: Icons.check_circle_outline,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.commonKeepEditing,
              variant: AppButtonVariant.text,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
