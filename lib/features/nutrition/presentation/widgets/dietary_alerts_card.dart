import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Thẻ cảnh báo dị ứng & chế độ y tế của lớp (chỉ hiển thị cho giáo viên).
class DietaryAlertsCard extends StatelessWidget {
  const DietaryAlertsCard({super.key, this.alerts, this.failure, this.onRetry});

  final ClassroomDietaryAlerts? alerts;
  final Failure? failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    if (failure != null && alerts == null) {
      return AppCard(
        child: AppErrorState(failure: failure!, onRetry: onRetry, compact: true),
      );
    }
    if (alerts == null) return const SizedBox.shrink();
    final data = alerts!;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (failure != null) ...[
            LucianInlineAlert(
              tone: LucianAlertTone.danger,
              icon: Icons.sync_problem_rounded,
              title: l10n.nutritionAlertsRefreshErrorTitle,
              message: l10n.nutritionAlertsRefreshErrorMessage(failureMessage(l10n, failure!)),
              action: onRetry != null
                  ? TextButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l10n.commonRetry),
                    )
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppCardHeader(
            title: Row(
              children: [
                Icon(
                  data.count > 0 ? Icons.warning_amber_rounded : Icons.verified_user_outlined,
                  color: data.count > 0 ? theme.colorScheme.error : theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    data.classroomName.isEmpty
                        ? l10n.nutritionDietaryAlertsTitle
                        : '${l10n.nutritionDietaryAlertsTitle} · ${data.classroomName}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            trailing: AppStatusChip(
              label: l10n.nutritionDietaryAlertsCount(data.count),
              tone: data.count > 0 ? StatusTone.warning : StatusTone.success,
              dense: true,
            ),
          ),
          if (data.blockedAllergens.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.nutritionBlockedAllergens,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final allergen in data.blockedAllergens)
                  AppStatusChip(
                    label: PreschoolEnums.allergenLabel(allergen, locale),
                    tone: StatusTone.danger,
                    icon: Icons.no_food_outlined,
                    dense: true,
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (data.alerts.isEmpty)
            Text(
              l10n.nutritionDietaryAlertsNone,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else
            Column(
              children: [
                for (var i = 0; i < data.alerts.length; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.sm),
                  _StudentAlertRow(alert: data.alerts[i]),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _StudentAlertRow extends StatelessWidget {
  const _StudentAlertRow({required this.alert});

  final StudentDietaryAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(alert.studentName, style: theme.textTheme.titleSmall)),
            if (alert.medicalReviewRequired)
              AppStatusChip(
                label: l10n.nutritionMedicalReviewBadge,
                tone: StatusTone.info,
                icon: Icons.medical_information_outlined,
                dense: true,
              ),
          ],
        ),
        if (alert.allergies.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final item in alert.allergies)
                AppStatusChip(
                  label: _allergyLabel(context, item),
                  tone: item.isHighDanger ? StatusTone.danger : StatusTone.warning,
                  dense: true,
                ),
            ],
          ),
        ],
        if (alert.medicalNote.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            alert.medicalNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }

  static String _allergyLabel(BuildContext context, StudentAllergyItem item) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final severity = switch (item.severity) {
      'mild' => l10n.nutritionSeverityMild,
      'severe' => l10n.nutritionSeveritySevere,
      'anaphylaxis' => l10n.nutritionSeverityAnaphylaxis,
      _ => l10n.nutritionSeverityModerate,
    };
    final base = '${PreschoolEnums.allergenLabel(item.allergen, locale)} ($severity)';
    return item.note.isEmpty ? base : '$base — ${item.note}';
  }
}
