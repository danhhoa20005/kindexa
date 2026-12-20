import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/hn_motion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../daily_care/domain/entities/care_entities.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../bloc/student_health_bloc.dart';
import '../widgets/growth_chart_card.dart';
import '../widgets/health_record_rows.dart';

/// Màn hình sức khỏe của bé (`/parent/health`, `P-08`).
///
/// SECURITY: Dữ liệu chỉ tồn tại trong bộ nhớ; không hiển thị chẩn đoán tự động.
class StudentHealthPage extends StatelessWidget {
  const StudentHealthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<StudentHealthBloc>();
        if (selectedId != null) bloc.add(StudentHealthRequested(selectedId));
        return bloc;
      },
      child: const StudentHealthView(),
    );
  }
}

/// Nội dung màn hình sức khỏe (tách riêng để thuận tiện widget test).
class StudentHealthView extends StatelessWidget {
  const StudentHealthView({super.key});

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
        appBar: AppBar(title: Text(l10n.healthTitle)),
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
                    return BlocBuilder<StudentHealthBloc, StudentHealthState>(
                      builder: (context, state) {
                        final synced = state.studentId == child.id;
                        return AsyncContent(
                          status: synced ? state.status : LoadStatus.loading,
                          failure: synced ? state.failure : null,
                          lastUpdated: synced ? state.lastUpdated : null,
                          onRetry: () => context.read<StudentHealthBloc>().add(StudentHealthRequested(child.id)),
                          onRefresh: () async {
                            final bloc = context.read<StudentHealthBloc>();
                            bloc.add(StudentHealthRefreshed(child.id));
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (context) => AppResponsiveFrame(
                            child: _HealthBody(
                              detail: state.detail!,
                              todayHealthReport: state.todayHealthReport,
                              todayHealthStatus: state.todayHealthStatus,
                              todayHealthFailure: state.todayHealthFailure,
                              lastUpdated: state.lastUpdated,
                              onRetryTodayHealth: () =>
                                  context.read<StudentHealthBloc>().add(StudentHealthRefreshed(child.id)),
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

class _HealthBody extends StatelessWidget {
  const _HealthBody({
    required this.detail,
    required this.todayHealthReport,
    required this.todayHealthStatus,
    required this.todayHealthFailure,
    required this.lastUpdated,
    required this.onRetryTodayHealth,
  });

  final StudentDetail detail;
  final StudentDailyReport? todayHealthReport;
  final LoadStatus todayHealthStatus;
  final Failure? todayHealthFailure;
  final DateTime? lastUpdated;
  final VoidCallback onRetryTodayHealth;

  static final RegExp _validYearMonthRe = RegExp(r'^(\d{4})-(0[1-9]|1[0-2])$');

  static String? _resolveGrowthMeasuredLabel(GrowthRecord? latest, String locale) {
    if (latest == null) return null;
    final trimmedMonth = latest.month.trim();
    if (_validYearMonthRe.hasMatch(trimmedMonth) && SchoolTime.parseDateKey('$trimmedMonth-01') != null) {
      return Formatters.period(trimmedMonth);
    }
    if (latest.date != null) return Formatters.date(latest.date, locale);
    return trimmedMonth.isNotEmpty ? Formatters.period(trimmedMonth) : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final showTodayHealth = isTenantModuleEnabled(context, TenantModules.dailyCare);
    final canRequestProfileUpdate = isAnyTenantModuleEnabled(context, TenantModules.profileRequestsAnyOf);

    final latest = detail.growthRecords.isEmpty ? null : detail.growthRecords.last;
    final heightText = latest?.heightCm != null ? l10n.healthCmValue(latest!.heightCm!.toStringAsFixed(1)) : '—';
    final weightText = latest?.weightKg != null ? l10n.healthKgValue(latest!.weightKg!.toStringAsFixed(1)) : '—';
    final latestMeasuredLabel = _resolveGrowthMeasuredLabel(latest, locale);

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
        if (showTodayHealth) ...[
          AppSectionHeader(title: l10n.ptUpHealthTodaySectionTitle, topPadding: 0),
          _TodayHealthSectionCard(
            report: todayHealthReport,
            status: todayHealthStatus,
            failure: todayHealthFailure,
            locale: locale,
            onRetry: onRetryTodayHealth,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        HnStaggerReveal(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HnCardGrid(
                columns: 2,
                compactColumns: 1,
                compactWidth: 340,
                compactTextScale: 1.35,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  StatTile(
                    labelAboveValue: true,
                    label: l10n.healthHeightLabel,
                    value: heightText,
                    icon: Icons.height_rounded,
                    tone: StatusTone.primary,
                  ),
                  StatTile(
                    labelAboveValue: true,
                    label: l10n.healthWeightLabel,
                    value: weightText,
                    icon: Icons.monitor_weight_outlined,
                    tone: StatusTone.info,
                  ),
                ],
              ),
              if (latestMeasuredLabel != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        l10n.healthLatestMeasuredDate(latestMeasuredLabel),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthGrowthSection),
        HnStaggerReveal(index: 1, child: GrowthChartCard(records: detail.growthRecords)),
        AppSectionHeader(title: l10n.healthAllergiesSection),
        AppCard(
          child: detail.resolvedAllergyItems.isEmpty
              ? Text(
                  l10n.healthAllergiesEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.resolvedAllergyItems.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      AllergySeverityRow(item: detail.resolvedAllergyItems[i]),
                    ],
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.healthConditionsSection),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InfoRow(
                icon: Icons.bloodtype_outlined,
                label: l10n.healthBloodTypeLabel,
                value: detail.bloodType.isEmpty ? l10n.healthBloodTypeUnknown : detail.bloodType,
              ),
              const Divider(height: AppSpacing.md),
              Text(
                detail.diseaseNote.isEmpty ? l10n.healthConditionsEmpty : detail.diseaseNote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: detail.diseaseNote.isEmpty ? theme.colorScheme.onSurfaceVariant : null,
                ),
              ),
            ],
          ),
        ),
        AppSectionHeader(title: l10n.healthVaccinationsSection),
        AppCard(
          child: detail.vaccinations.isEmpty
              ? Text(
                  l10n.healthVaccinationsEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    for (var i = 0; i < detail.vaccinations.length; i++) ...[
                      if (i > 0) const Divider(height: AppSpacing.md),
                      VaccinationRecordRow(record: detail.vaccinations[i], locale: locale),
                    ],
                  ],
                ),
        ),
        AppSectionHeader(title: l10n.healthEmergencySection),
        AppCard(
          child: detail.emergencyContactName.isEmpty && detail.emergencyContactPhone.isEmpty
              ? Text(
                  l10n.healthEmergencyEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              : Column(
                  children: [
                    if (detail.emergencyContactName.isNotEmpty)
                      InfoRow(
                        icon: Icons.contact_emergency_outlined,
                        label: l10n.healthEmergencyName,
                        value: detail.emergencyContactName,
                      ),
                    if (detail.emergencyContactPhone.isNotEmpty)
                      InfoRow(
                        icon: Icons.phone_outlined,
                        label: l10n.healthEmergencyPhone,
                        value: detail.emergencyContactPhone,
                      ),
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.healthRecordDisclaimer,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        if (canRequestProfileUpdate) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.healthRequestUpdateButton,
            icon: Icons.edit_note_rounded,
            onPressed: () => context.push(ProfileRequestsPaths.create),
          ),
        ],
      ],
    );
  }
}

class _TodayHealthSectionCard extends StatelessWidget {
  const _TodayHealthSectionCard({
    required this.report,
    required this.status,
    required this.failure,
    required this.locale,
    required this.onRetry,
  });

  final StudentDailyReport? report;
  final LoadStatus status;
  final Failure? failure;
  final String locale;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;

    if (status == LoadStatus.loading) {
      return const AppCard(child: AppSkeleton(lines: 2, showAvatar: false, itemCount: 1));
    }

    final healthText = report?.content.health.trim() ?? '';
    final hasRecordedNote = healthText.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (failure != null) ...[
          LucianInlineAlert(
            title: l10n.ptUpHealthTodayLoadError,
            message: hasRecordedNote ? l10n.ptUpSectionRefreshFailed : failureMessage(l10n, failure!),
            tone: hasRecordedNote ? LucianAlertTone.warning : LucianAlertTone.danger,
            action: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: Text(l10n.commonRetry),
            ),
          ),
          if (hasRecordedNote) const SizedBox(height: AppSpacing.xs),
        ],
        if (hasRecordedNote)
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: act.care.container, borderRadius: BorderRadius.circular(11)),
                  child: Icon(Icons.health_and_safety_rounded, size: 20, color: act.care.foreground),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(healthText, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      if (report!.recordedByName.trim().isNotEmpty || report!.sentAt != null) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          [
                            if (report!.recordedByName.trim().isNotEmpty)
                              l10n.dailyCareRecordedBy(report!.recordedByName.trim()),
                            if (report!.sentAt != null) l10n.dailyCareSentAt(Formatters.time(report!.sentAt, locale)),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          )
        else if (failure == null)
          AppCard(
            child: Text(
              l10n.ptUpHealthTodayEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
