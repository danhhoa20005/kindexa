import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';

/// Thẻ suất ăn theo từng lớp: cảnh báo dị ứng, sĩ số, suất thường/đặc biệt, trạng thái nấu/giao/nhận & lịch sử.
class ChefClassroomServingCard extends StatefulWidget {
  const ChefClassroomServingCard({
    super.key,
    required this.plan,
    this.operation,
    this.allergySummary,
    this.allergyLoadFailed = false,
    this.operationsLoadFailed = false,
    required this.canOperateToday,
    required this.busy,
    required this.onRecordCooked,
    required this.onRecordDelivered,
    this.onRetryAllergies,
  });

  final ClassroomServingPlan plan;
  final MealServingOperation? operation;
  final ClassroomAllergySummary? allergySummary;
  final bool allergyLoadFailed;
  final bool operationsLoadFailed;
  final bool canOperateToday;
  final bool busy;
  final VoidCallback onRecordCooked;
  final VoidCallback onRecordDelivered;
  final VoidCallback? onRetryAllergies;

  @override
  State<ChefClassroomServingCard> createState() => _ChefClassroomServingCardState();
}

class _ChefClassroomServingCardState extends State<ChefClassroomServingCard> {
  bool _showAllergyTrays = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final op = widget.operation;
    final allergies = widget.allergySummary;
    final hasAllergy = (allergies?.count ?? 0) > 0;
    final isConfirmed = widget.plan.attendanceComplete && widget.plan.unmarkedCount == 0;
    final canCook = widget.canOperateToday && !(op?.isDelivered ?? false);
    final canDeliver = widget.canOperateToday && op != null && !op.isReceived;
    final (statusLabel, statusTone) = _resolveStatus(l10n, op, widget.operationsLoadFailed);

    final specialPresent = (!widget.allergyLoadFailed && allergies != null)
        ? widget.plan.presentSpecialDietCount(allergies)
        : null;
    final regularPresent = specialPresent == null
        ? null
        : (widget.plan.recommendedServings - specialPresent).clamp(0, widget.plan.recommendedServings);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(widget.plan.className, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${l10n.kitchClassPresentCount(widget.plan.actualPresentStudents, widget.plan.totalEnrolledStudents)}'
              '${widget.plan.absentCount > 0 ? l10n.kitchClassAbsentSuffix(widget.plan.absentCount) : ''}'
              '${widget.plan.unmarkedCount > 0 ? l10n.kitchClassUnmarkedSuffix(widget.plan.unmarkedCount) : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppStatusChip(
                label: isConfirmed ? l10n.kitchStatConfirmedAtt : l10n.kitchStatProjected,
                tone: isConfirmed ? StatusTone.success : StatusTone.warning,
                icon: isConfirmed ? Icons.check_circle_outline_rounded : Icons.pending_outlined,
                dense: true,
              ),
              AppStatusChip(
                label: l10n.kitchRecommendedServings(widget.plan.recommendedServings),
                tone: StatusTone.primary,
                icon: Icons.restaurant_rounded,
                dense: true,
              ),
              if (widget.allergyLoadFailed)
                AppStatusChip(
                  label: l10n.kitchAllergyPortionsUnknown,
                  tone: StatusTone.danger,
                  icon: Icons.gpp_maybe_rounded,
                  dense: true,
                )
              else if (specialPresent != null &&
                  regularPresent != null &&
                  (specialPresent > 0 || widget.plan.presentStudentIds.isNotEmpty)) ...[
                AppStatusChip(label: l10n.kitchRegularPortions(regularPresent), tone: StatusTone.neutral, dense: true),
                if (specialPresent > 0)
                  AppStatusChip(
                    label: l10n.kitchSpecialPortions(specialPresent),
                    tone: StatusTone.danger,
                    icon: Icons.no_meals_rounded,
                    dense: true,
                  ),
              ],
              if (op != null)
                AppStatusChip(
                  label: l10n.kitchCookedChip(op.cookedCount),
                  tone: StatusTone.info,
                  icon: Icons.soup_kitchen_rounded,
                  dense: true,
                ),
              if (op?.deliveredCount != null)
                AppStatusChip(
                  label: l10n.kitchDeliveredChip(op!.deliveredCount!),
                  tone: StatusTone.warning,
                  icon: Icons.local_shipping_outlined,
                  dense: true,
                ),
              if (op?.receivedCount != null)
                AppStatusChip(
                  label: l10n.kitchReceivedChip(op!.receivedCount!),
                  tone: StatusTone.success,
                  icon: Icons.verified_outlined,
                  dense: true,
                ),
              if (hasAllergy)
                AppStatusChip(
                  label: l10n.kitchAllergyStudentsBadge(allergies!.count),
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
            ],
          ),
          if (op?.deliveredAt != null || op?.receivedAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                if (op?.deliveredAt != null) l10n.kitchDeliveredAtTime(Formatters.time(op!.deliveredAt)),
                if (op?.receivedAt != null) l10n.kitchReceivedAtTime(Formatters.time(op!.receivedAt)),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.info, fontWeight: FontWeight.w600),
            ),
          ],
          if (op != null && op.history.any((h) => h.note.trim().isNotEmpty)) ...[
            const SizedBox(height: AppSpacing.xxs),
            for (final item in op.history.where((h) => h.note.trim().isNotEmpty))
              Text(
                l10n.kitchActionNoteLine(item.actionLabel, item.note.trim()),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
          if (widget.allergyLoadFailed) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(color: semantic.dangerContainer, borderRadius: AppRadius.row),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, size: 16, color: semantic.danger),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.kitchClassAllergyFailMsg,
                      style: theme.textTheme.bodySmall?.copyWith(color: semantic.danger, fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (widget.onRetryAllergies != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: semantic.danger,
                        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      ),
                      onPressed: widget.onRetryAllergies,
                      child: Text(l10n.kitchRetry),
                    ),
                ],
              ),
            ),
          ],
          if (hasAllergy) ...[
            const SizedBox(height: AppSpacing.xs),
            Semantics(
              button: true,
              toggled: _showAllergyTrays,
              child: InkWell(
                borderRadius: AppRadius.row,
                onTap: () => setState(() => _showAllergyTrays = !_showAllergyTrays),
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(color: semantic.dangerContainer, borderRadius: AppRadius.row),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.no_meals_rounded, size: 16, color: semantic.danger),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              allergies!.blockedAllergens.isEmpty
                                  ? l10n.kitchSeparateTraysNote(allergies.count)
                                  : l10n.kitchExcludeAllergensLine(
                                      allergies.blockedAllergens.map(KitchenAllergenCatalog.label).join(', '),
                                    ),
                              style: theme.textTheme.labelMedium?.copyWith(color: semantic.danger),
                            ),
                          ),
                          Icon(
                            _showAllergyTrays ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                            size: 18,
                            color: semantic.danger,
                          ),
                        ],
                      ),
                      if (_showAllergyTrays) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        for (final student in allergies.alerts)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xxs),
                            child: Text(
                              '• ${student.studentName}: '
                              '${student.allergies.map(_formatAllergyDetail).join(', ')}'
                              '${student.medicalNote.isNotEmpty ? l10n.kitchMedicalNoteInline(student.medicalNote) : ''}',
                              style: theme.textTheme.bodySmall?.copyWith(color: semantic.danger),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (canCook || canDeliver) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                if (canCook)
                  AppButton(
                    label: op == null ? l10n.kitchBtnCookedDone : l10n.kitchBtnEditCooked,
                    icon: Icons.soup_kitchen_rounded,
                    variant: op == null ? AppButtonVariant.primary : AppButtonVariant.outlined,
                    expand: false,
                    onPressed: widget.busy ? null : widget.onRecordCooked,
                  ),
                if (canDeliver)
                  AppButton(
                    label: op.isDelivered ? l10n.kitchBtnUpdateDelivery : l10n.kitchBtnDelivered,
                    icon: Icons.local_shipping_outlined,
                    variant: op.isDelivered ? AppButtonVariant.outlined : AppButtonVariant.tonal,
                    expand: false,
                    onPressed: widget.busy ? null : widget.onRecordDelivered,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _formatAllergyDetail(KitchenAllergyItem a) {
    final base = '${KitchenAllergenCatalog.label(a.allergen)} (${a.severityLabel})';
    return a.note.trim().isEmpty ? base : '$base — ${a.note.trim()}';
  }

  static (String, StatusTone) _resolveStatus(
    AppLocalizations l10n,
    MealServingOperation? op,
    bool operationsLoadFailed,
  ) {
    if (op == null) {
      return operationsLoadFailed
          ? (l10n.statusUnknown, StatusTone.warning)
          : (l10n.kitchStatusWaitingCook, StatusTone.neutral);
    }
    if (op.isReceived) return (l10n.kitchStatusClassReceived, StatusTone.success);
    if (op.isDelivered) return (l10n.kitchBtnDelivered, StatusTone.warning);
    return (l10n.kitchBtnCookedDone, StatusTone.info);
  }
}
