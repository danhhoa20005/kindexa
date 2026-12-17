import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../domain/entities/care_entities.dart';
import 'care_allergy_callout.dart';
import 'care_content_card.dart';
import 'care_quick_chips.dart';

/// Thanh trạng thái & tiến độ 4 mục sổ chăm sóc lớp rút gọn trên 1 thẻ đơn cho di động:
/// hiển thị rõ trạng thái Chưa gửi / Đã gửi / Chưa lưu + nút Hoàn tác mà không đẩy ô nhập xuống sâu.
class TeacherCareStatusHeader extends StatelessWidget {
  const TeacherCareStatusHeader({
    super.key,
    required this.content,
    required this.notesCount,
    required this.isDirty,
    required this.submitting,
    required this.existingReport,
    required this.onDiscard,
  });

  final CareContent content;
  final int notesCount;
  final bool isDirty;
  final bool submitting;
  final ClassCareReport? existingReport;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final filled = CareField.values.where((f) => content.valueOf(f).trim().isNotEmpty).length;
    final existing = existingReport;
    final statusTitle = isDirty
        ? l10n.dailyCareUnsaved
        : existing != null
        ? formatCareSentBanner(l10n, sentAt: existing.sentAt, recordedByName: existing.recordedByName)
        : l10n.dailyCareNotSentYet;
    final tone = isDirty ? StatusTone.warning : (existing != null ? StatusTone.success : StatusTone.info);
    final icon = isDirty
        ? Icons.edit_note_rounded
        : (existing != null ? Icons.check_circle_outline_rounded : Icons.pending_outlined);
    final (_, fg) = AppStatusChip.toneColors(context, tone);

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(statusTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: AppStatusChip(
                  label: l10n.dailyCareTeacherProgressSummary(filled, notesCount),
                  tone: filled == CareField.values.length ? StatusTone.success : tone,
                  dense: true,
                ),
              ),
            ],
          ),
          if (isDirty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: submitting ? null : onDiscard,
                icon: const Icon(Icons.undo_rounded, size: 16),
                label: Text(l10n.dailyCareDiscardChanges),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Khối 4 mục nhập nội dung chung (Hoạt động, Bữa ăn + cảnh báo dị ứng, Giấc ngủ + chọn giờ ngủ, Sức khỏe)
/// dùng ô nhập tự co giãn (`minLines: 1, maxLines: 3`) giúp giáo viên nhập nhanh trên 1 màn hình điện thoại.
class TeacherCareFieldsSection extends StatelessWidget {
  const TeacherCareFieldsSection({
    super.key,
    required this.controllers,
    required this.submitting,
    required this.dietaryAlerts,
    required this.dietaryAlertsFailure,
    this.unverifiedAllergySource = false,
    required this.onRetryAlerts,
    required this.onFieldChanged,
    required this.onPickSleepTime,
  });

  final Map<CareField, TextEditingController> controllers;
  final bool submitting;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final bool unverifiedAllergySource;
  final VoidCallback onRetryAlerts;
  final void Function(CareField field, String value) onFieldChanged;
  final VoidCallback onPickSleepTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.dailyCareCommonSection, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.xs),
        for (final f in CareField.values) ...[
          if (f == CareField.meals &&
              (dietaryAlerts != null || dietaryAlertsFailure != null || unverifiedAllergySource)) ...[
            CareAllergyCallout(
              alerts: dietaryAlerts,
              failure: dietaryAlertsFailure,
              unverifiedSource: unverifiedAllergySource,
              onRetry: onRetryAlerts,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (f == CareField.sleep)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Align(
                alignment: Alignment.centerRight,
                child: ActionChip(
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  avatar: Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.primary),
                  label: Text(l10n.dailyCareSleepPickAction),
                  onPressed: submitting ? null : onPickSleepTime,
                ),
              ),
            ),
          if (controllers[f] != null)
            CareQuickChips(
              field: f,
              scope: CareQuickScope.classroom,
              controller: controllers[f]!,
              enabled: !submitting,
              onChanged: (v) => onFieldChanged(f, v),
            ),
          AppTextField(
            label: careFieldMeta(l10n, f).$2,
            hint: l10n.dailyCareFieldHint,
            controller: controllers[f],
            prefixIcon: careFieldMeta(l10n, f).$1,
            minLines: 1,
            maxLines: 3,
            maxLength: kCareFieldMaxLength,
            enabled: !submitting,
            onChanged: (v) => onFieldChanged(f, v),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }
}
