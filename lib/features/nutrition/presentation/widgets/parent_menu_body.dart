import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/nutrition_entities.dart';
import '../bloc/nutrition_bloc.dart';
import 'menu_weekday_bar.dart';

/// Giao diện thực đơn phụ huynh (P04): cảnh báo dị ứng thực tế của bé (biểu tượng + chữ),
/// thanh chọn ngày trong tuần và thẻ bữa ăn nhóm trắng ([HnGroupedCard]).
class ParentMenuBody extends StatefulWidget {
  const ParentMenuBody({super.key, required this.state});

  final NutritionState state;

  @override
  State<ParentMenuBody> createState() => _ParentMenuBodyState();
}

class _ParentMenuBodyState extends State<ParentMenuBody> {
  late String? _selectedDayOfWeek = _defaultDayFor(widget.state);

  @override
  void didUpdateWidget(covariant ParentMenuBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.selectedMenuId != widget.state.selectedMenuId ||
        oldWidget.state.studentId != widget.state.studentId) {
      _selectedDayOfWeek = _defaultDayFor(widget.state);
    }
  }

  static String? _defaultDayFor(NutritionState state) {
    final menu = state.selectedMenu;
    if (menu == null || !menu.isPublished) return null;
    final now = SchoolTime.now(state.lastUpdated);
    final todayKey = SchoolTime.dateKey(now);
    final weekday = NutritionDayHelpers.weekdayKey(now.weekday);
    if (weekday.isEmpty) return null;
    if (NutritionDayHelpers.isMenuCoveringToday(menu, todayKey)) return weekday;
    return null;
  }

  void _retryAllergies(BuildContext context, NutritionState state) {
    try {
      context.read<NutritionBloc>().add(
        NutritionRequested(classroomId: state.classroomId, studentId: state.studentId, isTeacher: false),
      );
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test không có NutritionBloc.
    }
  }

  Widget _buildAllergySection(
    BuildContext context, {
    required NutritionState state,
    required List<String> childAllergenNames,
    required List<String> blockedAllergens,
    required bool hasDiet,
  }) {
    final l10n = context.l10n;
    final allergyVerified = state.childAllergiesStatus == LoadStatus.success;
    final allergyFailed = state.childAllergiesStatus == LoadStatus.failure || state.childAllergiesFailure != null;
    final effectiveAllergens = childAllergenNames.isNotEmpty ? childAllergenNames : blockedAllergens;

    if (allergyFailed || (!allergyVerified && effectiveAllergens.isEmpty && !hasDiet)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LucianInlineAlert(
            title: l10n.ptUpMenuAllergyUnverifiedTitle,
            message: l10n.ptUpMenuAllergyUnverifiedBody,
            tone: allergyFailed ? LucianAlertTone.danger : LucianAlertTone.warning,
            dismissible: false,
            action: Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: () => _retryAllergies(context, state),
              ),
            ),
          ),
          if (childAllergenNames.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: AppStatusChip(
                label: l10n.rdNutrChildAllergyChip(childAllergenNames.join(', ')),
                tone: StatusTone.danger,
                icon: Icons.warning_amber_rounded,
              ),
            ),
          ],
        ],
      );
    }

    if (effectiveAllergens.isNotEmpty || hasDiet) {
      return LucianInlineAlert(
        title: effectiveAllergens.isNotEmpty ? l10n.nutritionAllergyAlertTitle : l10n.nutritionSpecialDietTitle,
        message: childAllergenNames.isNotEmpty
            ? l10n.rdNutrChildAllergyChip(childAllergenNames.join(', '))
            : (blockedAllergens.isNotEmpty
                  ? l10n.nutritionAllergensExcludedMessage(blockedAllergens.join(', '))
                  : l10n.nutritionSpecialDietMessage),
        tone: effectiveAllergens.isNotEmpty ? LucianAlertTone.danger : LucianAlertTone.warning,
        dismissible: false,
      );
    }

    // CHỈ hiển thị "chưa ghi nhận dị ứng" khi childAllergiesStatus == LoadStatus.success và danh sách trống.
    return LucianInlineAlert(
      title: l10n.ptUpMenuNoAllergyRecorded,
      message: l10n.nutritionNewAllergyHint,
      tone: LucianAlertTone.info,
      dismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final locale = Localizations.localeOf(context).languageCode;
    final menu = state.selectedMenu;

    // SECURITY (32.4, 94): Tuyệt đối không hiển thị thực đơn chưa published cho phụ huynh.
    if (menu == null || !menu.isPublished) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.page,
        children: [
          AppEmptyState(
            title: l10n.rdNutrMenuUnpublishedTitle,
            message: l10n.rdNutrMenuUnpublishedSub,
            icon: Icons.restaurant_menu_outlined,
          ),
        ],
      );
    }

    final hasDiet = menu.dietaryType == 'allergy_adjusted' || menu.dietaryType == 'medical_diet';
    final childAllergyItems = state.childAllergies;
    final childAllergenNames = childAllergyItems
        .map((e) => PreschoolEnums.allergenLabel(e.allergen, locale))
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    final blockedAllergens = (state.dietaryAlerts?.blockedAllergens ?? const <String>[])
        .map((e) => PreschoolEnums.allergenLabel(e, locale))
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
    final visibleDays = NutritionDayHelpers.resolveVisibleDays(menu, _selectedDayOfWeek);
    final todayKey = SchoolTime.todayKey(state.lastUpdated);
    final todayWeekdayKey = NutritionDayHelpers.weekdayKey(SchoolTime.now(state.lastUpdated).weekday);
    final publishedMenus = state.menus.where((item) => item.isPublished).toList(growable: false);
    final hasCurrentWeekMenu = publishedMenus.any((m) => _menuCoversCurrentWeek(m, todayKey));
    final showMenuHeader =
        menu.weekNumber > 0 || menu.className.isNotEmpty || (menu.startDate != null && menu.endDate != null);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page,
      children: [
        if (state.lastUpdated != null) ...[
          LastUpdatedLabel(time: state.lastUpdated),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (!hasCurrentWeekMenu) ...[
          AppNoticeBanner(
            tone: StatusTone.warning,
            icon: Icons.event_busy_outlined,
            title: l10n.rdNutrMenuUnpublishedTitle,
            message: l10n.rdNutrMenuUnpublishedSub,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        _buildAllergySection(
          context,
          state: state,
          childAllergenNames: childAllergenNames,
          blockedAllergens: blockedAllergens,
          hasDiet: hasDiet,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (publishedMenus.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final m in publishedMenus)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppFilterChip(
                      label: m.weekNumber > 0
                          ? '${l10n.nutritionWeekLabel(m.weekNumber)}${m.className.isNotEmpty ? ' · ${m.className}' : ''}'
                          : m.className,
                      selected: m.id == menu.id,
                      onSelected: (_) => context.read<NutritionBloc>().add(NutritionMenuSelected(m.id)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (showMenuHeader) ...[
          _ParentMenuHeaderCard(menu: menu, locale: locale),
          const SizedBox(height: AppSpacing.sm),
        ],
        MenuWeekdayBar(
          menu: menu,
          selectedDayOfWeek: _selectedDayOfWeek,
          todayDateTime: state.lastUpdated == null ? null : SchoolTime.now(state.lastUpdated),
          onSelected: (day) => setState(() => _selectedDayOfWeek = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (visibleDays.isEmpty)
          HnGroupedCard(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
                child: Text(
                  l10n.rdNutrDayNoDishes,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          )
        else
          for (final day in visibleDays) ...[
            _ParentDayCard(
              day: day,
              locale: locale,
              isToday: NutritionDayHelpers.isDayToday(menu, day, todayKey, todayWeekdayKey),
              childAllergies: childAllergyItems,
              menuWarnings: menu.allergyWarnings,
              studentId: state.studentId ?? '',
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }

  static bool _menuCoversCurrentWeek(WeeklyMenu menu, String todayKey) {
    if (NutritionDayHelpers.isMenuCoveringToday(menu, todayKey)) return true;
    final hasExplicitDates = menu.startDate != null || menu.endDate != null || menu.days.any((d) => d.date != null);
    return !hasExplicitDates;
  }
}

class _ParentMenuHeaderCard extends StatelessWidget {
  const _ParentMenuHeaderCard({required this.menu, required this.locale});

  final WeeklyMenu menu;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final title = menu.weekNumber > 0
        ? '${l10n.nutritionWeekLabel(menu.weekNumber)}${menu.className.isNotEmpty ? ' · ${menu.className}' : ''}'
        : menu.className;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          if (menu.startDate != null && menu.endDate != null) ...[
            if (title.isNotEmpty) const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.nutritionDateRange(Formatters.date(menu.startDate, locale), Formatters.date(menu.endDate, locale)),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

class _ParentDayCard extends StatelessWidget {
  const _ParentDayCard({
    required this.day,
    required this.locale,
    required this.isToday,
    required this.childAllergies,
    this.menuWarnings = const [],
    this.studentId = '',
  });

  final DayMenu day;
  final String locale;
  final bool isToday;
  final List<StudentAllergyItem> childAllergies;
  final List<MenuAllergyWarning> menuWarnings;
  final String studentId;

  String _replacementFor(String dishName) {
    final normalizedDish = dishName.trim().toLowerCase();
    for (final w in menuWarnings) {
      if (!w.hasReplacement) continue;
      if (studentId.isNotEmpty && w.studentId.isNotEmpty && w.studentId != studentId) continue;
      final sameDay = w.dayOfWeek.isEmpty || w.dayOfWeek == day.dayOfWeek;
      if (sameDay && w.dishName.trim().toLowerCase() == normalizedDish) {
        return w.replacementDishName.trim();
      }
    }
    return '';
  }

  List<(String, List<String>)> _dishMatches(List<String> dishes) {
    if (childAllergies.isEmpty || dishes.isEmpty) return const [];
    final hits = <(String, List<String>)>[];
    for (final dish in dishes) {
      final matched = AllergenMatcher.matchedAllergens(dish, childAllergies);
      if (matched.isNotEmpty) hits.add((dish, matched));
    }
    return hits;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final label = NutritionDayHelpers.dayLabel(context, day.dayOfWeek);
    String withNotes(List<String> dishes, String notes) =>
        [if (dishes.isNotEmpty) dishes.join(' · '), if (notes.trim().isNotEmpty) notes.trim()].join(' · ');
    final lunchLines = [
      if (day.lunch.mainDishes.isNotEmpty) '${l.nutritionLunchMain}: ${day.lunch.mainDishes.join(', ')}',
      if (day.lunch.stirFryDishes.isNotEmpty) '${l.nutritionLunchStirFry}: ${day.lunch.stirFryDishes.join(', ')}',
      if (day.lunch.soupDishes.isNotEmpty) '${l.nutritionLunchSoup}: ${day.lunch.soupDishes.join(', ')}',
      if (day.lunch.desserts.isNotEmpty) '${l.nutritionLunchDessert}: ${day.lunch.desserts.join(', ')}',
      if (day.lunch.extraDishes.isNotEmpty) day.lunch.extraDishes.join(' · '),
      if (day.lunch.notes.trim().isNotEmpty) day.lunch.notes.trim(),
    ];

    final allDayHits = <(String, List<String>)>[
      ..._dishMatches(day.breakfast.dishes),
      ..._dishMatches(day.morningSnack.dishes),
      ..._dishMatches(day.lunch.allDishes),
      ..._dishMatches(day.afternoonSnack.dishes),
      ..._dishMatches(day.dinner.dishes),
    ];

    HnGroupedRow mealRow(String title, String subtitle, IconData icon, ActivityTone tone, [String? asset]) =>
        HnGroupedRow(
          title: title,
          subtitle: subtitle,
          icon: icon,
          imageAsset: asset,
          tintContainer: tone.container,
          tintForeground: tone.foreground,
        );

    final stackBadges =
        (isToday || day.totalCalories > 0) &&
        (MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax ||
            MediaQuery.textScalerOf(context).scale(1.0) >= 1.35);

    return HnGroupedCard(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
          child: stackBadges
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      day.date == null ? label : '$label · ${Formatters.date(day.date, locale)}',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xxs,
                      children: [
                        if (isToday)
                          AppStatusChip(
                            label: l.rdNutrTodayBadge,
                            tone: StatusTone.primary,
                            icon: Icons.today_rounded,
                            dense: true,
                          ),
                        if (day.totalCalories > 0)
                          AppStatusChip(
                            label: l.nutritionCalories(day.totalCalories),
                            tone: StatusTone.info,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: Text(
                        day.date == null ? label : '$label · ${Formatters.date(day.date, locale)}',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (isToday) ...[
                      AppStatusChip(
                        label: l.rdNutrTodayBadge,
                        tone: StatusTone.primary,
                        icon: Icons.today_rounded,
                        dense: true,
                      ),
                      if (day.totalCalories > 0) const SizedBox(width: AppSpacing.xs),
                    ],
                    if (day.totalCalories > 0)
                      AppStatusChip(label: l.nutritionCalories(day.totalCalories), tone: StatusTone.info, dense: true),
                  ],
                ),
        ),
        if (!day.hasAnyMeal)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l.rdNutrDayNoDishes,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          )
        else ...[
          if (!day.breakfast.isEmpty)
            mealRow(
              l.nutritionMealBreakfast,
              withNotes(day.breakfast.dishes, day.breakfast.notes),
              Icons.wb_sunny_outlined,
              act.meal,
            ),
          if (!day.morningSnack.isEmpty)
            mealRow(
              l.nutritionMealMorningSnack,
              withNotes(day.morningSnack.dishes, day.morningSnack.notes),
              Icons.coffee_outlined,
              act.learning,
            ),
          if (lunchLines.isNotEmpty)
            mealRow(
              l.nutritionMealLunch,
              lunchLines.join(' · '),
              Icons.restaurant_rounded,
              act.care,
              HoaNangKitAssets.moduleMeal,
            ),
          if (!day.afternoonSnack.isEmpty)
            mealRow(
              l.nutritionMealAfternoonSnack,
              withNotes(day.afternoonSnack.dishes, day.afternoonSnack.notes),
              Icons.bakery_dining_outlined,
              act.sleep,
            ),
          if (!day.dinner.isEmpty)
            mealRow(
              l.nutritionMealDinner,
              withNotes(day.dinner.dishes, day.dinner.notes),
              Icons.nights_stay_outlined,
              act.learning,
            ),
          for (final (dishName, matched) in allDayHits) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs, horizontal: 2),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: AppRadius.input,
                    border: Border.all(color: theme.colorScheme.error, width: AppSizes.dividerWidth),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: AppSizes.iconSm, color: theme.colorScheme.error),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              '$dishName — ${l.rdNutrChildAllergyChip(matched.map((m) => PreschoolEnums.allergenLabel(m, locale)).join(', '))}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_replacementFor(dishName).isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '✓ ${l.nutritionKitchenReplacement(_replacementFor(dishName))}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: context.semantic.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ],
    );
  }
}
