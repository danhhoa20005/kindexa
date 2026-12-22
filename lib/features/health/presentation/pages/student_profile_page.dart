import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/student_health_bloc.dart';

/// Màn hình hồ sơ học sinh (`/parent/profile`).
class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<StudentHealthBloc>();
        if (selectedId != null) bloc.add(StudentHealthRequested(selectedId));
        return bloc;
      },
      child: const StudentProfileView(),
    );
  }
}

/// Nội dung hồ sơ học sinh (tách riêng để widget test inject MockBloc).
class StudentProfileView extends StatelessWidget {
  const StudentProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId == null,
          listener: (context, _) => context.read<StudentHealthBloc>().add(const StudentHealthCleared()),
        ),
        BlocListener<StudentHealthBloc, StudentHealthState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.healthProfileTitle)),
        body: SafeArea(
          child: Column(
            children: [
              AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                    AppSpacing.xs,
                    AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                    AppSpacing.xs,
                  ),
                  child: const ChildSwitcher(),
                ),
              ),
              Expanded(
                child: ChildScope(
                  onChanged: (child) => context.read<StudentHealthBloc>().add(StudentHealthRequested(child.id)),
                  builder: (context, child) {
                    final studentId = child.id;
                    return BlocBuilder<StudentHealthBloc, StudentHealthState>(
                      builder: (context, state) {
                        final synced = state.studentId == studentId;
                        return AsyncContent(
                          status: synced ? state.status : LoadStatus.loading,
                          failure: synced ? state.failure : null,
                          lastUpdated: synced ? state.lastUpdated : null,
                          onRetry: () => context.read<StudentHealthBloc>().add(StudentHealthRequested(studentId)),
                          onRefresh: () async {
                            final bloc = context.read<StudentHealthBloc>();
                            bloc.add(StudentHealthRefreshed(studentId));
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (context) => AppResponsiveFrame(
                            child: _ProfileBody(
                              detail: state.detail!,
                              transferHistory: state.transferHistory,
                              transferHistoryStatus: state.transferHistoryStatus,
                              transferHistoryFailure: state.transferHistoryFailure,
                              lastUpdated: state.lastUpdated,
                              onRetryTransfer: () =>
                                  context.read<StudentHealthBloc>().add(StudentHealthRefreshed(studentId)),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.detail,
    required this.transferHistory,
    required this.transferHistoryStatus,
    required this.transferHistoryFailure,
    required this.lastUpdated,
    required this.onRetryTransfer,
  });

  final StudentDetail detail;
  final List<StudentTransferRecord> transferHistory;
  final LoadStatus transferHistoryStatus;
  final Failure? transferHistoryFailure;
  final DateTime? lastUpdated;
  final VoidCallback onRetryTransfer;

  static AuthUser? _watchAuthUser(BuildContext context) {
    try {
      return context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final summary = detail.summary;
    final genderText = _genderLabel(context, summary.gender);
    final authUser = _watchAuthUser(context);
    final (statusLabel, statusTone) = _studentEnrollmentStatus(l10n, summary.status);
    final allergySummary = detail.resolvedAllergyItems.isEmpty
        ? l10n.healthAllergiesEmpty
        : detail.resolvedAllergyItems
              .map(
                (e) => PreschoolEnums.formatAllergyDisplay(
                  allergen: e.allergen,
                  severity: e.severity,
                  note: e.note,
                  locale: locale,
                ),
              )
              .where((s) => s.isNotEmpty)
              .join('; ');
    final diseaseSummary = detail.diseaseNote.trim().isEmpty ? l10n.healthConditionsEmpty : detail.diseaseNote.trim();
    final hasEmergencyContact =
        detail.emergencyContactName.trim().isNotEmpty ||
        detail.emergencyContactPhone.trim().isNotEmpty ||
        detail.emergencyContactRelationship.trim().isNotEmpty;

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      children: [
        if (lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: lastUpdated),
          ),
        if (summary.status.trim().isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
        AppSectionHeader(title: l10n.healthInfoSection),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                icon: Icons.badge_outlined,
                label: l10n.healthStudentCode,
                value: summary.studentCode.isEmpty ? l10n.commonNotAvailable : summary.studentCode,
              ),
              InfoRow(icon: Icons.person_outline, label: l10n.healthFullName, value: summary.fullName),
              InfoRow(
                icon: Icons.cake_outlined,
                label: l10n.healthBirthDate,
                value: Formatters.date(summary.birthDate, locale),
              ),
              InfoRow(icon: Icons.wc_outlined, label: l10n.healthGender, value: genderText),
              InfoRow(
                icon: Icons.class_outlined,
                label: l10n.healthClassName,
                value: summary.className.isEmpty ? l10n.commonNotAvailable : summary.className,
              ),
              InfoRow(
                icon: Icons.home_outlined,
                label: l10n.healthAddress,
                value: detail.address.isEmpty ? l10n.commonNotAvailable : detail.address,
              ),
              if (detail.nationality.isNotEmpty)
                InfoRow(icon: Icons.public_outlined, label: l10n.profileReqFieldNationality, value: detail.nationality),
              if (detail.healthInsuranceCode.isNotEmpty)
                _HealthInsuranceRow(label: l10n.profileReqFieldHealthInsuranceCode, code: detail.healthInsuranceCode),
              if (detail.ethnicity.isNotEmpty)
                InfoRow(
                  icon: Icons.diversity_3_outlined,
                  label: l10n.profileReqFieldEthnicity,
                  value: PreschoolEnums.ethnicityLabel(detail.ethnicity, locale),
                ),
              if (detail.birthPlace.isNotEmpty)
                InfoRow(
                  icon: Icons.location_city_outlined,
                  label: l10n.profileReqFieldBirthPlace,
                  value: detail.birthPlace,
                ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.rdHealthSchoolVerifiedSection),
        AppCard(
          child: Column(
            children: [
              if (summary.status.trim().isEmpty)
                InfoRow(icon: Icons.verified_outlined, label: l10n.prinFieldCurrentStatus, value: statusLabel),
              InfoRow(
                icon: Icons.event_available_outlined,
                label: l10n.rdHealthAdmissionDateLabel,
                value: Formatters.date(summary.admissionDate, locale),
              ),
              InfoRow(
                icon: Icons.calendar_month_outlined,
                label: l10n.rdHealthSchoolYearLabel,
                value: detail.schoolYear.trim().isEmpty ? l10n.commonNotAvailable : detail.schoolYear.trim(),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.rdHealthParentContactSection),
        AppCard(
          child: _ParentContactSectionBody(authUser: authUser, parents: detail.parents, locale: locale),
        ),
        AppSectionHeader(title: l10n.rdHealthEmergencyContactSection),
        AppCard(
          child: !hasEmergencyContact
              ? Text(
                  l10n.healthEmergencyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    if (detail.emergencyContactName.trim().isNotEmpty)
                      InfoRow(
                        icon: Icons.contact_emergency_outlined,
                        label: l10n.healthEmergencyName,
                        value: detail.emergencyContactName.trim(),
                      ),
                    if (detail.emergencyContactPhone.trim().isNotEmpty)
                      InfoRow(
                        icon: Icons.phone_outlined,
                        label: l10n.healthEmergencyPhone,
                        value: detail.emergencyContactPhone.trim(),
                      ),
                    if (detail.emergencyContactRelationship.trim().isNotEmpty)
                      InfoRow(
                        icon: Icons.family_restroom_outlined,
                        label: l10n.pickupsOtpRelationship,
                        value: PreschoolEnums.pickerRelationLabel(detail.emergencyContactRelationship.trim(), locale),
                      ),
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.rdHealthSummarySection),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InfoRow(
                icon: Icons.bloodtype_outlined,
                label: l10n.healthBloodTypeLabel,
                value: detail.bloodType.trim().isEmpty ? l10n.healthBloodTypeUnknown : detail.bloodType.trim(),
              ),
              InfoRow(icon: Icons.no_food_outlined, label: l10n.profileReqFieldAllergies, value: allergySummary),
              InfoRow(
                icon: Icons.medical_information_outlined,
                label: l10n.healthConditionsSection,
                value: diseaseSummary,
              ),
              if (detail.notes.trim().isNotEmpty)
                InfoRow(icon: Icons.sticky_note_2_outlined, label: l10n.commonNote, value: detail.notes.trim()),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.rdHealthOpenFullBtn,
                icon: Icons.monitor_heart_outlined,
                variant: AppButtonVariant.tonal,
                onPressed: () => context.push('/parent/health'),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthPickersSection),
        AppCard(
          child: detail.authorizedPickers.isEmpty
              ? Text(
                  l10n.healthPickersEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.authorizedPickers.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      _PickerRow(picker: detail.authorizedPickers[i]),
                    ],
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.rdHealthTransferHistorySection),
        AppCard(
          child: _TransferHistorySectionBody(
            records: transferHistory,
            status: transferHistoryStatus,
            failure: transferHistoryFailure,
            locale: locale,
            onRetry: onRetryTransfer,
          ),
        ),
        if (isAnyTenantModuleEnabled(context, TenantModules.profileRequestsAnyOf)) ...[
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: l10n.healthProfileRequestUpdateButton,
            icon: Icons.edit_note_rounded,
            onPressed: () => context.push(ProfileRequestsPaths.create),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.rdHealthViewProfileRequestsBtn,
            icon: Icons.assignment_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: () => context.push(ProfileRequestsPaths.list),
          ),
        ],
      ],
    );
  }

  static (String, StatusTone) _studentEnrollmentStatus(AppLocalizations l10n, String rawStatus) {
    return switch (rawStatus.trim().toLowerCase()) {
      '' || 'enrolled' => (l10n.prinStudentStatusEnrolled, StatusTone.success),
      'temporarily_absent' => (l10n.prinStudentStatusTempAbsent, StatusTone.warning),
      'pending_admission' => (l10n.prinStudentStatusPending, StatusTone.info),
      'transferred' => (l10n.prinStudentStatusTransferred, StatusTone.neutral),
      'graduated' => (l10n.prinStudentStatusGraduated, StatusTone.primary),
      'withdrawn' => (l10n.prinStudentStatusWithdrawn, StatusTone.danger),
      _ => (l10n.statusUnknown, StatusTone.neutral),
    };
  }

  String _genderLabel(BuildContext context, String raw) {
    final l10n = context.l10n;
    return switch (raw.trim().toLowerCase()) {
      '' => l10n.commonNotAvailable,
      'male' || 'm' || 'nam' => l10n.healthGenderMale,
      'female' || 'f' || 'nữ' || 'nu' => l10n.healthGenderFemale,
      'other' || 'khác' || 'khac' => l10n.healthGenderOther,
      _ => l10n.healthGenderOther,
    };
  }
}

class _ParentContactSectionBody extends StatelessWidget {
  const _ParentContactSectionBody({required this.authUser, required this.parents, required this.locale});

  final AuthUser? authUser;
  final List<StudentParentContact> parents;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final user = authUser;

    if (parents.isNotEmpty) {
      return Column(
        children: [
          for (var i = 0; i < parents.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.md),
            InfoRow(icon: Icons.person_outline, label: l10n.healthFullName, value: parents[i].fullName),
            if (parents[i].relationship.trim().isNotEmpty)
              InfoRow(
                icon: Icons.family_restroom_outlined,
                label: l10n.pickupsOtpRelationship,
                value: PreschoolEnums.pickerRelationLabel(parents[i].relationship.trim(), locale),
              ),
            if (parents[i].phone.trim().isNotEmpty)
              InfoRow(icon: Icons.phone_outlined, label: l10n.settingsPhoneLabel, value: parents[i].phone.trim()),
            if (parents[i].email.trim().isNotEmpty)
              InfoRow(icon: Icons.email_outlined, label: l10n.settingsEmailLabel, value: parents[i].email.trim()),
          ],
        ],
      );
    }

    if (user != null) {
      return Column(
        children: [
          InfoRow(icon: Icons.person_outline, label: l10n.healthFullName, value: user.displayName),
          if (user.phone.trim().isNotEmpty)
            InfoRow(icon: Icons.phone_outlined, label: l10n.settingsPhoneLabel, value: user.phone.trim()),
          if (user.email.trim().isNotEmpty)
            InfoRow(icon: Icons.email_outlined, label: l10n.settingsEmailLabel, value: user.email.trim()),
        ],
      );
    }

    return Text(
      l10n.commonNotAvailable,
      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}

class _TransferHistorySectionBody extends StatelessWidget {
  const _TransferHistorySectionBody({
    required this.records,
    required this.status,
    required this.failure,
    required this.locale,
    required this.onRetry,
  });

  final List<StudentTransferRecord> records;
  final LoadStatus status;
  final Failure? failure;
  final String locale;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    if (records.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < records.length; i++) ...[
            if (i > 0) const Divider(height: AppSpacing.md),
            _TransferRecordRow(record: records[i], locale: locale),
          ],
        ],
      );
    }

    if (status == LoadStatus.failure && failure != null && failure is! ForbiddenFailure) {
      return AppErrorState(failure: failure!, compact: true, onRetry: onRetry);
    }

    return Text(
      l10n.rdHealthTransferHistoryEmpty,
      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
  }
}

class _TransferRecordRow extends StatelessWidget {
  const _TransferRecordRow({required this.record, required this.locale});

  final StudentTransferRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final fromClass = record.fromClassName.isEmpty ? l10n.commonNotAvailable : record.fromClassName;
    final toClass = record.toClassName.isEmpty ? l10n.commonNotAvailable : record.toClassName;
    final meta = [
      if (record.effectiveDate != null) Formatters.date(record.effectiveDate, locale),
      if (record.schoolYear.isNotEmpty) record.schoolYear,
    ].join(' · ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.swap_horiz_rounded, size: AppSizes.iconSm, color: theme.colorScheme.primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.rdHealthTransferArrow(fromClass, toClass), style: theme.textTheme.titleSmall),
              if (meta.isNotEmpty)
                Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (record.reason.isNotEmpty) Text(record.reason, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.picker});

  final AuthorizedPicker picker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final details = [
      if (picker.relationship.isNotEmpty) PreschoolEnums.pickerRelationLabel(picker.relationship, locale),
      if (picker.phone.isNotEmpty) picker.phone,
    ].join(' · ');
    final vehicle = [
      if (picker.vehicleType.isNotEmpty) PreschoolEnums.vehicleTypeLabel(picker.vehicleType, locale),
      if (picker.vehiclePlate.isNotEmpty) picker.vehiclePlate,
    ].join(' · ');
    return Row(
      children: [
        AppAvatar(name: picker.fullName, photoUrl: picker.photoUrl, size: AppSizes.avatarSm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(picker.fullName, style: theme.textTheme.titleSmall),
              if (details.isNotEmpty)
                Text(details, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (vehicle.isNotEmpty)
                Text(vehicle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _HealthInsuranceRow extends StatefulWidget {
  const _HealthInsuranceRow({required this.label, required this.code});

  final String label;
  final String code;

  @override
  State<_HealthInsuranceRow> createState() => _HealthInsuranceRowState();
}

class _HealthInsuranceRowState extends State<_HealthInsuranceRow> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(Icons.health_and_safety_outlined, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.label,
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                Text(
                  PrivacyMask.code(widget.code, revealed: _revealed, emptyText: l10n.commonNotAvailable),
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          PrivacyRevealButton(
            revealed: _revealed,
            onToggle: () => setState(() => _revealed = !_revealed),
            onAutoHide: () => setState(() => _revealed = false),
            showLabel: l10n.privacyShowSensitive,
            hideLabel: l10n.privacyHideSensitive,
            compact: true,
          ),
        ],
      ),
    );
  }
}
