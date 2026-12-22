import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../attendance/presentation/widgets/attendance_record_tile.dart';
import '../../../attendance/presentation/widgets/attendance_tally_grid.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/student_detail_bloc.dart';

/// Cảnh báo dị ứng / bệnh nền nổi bật đặt ngay đầu hồ sơ để giáo viên không bỏ sót.
class StudentHealthAlertCard extends StatelessWidget {
  const StudentHealthAlertCard({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    if (!detail.hasHealthAlert) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Icon(Icons.verified_user_outlined, color: semantic.success),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(l10n.classroomsNoHealthAlert, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
    }
    final locale = Localizations.localeOf(context).languageCode;
    final allergyLabels = [
      for (final item in detail.resolvedAllergyItems)
        PreschoolEnums.formatAllergyDisplay(
          allergen: item.allergen,
          severity: item.severity,
          note: item.note,
          locale: locale,
        ),
    ];
    final diseaseText = detail.diseaseNote.trim().isNotEmpty
        ? detail.diseaseNote.trim()
        : (detail.resolvedDiseaseInfo?.summaryText ?? '');

    return Semantics(
      label: l10n.classroomsHealthAlertTitle,
      child: AppCard(
        color: semantic.dangerContainer,
        padding: AppSpacing.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: semantic.danger),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.classroomsHealthAlertTitle,
                    style: theme.textTheme.titleSmall?.copyWith(color: semantic.danger, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (allergyLabels.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.classroomsAllergiesLabel,
                style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  for (final item in allergyLabels)
                    AppStatusChip(label: item, tone: StatusTone.danger, icon: Icons.no_food_outlined, dense: true),
                ],
              ),
            ],
            if (diseaseText.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${l10n.classroomsDiseaseLabel}: $diseaseText',
                style: theme.textTheme.bodyMedium?.copyWith(color: semantic.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Khối Liên hệ khẩn cấp, phụ huynh liên kết và danh sách người đón được ủy quyền (`T-04`).
class StudentEmergencyAndPickersSection extends StatelessWidget {
  const StudentEmergencyAndPickersSection({super.key, required this.detail});

  final StudentDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final emergencyName = detail.emergencyContactName.trim();
    final emergencyPhone = detail.emergencyContactPhone.trim();
    final emergencyRel = detail.emergencyContactRelationship.trim();
    final hasEmergency = emergencyName.isNotEmpty || emergencyPhone.isNotEmpty;
    final relLabel = emergencyRel.isNotEmpty ? PreschoolEnums.pickerRelationLabel(emergencyRel, locale) : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasEmergency) ...[
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.emergency_outlined, color: context.semantic.danger, size: AppSizes.iconSm),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.classroomsEmergencyContact,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: context.semantic.danger,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (emergencyName.isNotEmpty)
                        Text(
                          relLabel.isNotEmpty ? '$emergencyName ($relLabel)' : emergencyName,
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        )
                      else if (relLabel.isNotEmpty)
                        Text(relLabel, style: theme.textTheme.bodySmall),
                      if (emergencyPhone.isNotEmpty) Text(emergencyPhone, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
                if (_extractDialablePhone(emergencyPhone) != null)
                  _CopyPhoneIconButton(phone: emergencyPhone, contactName: emergencyName),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (detail.parents.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
            child: Text(
              l10n.rdClsParentContactsSection,
              style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          StudentParentsSection(parents: detail.parents),
          const SizedBox(height: AppSpacing.xxs),
        ],
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
          child: Text(
            l10n.classroomsAuthorizedPickersTitle,
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        StudentPickersSection(pickers: detail.authorizedPickers),
      ],
    );
  }
}

/// Thông tin hồ sơ cơ bản, nhóm máu & mã BHYT (che mặc định kèm [PrivacyRevealButton]).
class StudentBasicInfoCard extends StatefulWidget {
  const StudentBasicInfoCard({super.key, required this.detail});

  final StudentDetail detail;

  @override
  State<StudentBasicInfoCard> createState() => _StudentBasicInfoCardState();
}

class _StudentBasicInfoCardState extends State<StudentBasicInfoCard> {
  bool _bhytRevealed = false;

  @override
  void didUpdateWidget(covariant StudentBasicInfoCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.summary.id != widget.detail.summary.id) {
      _bhytRevealed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final detail = widget.detail;
    final s = detail.summary;
    final bhyt = detail.healthInsuranceCode.trim();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        children: [
          if (s.studentCode.isNotEmpty)
            InfoRow(icon: Icons.badge_outlined, label: l10n.classroomsStudentCode, value: s.studentCode),
          if (s.className.isNotEmpty)
            InfoRow(icon: Icons.groups_outlined, label: l10n.classroomsClassName, value: s.className),
          InfoRow(icon: Icons.cake_outlined, label: l10n.classroomsBirthDate, value: Formatters.date(s.birthDate)),
          if (s.gender.isNotEmpty)
            InfoRow(icon: Icons.wc_outlined, label: l10n.classroomsGender, value: _genderLabel(context, s.gender)),
          InfoRow(
            icon: Icons.bloodtype_outlined,
            label: l10n.rdClsBloodTypeLabel,
            value: detail.bloodType.trim().isEmpty ? l10n.commonNotAvailable : detail.bloodType.trim(),
          ),
          if (bhyt.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
              child: Row(
                children: [
                  Icon(Icons.medical_information_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.rdClsHealthInsuranceLabel,
                          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        Text(
                          PrivacyMask.code(bhyt, revealed: _bhytRevealed, emptyText: l10n.commonNotAvailable),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  PrivacyRevealButton(
                    revealed: _bhytRevealed,
                    onToggle: () => setState(() => _bhytRevealed = !_bhytRevealed),
                    onAutoHide: () => setState(() => _bhytRevealed = false),
                    showLabel: l10n.privacyShowSensitive,
                    hideLabel: l10n.privacyHideSensitive,
                    compact: true,
                  ),
                ],
              ),
            ),
          if (detail.address.isNotEmpty)
            InfoRow(icon: Icons.home_outlined, label: l10n.classroomsAddress, value: detail.address),
          if (detail.notes.isNotEmpty)
            InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: detail.notes),
        ],
      ),
    );
  }

  String _genderLabel(BuildContext context, String raw) {
    final l10n = context.l10n;
    return switch (raw.toLowerCase()) {
      'male' || 'nam' => l10n.classroomsGenderMale,
      'female' || 'nữ' || 'nu' => l10n.classroomsGenderFemale,
      _ => raw,
    };
  }
}

/// Danh sách phụ huynh liên hệ của học sinh (đánh dấu liên hệ chính và dịch mối quan hệ theo locale).
class StudentParentsSection extends StatelessWidget {
  const StudentParentsSection({super.key, required this.parents});

  final List<StudentParentContact> parents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        for (final parent in parents)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppAvatar(name: parent.fullName, size: AppSizes.avatarSm),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(parent.fullName, style: theme.textTheme.titleSmall),
                            if (parent.isPrimary)
                              AppStatusChip(
                                label: l10n.rdClsParentPrimaryBadge,
                                tone: StatusTone.primary,
                                icon: Icons.star_rounded,
                                dense: true,
                              ),
                          ],
                        ),
                        if (parent.relationship.isNotEmpty)
                          Text(
                            PreschoolEnums.pickerRelationLabel(parent.relationship, locale),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        if (parent.phone.trim().isNotEmpty)
                          Text(parent.phone.trim(), style: theme.textTheme.bodyMedium),
                        if (parent.email.isNotEmpty)
                          Text(
                            parent.email,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  if (_extractDialablePhone(parent.phone) != null)
                    _CopyPhoneIconButton(phone: parent.phone, contactName: parent.fullName),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Danh sách người được phép đón trẻ và số điện thoại liên hệ.
class StudentPickersSection extends StatelessWidget {
  const StudentPickersSection({super.key, required this.pickers});

  final List<AuthorizedPicker> pickers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    if (pickers.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(l10n.classroomsNoPickers, style: Theme.of(context).textTheme.bodyMedium),
      );
    }
    return Column(
      children: [
        for (final picker in pickers)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  AppAvatar(name: picker.fullName, size: AppSizes.avatarSm),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(picker.fullName, style: Theme.of(context).textTheme.titleSmall),
                        if (picker.relationship.isNotEmpty)
                          Text(
                            PreschoolEnums.pickerRelationLabel(picker.relationship, locale),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        if (picker.phone.trim().isNotEmpty)
                          Text(picker.phone.trim(), style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  if (_extractDialablePhone(picker.phone) != null)
                    _CopyPhoneIconButton(phone: picker.phone, contactName: picker.fullName),
                  const Icon(Icons.verified_outlined, size: AppSizes.iconSm),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String? _extractDialablePhone(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.contains('*')) return null;
  final hasLeadingPlus = trimmed.startsWith('+');
  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 7) return null;
  return hasLeadingPlus ? '+$digits' : digits;
}

class _CopyPhoneIconButton extends StatelessWidget {
  const _CopyPhoneIconButton({required this.phone, this.contactName = ''});

  final String phone;
  final String contactName;

  @override
  Widget build(BuildContext context) {
    final normalized = _extractDialablePhone(phone);
    if (normalized == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final cleanName = contactName.trim();
    final semanticLabel = cleanName.isEmpty ? l10n.ptFastCopyPhone : '${l10n.ptFastCopyPhone}: $cleanName';
    return Semantics(
      button: true,
      label: semanticLabel,
      child: IconButton(
        tooltip: l10n.ptFastCopyPhone,
        constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
        icon: const Icon(Icons.copy_rounded, size: AppSizes.iconSm),
        onPressed: () async {
          try {
            await Clipboard.setData(ClipboardData(text: normalized));
          } on Object {
            return;
          }
          if (!context.mounted) return;
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l10n.ptFastCopiedPhone(normalized))));
        },
      ),
    );
  }
}

/// Khối lịch sử chuyển lớp của học sinh (xử lý lỗi độc lập với hồ sơ chính).
class StudentTransferHistorySection extends StatelessWidget {
  const StudentTransferHistorySection({super.key, required this.state, required this.onRetry});

  final StudentDetailState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final na = l10n.commonNotAvailable;
    return switch (state.transferStatus) {
      LoadStatus.loading => const AppSkeleton(itemCount: 1, lines: 2, showAvatar: false),
      LoadStatus.failure when state.transferFailure != null => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AppErrorState(failure: state.transferFailure!, compact: true, onRetry: onRetry),
      ),
      _ when state.transferHistory.isEmpty => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(l10n.rdHealthTransferHistoryEmpty, style: theme.textTheme.bodyMedium),
      ),
      _ => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < state.transferHistory.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.md),
              _buildTransferItem(context, state.transferHistory[i], na),
            ],
          ],
        ),
      ),
    };
  }

  Widget _buildTransferItem(BuildContext context, StudentTransferRecord record, String na) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final from = record.fromClassName.isEmpty ? na : record.fromClassName;
    final to = record.toClassName.isEmpty ? na : record.toClassName;
    final meta = [
      if (record.effectiveDate != null) Formatters.date(record.effectiveDate),
      if (record.schoolYear.isNotEmpty) '${l10n.rdHealthSchoolYearLabel}: ${record.schoolYear}',
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.swap_horiz_rounded, size: AppSizes.iconSm, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppReadableText(
                l10n.rdHealthTransferArrow(from, to),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
        if (record.reason.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(record.reason, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

/// Tăng trưởng (chiều cao/cân nặng/BMI/tình trạng dinh dưỡng) và sổ tiêm chủng (trạng thái/cơ sở tiêm).
class StudentHealthRecordsSection extends StatelessWidget {
  const StudentHealthRecordsSection({
    super.key,
    required this.detail,
    this.canMutate = false,
    this.mutationLocked = false,
    this.onAddGrowth,
    this.onDeleteGrowth,
    this.onAddVaccination,
    this.onDeleteVaccination,
  });

  final StudentDetail detail;
  final bool canMutate;
  final bool mutationLocked;
  final VoidCallback? onAddGrowth;
  final ValueChanged<GrowthRecord>? onDeleteGrowth;
  final VoidCallback? onAddVaccination;
  final ValueChanged<VaccinationRecord>? onDeleteVaccination;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final growthNewest = detail.growthRecords.reversed.toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeaderWithAction(
          context,
          title: l10n.classroomsGrowthTitle,
          actionLabel: canMutate && onAddGrowth != null ? l10n.rdClsGrowthAddBtn : null,
          actionIcon: Icons.add_chart_rounded,
          onAction: onAddGrowth,
        ),
        if (growthNewest.isEmpty)
          AppCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Text(l10n.classroomsNoGrowth))
        else
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < growthNewest.length && i < 8; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.md),
                  _buildGrowthItem(context, growthNewest[i]),
                ],
              ],
            ),
          ),
        _buildHeaderWithAction(
          context,
          title: l10n.classroomsVaccinationsTitle,
          actionLabel: canMutate && onAddVaccination != null ? l10n.rdClsVaxAddBtn : null,
          actionIcon: Icons.vaccines_outlined,
          onAction: onAddVaccination,
        ),
        if (detail.vaccinations.isEmpty)
          AppCard(padding: const EdgeInsets.all(AppSpacing.sm), child: Text(l10n.classroomsNoVaccinations))
        else
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < detail.vaccinations.length; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.md),
                  _buildVaccinationItem(context, detail.vaccinations[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderWithAction(
    BuildContext context, {
    required String title,
    String? actionLabel,
    required IconData actionIcon,
    VoidCallback? onAction,
  }) {
    if (actionLabel == null || onAction == null) {
      return AppSectionHeader(title: title);
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          AppButton(
            label: actionLabel,
            icon: actionIcon,
            variant: AppButtonVariant.tonal,
            expand: false,
            onPressed: mutationLocked ? null : onAction,
          ),
        ],
      ),
    );
  }

  Widget _buildGrowthItem(BuildContext context, GrowthRecord g) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final periodLabel = g.month.isNotEmpty ? g.month : Formatters.date(g.date);
    final metrics = [
      if (g.weightKg != null) '${g.weightKg!.toStringAsFixed(1)} kg',
      if (g.heightCm != null) '${g.heightCm!.toStringAsFixed(1)} cm',
      if (g.bmi != null) 'BMI ${g.bmi!.toStringAsFixed(1)}',
    ];
    final canDelete = canMutate && onDeleteGrowth != null && (g.id?.isNotEmpty ?? false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.monitor_weight_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(periodLabel, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  if (g.nutritionStatus.isNotEmpty)
                    AppStatusChip(label: g.nutritionStatus, tone: StatusTone.info, dense: true),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(metrics.isEmpty ? l10n.commonNotAvailable : metrics.join(' · '), style: theme.textTheme.bodyMedium),
              if (g.note.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(g.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        if (canDelete)
          IconButton(
            tooltip: l10n.rdClsGrowthDeleteTitle,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: mutationLocked ? null : () => onDeleteGrowth!(g),
            icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
          ),
      ],
    );
  }

  Widget _buildVaccinationItem(BuildContext context, VaccinationRecord v) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusText, statusTone) = _vaxStatusPresentation(l10n, v.status);
    final meta = [
      if (v.doseNumber != null) l10n.healthVaccinationDose(v.doseNumber!),
      if (v.date != null) Formatters.date(v.date),
    ].join(' · ');
    final canDelete = canMutate && onDeleteVaccination != null && (v.id?.isNotEmpty ?? false);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.vaccines_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(v.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  AppStatusChip(label: statusText, tone: statusTone, dense: true),
                ],
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(meta, style: theme.textTheme.bodyMedium),
              ],
              if (v.facility.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.rdHealthVaxFacility(v.facility),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              if (v.note.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(v.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        if (canDelete)
          IconButton(
            tooltip: l10n.rdClsVaxDeleteTitle,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: mutationLocked ? null : () => onDeleteVaccination!(v),
            icon: Icon(Icons.delete_outline_rounded, color: theme.colorScheme.error),
          ),
      ],
    );
  }

  (String, StatusTone) _vaxStatusPresentation(AppLocalizations l10n, String raw) {
    return switch (raw.trim().toLowerCase()) {
      'scheduled' => (l10n.rdHealthVaxStatusScheduled, StatusTone.info),
      'missed' => (l10n.rdHealthVaxStatusMissed, StatusTone.warning),
      _ => (l10n.rdHealthVaxStatusCompleted, StatusTone.success),
    };
  }
}

/// Lịch sử điểm danh 30 ngày gần nhất với xử lý lỗi độc lập.
class StudentAttendanceHistorySection extends StatelessWidget {
  const StudentAttendanceHistorySection({super.key, required this.state, required this.onRetry});

  final StudentDetailState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (state.attendanceStatus) {
      LoadStatus.initial || LoadStatus.loading => const AppSkeleton(itemCount: 2, lines: 2, showAvatar: false),
      LoadStatus.failure when state.attendanceFailure != null => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: AppErrorState(failure: state.attendanceFailure!, compact: true, onRetry: onRetry),
      ),
      LoadStatus.empty => AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Text(l10n.classroomsNoAttendance30d),
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AttendanceTallyGrid(tally: state.attendanceTally),
          const SizedBox(height: AppSpacing.sm),
          for (final record in state.attendanceRecords)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AttendanceRecordTile(record: record),
            ),
        ],
      ),
    };
  }
}
