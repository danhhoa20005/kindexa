import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/personal_profile_entities.dart';
import '../bloc/personal_profile_bloc.dart';

/// Màn hình chỉnh sửa hồ sơ cá nhân (`PUT /auth/me/profile`) có bảo vệ thoát khi chưa lưu.
///
/// NOTE: Chỉ chỉnh sửa các trường backend cho phép tự cập nhật; trường pháp lý HR
/// (CCCD/BHXH/MST/bằng cấp) được giữ chỉ đọc cho phụ huynh và giáo viên.
class PersonalProfileEditPage extends StatefulWidget {
  const PersonalProfileEditPage({super.key, required this.initial});

  final PersonalProfile initial;

  @override
  State<PersonalProfileEditPage> createState() => _PersonalProfileEditPageState();
}

class _PersonalProfileEditPageState extends State<PersonalProfileEditPage> {
  late final _fullName = TextEditingController(text: widget.initial.fullName);
  late final _phone = TextEditingController(text: widget.initial.phone);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _address = TextEditingController(text: widget.initial.address);
  late final _hometown = TextEditingController(text: widget.initial.hometown);
  late final _spouseName = TextEditingController(text: widget.initial.familyInfo.spouseName);
  late final _spousePhone = TextEditingController(text: widget.initial.familyInfo.spousePhone);
  late final _emergencyName = TextEditingController(text: widget.initial.familyInfo.emergencyContactName);
  late final _emergencyPhone = TextEditingController(text: widget.initial.familyInfo.emergencyContactPhone);
  late final _bankNumber = TextEditingController(text: widget.initial.employee?.bankAccount.accountNumber ?? '');
  late final _bankHolder = TextEditingController(text: widget.initial.employee?.bankAccount.accountHolder ?? '');

  late String _gender = widget.initial.gender;
  late String _ethnicity = widget.initial.ethnicity.trim().isEmpty ? 'Kinh' : widget.initial.ethnicity.trim();
  late String _birthDateKey = widget.initial.birthDate == null ? '' : SchoolTime.dateKey(widget.initial.birthDate!);
  late String _maritalStatus = widget.initial.familyInfo.maritalStatus;
  late String _emergencyRelation = widget.initial.familyInfo.emergencyContactRelation;
  late String _bankName = widget.initial.employee?.bankAccount.bankName ?? '';
  String? _initialTenantId;
  UpdatePersonalProfileInput? _lastSubmittedInput;
  bool _syncingForm = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    try {
      _initialTenantId = context.read<AuthBloc>().state.session?.tenant.id;
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có AuthBloc.
    }
    for (final c in [
      _fullName,
      _phone,
      _email,
      _address,
      _hometown,
      _spouseName,
      _spousePhone,
      _emergencyName,
      _emergencyPhone,
      _bankNumber,
      _bankHolder,
    ]) {
      c.addListener(_markDirty);
    }
  }

  void _markDirty() {
    if (_syncingForm) return;
    if (!_dirty) setState(() => _dirty = true);
  }

  void _syncAuthProfile(PersonalProfile profile) {
    try {
      context.read<AuthBloc>().add(
        AuthUserProfileSynced(
          fullName: profile.fullName,
          phone: profile.phone,
          email: profile.email,
          userId: profile.userId,
          tenantId: _initialTenantId,
        ),
      );
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có AuthBloc.
    }
  }

  void _applyProfileToForm(PersonalProfile profile) {
    _syncingForm = true;
    try {
      _fullName.text = profile.fullName;
      _phone.text = profile.phone;
      _email.text = profile.email;
      _address.text = profile.address;
      _hometown.text = profile.hometown;
      _spouseName.text = profile.familyInfo.spouseName;
      _spousePhone.text = profile.familyInfo.spousePhone;
      _emergencyName.text = profile.familyInfo.emergencyContactName;
      _emergencyPhone.text = profile.familyInfo.emergencyContactPhone;
      _bankNumber.text = profile.employee?.bankAccount.accountNumber ?? '';
      _bankHolder.text = profile.employee?.bankAccount.accountHolder ?? '';
    } finally {
      _syncingForm = false;
    }
    setState(() {
      _gender = profile.gender;
      _ethnicity = profile.ethnicity.trim().isEmpty ? 'Kinh' : profile.ethnicity.trim();
      _birthDateKey = profile.birthDate == null ? '' : SchoolTime.dateKey(profile.birthDate!);
      _maritalStatus = profile.familyInfo.maritalStatus;
      _emergencyRelation = profile.familyInfo.emergencyContactRelation;
      _bankName = profile.employee?.bankAccount.bankName ?? '';
      _dirty = false;
    });
  }

  @override
  void dispose() {
    for (final c in [
      _fullName,
      _phone,
      _email,
      _address,
      _hometown,
      _spouseName,
      _spousePhone,
      _emergencyName,
      _emergencyPhone,
      _bankNumber,
      _bankHolder,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = SchoolTime.now();
    final initial = SchoolTime.parseDateKey(_birthDateKey) ?? DateTime(now.year - 30, 1, 1);
    final picked = await pickAppDate(context, initial: initial, first: DateTime(1940), last: now);
    if (picked != null && mounted) {
      setState(() {
        _birthDateKey = SchoolTime.dateKey(picked);
        _dirty = true;
      });
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final hasEmployee = widget.initial.employee != null;
    final input = UpdatePersonalProfileInput(
      fullName: _fullName.text,
      phone: _phone.text,
      email: _email.text,
      gender: _gender,
      birthDateKey: _birthDateKey,
      address: _address.text,
      hometown: _hometown.text,
      ethnicity: _ethnicity,
      familyInfo: PersonalFamilyInfo(
        maritalStatus: _maritalStatus,
        spouseName: _spouseName.text,
        spousePhone: _spousePhone.text,
        childrenCount: widget.initial.familyInfo.childrenCount,
        emergencyContactName: _emergencyName.text,
        emergencyContactRelation: _emergencyRelation,
        emergencyContactPhone: _emergencyPhone.text,
        familyNote: widget.initial.familyInfo.familyNote,
      ),
      bankAccount: hasEmployee
          ? PersonalBankAccount(bankName: _bankName, accountNumber: _bankNumber.text, accountHolder: _bankHolder.text)
          : null,
    );
    _lastSubmittedInput = input;
    context.read<PersonalProfileBloc>().add(PersonalProfileSubmitted(input));
  }

  bool _reconciledMatchesDraft(PersonalProfile profile, UpdatePersonalProfileInput draft) {
    final profileBirthKey = profile.birthDate == null ? '' : SchoolTime.dateKey(profile.birthDate!);
    final basicMatches =
        profile.fullName.trim() == draft.fullName.trim() &&
        profile.phone.trim() == draft.phone.trim() &&
        profile.email.trim() == draft.email.trim() &&
        profile.gender.trim() == draft.gender.trim() &&
        profileBirthKey == draft.birthDateKey.trim() &&
        profile.address.trim() == draft.address.trim() &&
        profile.hometown.trim() == draft.hometown.trim() &&
        profile.familyInfo.maritalStatus.trim() == draft.familyInfo.maritalStatus.trim() &&
        profile.familyInfo.spouseName.trim() == draft.familyInfo.spouseName.trim() &&
        profile.familyInfo.spousePhone.trim() == draft.familyInfo.spousePhone.trim() &&
        profile.familyInfo.emergencyContactName.trim() == draft.familyInfo.emergencyContactName.trim() &&
        profile.familyInfo.emergencyContactRelation.trim() == draft.familyInfo.emergencyContactRelation.trim() &&
        profile.familyInfo.emergencyContactPhone.trim() == draft.familyInfo.emergencyContactPhone.trim();
    if (!basicMatches) return false;
    final draftBank = draft.bankAccount;
    if (draftBank == null) return true;
    final profileBank = profile.employee?.bankAccount;
    if (profileBank == null) return false;
    return profileBank.bankName.trim() == draftBank.bankName.trim() &&
        profileBank.accountNumber.trim() == draftBank.accountNumber.trim() &&
        profileBank.accountHolder.trim() == draftBank.accountHolder.trim();
  }

  String _errorMessage(BuildContext context, Failure failure) {
    final l10n = context.l10n;
    if (failure is ValidationFailure) {
      return switch (failure.code) {
        'PROFILE_FULLNAME_INVALID' => l10n.personalProfileErrorFullName,
        'PROFILE_PHONE_INVALID' => l10n.personalProfileErrorPhone,
        'PROFILE_EMAIL_INVALID' => l10n.personalProfileErrorEmail,
        'PROFILE_BIRTHDATE_INVALID' => l10n.personalProfileErrorBirthDate,
        _ => failureMessage(l10n, failure),
      };
    }
    return failureMessage(l10n, failure);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasEmployee = widget.initial.employee != null;
    return BlocConsumer<PersonalProfileBloc, PersonalProfileState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus || a.submitFailure != b.submitFailure,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          final updated = state.profile;
          if (updated != null) {
            _syncAuthProfile(updated);
          }
          if (_dirty) setState(() => _dirty = false);
          final nav = Navigator.of(context);
          if (nav.canPop()) {
            nav.pop(true);
          } else {
            showLucianPopupToast(context, message: l10n.personalProfileSaveSuccess);
            GoRouter.maybeOf(context)?.go(AppPaths.personalProfile);
          }
          return;
        }
        if (state.submitStatus == SubmitStatus.failure &&
            state.submitFailure != null &&
            state.submitFailure is! TimeoutFailure &&
            state.submitFailure is! NetworkFailure &&
            state.submitFailure is! MalformedResponseFailure) {
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(_errorMessage(context, state.submitFailure!))));
          return;
        }
        if (state.submitStatus == SubmitStatus.idle && state.profile != null) {
          final reconciled = state.profile!;
          _syncAuthProfile(reconciled);
          final pendingDraft = _lastSubmittedInput;
          _lastSubmittedInput = null;
          if (pendingDraft != null && _reconciledMatchesDraft(reconciled, pendingDraft)) {
            _applyProfileToForm(reconciled);
            final nav = Navigator.of(context);
            if (nav.canPop()) {
              nav.pop(true);
            } else {
              showLucianPopupToast(context, message: l10n.personalProfileSaveSuccess);
              GoRouter.maybeOf(context)?.go(AppPaths.personalProfile);
            }
            return;
          }
          if (!_dirty) {
            _applyProfileToForm(reconciled);
          }
        }
      },
      builder: (context, state) {
        final locale = Localizations.localeOf(context).languageCode;
        final saving = state.submitStatus == SubmitStatus.submitting;
        final isUnknownWrite =
            state.submitStatus == SubmitStatus.failure &&
            (state.submitFailure is TimeoutFailure ||
                state.submitFailure is NetworkFailure ||
                state.submitFailure is MalformedResponseFailure);
        final locked = saving || isUnknownWrite;
        final ethnicityOptions = PreschoolEnums.ethnicities.contains(_ethnicity)
            ? PreschoolEnums.ethnicities
            : [...PreschoolEnums.ethnicities, _ethnicity];
        final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
        return FormGuardScope(
          isDirty: _dirty,
          showUnsavedBar: true,
          onSave: isUnknownWrite ? null : _submit,
          saving: locked,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.personalProfileEditTitle)),
            body: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
                child: AutofillGroup(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.xxxl + AppSpacing.xxl),
                    children: [
                      if (isUnknownWrite) ...[
                        AppUnknownWriteState(
                          title: l10n.acctUnknownWriteTitle,
                          message: l10n.acctUnknownWriteFallback,
                          reconcileLabel: l10n.attendanceReloadStatus,
                          onReconcile: () => context.read<PersonalProfileBloc>().add(const PersonalProfileRefreshed()),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      AppTextField(
                        label: l10n.personalProfileFullName,
                        controller: _fullName,
                        maxLength: 120,
                        counterOnFocus: true,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.settingsPhoneLabel,
                        controller: _phone,
                        maxLength: 20,
                        counterOnFocus: true,
                        keyboardType: TextInputType.phone,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.settingsEmailLabel,
                        controller: _email,
                        maxLength: 120,
                        counterOnFocus: true,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        itemHeight: null,
                        key: ValueKey('gender-$_gender'),
                        initialValue: const {'', 'male', 'female', 'other'}.contains(_gender) ? _gender : '',
                        decoration: InputDecoration(labelText: l10n.personalProfileGender),
                        items: [
                          DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                          DropdownMenuItem(value: 'male', child: Text(l10n.personalProfileGenderMale)),
                          DropdownMenuItem(value: 'female', child: Text(l10n.personalProfileGenderFemale)),
                          DropdownMenuItem(value: 'other', child: Text(l10n.personalProfileGenderOther)),
                        ],
                        onChanged: locked
                            ? null
                            : (v) => setState(() {
                                _gender = v ?? '';
                                _dirty = true;
                              }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Semantics(
                        button: !locked,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          minVerticalPadding: AppSpacing.xs,
                          leading: const Icon(Icons.cake_outlined),
                          title: Text(l10n.personalProfileBirthDate),
                          subtitle: Text(
                            _birthDateKey.isEmpty ? l10n.commonNotAvailable : Formatters.dateKeyDisplay(_birthDateKey),
                          ),
                          trailing: const Icon(Icons.calendar_today_outlined),
                          onTap: locked ? null : _pickBirthDate,
                        ),
                      ),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        itemHeight: null,
                        key: ValueKey('ethnicity-$_ethnicity'),
                        initialValue: _ethnicity,
                        decoration: InputDecoration(labelText: l10n.personalProfileEthnicity),
                        items: [
                          for (final e in ethnicityOptions)
                            DropdownMenuItem(value: e, child: Text(PreschoolEnums.ethnicityLabel(e, locale))),
                        ],
                        onChanged: locked
                            ? null
                            : (v) => setState(() {
                                _ethnicity = v ?? 'Kinh';
                                _dirty = true;
                              }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileAddress,
                        controller: _address,
                        maxLength: 500,
                        counterOnFocus: true,
                        keyboardType: TextInputType.streetAddress,
                        autofillHints: const [AutofillHints.fullStreetAddress],
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileHometown,
                        controller: _hometown,
                        maxLength: 250,
                        counterOnFocus: true,
                        autofillHints: const [AutofillHints.addressCityAndState],
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        itemHeight: null,
                        key: ValueKey('marital-$_maritalStatus'),
                        initialValue: PreschoolEnums.maritalStatusLabelsFor(locale).containsKey(_maritalStatus)
                            ? _maritalStatus
                            : '',
                        decoration: InputDecoration(labelText: l10n.personalProfileMaritalStatus),
                        items: [
                          DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                          for (final e in PreschoolEnums.maritalStatusLabelsFor(locale).entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: locked
                            ? null
                            : (v) => setState(() {
                                _maritalStatus = v ?? '';
                                _dirty = true;
                              }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileSpouseName,
                        controller: _spouseName,
                        maxLength: 120,
                        counterOnFocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileSpousePhone,
                        controller: _spousePhone,
                        maxLength: 20,
                        counterOnFocus: true,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileEmergencyName,
                        controller: _emergencyName,
                        maxLength: 120,
                        counterOnFocus: true,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        enabled: !locked,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        itemHeight: null,
                        key: ValueKey('emergency-rel-$_emergencyRelation'),
                        initialValue: PreschoolEnums.familyRelationLabelsFor(locale).containsKey(_emergencyRelation)
                            ? _emergencyRelation
                            : '',
                        decoration: InputDecoration(labelText: l10n.personalProfileEmergencyRelation),
                        items: [
                          DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                          for (final e in PreschoolEnums.familyRelationLabelsFor(locale).entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: locked
                            ? null
                            : (v) => setState(() {
                                _emergencyRelation = v ?? '';
                                _dirty = true;
                              }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileEmergencyPhone,
                        controller: _emergencyPhone,
                        maxLength: 20,
                        counterOnFocus: true,
                        keyboardType: TextInputType.phone,
                        textInputAction: hasEmployee ? TextInputAction.next : TextInputAction.done,
                        enabled: !locked,
                      ),
                      if (hasEmployee) ...[
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String>(
                          isExpanded: true,
                          itemHeight: null,
                          key: ValueKey('bank-$_bankName'),
                          initialValue: PreschoolEnums.bankLabelsFor(locale).containsKey(_bankName) ? _bankName : '',
                          decoration: InputDecoration(labelText: l10n.personalProfileBankName),
                          items: [
                            DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                            for (final e in PreschoolEnums.bankLabelsFor(locale).entries)
                              DropdownMenuItem(value: e.key, child: Text(e.value)),
                          ],
                          onChanged: locked
                              ? null
                              : (v) => setState(() {
                                  _bankName = v ?? '';
                                  _dirty = true;
                                }),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppTextField(
                          label: l10n.personalProfileBankAccount,
                          controller: _bankNumber,
                          maxLength: 40,
                          counterOnFocus: true,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          enabled: !locked,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        AppTextField(
                          label: l10n.personalProfileBankHolder,
                          controller: _bankHolder,
                          maxLength: 120,
                          counterOnFocus: true,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.done,
                          enabled: !locked,
                        ),
                      ],
                      if (state.submitFailure != null && !isUnknownWrite) ...[
                        const SizedBox(height: AppSpacing.sm),
                        AppInlineErrorText(message: _errorMessage(context, state.submitFailure!)),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      AppButton(label: l10n.commonSave, onPressed: isUnknownWrite ? null : _submit, loading: saving),
                    ],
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
