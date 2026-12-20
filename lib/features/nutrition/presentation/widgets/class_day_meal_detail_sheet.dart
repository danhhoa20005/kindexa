import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';
import 'dietary_alerts_card.dart';
import 'meal_serving_card.dart';
import 'menu_weekday_bar.dart';

/// Mở bottom sheet chi tiết bữa ăn & suất ăn của lớp theo ngày (giáo viên — STT 74.1–74.4).
Future<void> showClassDayMealDetailSheet(BuildContext context, {DateTime? initialDate, String? initialDayOfWeek}) {
  final bloc = context.read<NutritionBloc>();
  final resolvedDate = _resolveInitialDate(bloc.state, initialDate: initialDate, initialDayOfWeek: initialDayOfWeek);
  bloc.add(NutritionServingDateSelected(SchoolTime.dateKey(resolvedDate)));
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: _ClassDayMealDetailSheet(initialDate: resolvedDate),
    ),
  );
}

DateTime _resolveInitialDate(NutritionState state, {DateTime? initialDate, String? initialDayOfWeek}) {
  if (initialDate != null) return initialDate;
  final menu = state.selectedMenu;
  if (initialDayOfWeek != null && menu != null) {
    final dayEntry = menu.days.where((d) => d.dayOfWeek == initialDayOfWeek).firstOrNull;
    if (dayEntry?.date != null) return SchoolTime.toSchool(dayEntry!.date!);
    if (menu.startDate != null) {
      final idx = NutritionDayHelpers.orderedWeekdays.indexOf(initialDayOfWeek);
      if (idx >= 0) {
        final base = SchoolTime.toSchool(menu.startDate!);
        return DateTime(base.year, base.month, base.day + idx);
      }
    }
  }
  final activeKey = state.selectedServingDateKey;
  if (activeKey != null) {
    final parts = activeKey.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) return DateTime(y, m, d);
    }
  }
  return SchoolTime.now();
}

class _ClassDayMealDetailSheet extends StatefulWidget {
  const _ClassDayMealDetailSheet({required this.initialDate});

  final DateTime initialDate;

  @override
  State<_ClassDayMealDetailSheet> createState() => _ClassDayMealDetailSheetState();
}

class _ClassDayMealDetailSheetState extends State<_ClassDayMealDetailSheet> {
  late DateTime _selectedDate = widget.initialDate;

  void _changeDate(DateTime next) {
    setState(() => _selectedDate = next);
    context.read<NutritionBloc>().add(NutritionServingDateSelected(SchoolTime.dateKey(next)));
  }

  void _selectWeekdayInWeek(String dayKey) {
    final targetIdx = NutritionDayHelpers.orderedWeekdays.indexOf(dayKey);
    if (targetIdx < 0) return;
    final monday = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day - (_selectedDate.weekday - DateTime.monday),
    );
    _changeDate(DateTime(monday.year, monday.month, monday.day + targetIdx));
  }

  (WeeklyMenu?, DayMenu?) _findDayMenu(NutritionState state, String dateKey, String weekdayKey) {
    for (final menu in state.menus) {
      for (final day in menu.days) {
        if (day.date != null && SchoolTime.dateKey(day.date!) == dateKey) return (menu, day);
      }
      if (menu.startDate != null && menu.endDate != null) {
        final startKey = SchoolTime.dateKey(menu.startDate!);
        final endKey = SchoolTime.dateKey(menu.endDate!);
        if (dateKey.compareTo(startKey) >= 0 && dateKey.compareTo(endKey) <= 0) {
          final matched = menu.days.where((d) => d.dayOfWeek == weekdayKey).firstOrNull;
          return (menu, matched);
        }
      }
    }
    final fallbackMenu = state.selectedMenu;
    if (fallbackMenu != null && fallbackMenu.startDate == null && fallbackMenu.endDate == null) {
      final matched = fallbackMenu.days.where((d) => d.dayOfWeek == weekdayKey).firstOrNull;
      return (fallbackMenu, matched);
    }
    return (fallbackMenu, null);
  }

  List<String> _affectedStudentsForDish({
    required String dishName,
    required String dayOfWeek,
    required WeeklyMenu? menu,
    required ClassroomDietaryAlerts? alerts,
  }) {
    final names = <String>[];
    void addName(String raw) {
      final trimmed = raw.trim();
      if (trimmed.isNotEmpty && !names.contains(trimmed)) names.add(trimmed);
    }

    if (menu != null) {
      for (final w in menu.allergyWarnings) {
        final sameDay = w.dayOfWeek.isEmpty || w.dayOfWeek == dayOfWeek;
        final sameDish =
            w.dishName.toLowerCase() == dishName.toLowerCase() ||
            (w.allergenMatched.isNotEmpty && AllergenMatcher.dishMatchesAllergen(dishName, w.allergenMatched));
        if (sameDay && sameDish) addName(w.studentName);
      }
    }
    if (alerts != null) {
      for (final student in alerts.alerts) {
        if (AllergenMatcher.matchedAllergens(dishName, student.allergies).isNotEmpty) {
          addName(student.studentName);
        }
      }
    }
    return names;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateKey = SchoolTime.dateKey(_selectedDate);
    final weekdayKey = NutritionDayHelpers.weekdayKey(_selectedDate.weekday);
    final dayTitleLabel = weekdayKey.isEmpty
        ? Formatters.date(_selectedDate, locale)
        : '${NutritionDayHelpers.dayLabel(context, weekdayKey)} (${Formatters.date(_selectedDate, locale)})';

    final today = SchoolTime.now();
    final defaultLast = DateTime(today.year + 1, 12, 31);
    final maxDate = _selectedDate.isAfter(defaultLast) ? _selectedDate : defaultLast;

    return BlocBuilder<NutritionBloc, NutritionState>(
      builder: (context, state) {
        final (menu, dayMenu) = _findDayMenu(state, dateKey, weekdayKey);
        final serving = state.mealServing != null && state.mealServing!.dateKey == dateKey ? state.mealServing : null;
        final plannedCount = state.servingDateKey == dateKey
            ? (state.plannedServings ?? serving?.plannedAtCook)
            : serving?.plannedAtCook;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.rdNutrClassDayDetailTitle(dayTitleLabel), style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                AppDateSelector(date: _selectedDate, last: maxDate, onChanged: _changeDate),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final dayKey in NutritionDayHelpers.orderedWeekdays)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.xs),
                          child: AppFilterChip(
                            label: NutritionDayHelpers.dayLabel(context, dayKey),
                            selected: weekdayKey == dayKey,
                            onSelected: (_) => _selectWeekdayInWeek(dayKey),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.dietaryAlertsFailure != null) ...[
                  if (state.dietaryAlerts != null)
                    DietaryAlertsCard(
                      alerts: state.dietaryAlerts,
                      failure: state.dietaryAlertsFailure,
                      onRetry: () => context.read<NutritionBloc>().add(
                        NutritionRequested(classroomId: state.classroomId, isTeacher: true),
                      ),
                    )
                  else
                    LucianInlineAlert(
                      title: l10n.nutritionAlertsRefreshErrorTitle,
                      message: failureMessage(l10n, state.dietaryAlertsFailure!),
                      tone: LucianAlertTone.danger,
                      dismissible: false,
                    ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (state.dailySummaryFailure != null) ...[
                  LucianInlineAlert(
                    title: l10n.ptUpMealDailyLoadFailed,
                    message: failureMessage(l10n, state.dailySummaryFailure!),
                    tone: LucianAlertTone.warning,
                    dismissible: false,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _ServingSummarySection(serving: serving, plannedCount: plannedCount, locale: locale),
                const SizedBox(height: AppSpacing.sm),
                if (dayMenu == null || !dayMenu.hasAnyMeal)
                  AppCard(
                    child: Text(
                      l10n.rdNutrDayNoDishes,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  )
                else
                  _DayMealsDetailSection(
                    day: dayMenu,
                    resolveAffectedStudents: (dish) => _affectedStudentsForDish(
                      dishName: dish,
                      dayOfWeek: dayMenu.dayOfWeek,
                      menu: menu,
                      alerts: state.dietaryAlerts,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ServingSummarySection extends StatelessWidget {
  const _ServingSummarySection({required this.serving, required this.plannedCount, required this.locale});

  final MealServingRecord? serving;
  final int? plannedCount;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.nutritionServingTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(
                label: l10n.rdNutrPlannedServings(plannedCount == null ? '—' : '$plannedCount'),
                tone: StatusTone.neutral,
                icon: Icons.groups_2_outlined,
                dense: true,
              ),
              if (serving != null) ...[
                AppStatusChip(
                  label: serving!.cookedCount != null
                      ? l10n.nutritionServingCooked(serving!.cookedCount!)
                      : l10n.rdNutrHistoryCooked('—'),
                  tone: StatusTone.info,
                  icon: Icons.soup_kitchen_outlined,
                  dense: true,
                ),
                if (serving!.deliveredCount != null)
                  AppStatusChip(
                    label: l10n.nutritionServingDelivered(serving!.deliveredCount!),
                    tone: StatusTone.primary,
                    icon: Icons.local_shipping_outlined,
                    dense: true,
                  ),
                if (serving!.receivedCount != null)
                  AppStatusChip(
                    label: l10n.nutritionServingReceived(serving!.receivedCount!),
                    tone: StatusTone.success,
                    icon: Icons.check_circle_outline,
                    dense: true,
                  ),
              ],
            ],
          ),
          if (serving == null || !serving!.isDelivered) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.rdNutrServingStatusNone,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const Divider(height: AppSpacing.md),
          MealServingHistorySection(entries: serving?.history ?? const [], locale: locale),
        ],
      ),
    );
  }
}

class _DayMealsDetailSection extends StatelessWidget {
  const _DayMealsDetailSection({required this.day, required this.resolveAffectedStudents});

  final DayMenu day;
  final List<String> Function(String dishName) resolveAffectedStudents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (day.totalCalories > 0) ...[
            Align(
              alignment: Alignment.centerRight,
              child: AppStatusChip(
                label: l10n.nutritionCalories(day.totalCalories),
                tone: StatusTone.info,
                icon: Icons.local_fire_department_outlined,
                dense: true,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (!day.breakfast.isEmpty)
            _MealDetailTile(
              title: l10n.nutritionMealBreakfast,
              dishes: day.breakfast.dishes,
              calories: day.breakfast.calories,
              notes: day.breakfast.notes,
              resolveAffectedStudents: resolveAffectedStudents,
            ),
          if (!day.morningSnack.isEmpty)
            _MealDetailTile(
              title: l10n.nutritionMealMorningSnack,
              dishes: day.morningSnack.dishes,
              calories: day.morningSnack.calories,
              notes: day.morningSnack.notes,
              resolveAffectedStudents: resolveAffectedStudents,
            ),
          if (!day.lunch.isEmpty)
            _MealDetailTile(
              title: l10n.nutritionMealLunch,
              dishes: day.lunch.allDishes,
              calories: day.lunch.calories,
              notes: day.lunch.notes,
              resolveAffectedStudents: resolveAffectedStudents,
            ),
          if (!day.afternoonSnack.isEmpty)
            _MealDetailTile(
              title: l10n.nutritionMealAfternoonSnack,
              dishes: day.afternoonSnack.dishes,
              calories: day.afternoonSnack.calories,
              notes: day.afternoonSnack.notes,
              resolveAffectedStudents: resolveAffectedStudents,
            ),
          if (!day.dinner.isEmpty)
            _MealDetailTile(
              title: l10n.nutritionMealDinner,
              dishes: day.dinner.dishes,
              calories: day.dinner.calories,
              notes: day.dinner.notes,
              resolveAffectedStudents: resolveAffectedStudents,
            ),
        ],
      ),
    );
  }
}

class _MealDetailTile extends StatelessWidget {
  const _MealDetailTile({
    required this.title,
    required this.dishes,
    required this.calories,
    required this.notes,
    required this.resolveAffectedStudents,
  });

  final String title;
  final List<String> dishes;
  final int calories;
  final String notes;
  final List<String> Function(String dishName) resolveAffectedStudents;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.labelLarge)),
              if (calories > 0)
                Text(
                  l10n.nutritionCalories(calories),
                  style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          for (final dish in dishes) ...[
            Builder(
              builder: (context) {
                final affected = resolveAffectedStudents(dish);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (affected.isNotEmpty) ...[
                            Icon(Icons.warning_amber_rounded, size: AppSizes.iconSm, color: theme.colorScheme.error),
                            const SizedBox(width: AppSpacing.xxs),
                          ],
                          Expanded(
                            child: Text(
                              dish,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: affected.isNotEmpty ? FontWeight.w700 : null,
                                color: affected.isNotEmpty ? theme.colorScheme.error : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (affected.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: AppStatusChip(
                            label: l10n.rdNutrAffectedStudents(affected.join(', ')),
                            tone: StatusTone.danger,
                            icon: Icons.medical_information_outlined,
                            dense: true,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
          if (notes.isNotEmpty)
            Text(notes, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
