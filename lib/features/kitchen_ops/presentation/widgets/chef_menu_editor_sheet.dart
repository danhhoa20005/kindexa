import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';

const List<String> _weekdays = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'];

/// Chuẩn hóa bất kỳ ngày nào về ngày Thứ Hai cùng tuần theo giờ trường (khớp quy tắc `isMonday` của backend).
DateTime snapToMonday(DateTime date) {
  final s = date.isUtc ? SchoolTime.toSchool(date) : date;
  return DateTime(s.year, s.month, s.day - (s.weekday - 1));
}

/// Tính số tuần ISO-8601 khớp `getIsoWeekNumber` trong `nutritionController.js`.
int isoWeekNumber(DateTime date) {
  final utc = DateTime.utc(date.year, date.month, date.day);
  final weekday = utc.weekday;
  final thursday = utc.add(Duration(days: 4 - weekday));
  final yearStart = DateTime.utc(thursday.year, 1, 1);
  return ((thursday.difference(yearStart).inDays + 1) / 7).ceil();
}

/// Tính năm học chuẩn `YYYY-(YYYY+1)` bắt đầu từ tháng 8.
String schoolYearForDate(DateTime date) =>
    date.month >= 8 ? '${date.year}-${date.year + 1}' : '${date.year - 1}-${date.year}';

/// Bottom sheet tạo mới hoặc chỉnh sửa thực đơn tuần (chỉ bản nháp).
Future<void> showChefMenuEditorSheet(
  BuildContext context, {
  required ChefMenusBloc bloc,
  required String classroomId,
  required String classroomName,
  required List<KitchenDish> dishes,
  KitchenWeeklyMenu? existing,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _MenuEditorBody(
      bloc: bloc,
      classroomId: classroomId,
      classroomName: classroomName,
      dishes: dishes,
      existing: existing,
    ),
  );
}

class _MenuEditorBody extends StatefulWidget {
  const _MenuEditorBody({
    required this.bloc,
    required this.classroomId,
    required this.classroomName,
    required this.dishes,
    this.existing,
  });

  final ChefMenusBloc bloc;
  final String classroomId;
  final String classroomName;
  final List<KitchenDish> dishes;
  final KitchenWeeklyMenu? existing;

  @override
  State<_MenuEditorBody> createState() => _MenuEditorBodyState();
}

class _MenuEditorBodyState extends State<_MenuEditorBody> {
  late DateTime _monday = snapToMonday(widget.existing?.startDate ?? SchoolTime.now());
  late String _dietaryType = widget.existing?.dietaryType ?? 'standard';
  late final TextEditingController _notesCtrl = TextEditingController(text: widget.existing?.medicalNotes ?? '');
  String _activeDay = 'monday';
  late final Map<String, Map<String, KitchenMenuMealItem?>> _slots = _initSlots();
  bool _dirty = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _notesCtrl.addListener(_onNotesChanged);
  }

  void _onNotesChanged() {
    final initial = widget.existing?.medicalNotes ?? '';
    if (!_dirty && _notesCtrl.text != initial) {
      setState(() => _dirty = true);
    }
  }

  KitchenMenuDay? _existingDay(String dayOfWeek) {
    for (final d in widget.existing?.days ?? const <KitchenMenuDay>[]) {
      if (d.dayOfWeek == dayOfWeek) return d;
    }
    return null;
  }

  Map<String, Map<String, KitchenMenuMealItem?>> _initSlots() {
    final map = <String, Map<String, KitchenMenuMealItem?>>{};
    for (final day in _weekdays) {
      final found = _existingDay(day);
      map[day] = {
        'breakfast': found?.breakfast.items.firstOrNull,
        'morningSnack': found?.morningSnack.items.firstOrNull,
        'lunchMain': found?.lunch.mainDishes.firstOrNull,
        'lunchStirFry': found?.lunch.stirFryDishes.firstOrNull,
        'lunchSoup': found?.lunch.soupDishes.firstOrNull,
        'lunchDessert': found?.lunch.desserts.firstOrNull,
        'afternoonSnack': found?.afternoonSnack.items.firstOrNull,
        'dinner': found?.dinner.items.firstOrNull,
      };
    }
    return map;
  }

  @override
  void dispose() {
    _notesCtrl.removeListener(_onNotesChanged);
    _notesCtrl.dispose();
    super.dispose();
  }

  List<KitchenMenuMealItem> _mergeSlot(KitchenMenuMealItem? primary, List<KitchenMenuMealItem>? original) {
    final tail = (original != null && original.length > 1) ? original.sublist(1) : const <KitchenMenuMealItem>[];
    if (primary == null) return tail;
    return [
      primary,
      for (final item in tail)
        if (primary.dishId == null || item.dishId != primary.dishId) item,
    ];
  }

  List<KitchenMenuDay> _buildDays() {
    final days = <KitchenMenuDay>[
      for (final day in _weekdays)
        () {
          final existing = _existingDay(day);
          final slots = _slots[day]!;
          return KitchenMenuDay(
            dayOfWeek: day,
            date: existing?.date,
            breakfast: KitchenMenuMeal(
              items: _mergeSlot(slots['breakfast'], existing?.breakfast.items),
              notes: existing?.breakfast.notes ?? '',
            ),
            morningSnack: KitchenMenuMeal(
              items: _mergeSlot(slots['morningSnack'], existing?.morningSnack.items),
              notes: existing?.morningSnack.notes ?? '',
            ),
            lunch: KitchenMenuLunch(
              mainDishes: _mergeSlot(slots['lunchMain'], existing?.lunch.mainDishes),
              stirFryDishes: _mergeSlot(slots['lunchStirFry'], existing?.lunch.stirFryDishes),
              soupDishes: _mergeSlot(slots['lunchSoup'], existing?.lunch.soupDishes),
              desserts: _mergeSlot(slots['lunchDessert'], existing?.lunch.desserts),
              notes: existing?.lunch.notes ?? '',
            ),
            afternoonSnack: KitchenMenuMeal(
              items: _mergeSlot(slots['afternoonSnack'], existing?.afternoonSnack.items),
              notes: existing?.afternoonSnack.notes ?? '',
            ),
            dinner: KitchenMenuMeal(
              items: _mergeSlot(slots['dinner'], existing?.dinner.items),
              notes: existing?.dinner.notes ?? '',
            ),
          );
        }(),
      // Bảo toàn Thứ Bảy và mọi ngày bổ sung đã có trên thực đơn gốc (không âm thầm cắt bỏ khi sửa).
      for (final extra in widget.existing?.days ?? const <KitchenMenuDay>[])
        if (!_weekdays.contains(extra.dayOfWeek)) extra,
    ];
    return days;
  }

  void _save() {
    if (_submitting) return;
    final days = _buildDays();
    final hasAnyDish = days.any(
      (d) =>
          !d.breakfast.isEmpty ||
          !d.morningSnack.isEmpty ||
          d.lunch.mainDishes.isNotEmpty ||
          d.lunch.stirFryDishes.isNotEmpty ||
          d.lunch.soupDishes.isNotEmpty ||
          d.lunch.desserts.isNotEmpty ||
          !d.afternoonSnack.isEmpty ||
          !d.dinner.isEmpty,
    );
    if (!hasAnyDish) {
      setState(() => _error = context.l10n.kitchErrMenuNoDish);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    if (widget.existing == null) {
      widget.bloc.add(
        ChefMenuCreated(
          classroomId: widget.classroomId,
          startDateKey: SchoolTime.dateKey(_monday),
          days: days,
          dietaryType: _dietaryType,
          medicalNotes: _notesCtrl.text.trim(),
        ),
      );
    } else {
      widget.bloc.add(
        ChefMenuUpdated(
          menuId: widget.existing!.id,
          days: days,
          dietaryType: _dietaryType,
          medicalNotes: _notesCtrl.text.trim(),
          allergensExcluded: widget.existing!.allergensExcluded,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final daySlots = _slots[_activeDay]!;

    return BlocListener<ChefMenusBloc, ChefMenusState>(
      bloc: widget.bloc,
      listenWhen: (prev, curr) => _submitting && prev.submitStatus != curr.submitStatus,
      listener: (context, state) {
        if (state.submitStatus == SubmitStatus.success) {
          setState(() {
            _dirty = false;
            _submitting = false;
          });
          if (mounted) Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _submitting = false;
            _error = state.submitFailure != null ? failureMessage(l10n, state.submitFailure!) : null;
          });
        }
      },
      child: FormGuardScope(
        isDirty: _dirty && !_submitting,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? l10n.kitchCreateMenuTitle(widget.classroomName)
                    : l10n.kitchEditMenuTitle(widget.classroomName),
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (widget.existing == null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month_rounded),
                  title: Text(l10n.kitchMenuMondayStart(Formatters.date(_monday), isoWeekNumber(_monday))),
                  trailing: TextButton(
                    onPressed: _submitting
                        ? null
                        : () async {
                            final picked = await pickAppDate(context, initial: _monday);
                            if (picked != null && mounted) {
                              setState(() {
                                _monday = snapToMonday(picked);
                                _dirty = true;
                              });
                            }
                          },
                    child: Text(l10n.kitchBtnChangeWeek),
                  ),
                ),
              DropdownButtonFormField<String>(
                initialValue: _dietaryType,
                decoration: InputDecoration(labelText: l10n.kitchFieldDietaryType),
                items: [
                  DropdownMenuItem(value: 'standard', child: Text(l10n.kitchDietStandard)),
                  DropdownMenuItem(value: 'allergy_adjusted', child: Text(l10n.kitchDietAllergyAdjusted)),
                  DropdownMenuItem(value: 'medical_diet', child: Text(l10n.kitchDietMedical)),
                  DropdownMenuItem(value: 'custom', child: Text(l10n.kitchDietCustom)),
                ],
                onChanged: _submitting
                    ? null
                    : (v) {
                        if (v != null) {
                          setState(() {
                            _dietaryType = v;
                            _dirty = true;
                          });
                        }
                      },
              ),
              const SizedBox(height: AppSpacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final day in _weekdays) ...[
                      AppFilterChip(
                        label: KitchenMenuDay.dayLabel(day),
                        selected: _activeDay == day,
                        onSelected: (_) => setState(() => _activeDay = day),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchMealBreakfast,
                value: daySlots['breakfast'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['breakfast'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchMealMorningSnack,
                value: daySlots['morningSnack'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['morningSnack'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchSlotLunchMain,
                value: daySlots['lunchMain'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['lunchMain'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchSlotLunchStirFry,
                value: daySlots['lunchStirFry'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['lunchStirFry'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchSlotLunchSoup,
                value: daySlots['lunchSoup'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['lunchSoup'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchSlotLunchDessert,
                value: daySlots['lunchDessert'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['lunchDessert'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.kitchMealAfternoonSnack,
                value: daySlots['afternoonSnack'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['afternoonSnack'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.xs),
              _DishDropdown(
                dayKey: _activeDay,
                label: l10n.nutritionMealDinner,
                value: daySlots['dinner'],
                dishes: widget.dishes,
                onChanged: (v) => setState(() {
                  daySlots['dinner'] = v;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.kitchFieldMedicalAllergyNote,
                controller: _notesCtrl,
                maxLines: 2,
                errorText: _error,
              ),
              BlocBuilder<ChefMenusBloc, ChefMenusState>(
                bloc: widget.bloc,
                buildWhen: (a, b) =>
                    a.checkedWarnings != b.checkedWarnings ||
                    a.hasCheckedAllergies != b.hasCheckedAllergies ||
                    a.submitStatus != b.submitStatus,
                builder: (context, menuState) {
                  if (!menuState.hasCheckedAllergies) return const SizedBox.shrink();
                  final warnings = menuState.checkedWarnings;
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      warnings.isEmpty
                          ? l10n.kitchAllergyCheckSafeTitle
                          : warnings
                                .take(8)
                                .map(
                                  (w) => l10n.kitchAllergyCheckLine(
                                    w.studentName,
                                    KitchenAllergenCatalog.label(w.allergenMatched),
                                    KitchenAllergyItem.labelForSeverity(w.severity),
                                    w.dishName,
                                    KitchenMenuDay.dayLabel(w.dayOfWeek),
                                  ),
                                )
                                .join('\n'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: warnings.isEmpty ? theme.colorScheme.primary : theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              BlocBuilder<ChefMenusBloc, ChefMenusState>(
                bloc: widget.bloc,
                buildWhen: (a, b) => a.submitStatus != b.submitStatus,
                builder: (context, menuState) {
                  final blocBusy = _submitting || menuState.submitStatus == SubmitStatus.submitting;
                  return Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n.kitchBtnCheckAllergies,
                          icon: Icons.health_and_safety_outlined,
                          variant: AppButtonVariant.outlined,
                          onPressed: blocBusy
                              ? null
                              : () {
                                  widget.bloc.add(
                                    ChefMenuAllergiesChecked(classroomId: widget.classroomId, days: _buildDays()),
                                  );
                                },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppButton(
                          label: l10n.kitchBtnSaveMenu,
                          icon: Icons.save_outlined,
                          onPressed: blocBusy ? null : _save,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DishDropdown extends StatelessWidget {
  const _DishDropdown({
    required this.dayKey,
    required this.label,
    required this.value,
    required this.dishes,
    required this.onChanged,
  });

  final String dayKey;
  final String label;
  final KitchenMenuMealItem? value;
  final List<KitchenDish> dishes;
  final ValueChanged<KitchenMenuMealItem?> onChanged;

  @override
  Widget build(BuildContext context) {
    final currentId = dishes.any((d) => d.id == value?.dishId) ? value?.dishId : null;
    return DropdownButtonFormField<String?>(
      key: ValueKey('$dayKey-$label-${currentId ?? ''}'),
      initialValue: currentId,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<String?>(value: null, child: Text(context.l10n.kitchDropdownUnselected)),
        for (final d in dishes)
          DropdownMenuItem<String?>(
            value: d.id,
            child: AppReadableText(
              '${d.name} (${d.calories.round()} kcal)',
              preferSingleLine: true,
              minSingleLineScale: 0.88,
            ),
          ),
      ],
      onChanged: (id) {
        if (id == null) {
          onChanged(null);
          return;
        }
        final dish = dishes.firstWhere((d) => d.id == id);
        onChanged(KitchenMenuMealItem(dishId: dish.id, dishName: dish.name, calories: dish.calories));
      },
    );
  }
}
