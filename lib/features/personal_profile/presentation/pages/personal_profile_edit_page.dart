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
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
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
    if (!_dirty) setState(() => _dirty = true);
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
    context.read<PersonalProfileBloc>().add(
      PersonalProfileSubmitted(
        UpdatePersonalProfileInput(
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
              ? PersonalBankAccount(
                  bankName: _bankName,
                  accountNumber: _bankNumber.text,
                  accountHolder: _bankHolder.text,
                )
              : null,
        ),
      ),
    );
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
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          final updated = state.profile;
          if (updated != null) {
            try {
              final authBloc = context.read<AuthBloc>();
              final session = authBloc.state.session;
              authBloc.add(
                AuthUserProfileSynced(
                  fullName: updated.fullName,
                  phone: updated.phone,
                  email: updated.email,
                  userId: session?.user.id,
                  tenantId: session?.tenant.id,
                ),
              );
            } on ProviderNotFoundException {
              // NOTE: widget dựng độc lập trong test không có AuthBloc.
            }
          }
          if (_dirty) setState(() => _dirty = false);
          final nav = Navigator.of(context);
          if (nav.canPop()) {
            nav.pop(true);
          } else {
            showLucianPopupToast(context, message: l10n.personalProfileSaveSuccess);
            GoRouter.maybeOf(context)?.go(AppPaths.personalProfile);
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
        final ethnicityOptions = PreschoolEnums.ethnicities.contains(_ethnicity)
            ? PreschoolEnums.ethnicities
            : [...PreschoolEnums.ethnicities, _ethnicity];
        return FormGuardScope(
          isDirty: _dirty,
          showUnsavedBar: true,
          onSave: isUnknownWrite ? null : _submit,
          saving: saving,
          child: Scaffold(
            appBar: AppBar(title: Text(l10n.personalProfileEditTitle)),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
                child: ListView(
                  padding: AppSpacing.page,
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
                    AppTextField(label: l10n.personalProfileFullName, controller: _fullName, enabled: !saving),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.settingsPhoneLabel,
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      enabled: !saving,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.settingsEmailLabel,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !saving,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: const {'', 'male', 'female', 'other'}.contains(_gender) ? _gender : '',
                      decoration: InputDecoration(labelText: l10n.personalProfileGender),
                      items: [
                        DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                        DropdownMenuItem(value: 'male', child: Text(l10n.personalProfileGenderMale)),
                        DropdownMenuItem(value: 'female', child: Text(l10n.personalProfileGenderFemale)),
                        DropdownMenuItem(value: 'other', child: Text(l10n.personalProfileGenderOther)),
                      ],
                      onChanged: saving
                          ? null
                          : (v) => setState(() {
                              _gender = v ?? '';
                              _dirty = true;
                            }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.cake_outlined),
                      title: Text(l10n.personalProfileBirthDate),
                      subtitle: Text(
                        _birthDateKey.isEmpty ? l10n.commonNotAvailable : Formatters.dateKeyDisplay(_birthDateKey),
                      ),
                      trailing: const Icon(Icons.calendar_today_outlined),
                      onTap: saving ? null : _pickBirthDate,
                    ),
                    DropdownButtonFormField<String>(
                      initialValue: _ethnicity,
                      decoration: InputDecoration(labelText: l10n.personalProfileEthnicity),
                      items: [
                        for (final e in ethnicityOptions)
                          DropdownMenuItem(value: e, child: Text(PreschoolEnums.ethnicityLabel(e, locale))),
                      ],
                      onChanged: saving
                          ? null
                          : (v) => setState(() {
                              _ethnicity = v ?? 'Kinh';
                              _dirty = true;
                            }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(label: l10n.personalProfileAddress, controller: _address, enabled: !saving),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(label: l10n.personalProfileHometown, controller: _hometown, enabled: !saving),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: PreschoolEnums.maritalStatusLabelsFor(locale).containsKey(_maritalStatus)
                          ? _maritalStatus
                          : '',
                      decoration: InputDecoration(labelText: l10n.personalProfileMaritalStatus),
                      items: [
                        DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                        for (final e in PreschoolEnums.maritalStatusLabelsFor(locale).entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: saving
                          ? null
                          : (v) => setState(() {
                              _maritalStatus = v ?? '';
                              _dirty = true;
                            }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(label: l10n.personalProfileSpouseName, controller: _spouseName, enabled: !saving),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.personalProfileSpousePhone,
                      controller: _spousePhone,
                      keyboardType: TextInputType.phone,
                      enabled: !saving,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.personalProfileEmergencyName,
                      controller: _emergencyName,
                      enabled: !saving,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: PreschoolEnums.familyRelationLabelsFor(locale).containsKey(_emergencyRelation)
                          ? _emergencyRelation
                          : '',
                      decoration: InputDecoration(labelText: l10n.personalProfileEmergencyRelation),
                      items: [
                        DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                        for (final e in PreschoolEnums.familyRelationLabelsFor(locale).entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: saving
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
                      keyboardType: TextInputType.phone,
                      enabled: !saving,
                    ),
                    if (hasEmployee) ...[
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: PreschoolEnums.bankLabelsFor(locale).containsKey(_bankName) ? _bankName : '',
                        decoration: InputDecoration(labelText: l10n.personalProfileBankName),
                        items: [
                          DropdownMenuItem(value: '', child: Text(l10n.commonNotAvailable)),
                          for (final e in PreschoolEnums.bankLabelsFor(locale).entries)
                            DropdownMenuItem(value: e.key, child: Text(e.value)),
                        ],
                        onChanged: saving
                            ? null
                            : (v) => setState(() {
                                _bankName = v ?? '';
                                _dirty = true;
                              }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(label: l10n.personalProfileBankAccount, controller: _bankNumber, enabled: !saving),
                      const SizedBox(height: AppSpacing.sm),
                      AppTextField(
                        label: l10n.personalProfileBankHolder,
                        controller: _bankHolder,
                        textCapitalization: TextCapitalization.characters,
                        enabled: !saving,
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
        );
      },
    );
  }
}
