import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/profile_change_request.dart';
import 'allergies_editor_section.dart';
import 'pickers_editor_section.dart';

/// Nội dung các trường nhập liệu của biểu mẫu yêu cầu cập nhật hồ sơ.
class ProfileRequestFormFields extends StatelessWidget {
  const ProfileRequestFormFields({
    super.key,
    required this.studentId,
    required this.prefillStatus,
    required this.baseline,
    required this.busy,
    this.focusPickers = false,
    this.hasUnknownWrite = false,
    this.onReconcileUnknownWrite,
    required this.fullNameController,
    required this.birthDateIso,
    required this.gender,
    required this.addressController,
    required this.nationalityController,
    required this.ethnicity,
    required this.birthPlaceController,
    required this.healthInsuranceController,
    required this.allergiesController,
    required this.diseaseController,
    required this.emergencyNameController,
    required this.emergencyPhoneController,
    required this.emergencyRelationController,
    required this.bloodType,
    required this.allergyItems,
    required this.pickers,
    this.pendingAllergySeverity = 'moderate',
    this.onPendingAllergySeverityChanged,
    required this.onBirthDateChanged,
    required this.onGenderChanged,
    required this.onEthnicityChanged,
    required this.onBloodTypeChanged,
    required this.onAllergiesChanged,
    required this.onPickersChanged,
    required this.onSubmit,
  });

  final String studentId;
  final LoadStatus prefillStatus;
  final StudentDetail? baseline;
  final bool busy;
  final bool focusPickers;
  final bool hasUnknownWrite;
  final VoidCallback? onReconcileUnknownWrite;
  final TextEditingController fullNameController;
  final String birthDateIso;
  final String gender;
  final TextEditingController addressController;
  final TextEditingController nationalityController;
  final String ethnicity;
  final TextEditingController birthPlaceController;
  final TextEditingController healthInsuranceController;
  final TextEditingController allergiesController;
  final TextEditingController diseaseController;
  final TextEditingController emergencyNameController;
  final TextEditingController emergencyPhoneController;
  final TextEditingController emergencyRelationController;
  final String bloodType;
  final List<StudentAllergyItem> allergyItems;
  final List<EditablePickerInput> pickers;
  final String pendingAllergySeverity;
  final ValueChanged<String>? onPendingAllergySeverityChanged;
  final ValueChanged<String> onBirthDateChanged;
  final ValueChanged<String> onGenderChanged;
  final ValueChanged<String> onEthnicityChanged;
  final ValueChanged<String> onBloodTypeChanged;
  final ValueChanged<List<StudentAllergyItem>> onAllergiesChanged;
  final ValueChanged<List<EditablePickerInput>> onPickersChanged;
  final VoidCallback onSubmit;

  String? _preservedDiseaseHelper() {
    final info = baseline?.diseaseInfo;
    if (info == null) return null;
    final preserved = [info.description.trim(), info.medication.trim()].where((s) => s.isNotEmpty).join(' · ');
    return preserved.isEmpty ? null : preserved;
  }

  Future<void> _pickBirthDate(BuildContext context) async {
    final today = SchoolTime.now();
    final minDate = DateTime(today.year - 9, today.month, today.day);
    final parsed = SchoolTime.parseDateKey(birthDateIso);
    var initial = parsed ?? DateTime(today.year - 4, today.month, today.day);
    if (initial.isBefore(minDate)) initial = minDate;
    if (initial.isAfter(today)) initial = today;

    final picked = await pickAppDate(context, initial: initial, first: minDate, last: today);
    if (picked != null) {
      onBirthDateChanged(SchoolTime.dateKey(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final genderOptions = <String>[
      '',
      'male',
      'female',
      if (gender.isNotEmpty && gender != 'male' && gender != 'female') gender,
    ];
    final baseEthnicities = PreschoolEnums.ethnicities;
    final ethnicityOptions = <String>[
      '',
      ...baseEthnicities,
      if (ethnicity.isNotEmpty && !baseEthnicities.contains(ethnicity)) ethnicity,
    ];
    final birthDateDisplay = birthDateIso.trim().isEmpty
        ? l10n.commonNotSelected
        : Formatters.dateKeyDisplay(birthDateIso, locale);
    final locked = busy || hasUnknownWrite;

    return SingleChildScrollView(
      padding: AppSpacing.page,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxFormWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ChildSwitcher(),
              const SizedBox(height: AppSpacing.sm),
              if (hasUnknownWrite && onReconcileUnknownWrite != null) ...[
                AppUnknownWriteState(
                  title: l10n.acctUnknownWriteTitle,
                  message: l10n.acctUnknownWriteFallback,
                  reconcileLabel: l10n.attendanceReloadStatus,
                  onReconcile: onReconcileUnknownWrite!,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (prefillStatus == LoadStatus.failure)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    color: theme.colorScheme.secondaryContainer,
                    child: Text(l10n.profileReqPrefillWarning, style: theme.textTheme.bodySmall),
                  ),
                ),
              if (focusPickers) ...[
                AppSectionHeader(title: l10n.profileReqPickersSection),
                PickersEditorSection(pickers: pickers, enabled: !locked, onChanged: onPickersChanged),
                AppSectionHeader(title: l10n.profileReqEmergencySection),
                AppTextField(
                  label: l10n.profileReqEmergencyName,
                  controller: emergencyNameController,
                  enabled: !locked,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.profileReqEmergencyPhone,
                  controller: emergencyPhoneController,
                  enabled: !locked,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.profileReqPickerRelation,
                  controller: emergencyRelationController,
                  enabled: !locked,
                ),
                const SizedBox(height: AppSpacing.md),
                HnCollapsibleSection(
                  title: l10n.ptFastProfileAdminSection,
                  icon: Icons.badge_outlined,
                  child: _buildIdentityAndHealthFields(
                    context,
                    theme: theme,
                    locale: locale,
                    locked: locked,
                    birthDateDisplay: birthDateDisplay,
                    genderOptions: genderOptions,
                    ethnicityOptions: ethnicityOptions,
                  ),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.md),
                _buildIdentityAndHealthFields(
                  context,
                  theme: theme,
                  locale: locale,
                  locked: locked,
                  birthDateDisplay: birthDateDisplay,
                  genderOptions: genderOptions,
                  ethnicityOptions: ethnicityOptions,
                ),
                AppSectionHeader(title: l10n.profileReqEmergencySection),
                AppTextField(
                  label: l10n.profileReqEmergencyName,
                  controller: emergencyNameController,
                  enabled: !locked,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.profileReqEmergencyPhone,
                  controller: emergencyPhoneController,
                  enabled: !locked,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.profileReqPickerRelation,
                  controller: emergencyRelationController,
                  enabled: !locked,
                ),
                AppSectionHeader(title: l10n.profileReqPickersSection),
                PickersEditorSection(pickers: pickers, enabled: !locked, onChanged: onPickersChanged),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.profileReqSubmit,
                icon: Icons.send_outlined,
                loading: busy,
                onPressed: hasUnknownWrite ? null : onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityAndHealthFields(
    BuildContext context, {
    required ThemeData theme,
    required String locale,
    required bool locked,
    required String birthDateDisplay,
    required List<String> genderOptions,
    required List<String> ethnicityOptions,
  }) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: l10n.rdProfReqFieldFullName,
          controller: fullNameController,
          enabled: !locked,
          textCapitalization: TextCapitalization.words,
          counterOnFocus: true,
          maxLength: ProfileChangeWhitelist.maxFullNameLength,
        ),
        const SizedBox(height: AppSpacing.sm),
        Semantics(
          button: true,
          label: '${l10n.rdProfReqFieldBirthDate}: $birthDateDisplay',
          child: InkWell(
            borderRadius: AppRadius.input,
            onTap: locked ? null : () => _pickBirthDate(context),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.rdProfReqFieldBirthDate,
                suffixIcon: const Icon(Icons.calendar_today_outlined),
              ),
              child: Text(birthDateDisplay, style: theme.textTheme.bodyLarge),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          key: ValueKey('gender-$studentId-$gender'),
          initialValue: gender,
          decoration: InputDecoration(labelText: l10n.rdProfReqFieldGender),
          items: [
            for (final g in genderOptions)
              DropdownMenuItem(
                value: g,
                child: Text(switch (g) {
                  '' => l10n.commonNotSelected,
                  'male' => l10n.healthGenderMale,
                  'female' => l10n.healthGenderFemale,
                  _ => l10n.healthGenderOther,
                }),
              ),
          ],
          onChanged: locked ? null : (v) => onGenderChanged(v ?? ''),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(label: l10n.profileReqAddress, controller: addressController, enabled: !locked, maxLines: 2),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.rdProfReqFieldNationality,
          controller: nationalityController,
          enabled: !locked,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          key: ValueKey('ethnicity-$studentId-$ethnicity'),
          initialValue: ethnicity,
          decoration: InputDecoration(labelText: l10n.rdProfReqFieldEthnicity),
          items: [
            for (final eth in ethnicityOptions)
              DropdownMenuItem(
                value: eth,
                child: Text(eth.isEmpty ? l10n.commonNotSelected : PreschoolEnums.ethnicityLabel(eth, locale)),
              ),
          ],
          onChanged: locked ? null : (v) => onEthnicityChanged(v ?? ''),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.rdProfReqFieldBirthPlace,
          controller: birthPlaceController,
          enabled: !locked,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          isExpanded: true,
          itemHeight: null,
          key: ValueKey('blood-$studentId-$bloodType'),
          initialValue: bloodType,
          decoration: InputDecoration(labelText: l10n.profileReqBloodType),
          items: [
            for (final bt in ProfileChangeWhitelist.validBloodTypes)
              DropdownMenuItem(value: bt, child: Text(bt.isEmpty ? l10n.profileReqBloodTypeUnset : bt)),
          ],
          onChanged: locked ? null : (v) => onBloodTypeChanged(v ?? ''),
        ),
        const SizedBox(height: AppSpacing.sm),
        AllergiesEditorSection(
          key: ValueKey('allergies-$studentId'),
          items: allergyItems,
          pendingController: allergiesController,
          pendingSeverity: pendingAllergySeverity,
          onPendingSeverityChanged: onPendingAllergySeverityChanged,
          enabled: !locked,
          baselineItems: baseline?.resolvedAllergyItems ?? const [],
          onChanged: onAllergiesChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.profileReqDisease,
          helperText: _preservedDiseaseHelper(),
          controller: diseaseController,
          enabled: !locked,
          maxLines: 2,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: l10n.profileReqFieldHealthInsuranceCode,
          controller: healthInsuranceController,
          enabled: !locked,
          textCapitalization: TextCapitalization.characters,
        ),
      ],
    );
  }
}
