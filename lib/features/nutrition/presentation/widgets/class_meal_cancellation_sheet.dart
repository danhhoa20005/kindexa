import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/nutrition_entities.dart';

/// Mở bottom sheet giáo viên đăng ký phiếu báo cắt suất ăn lớp (`POST /nutrition/meal-cancellations`).
Future<CreateClassMealCancellationParams?> showClassMealCancellationSheet(
  BuildContext context, {
  required String classroomId,
}) {
  return showAppBottomSheet<CreateClassMealCancellationParams>(
    context,
    showCloseButton: true,
    builder: (_) => ClassMealCancellationSheet(classroomId: classroomId),
  );
}

class ClassMealCancellationSheet extends StatefulWidget {
  const ClassMealCancellationSheet({super.key, required this.classroomId});

  final String classroomId;

  @override
  State<ClassMealCancellationSheet> createState() => _ClassMealCancellationSheetState();
}

class _ClassMealCancellationSheetState extends State<ClassMealCancellationSheet> {
  late DateTime _targetDate = _tomorrowSchoolDate();
  final Set<String> _selectedMeals = {'lunch'};
  String _eventType = 'class_party';
  String _billingPolicy = 'convert_to_party_fund';
  final _reasonCtrl = TextEditingController();
  String? _mealError;

  static DateTime _tomorrowSchoolDate() {
    final now = SchoolTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  String _eventLabel(BuildContext context, String type) {
    final l10n = context.l10n;
    return switch (type) {
      'class_party' => l10n.ptUpMealCancelEventParty,
      'birthday_event' => l10n.ptUpMealCancelEventBirthday,
      'field_trip' => l10n.ptUpMealCancelEventTrip,
      'school_event' => l10n.ptUpMealCancelEventSchool,
      _ => l10n.ptUpMealCancelEventParty,
    };
  }

  void _toggleMeal(String key) {
    setState(() {
      if (_selectedMeals.contains(key)) {
        _selectedMeals.remove(key);
      } else {
        _selectedMeals.add(key);
      }
      _mealError = null;
    });
  }

  void _submit() {
    if (_selectedMeals.isEmpty) {
      setState(() => _mealError = context.l10n.ptUpMealCancelErrSelectMeal);
      return;
    }
    Navigator.of(context).pop(
      CreateClassMealCancellationParams(
        classroomId: widget.classroomId,
        targetDateKey: SchoolTime.dateKey(_targetDate),
        cancelledMeals: _selectedMeals.toList(growable: false),
        eventType: _eventType,
        title: _eventLabel(context, _eventType),
        billingPolicy: _billingPolicy,
        reason: _reasonCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = SchoolTime.now();
    final minDate = DateTime(now.year, now.month, now.day);
    final mealOptions = <(String, String)>[
      ('breakfast', l10n.nutritionMealBreakfast),
      ('morningSnack', l10n.nutritionMealMorningSnack),
      ('lunch', l10n.nutritionMealLunch),
      ('afternoonSnack', l10n.nutritionMealAfternoonSnack),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.ptUpMealCancelSheetTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.ptUpMealCancelDateLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xxs),
            AppDateSelector(
              date: _targetDate,
              first: minDate,
              last: minDate.add(const Duration(days: 60)),
              onChanged: (d) => setState(() => _targetDate = d),
            ),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _eventType,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.ptUpMealCancelEventLabel,
                prefixIcon: const Icon(Icons.celebration_outlined),
              ),
              items: [
                for (final code in const ['class_party', 'birthday_event', 'field_trip', 'school_event'])
                  DropdownMenuItem(value: code, child: Text(_eventLabel(context, code))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _eventType = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.ptUpMealCancelMealsLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final (key, label) in mealOptions)
                  AppFilterChip(
                    label: label,
                    selected: _selectedMeals.contains(key),
                    onSelected: (_) => _toggleMeal(key),
                  ),
              ],
            ),
            if (_mealError != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(_mealError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: _billingPolicy,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.ptUpMealCancelBillingLabel,
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
              ),
              items: [
                DropdownMenuItem(value: 'convert_to_party_fund', child: Text(l10n.ptUpMealCancelBillingPartyFund)),
                DropdownMenuItem(value: 'refund_to_parent', child: Text(l10n.ptUpMealCancelBillingRefund)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _billingPolicy = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: l10n.ptUpMealCancelReasonLabel,
              controller: _reasonCtrl,
              maxLines: 2,
              maxLength: 300,
              counterOnFocus: true,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: l10n.ptUpMealCancelSubmitBtn, icon: Icons.send_outlined, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
