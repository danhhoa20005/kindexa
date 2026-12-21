import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/care_note_severity.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/care_entities.dart';

/// Quy đổi mã lỗi validate cục bộ của sổ chăm sóc sang thông điệp bản địa hóa.
String careFailureMessage(AppLocalizations l10n, Failure failure) {
  if (failure is ValidationFailure) {
    return switch (failure.code) {
      'CARE_EMPTY' => l10n.dailyCareErrorEmpty,
      'CARE_TOO_LONG' => l10n.dailyCareErrorTooLong,
      'CARE_FUTURE_DATE' => l10n.dailyCareErrorFuture,
      _ => failureMessage(l10n, failure),
    };
  }
  return failureMessage(l10n, failure);
}

/// Nhãn và icon chuẩn cho 4 mục nội dung chăm sóc (không chỉ dựa vào màu).
(IconData, String) careFieldMeta(AppLocalizations l10n, CareField field) => switch (field) {
  CareField.activities => (Icons.palette_outlined, l10n.dailyCareActivities),
  CareField.meals => (Icons.restaurant_outlined, l10n.dailyCareMeals),
  CareField.sleep => (Icons.bedtime_outlined, l10n.dailyCareSleep),
  CareField.health => (Icons.favorite_outline, l10n.dailyCareHealth),
};

/// Đường dẫn SVG đồng bộ họ icon chăm sóc Kindexa cho từng mục Sổ chăm sóc.
String careFieldSvgAsset(CareField field) => switch (field) {
  CareField.activities => AppAssets.careActivity,
  CareField.meals => AppAssets.careMeal,
  CareField.sleep => AppAssets.careSleep,
  CareField.health => AppAssets.careHealth,
};

/// Cặp màu hoạt động chuẩn Kindexa cho từng mục Sổ chăm sóc.
ActivityTone careFieldActivityTone(BuildContext context, CareField field) {
  final act = context.activityColors;
  return switch (field) {
    CareField.activities => act.learning,
    CareField.meals => act.meal,
    CareField.sleep => act.sleep,
    CareField.health => act.care,
  };
}

/// Thẻ hiển thị 4 mục nội dung chăm sóc (Hoạt động / Ăn uống / Giấc ngủ / Sức khỏe).
///
/// NOTE: Không hiển thị ảnh/media vì mobile chưa có luồng ảnh sổ chăm sóc.
class CareContentCard extends StatelessWidget {
  const CareContentCard({
    super.key,
    required this.title,
    required this.content,
    required this.tone,
    required this.headerIcon,
    this.subtitle,
    this.recordedByName = '',
    this.sentAt,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final CareContent content;
  final StatusTone tone;
  final IconData headerIcon;
  final String recordedByName;
  final DateTime? sentAt;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final metaParts = <String>[
      if (recordedByName.trim().isNotEmpty) l10n.dailyCareRecordedBy(recordedByName.trim()),
      if (sentAt != null) l10n.dailyCareSentAt(Formatters.time(sentAt)),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppStatusChip(label: title, tone: tone, icon: headerIcon, dense: true),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppReadableText(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final field in CareField.values) _CareFieldRow(field: field, value: content.valueOf(field)),
          if (footer != null) ...[const SizedBox(height: AppSpacing.sm), footer!],
          if (metaParts.isNotEmpty) ...[
            const Divider(height: AppSpacing.lg),
            Text(
              metaParts.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _CareFieldRow extends StatelessWidget {
  const _CareFieldRow({required this.field, required this.value});

  final CareField field;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final (icon, label) = careFieldMeta(l10n, field);
    final tone = switch (field) {
      CareField.activities => act.learning,
      CareField.meals => act.meal,
      CareField.sleep => act.sleep,
      CareField.health => act.care,
    };
    final trimmed = value.trim();
    final isEmpty = trimmed.isEmpty;
    return Semantics(
      label: '$label: ${isEmpty ? l10n.dailyCareNotRecorded : trimmed}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(12)),
              child: context.showMascots
                  ? AppSvg(asset: careFieldSvgAsset(field), size: AppSizes.iconSm + 4, fallbackIcon: icon)
                  : Icon(icon, size: 20, color: tone.foreground),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelLarge?.copyWith(color: tone.foreground)),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    isEmpty ? l10n.dailyCareNotRecorded : trimmed,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isEmpty ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
                      fontStyle: isEmpty ? FontStyle.italic : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Khung nổi bật hiển thị lưu ý riêng cho đúng bé của phụ huynh.
class CarePrivateNoteBox extends StatelessWidget {
  const CarePrivateNoteBox({super.key, required this.note});

  final StudentCareNote note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final parsed = ParsedCareNote.parse(note.note);
    final isSevere = parsed.severity == CareNoteSeverity.severe;
    final isMedium = parsed.severity == CareNoteSeverity.medium;
    final bg = isSevere ? semantic.dangerContainer : semantic.warningContainer;
    final fg = isSevere ? semantic.danger : semantic.warning;
    final icon = isSevere ? Icons.warning_amber_rounded : Icons.sticky_note_2_outlined;
    final cleanText = parsed.displayBody.isEmpty ? note.note.trim() : parsed.displayBody;

    return Semantics(
      label: '${l10n.dailyCarePrivateNote}: $cleanText',
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.input,
          border: Border.all(color: fg.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: AppSizes.iconSm, color: fg),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(l10n.dailyCarePrivateNote, style: theme.textTheme.labelLarge?.copyWith(color: fg)),
                ),
                if (isSevere || isMedium)
                  AppStatusChip(
                    label: isSevere ? l10n.dailyCareNoteSeveritySevere : l10n.dailyCareNoteSeverityMedium,
                    tone: isSevere ? StatusTone.danger : StatusTone.warning,
                    dense: true,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(cleanText, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
