import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../domain/entities/care_entities.dart';
import 'care_allergy_callout.dart';
import 'care_content_card.dart';
import 'care_quick_preset_sheet.dart';
import 'care_sent_banner.dart';

/// Ngưỡng ký tự bắt đầu hiện bộ đếm `850/1000` để không gây nhiễu thị giác khi cô giáo mới gõ vài câu.
const int _kCareCounterVisibleThreshold = 850;

/// Gợi ý nhập liệu tương ứng từng mục chăm sóc mầm non (chỉ là placeholder mờ, không bao giờ tự điền sẵn).
String careFieldPlaceholder(AppLocalizations l10n, CareField field) => switch (field) {
  CareField.activities => l10n.dailyCareActivitiesHint,
  CareField.meals => l10n.dailyCareMealsHint,
  CareField.sleep => l10n.dailyCareSleepHint,
  CareField.health => l10n.dailyCareHealthHint,
};

/// Thanh trạng thái & tiến độ 4 mục sổ chăm sóc lớp gọn trên 1 thẻ tổng quan:
/// hiển thị rõ trạng thái Chưa gửi / Đã gửi / Bản nháp chưa gửi + thanh tiến độ 4 sắc màu hoạt động + nút Hoàn tác.
class TeacherCareStatusHeader extends StatelessWidget {
  const TeacherCareStatusHeader({
    super.key,
    required this.content,
    required this.notesCount,
    required this.isDirty,
    required this.submitting,
    required this.existingReport,
    required this.onDiscard,
    this.lastUpdated,
  });

  final CareContent content;
  final int notesCount;
  final bool isDirty;
  final bool submitting;
  final ClassCareReport? existingReport;
  final VoidCallback onDiscard;
  final DateTime? lastUpdated;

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
    final (bg, fg) = AppStatusChip.toneColors(context, tone);

    return AppCard(
      borderColor: isDirty ? context.semantic.warning.withValues(alpha: 0.45) : null,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: fg),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(statusTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    if (lastUpdated != null) LastUpdatedLabel(time: lastUpdated),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              for (var i = 0; i < CareField.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: AppDurations.fast,
                    height: 6,
                    decoration: BoxDecoration(
                      color: content.valueOf(CareField.values[i]).trim().isNotEmpty
                          ? careFieldActivityTone(context, CareField.values[i]).foreground
                          : theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(
                label: l10n.dailyCareTeacherProgressSummary(filled, notesCount),
                tone: filled == CareField.values.length ? StatusTone.success : tone,
                dense: true,
              ),
              if (isDirty)
                TextButton.icon(
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs)),
                  onPressed: submitting ? null : onDiscard,
                  icon: const Icon(Icons.undo_rounded, size: 16),
                  label: Text(l10n.dailyCareDiscardChanges),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Khối 4 mục nhập nội dung chung (Hoạt động, Ăn uống + an toàn dị ứng, Giấc ngủ + chọn giờ ngủ, Sức khỏe)
/// thiết kế theo thẻ màu hoạt động Kindexa giúp giáo viên mầm non lướt và nhập nhanh bằng một tay.
class TeacherCareFieldsSection extends StatelessWidget {
  const TeacherCareFieldsSection({
    super.key,
    required this.controllers,
    required this.submitting,
    required this.dietaryAlerts,
    required this.dietaryAlertsFailure,
    this.unverifiedAllergySource = false,
    this.studentNamesById = const {},
    required this.onRetryAlerts,
    required this.onFieldChanged,
    required this.onPickSleepTime,
  });

  final Map<CareField, TextEditingController> controllers;
  final bool submitting;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;
  final bool unverifiedAllergySource;
  final Map<String, String> studentNamesById;
  final VoidCallback onRetryAlerts;
  final void Function(CareField field, String value) onFieldChanged;
  final VoidCallback onPickSleepTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final showMealCallout = dietaryAlerts != null || dietaryAlertsFailure != null || unverifiedAllergySource;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.dailyCareCommonSection,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final field in CareField.values) ...[
          CareFieldComposerCard(
            field: field,
            controller: controllers[field]!,
            enabled: !submitting,
            onChanged: (v) => onFieldChanged(field, v),
            headerTrailing: Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton.icon(
                  key: ValueKey<String>('care.field.quickPreset.${field.name}'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  icon: Icon(Icons.auto_awesome_outlined, size: 16, color: theme.colorScheme.primary),
                  label: Text(l10n.dailyCareQuickPresetBtn),
                  onPressed: submitting ? null : () => _pickQuickPreset(context, field),
                ),
                if (field == CareField.sleep)
                  ActionChip(
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    avatar: Icon(Icons.schedule_rounded, size: 18, color: theme.colorScheme.primary),
                    label: Text(l10n.dailyCareSleepPickAction),
                    onPressed: submitting ? null : onPickSleepTime,
                  ),
              ],
            ),
            topNotice: field == CareField.meals && showMealCallout
                ? CareAllergyCallout(
                    alerts: dietaryAlerts,
                    failure: dietaryAlertsFailure,
                    unverifiedSource: unverifiedAllergySource,
                    studentNamesById: studentNamesById,
                    onRetry: onRetryAlerts,
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ],
    );
  }

  Future<void> _pickQuickPreset(BuildContext context, CareField field) async {
    final picked = await showCareQuickPresetSheet(context, field: field);
    if (picked == null || !context.mounted) return;
    final ctrl = controllers[field]!;
    final current = ctrl.text.trim();
    final next = current.isEmpty ? picked : '$current\n$picked';
    if (next.length > kCareFieldMaxLength) return;
    ctrl.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    onFieldChanged(field, next);
  }
}

/// Thẻ soạn thảo một mục chăm sóc (dùng thống nhất cho cả Sổ chăm sóc lớp và Nhật ký riêng từng bé).
class CareFieldComposerCard extends StatefulWidget {
  const CareFieldComposerCard({
    super.key,
    required this.field,
    required this.controller,
    required this.enabled,
    this.onChanged,
    this.headerTrailing,
    this.topNotice,
    this.minLines = 2,
    this.maxLines = 4,
  });

  final CareField field;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final Widget? headerTrailing;
  final Widget? topNotice;
  final int minLines;
  final int maxLines;

  @override
  State<CareFieldComposerCard> createState() => _CareFieldComposerCardState();
}

class _CareFieldComposerCardState extends State<CareFieldComposerCard> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (!mounted || _focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (icon, label) = careFieldMeta(l10n, widget.field);
    final tone = careFieldActivityTone(context, widget.field);
    final hint = careFieldPlaceholder(l10n, widget.field);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, value, _) {
        final hasText = value.text.trim().isNotEmpty;
        final showCounter = value.text.length >= _kCareCounterVisibleThreshold;
        final borderColor = _focused
            ? tone.foreground
            : (hasText ? tone.foreground.withValues(alpha: 0.35) : theme.colorScheme.outlineVariant);

        return AppCard(
          borderColor: borderColor,
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: tone.container, borderRadius: BorderRadius.circular(10)),
                        child: Icon(icon, size: 19, color: tone.foreground),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Flexible(
                        child: Text(
                          label,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: tone.foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (hasText) ...[
                        const SizedBox(width: 6),
                        Tooltip(
                          message: l10n.dailyCareRecordedBadge,
                          child: Icon(Icons.check_circle_rounded, size: 17, color: context.semantic.success),
                        ),
                      ],
                    ],
                  ),
                  if (widget.headerTrailing != null) widget.headerTrailing!,
                ],
              ),
              if (widget.topNotice != null) ...[const SizedBox(height: AppSpacing.xs), widget.topNotice!],
              const SizedBox(height: AppSpacing.xs),
              Semantics(
                label: label,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  minLines: widget.minLines,
                  maxLines: widget.maxLines,
                  maxLength: kCareFieldMaxLength,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  textAlignVertical: TextAlignVertical.top,
                  onChanged: widget.onChanged,
                  decoration: InputDecoration(
                    hintText: hint,
                    hintMaxLines: 2,
                    isDense: true,
                    filled: true,
                    fillColor: theme.brightness == Brightness.dark
                        ? AppPalette.darkSurfaceSubtle
                        : AppPalette.surfaceSubtle.withValues(alpha: 0.72),
                    contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                    counterText: showCounter ? null : '',
                    border: OutlineInputBorder(
                      borderRadius: AppRadius.input,
                      borderSide: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.65)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadius.input,
                      borderSide: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.65)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadius.input,
                      borderSide: BorderSide(color: tone.foreground, width: 1.6),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
