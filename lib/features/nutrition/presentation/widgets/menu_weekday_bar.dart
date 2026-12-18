import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Tiện ích nhãn thứ và chọn danh sách ngày hiển thị trong thực đơn tuần.
abstract final class NutritionDayHelpers {
  static const List<String> orderedWeekdays = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];

  static String dayLabel(BuildContext context, String dayOfWeek) {
    final l10n = context.l10n;
    return switch (dayOfWeek.toLowerCase()) {
      'monday' => l10n.nutritionDayMonday,
      'tuesday' => l10n.nutritionDayTuesday,
      'wednesday' => l10n.nutritionDayWednesday,
      'thursday' => l10n.nutritionDayThursday,
      'friday' => l10n.nutritionDayFriday,
      'saturday' => l10n.nutritionDaySaturday,
      _ => dayOfWeek,
    };
  }

  static String weekdayKey(int weekday) => switch (weekday) {
    DateTime.monday => 'monday',
    DateTime.tuesday => 'tuesday',
    DateTime.wednesday => 'wednesday',
    DateTime.thursday => 'thursday',
    DateTime.friday => 'friday',
    DateTime.saturday => 'saturday',
    _ => '',
  };

  static bool isMenuCoveringToday(WeeklyMenu menu, String todayKey) {
    if (menu.days.any((d) => d.date != null && SchoolTime.dateKey(d.date!) == todayKey)) return true;
    if (menu.startDate != null && menu.endDate != null) {
      final start = SchoolTime.dateKey(menu.startDate!);
      final end = SchoolTime.dateKey(menu.endDate!);
      return todayKey.compareTo(start) >= 0 && todayKey.compareTo(end) <= 0;
    }
    return false;
  }

  static bool isDayToday(WeeklyMenu menu, DayMenu day, String todayKey, String todayWeekdayKey) {
    if (day.date != null) return SchoolTime.dateKey(day.date!) == todayKey;
    if (menu.startDate != null && menu.endDate != null) {
      final start = SchoolTime.dateKey(menu.startDate!);
      final end = SchoolTime.dateKey(menu.endDate!);
      return todayKey.compareTo(start) >= 0 && todayKey.compareTo(end) <= 0 && day.dayOfWeek == todayWeekdayKey;
    }
    return false;
  }

  static List<DayMenu> resolveVisibleDays(WeeklyMenu menu, String? selectedDayOfWeek) {
    if (selectedDayOfWeek == null || selectedDayOfWeek.isEmpty) return menu.days;
    final matched = menu.days.where((d) => d.dayOfWeek == selectedDayOfWeek).toList(growable: false);
    if (matched.isNotEmpty) return matched;
    DateTime? inferredDate;
    if (menu.startDate != null) {
      final idx = orderedWeekdays.indexOf(selectedDayOfWeek);
      if (idx >= 0) {
        final base = SchoolTime.toSchool(menu.startDate!);
        inferredDate = DateTime(base.year, base.month, base.day + idx);
      }
    }
    return [DayMenu(dayOfWeek: selectedDayOfWeek, date: inferredDate)];
  }
}

/// Thanh chip chọn ngày trong tuần (`Cả tuần` + Thứ Hai..Thứ Bảy, gắn nhãn `Hôm nay`).
class MenuWeekdayBar extends StatelessWidget {
  const MenuWeekdayBar({
    super.key,
    required this.menu,
    required this.selectedDayOfWeek,
    required this.onSelected,
    this.todayDateTime,
  });

  final WeeklyMenu menu;
  final String? selectedDayOfWeek;
  final ValueChanged<String?> onSelected;
  final DateTime? todayDateTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = todayDateTime ?? SchoolTime.now();
    final todayKey = SchoolTime.dateKey(now);
    final todayWeekday = NutritionDayHelpers.weekdayKey(now.weekday);
    final menuHasToday =
        NutritionDayHelpers.isMenuCoveringToday(menu, todayKey) ||
        (menu.startDate == null && menu.endDate == null && todayWeekday.isNotEmpty);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: AppFilterChip(
              label: l10n.rdNutrAllDays,
              selected: selectedDayOfWeek == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final dayKey in NutritionDayHelpers.orderedWeekdays)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: AppFilterChip(
                label: (menuHasToday && dayKey == todayWeekday)
                    ? '${NutritionDayHelpers.dayLabel(context, dayKey)} · ${l10n.rdNutrTodayBadge}'
                    : NutritionDayHelpers.dayLabel(context, dayKey),
                selected: selectedDayOfWeek == dayKey,
                onSelected: (_) => onSelected(selectedDayOfWeek == dayKey ? null : dayKey),
              ),
            ),
        ],
      ),
    );
  }
}
