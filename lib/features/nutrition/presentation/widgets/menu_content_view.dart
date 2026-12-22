import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';
import 'class_day_meal_detail_sheet.dart';
import 'class_meal_cancellation_sheet.dart';
import 'day_menu_card.dart';
import 'dietary_alerts_card.dart';
import 'meal_serving_card.dart';
import 'menu_weekday_bar.dart';

/// Nội dung danh sách thực đơn tuần, nhận suất ăn và cảnh báo dị ứng của lớp.
class NutritionMenuContent extends StatefulWidget {
  const NutritionMenuContent({
    super.key,
    required this.state,
    required this.isTeacher,
    required this.onRetryAlerts,
    required this.onRetryServing,
  });

  final NutritionState state;
  final bool isTeacher;
  final VoidCallback onRetryAlerts;
  final VoidCallback onRetryServing;

  @override
  State<NutritionMenuContent> createState() => _NutritionMenuContentState();
}

class _NutritionMenuContentState extends State<NutritionMenuContent> {
  String? _selectedDayOfWeek;

  @override
  void didUpdateWidget(covariant NutritionMenuContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.selectedMenuId != widget.state.selectedMenuId ||
        oldWidget.state.classroomId != widget.state.classroomId) {
      _selectedDayOfWeek = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isTeacher = widget.isTeacher;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final menu = state.selectedMenu;
    if (menu == null) return const SizedBox.shrink();

    final todayKey = SchoolTime.todayKey();
    final todayWeekdayKey = NutritionDayHelpers.weekdayKey(SchoolTime.now().weekday);
    final showServing = isTeacher && (state.servingStatus != LoadStatus.initial || state.mealServing != null);
    final visibleDays = NutritionDayHelpers.resolveVisibleDays(menu, _selectedDayOfWeek);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: LastUpdatedLabel(time: state.lastUpdated),
          ),
        if (isTeacher && (state.dietaryAlerts != null || state.dietaryAlertsFailure != null)) ...[
          DietaryAlertsCard(
            alerts: state.dietaryAlerts,
            failure: state.dietaryAlertsFailure,
            onRetry: widget.onRetryAlerts,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (isTeacher && state.hasUnknownKitchenAction) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: () => context.read<NutritionBloc>()
              ..add(NutritionMealServingRefreshed(dateKey: state.selectedServingDateKey))
              ..add(const NutritionMealCancellationsLoaded()),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (showServing) ...[
          MealServingCard(
            servingStatus: state.servingStatus,
            record: state.mealServing,
            plannedServings: state.plannedServings,
            mealCancellations: state.mealCancellations,
            kitchenActionBusy: state.kitchenActionStatus == SubmitStatus.submitting || state.hasUnknownKitchenAction,
            failure: state.servingFailure,
            todayKey: todayKey,
            selectedDateKey: state.selectedServingDateKey ?? todayKey,
            className: menu.className,
            onDateChanged: (dateKey) => context.read<NutritionBloc>().add(NutritionServingDateSelected(dateKey)),
            onOpenDayDetail: () => showClassDayMealDetailSheet(context, initialDayOfWeek: _selectedDayOfWeek),
            onReportMorning: () => context.read<NutritionBloc>().add(const NutritionMorningReportConfirmed()),
            onOpenMealCancellation: state.classroomId == null
                ? null
                : () async {
                    final bloc = context.read<NutritionBloc>();
                    final params = await showClassMealCancellationSheet(
                      context,
                      classroomId: state.classroomId!,
                      bloc: bloc,
                    );
                    if (params != null && context.mounted) {
                      bloc.add(NutritionMealCancellationCreated(params));
                    }
                  },
            onRevokeMealCancellation: (id) => context.read<NutritionBloc>().add(NutritionMealCancellationRevoked(id)),
            onRetry: widget.onRetryServing,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.menus.length > 1) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final item in state.menus)
                AppFilterChip(
                  label: item.weekNumber > 0
                      ? '${l10n.nutritionWeekLabel(item.weekNumber)}${item.className.isNotEmpty ? ' · ${item.className}' : ''}'
                      : item.className,
                  selected: item.id == menu.id,
                  onSelected: (_) => context.read<NutritionBloc>().add(NutritionMenuSelected(item.id)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _MenuHeaderCard(menu: menu, isTeacher: isTeacher, locale: locale),
        const SizedBox(height: AppSpacing.sm),
        MenuWeekdayBar(
          menu: menu,
          selectedDayOfWeek: _selectedDayOfWeek,
          onSelected: (day) => setState(() => _selectedDayOfWeek = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (visibleDays.isEmpty)
          AppCard(
            child: Text(
              l10n.nutritionEmptyDays,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final day in visibleDays)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: DayMenuCard(
                day: day,
                isToday: NutritionDayHelpers.isDayToday(menu, day, todayKey, todayWeekdayKey),
                onTap: isTeacher
                    ? () => showClassDayMealDetailSheet(
                        context,
                        initialDate: day.date == null ? null : SchoolTime.toSchool(day.date!),
                        initialDayOfWeek: day.dayOfWeek,
                      )
                    : null,
              ),
            ),
      ],
    );
  }
}

class _MenuHeaderCard extends StatelessWidget {
  const _MenuHeaderCard({required this.menu, required this.isTeacher, required this.locale});

  final WeeklyMenu menu;
  final bool isTeacher;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final dietLabel = switch (menu.dietaryType) {
      'allergy_adjusted' => l10n.nutritionDietAllergyAdjusted,
      'medical_diet' => l10n.nutritionDietMedical,
      'custom' => l10n.nutritionDietCustom,
      _ => l10n.nutritionDietStandard,
    };
    final statusLabel = switch (menu.status) {
      'published' => (l10n.nutritionStatusPublished, StatusTone.success),
      'pending_approval' => (l10n.nutritionStatusPendingApproval, StatusTone.warning),
      'archived' => (l10n.nutritionStatusArchived, StatusTone.neutral),
      _ => (l10n.nutritionStatusDraft, StatusTone.info),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  menu.weekNumber > 0
                      ? '${l10n.nutritionWeekLabel(menu.weekNumber)} · ${menu.className}'
                      : menu.className,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (isTeacher) AppStatusChip(label: statusLabel.$1, tone: statusLabel.$2, dense: true),
            ],
          ),
          if (menu.startDate != null && menu.endDate != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.nutritionDateRange(Formatters.date(menu.startDate, locale), Formatters.date(menu.endDate, locale)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: dietLabel, tone: StatusTone.primary, icon: Icons.eco_outlined, dense: true),
              if (menu.schoolYear.isNotEmpty)
                AppStatusChip(label: menu.schoolYear, tone: StatusTone.neutral, dense: true),
            ],
          ),
          if (menu.approvalNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(menu.approvalNote, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
