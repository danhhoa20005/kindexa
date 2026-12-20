import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/care_entities.dart';
import 'care_allergy_callout.dart';
import 'care_content_card.dart';

/// Mở bottom sheet xem lại sổ lớp trước khi xác nhận gửi tới phụ huynh.
///
/// Trả `true` chỉ khi giáo viên đã xem lại VÀ xác nhận hộp thoại gửi.
Future<bool> showCarePreviewSheet(
  BuildContext context, {
  required String className,
  required CareReportDraft draft,
  required List<StudentSummary> students,
  ClassroomDietaryAlerts? dietaryAlerts,
  Failure? dietaryAlertsFailure,
}) async {
  final result = await showAppBottomSheet<bool>(
    context,
    builder: (ctx) => _CarePreviewSheet(
      className: className,
      draft: draft,
      students: students,
      dietaryAlerts: dietaryAlerts,
      dietaryAlertsFailure: dietaryAlertsFailure,
    ),
  );
  return result ?? false;
}

class _CarePreviewSheet extends StatelessWidget {
  const _CarePreviewSheet({
    required this.className,
    required this.draft,
    required this.students,
    this.dietaryAlerts,
    this.dietaryAlertsFailure,
  });

  final String className;
  final CareReportDraft draft;
  final List<StudentSummary> students;
  final ClassroomDietaryAlerts? dietaryAlerts;
  final Failure? dietaryAlertsFailure;

  String _nameFor(String studentId) {
    for (final s in students) {
      if (s.id == studentId) return s.fullName;
    }
    return studentId;
  }

  Future<void> _confirmAndSend(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.dailyCareConfirmTitle,
      message: l10n.dailyCareConfirmMessage(className),
      confirmLabel: l10n.dailyCareSubmit,
    );
    if (ok && context.mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final date = SchoolTime.parseDateKey(draft.dateKey);
    final notes = draft.nonEmptyNotes;
    final alertByStudent = {for (final a in dietaryAlerts?.alerts ?? const <StudentDietaryAlert>[]) a.studentId: a};

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, controller) => SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.dailyCarePreviewTitle,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          '$className · ${Formatters.date(date)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonClose,
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: controller,
                padding: AppSpacing.page,
                children: [
                  if (dietaryAlertsFailure != null) ...[
                    LucianInlineAlert(
                      tone: LucianAlertTone.danger,
                      icon: Icons.warning_amber_rounded,
                      title: l10n.dailyCarePreviewAllergyUnverifiedTitle,
                      message: l10n.dailyCarePreviewAllergyUnverifiedMessage,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ] else if (dietaryAlerts != null && dietaryAlerts!.alerts.isNotEmpty) ...[
                    LucianInlineAlert(
                      tone: LucianAlertTone.warning,
                      icon: Icons.warning_amber_rounded,
                      title: l10n.dailyCarePreviewAllergyCountTitle(dietaryAlerts!.alerts.length),
                      message: [
                        for (final a in dietaryAlerts!.alerts)
                          (a.studentName.trim().isNotEmpty ? a.studentName.trim() : _nameFor(a.studentId).trim()),
                      ].where((name) => name.isNotEmpty).join(', '),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  CareContentCard(
                    title: l10n.dailyCareClassReport,
                    content: draft.content.trimmed,
                    tone: StatusTone.primary,
                    headerIcon: Icons.groups_outlined,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      Text(
                        l10n.dailyCareStudentNotesTitle,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      AppStatusChip(
                        label: l10n.dailyCareNotesCount(notes.length),
                        tone: notes.isNotEmpty ? StatusTone.warning : StatusTone.neutral,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.lock_outline_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.dailyCareStudentNotesHelp,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (notes.isEmpty)
                    Text(
                      l10n.dailyCareNotesCount(0),
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    )
                  else
                    for (final item in notes)
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: semantic.warningContainer.withValues(alpha: 0.72),
                          borderRadius: AppRadius.input,
                          border: Border(left: BorderSide(color: semantic.warning, width: 3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _nameFor(item.studentId),
                                  style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                if (alertByStudent[item.studentId] case final alert?) buildStudentAllergyBadge(alert),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(item.note, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                child: AppButton(
                  label: l10n.dailyCareSubmit,
                  icon: Icons.send_rounded,
                  onPressed: () => _confirmAndSend(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
