import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../students/domain/entities/student.dart';

/// Dòng hiển thị một dị nguyên kèm huy hiệu mức độ (`mild` | `moderate` | `severe`).
///
/// SAFETY: Mức độ dị ứng luôn hiển thị đồng thời màu sắc, biểu tượng và nhãn
/// chữ theo locale để phụ huynh nhận diện nhanh dị ứng nặng.
class AllergySeverityRow extends StatelessWidget {
  const AllergySeverityRow({super.key, required this.item});

  final StudentAllergyItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (label, tone, icon) = switch (normalizeAllergySeverity(item.severity)) {
      'anaphylaxis' => (l10n.nutritionSeverityAnaphylaxis, StatusTone.danger, Icons.report_rounded),
      'severe' => (l10n.nutritionSeveritySevere, StatusTone.danger, Icons.error_outline_rounded),
      'mild' => (l10n.nutritionSeverityMild, StatusTone.info, Icons.info_outline_rounded),
      _ => (l10n.nutritionSeverityModerate, StatusTone.warning, Icons.warning_amber_rounded),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                PreschoolEnums.allergenLabel(item.allergen, Localizations.localeOf(context).languageCode),
                style: theme.textTheme.titleSmall,
              ),
              if (item.note.isNotEmpty)
                Text(item.note, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        AppStatusChip(label: label, tone: tone, icon: icon, dense: true),
      ],
    );
  }
}

/// Dòng hiển thị một mũi tiêm chủng, định dạng số mũi, trạng thái và cơ sở tiêm theo locale hiện hành.
class VaccinationRecordRow extends StatelessWidget {
  const VaccinationRecordRow({super.key, required this.record, required this.locale});

  final VaccinationRecord record;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final title = record.doseNumber == null
        ? record.name
        : '${record.name} (${l10n.healthVaccinationDose(record.doseNumber!)})';
    final (statusLabel, statusTone, statusIcon) = switch (record.status.trim().toLowerCase()) {
      'scheduled' => (l10n.rdHealthVaxStatusScheduled, StatusTone.info, Icons.event_available_outlined),
      'missed' => (l10n.rdHealthVaxStatusMissed, StatusTone.warning, Icons.event_busy_outlined),
      _ => (l10n.rdHealthVaxStatusCompleted, StatusTone.success, Icons.check_circle_outline),
    };
    final facility = record.facility.trim();

    return AppCardHeader(
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.vaccines_outlined, size: AppSizes.iconSm, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall),
                if (record.date != null)
                  Text(
                    Formatters.date(record.date, locale),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                if (facility.isNotEmpty)
                  Text(
                    l10n.rdHealthVaxFacility(facility),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                if (record.note.isNotEmpty) Text(record.note, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
      trailing: AppStatusChip(label: statusLabel, tone: statusTone, icon: statusIcon, dense: true),
    );
  }
}

typedef VaccinationRow = VaccinationRecordRow;
