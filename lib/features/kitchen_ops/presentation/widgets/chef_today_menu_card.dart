import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_menu_entities.dart';

/// Thẻ tóm tắt "Thực đơn hôm nay" gọn trên màn Bếp hôm nay giúp bếp trưởng/phụ bếp
/// đối chiếu nhanh món ăn 4 bữa mà không cần chuyển tab.
class ChefTodayMenuCard extends StatelessWidget {
  const ChefTodayMenuCard({super.key, required this.day, this.menu, required this.onOpenMenus});

  final KitchenMenuDay day;
  final KitchenWeeklyMenu? menu;
  final VoidCallback onOpenMenus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final sem = context.semantic;
    final lunchDishes = [
      ...day.lunch.mainDishes,
      ...day.lunch.stirFryDishes,
      ...day.lunch.soupDishes,
      ...day.lunch.desserts,
    ].map((e) => e.dishName).where((n) => n.isNotEmpty).join(', ');

    final meals = <(String, String)>[
      if (day.breakfast.summaryText.isNotEmpty) (l10n.kitchMealShortBreakfast, day.breakfast.summaryText),
      if (day.morningSnack.summaryText.isNotEmpty) (l10n.kitchMealMorningSnack, day.morningSnack.summaryText),
      if (lunchDishes.isNotEmpty) (l10n.kitchMealShortLunch, lunchDishes),
      if (day.afternoonSnack.summaryText.isNotEmpty) (l10n.kitchMealShortAfternoon, day.afternoonSnack.summaryText),
      if (day.dinner.summaryText.isNotEmpty) (l10n.nutritionMealDinner, day.dinner.summaryText),
    ];

    final subtitleParts = <String>[
      if (menu != null && menu!.weekNumber > 0) l10n.kitchWeekNumber(menu!.weekNumber),
      if (menu != null && menu!.className.isNotEmpty) menu!.className,
      KitchenMenuDay.dayLabel(day.dayOfWeek),
    ];

    final statusTone = switch (menu?.status) {
      'published' => StatusTone.success,
      'pending_approval' => StatusTone.warning,
      _ => StatusTone.info,
    };

    return AppCard(
      onTap: onOpenMenus,
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(
              l10n.kitchTodayMenuTitle,
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: subtitleParts.isNotEmpty
                ? Text(subtitleParts.join(' · '), style: theme.textTheme.bodySmall?.copyWith(color: sem.muted))
                : null,
            trailing: AppStatusChip(dense: true, label: menu?.statusLabel ?? l10n.kitchToday, tone: statusTone),
          ),
          if (meals.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            for (final (mealLabel, dishes) in meals)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale = MediaQuery.textScalerOf(context).scale(1);
                    final labelWidget = Text(
                      mealLabel,
                      style: theme.textTheme.bodySmall?.copyWith(color: sem.muted, fontWeight: FontWeight.w700),
                    );
                    final dishesWidget = AppReadableText(
                      dishes,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                      preferSingleLine: false,
                    );
                    if (constraints.maxWidth < 260 || textScale >= 1.45) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [labelWidget, dishesWidget],
                      );
                    }
                    final labelWidth = (constraints.maxWidth * 0.28).clamp(72.0, 100.0);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: labelWidth, child: labelWidget),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(child: dishesWidget),
                      ],
                    );
                  },
                ),
              ),
          ],
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
              onPressed: onOpenMenus,
              icon: const Icon(Icons.restaurant_menu_rounded, size: 16),
              label: Text(l10n.kitchViewWeeklyMenuBtn),
            ),
          ),
        ],
      ),
    );
  }
}
