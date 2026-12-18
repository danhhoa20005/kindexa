import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/personal_profile_entities.dart';
import 'personal_profile_header_card.dart';

/// Các thẻ hiển thị hồ sơ cá nhân theo nhóm thông tin, hỗ trợ che dữ liệu nhạy cảm.
class PersonalProfileSections extends StatelessWidget {
  const PersonalProfileSections({super.key, required this.profile, required this.revealed, this.schoolName});

  final PersonalProfile profile;
  final bool revealed;
  final String? schoolName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final emp = profile.employee;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HnStaggerReveal(
          index: 0,
          child: PersonalProfileHeaderCard(profile: profile, schoolName: schoolName),
        ),
        AppSectionHeader(title: l10n.personalProfileSectionBasic),
        HnStaggerReveal(
          index: 1,
          child: AppCard(
            child: Column(
              children: [
                InfoRow(
                  icon: Icons.phone_outlined,
                  label: l10n.settingsPhoneLabel,
                  value: PrivacyMask.phone(profile.phone, revealed: revealed),
                ),
                InfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: l10n.settingsEmailLabel,
                  value: PrivacyMask.email(profile.email, revealed: revealed),
                ),
                if (profile.gender.isNotEmpty)
                  InfoRow(icon: Icons.wc_outlined, label: l10n.personalProfileGender, value: _genderLabel(context)),
                if (profile.birthDate != null)
                  InfoRow(
                    icon: Icons.cake_outlined,
                    label: l10n.personalProfileBirthDate,
                    value: Formatters.date(profile.birthDate, locale),
                  ),
                if (profile.ethnicity.isNotEmpty)
                  InfoRow(
                    icon: Icons.diversity_3_outlined,
                    label: l10n.personalProfileEthnicity,
                    value: PreschoolEnums.ethnicityLabel(profile.ethnicity, locale),
                  ),
                if (profile.address.isNotEmpty)
                  InfoRow(icon: Icons.home_outlined, label: l10n.personalProfileAddress, value: profile.address),
                if (profile.hometown.isNotEmpty)
                  InfoRow(
                    icon: Icons.location_city_outlined,
                    label: l10n.personalProfileHometown,
                    value: profile.hometown,
                  ),
              ],
            ),
          ),
        ),
        if (profile.familyInfo.hasAny) ...[
          AppSectionHeader(title: l10n.personalProfileSectionFamily),
          AppCard(
            child: Column(
              children: [
                if (profile.familyInfo.maritalStatus.isNotEmpty)
                  InfoRow(
                    icon: Icons.favorite_border_rounded,
                    label: l10n.personalProfileMaritalStatus,
                    value: PreschoolEnums.maritalStatusLabel(profile.familyInfo.maritalStatus),
                  ),
                if (profile.familyInfo.spouseName.isNotEmpty)
                  InfoRow(
                    icon: Icons.person_outline,
                    label: l10n.personalProfileSpouseName,
                    value: profile.familyInfo.spouseName,
                  ),
                if (profile.familyInfo.spousePhone.isNotEmpty)
                  InfoRow(
                    icon: Icons.phone_outlined,
                    label: l10n.personalProfileSpousePhone,
                    value: PrivacyMask.phone(profile.familyInfo.spousePhone, revealed: revealed),
                  ),
                if (profile.familyInfo.childrenCount > 0)
                  InfoRow(
                    icon: Icons.child_care_outlined,
                    label: l10n.personalProfileChildrenCount,
                    value: '${profile.familyInfo.childrenCount}',
                  ),
                if (profile.familyInfo.emergencyContactName.isNotEmpty)
                  InfoRow(
                    icon: Icons.contact_emergency_outlined,
                    label: l10n.personalProfileEmergencyName,
                    value: [
                      profile.familyInfo.emergencyContactName,
                      if (profile.familyInfo.emergencyContactRelation.isNotEmpty)
                        '(${PreschoolEnums.familyRelationLabel(profile.familyInfo.emergencyContactRelation)})',
                    ].join(' '),
                  ),
                if (profile.familyInfo.emergencyContactPhone.isNotEmpty)
                  InfoRow(
                    icon: Icons.phone_in_talk_outlined,
                    label: l10n.personalProfileEmergencyPhone,
                    value: PrivacyMask.phone(profile.familyInfo.emergencyContactPhone, revealed: revealed),
                  ),
                if (profile.familyInfo.familyNote.isNotEmpty)
                  InfoRow(
                    icon: Icons.notes_outlined,
                    label: l10n.personalProfileFamilyNote,
                    value: profile.familyInfo.familyNote,
                  ),
              ],
            ),
          ),
        ],
        if (emp != null) ..._employeeCards(context, emp, locale),
        if (profile.idCard.isNotEmpty || profile.taxCode.isNotEmpty || profile.socialInsuranceNumber.isNotEmpty)
          ..._legalCard(context, locale),
        if (profile.assignedClassrooms.isNotEmpty) ...[
          AppSectionHeader(title: l10n.personalProfileSectionClasses),
          _LinkListCard(items: profile.assignedClassrooms, icon: Icons.groups_outlined),
        ],
        if (profile.linkedChildren.isNotEmpty) ...[
          AppSectionHeader(title: l10n.personalProfileSectionChildren),
          _LinkListCard(items: profile.linkedChildren, icon: Icons.child_care_outlined),
        ],
      ],
    );
  }

  List<Widget> _employeeCards(BuildContext context, PersonalEmployeeInfo emp, String locale) {
    final l10n = context.l10n;
    return [
      AppSectionHeader(title: l10n.personalProfileSectionWork),
      AppCard(
        child: Column(
          children: [
            if (emp.employeeCode.isNotEmpty)
              Row(
                children: [
                  Expanded(
                    child: InfoRow(
                      icon: Icons.badge_outlined,
                      label: l10n.personalProfileEmployeeCode,
                      value: emp.employeeCode,
                    ),
                  ),
                  LucianCopyButton(text: emp.employeeCode, tooltip: l10n.personalProfileCopyEmployeeCode),
                ],
              ),
            if (emp.departmentName.isNotEmpty)
              InfoRow(
                icon: Icons.account_tree_outlined,
                label: l10n.personalProfileDepartment,
                value: emp.departmentName,
              ),
            if (emp.campus.isNotEmpty)
              InfoRow(icon: Icons.apartment_outlined, label: l10n.personalProfileCampus, value: emp.campus),
            if (emp.contractType.isNotEmpty)
              InfoRow(
                icon: Icons.description_outlined,
                label: l10n.personalProfileContract,
                value: PreschoolEnums.contractTypeLabel(emp.contractType),
              ),
            if (emp.degree.isNotEmpty)
              InfoRow(
                icon: Icons.school_outlined,
                label: l10n.personalProfileQualification,
                value: [PreschoolEnums.degreeLabel(emp.degree), if (emp.major.isNotEmpty) emp.major].join(' · '),
              ),
          ],
        ),
      ),
      if (emp.baseSalary > 0 || emp.bankAccount.hasAny) ...[
        AppSectionHeader(title: l10n.personalProfileSectionBank),
        AppCard(
          child: Column(
            children: [
              if (emp.baseSalary > 0)
                InfoRow(
                  icon: Icons.payments_outlined,
                  label: l10n.personalProfileBaseSalary,
                  value: PrivacyMask.money(emp.baseSalary, revealed: revealed, locale: locale),
                ),
              if (emp.bankAccount.bankName.isNotEmpty)
                InfoRow(
                  icon: Icons.account_balance_outlined,
                  label: l10n.personalProfileBankName,
                  value: PreschoolEnums.bankLabel(emp.bankAccount.bankName),
                ),
              if (emp.bankAccount.accountNumber.isNotEmpty)
                InfoRow(
                  icon: Icons.credit_card_outlined,
                  label: l10n.personalProfileBankAccount,
                  value: PrivacyMask.code(emp.bankAccount.accountNumber, revealed: revealed),
                ),
              if (emp.bankAccount.accountHolder.isNotEmpty)
                InfoRow(
                  icon: Icons.person_pin_outlined,
                  label: l10n.personalProfileBankHolder,
                  value: emp.bankAccount.accountHolder,
                ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _legalCard(BuildContext context, String locale) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return [
      AppSectionHeader(title: l10n.personalProfileSectionLegal),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (profile.idCard.isNotEmpty)
              InfoRow(
                icon: Icons.perm_identity_outlined,
                label: l10n.personalProfileIdCard,
                value: PrivacyMask.code(profile.idCard, revealed: revealed),
              ),
            if (profile.idCardIssueDate != null)
              InfoRow(
                icon: Icons.event_outlined,
                label: l10n.personalProfileIdCardDate,
                value: Formatters.date(profile.idCardIssueDate, locale),
              ),
            if (profile.idCardIssuePlace.isNotEmpty)
              InfoRow(
                icon: Icons.account_balance_outlined,
                label: l10n.personalProfileIdCardPlace,
                value: PreschoolEnums.idCardIssuePlaceLabel(profile.idCardIssuePlace),
              ),
            if (profile.taxCode.isNotEmpty)
              InfoRow(
                icon: Icons.receipt_outlined,
                label: l10n.personalProfileTaxCode,
                value: PrivacyMask.code(profile.taxCode, revealed: revealed),
              ),
            if (profile.socialInsuranceNumber.isNotEmpty)
              InfoRow(
                icon: Icons.health_and_safety_outlined,
                label: l10n.personalProfileSocialInsurance,
                value: PrivacyMask.code(profile.socialInsuranceNumber, revealed: revealed),
              ),
            if (!profile.canSelfEditLegalHrFields) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.personalProfileLegalReadOnlyNote,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  String _genderLabel(BuildContext context) {
    final l10n = context.l10n;
    return switch (profile.gender.toLowerCase()) {
      'male' => l10n.personalProfileGenderMale,
      'female' => l10n.personalProfileGenderFemale,
      'other' => l10n.personalProfileGenderOther,
      _ => profile.gender,
    };
  }
}

class _LinkListCard extends StatelessWidget {
  const _LinkListCard({required this.items, required this.icon});

  final List<ProfileLinkItem> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            ListTile(
              leading: Icon(icon),
              title: Text(items[i].title),
              subtitle: items[i].subtitle.isEmpty ? null : Text(items[i].subtitle),
            ),
          ],
        ],
      ),
    );
  }
}
