import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/nutrition_entities.dart';
import 'meal_receipt_sheet.dart';

export 'meal_receipt_sheet.dart' show showMealReceiptSheet;

/// Thẻ theo dõi, chọn ngày xem lịch sử giao nhận và xác nhận nhận suất ăn của lớp (giáo viên).
class MealServingCard extends StatelessWidget {
  const MealServingCard({
    super.key,
    required this.servingStatus,
    this.record,
    this.plannedServings,
    this.mealCancellations = const [],
    this.kitchenActionBusy = false,
    this.failure,
    this.todayKey,
    this.selectedDateKey,
    this.className = '',
    this.onDateChanged,
    this.onOpenDayDetail,
    this.onReportMorning,
    this.onOpenMealCancellation,
    this.onRevokeMealCancellation,
    this.onRetry,
    this.onConfirmPressed,
  });

  final LoadStatus servingStatus;
  final MealServingRecord? record;
  final int? plannedServings;
  final List<ClassMealCancellationNotice> mealCancellations;
  final bool kitchenActionBusy;
  final Failure? failure;
  final String? todayKey;
  final String? selectedDateKey;
  final String className;
  final ValueChanged<String>? onDateChanged;
  final VoidCallback? onOpenDayDetail;
  final VoidCallback? onReportMorning;
  final VoidCallback? onOpenMealCancellation;
  final ValueChanged<String>? onRevokeMealCancellation;
  final VoidCallback? onRetry;
  final ValueChanged<MealServingRecord>? onConfirmPressed;

  static DateTime _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }
    return SchoolTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    if (servingStatus == LoadStatus.initial && record == null && failure == null && onDateChanged == null) {
      return const SizedBox.shrink();
    }

    final effectiveTodayKey = todayKey ?? SchoolTime.todayKey();
    final activeDateKey = selectedDateKey ?? record?.dateKey ?? effectiveTodayKey;
    final activeDate = _parseDateKey(activeDateKey);

    if (servingStatus == LoadStatus.loading && record == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.nutritionServingTitle, style: theme.textTheme.titleSmall),
            if (onDateChanged != null) ...[
              const SizedBox(height: AppSpacing.xs),
              AppDateSelector(
                date: activeDate,
                last: _parseDateKey(effectiveTodayKey),
                onChanged: (d) => onDateChanged!(SchoolTime.dateKey(d)),
              ),
            ],
            const SizedBox(height: AppSpacing.xs),
            const AppSkeleton(lines: 2, showAvatar: false, itemCount: 1),
          ],
        ),
      );
    }
    if (servingStatus == LoadStatus.failure && record == null && failure != null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (onDateChanged != null) ...[
              AppDateSelector(
                date: activeDate,
                last: _parseDateKey(effectiveTodayKey),
                onChanged: (d) => onDateChanged!(SchoolTime.dateKey(d)),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppErrorState(failure: failure!, onRetry: onRetry, compact: true),
          ],
        ),
      );
    }

    final data = record;
    final isTodaySelected = activeDateKey == effectiveTodayKey;
    final isRecordToday = isTodaySelected && (data == null || data.dateKey == effectiveTodayKey);
    final effectivePlanned = plannedServings ?? data?.plannedAtCook;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lunch_dining_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Flexible(child: Text(l10n.nutritionServingTitle, style: theme.textTheme.titleSmall)),
              ],
            ),
            trailing: _statusChip(context, data),
          ),
          if (onDateChanged != null) ...[
            const SizedBox(height: AppSpacing.xs),
            AppDateSelector(
              date: activeDate,
              last: _parseDateKey(effectiveTodayKey),
              onChanged: (d) => onDateChanged!(SchoolTime.dateKey(d)),
            ),
          ],
          if (effectivePlanned != null || data != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                AppStatusChip(
                  label: l10n.rdNutrPlannedServings(effectivePlanned == null ? '—' : '$effectivePlanned'),
                  tone: StatusTone.neutral,
                  icon: Icons.event_note_outlined,
                  dense: true,
                ),
                if (data != null) ...[
                  if (data.standardServingsCount != null || data.allergyTraysCount != null)
                    AppStatusChip(
                      label: l10n.ptUpMealStandardAndAllergy(
                        data.standardServingsCount ?? 0,
                        data.allergyTraysCount ?? 0,
                      ),
                      tone: (data.allergyTraysCount ?? 0) > 0 ? StatusTone.warning : StatusTone.neutral,
                      icon: Icons.bento_outlined,
                      dense: true,
                    ),
                  if (data.morningReported)
                    AppStatusChip(
                      label: l10n.ptUpMealReportedMorningChip,
                      tone: StatusTone.success,
                      icon: Icons.task_alt_rounded,
                      dense: true,
                    ),
                  AppStatusChip(
                    label: data.cookedCount != null
                        ? l10n.nutritionServingCooked(data.cookedCount!)
                        : l10n.rdNutrHistoryCooked('—'),
                    tone: StatusTone.info,
                    icon: Icons.soup_kitchen_outlined,
                    dense: true,
                  ),
                  if (data.deliveredCount != null)
                    AppStatusChip(
                      label: l10n.nutritionServingDelivered(data.deliveredCount!),
                      tone: StatusTone.primary,
                      icon: Icons.local_shipping_outlined,
                      dense: true,
                    ),
                  if (data.receivedCount != null)
                    AppStatusChip(
                      label: l10n.nutritionServingReceived(data.receivedCount!),
                      tone: StatusTone.success,
                      icon: Icons.check_circle_outline,
                      dense: true,
                    ),
                ],
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          if (data == null || !data.isDelivered)
            Text(
              isTodaySelected ? l10n.nutritionServingWaitingKitchen : l10n.rdNutrServingStatusNone,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            )
          else if (data.canConfirmReceived) ...[
            Text(
              l10n.nutritionServingReadyConfirm,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (isRecordToday)
              AppButton(
                label: l10n.nutritionServingConfirmAction,
                icon: Icons.check_circle_outline,
                onPressed: () {
                  if (onConfirmPressed != null) {
                    onConfirmPressed!(data);
                  } else {
                    showMealReceiptSheet(context, record: data, className: className);
                  }
                },
              )
            else
              Text(
                l10n.nutritionServingTodayOnly,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
          ] else if (data.receivedAt != null)
            Text(
              Formatters.time(data.receivedAt, locale),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          const Divider(height: AppSpacing.md),
          MealServingHistorySection(entries: data?.history ?? const [], locale: locale),
          if (isTodaySelected &&
              onReportMorning != null &&
              !(data?.morningReported ?? false) &&
              !(data?.isReceived ?? false)) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.ptUpMealReportMorningBtn,
              icon: Icons.fact_check_outlined,
              variant: AppButtonVariant.tonal,
              loading: kitchenActionBusy,
              onPressed: (kitchenActionBusy || ((effectivePlanned ?? 0) <= 0 && (data?.cookedCount ?? 0) <= 0))
                  ? null
                  : onReportMorning,
            ),
          ],
          if (mealCancellations.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(l10n.ptUpMealCancelSectionTitle, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xxs),
            for (final item in mealCancellations)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Formatters.dateKeyDisplay(item.targetDateKey, locale)} · ${item.title}',
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (onRevokeMealCancellation != null)
                      TextButton(
                        onPressed: kitchenActionBusy ? null : () => onRevokeMealCancellation!(item.id),
                        child: Text(l10n.ptUpMealCancelRevokeBtn),
                      ),
                  ],
                ),
              ),
          ],
          if (onOpenMealCancellation != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.ptUpMealCancelOpenBtn,
              icon: Icons.event_busy_outlined,
              variant: AppButtonVariant.outlined,
              onPressed: kitchenActionBusy ? null : onOpenMealCancellation,
            ),
          ],
          if (onOpenDayDetail != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.rdNutrClassDayDetailBtn,
              icon: Icons.menu_book_outlined,
              variant: AppButtonVariant.outlined,
              onPressed: onOpenDayDetail,
            ),
          ],
        ],
      ),
    );
  }

  Widget _statusChip(BuildContext context, MealServingRecord? data) {
    final l10n = context.l10n;
    if (data != null && data.isReceived) {
      return AppStatusChip(
        label: l10n.nutritionServingConfirmedBadge,
        tone: StatusTone.success,
        icon: Icons.check_circle_outline,
        dense: true,
      );
    }
    if (data != null && data.canConfirmReceived) {
      return AppStatusChip(label: l10n.statusPending, tone: StatusTone.warning, icon: Icons.schedule, dense: true);
    }
    return AppStatusChip(label: l10n.statusNotRecorded, tone: StatusTone.neutral, dense: true);
  }
}

/// Khối hiển thị nhật ký giao nhận suất ăn (`cooked`, `delivered`, `received`).
class MealServingHistorySection extends StatelessWidget {
  const MealServingHistorySection({super.key, required this.entries, required this.locale});

  final List<MealServingHistoryEntry> entries;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.rdNutrServingHistoryTitle, style: theme.textTheme.labelLarge),
        const SizedBox(height: AppSpacing.xxs),
        if (entries.isEmpty)
          Text(
            l10n.rdNutrServingHistoryEmpty,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          )
        else
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_historyIcon(entry.action), size: AppSizes.iconMetadata, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_historyLabel(context, entry), style: theme.textTheme.bodySmall),
                        if (entry.note.isNotEmpty)
                          Text(
                            entry.note,
                            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  if (entry.at != null)
                    Text(
                      Formatters.time(entry.at, locale),
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  static IconData _historyIcon(String action) => switch (action) {
    'cooked' => Icons.soup_kitchen_outlined,
    'delivered' => Icons.local_shipping_outlined,
    'received' => Icons.check_circle_outline,
    _ => Icons.history_rounded,
  };

  static String _historyLabel(BuildContext context, MealServingHistoryEntry entry) {
    final l10n = context.l10n;
    return switch (entry.action) {
      'cooked' => l10n.rdNutrHistoryCooked('${entry.count}'),
      'delivered' => l10n.rdNutrHistoryDelivered('${entry.count}'),
      'received' => l10n.rdNutrHistoryReceived('${entry.count}'),
      _ => '${entry.action}: ${entry.count}',
    };
  }
}
