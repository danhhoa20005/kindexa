import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_menu_editor_sheet.dart';

/// Bottom sheet sao chép thực đơn tuần sang lớp khác hoặc tuần khác (`POST /nutrition/menus/clone`).
Future<void> showChefMenuCloneSheet(
  BuildContext context, {
  required ChefMenusBloc bloc,
  required KitchenWeeklyMenu sourceMenu,
  required List<KitchenClassroomSummary> classrooms,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _MenuCloneBody(bloc: bloc, sourceMenu: sourceMenu, classrooms: classrooms),
  );
}

class _MenuCloneBody extends StatefulWidget {
  const _MenuCloneBody({required this.bloc, required this.sourceMenu, required this.classrooms});

  final ChefMenusBloc bloc;
  final KitchenWeeklyMenu sourceMenu;
  final List<KitchenClassroomSummary> classrooms;

  @override
  State<_MenuCloneBody> createState() => _MenuCloneBodyState();
}

class _MenuCloneBodyState extends State<_MenuCloneBody> {
  late String _targetClassId = widget.classrooms.any((c) => c.id == widget.sourceMenu.classroomId)
      ? widget.sourceMenu.classroomId
      : (widget.classrooms.isNotEmpty ? widget.classrooms.first.id : '');
  late DateTime _targetMonday = () {
    final base = widget.sourceMenu.startDate ?? SchoolTime.now();
    final schoolBase = base.isUtc ? SchoolTime.toSchool(base) : base;
    return snapToMonday(DateTime(schoolBase.year, schoolBase.month, schoolBase.day + 7));
  }();

  void _submit() {
    if (_targetClassId.isEmpty) return;
    final friday = DateTime(_targetMonday.year, _targetMonday.month, _targetMonday.day + 4);
    widget.bloc.add(
      ChefMenuCloned(
        sourceMenuId: widget.sourceMenu.id,
        targetClassroomId: _targetClassId,
        targetWeekNumber: isoWeekNumber(_targetMonday),
        targetSchoolYear: schoolYearForDate(_targetMonday),
        targetStartDateKey: SchoolTime.dateKey(_targetMonday),
        targetEndDateKey: SchoolTime.dateKey(friday),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final friday = DateTime(_targetMonday.year, _targetMonday.month, _targetMonday.day + 4);
    final week = isoWeekNumber(_targetMonday);

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
          Text(l10n.kitchCloneMenuTitle(widget.sourceMenu.weekNumber), style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.kitchCloneMenuSubtitle(widget.sourceMenu.className),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _targetClassId.isEmpty ? null : _targetClassId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.kitchFieldTargetClass),
            items: [for (final cls in widget.classrooms) DropdownMenuItem(value: cls.id, child: Text(cls.name))],
            onChanged: (v) {
              if (v != null) setState(() => _targetClassId = v);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Builder(
            builder: (context) {
              final compact =
                  MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(1) >= 1.35;
              final pickBtn = TextButton(
                onPressed: () async {
                  final picked = await pickAppDate(context, initial: _targetMonday);
                  if (picked != null && mounted) setState(() => _targetMonday = snapToMonday(picked));
                },
                child: Text(l10n.kitchBtnPickWeek),
              );
              final info = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.kitchWeekDateRange(week, Formatters.date(_targetMonday), Formatters.date(friday)),
                    style: theme.textTheme.bodyLarge,
                  ),
                  Text(
                    l10n.kitchSchoolYearLabel(schoolYearForDate(_targetMonday)),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              );
              if (compact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.date_range_rounded)),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: info),
                      ],
                    ),
                    Align(alignment: Alignment.centerRight, child: pickBtn),
                  ],
                );
              }
              return Row(
                children: [
                  const Icon(Icons.date_range_rounded),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: info),
                  const SizedBox(width: AppSpacing.xs),
                  pickBtn,
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.kitchBtnCloneMenu,
            icon: Icons.copy_rounded,
            onPressed: _targetClassId.isEmpty ? null : _submit,
          ),
        ],
      ),
    );
  }
}
