import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_menu_editor_sheet.dart';
import 'chef_weekly_menu_card.dart';

/// Nhánh 1 của Tab 2: Thực đơn tuần theo lớp, cảnh báo dị ứng (**Lucian #072**),
/// chi tiết món theo ngày dạng **Lucian #044** accordion, sao chép & gửi BGH duyệt.
class ChefWeeklyMenusTab extends StatelessWidget {
  const ChefWeeklyMenusTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefMenusState state;
  final bool isKitchenHelper;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ChefMenusBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final selectedClass = state.selectedClassroom;
    final alerts = state.dietaryAlerts;
    final busy = state.submitStatus == SubmitStatus.submitting;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.kitchStatClasses,
              value: '${state.classrooms.length}',
              accentColor: theme.colorScheme.primary,
            ),
            HnStatItem(label: l10n.kitchStatMenus, value: '${state.menus.length}', accentColor: sem.info),
            HnStatItem(label: l10n.kitchStatDishes, value: '${state.dishes.length}', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.classrooms.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cls in state.classrooms) ...[
                  AppFilterChip(
                    label: cls.name,
                    selected: cls.id == state.selectedClassroomId,
                    onSelected: (_) => bloc.add(ChefMenusClassroomSelected(cls.id)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.allergyLoadFailed) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.gpp_maybe_rounded,
            title: l10n.kitchAllergyFailTitle(state.failedAllergyClassroomNames.length),
            message: l10n.kitchAllergyFailMessage(
              state.failedAllergyClassroomNames.length,
              state.failedAllergyClassroomNames.join(', '),
            ),
            action: AppButton(
              label: l10n.kitchRetry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.danger,
              expand: false,
              onPressed: () {
                final classId = state.selectedClassroomId;
                if (classId != null) {
                  bloc.add(ChefMenusClassroomSelected(classId));
                } else {
                  bloc.add(const ChefMenusRefreshed());
                }
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ] else if (alerts != null && alerts.count > 0) ...[
          _DietaryAlertBanner(alerts: alerts),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.hasCheckedAllergies) ...[
          LucianInlineAlert(
            tone: state.checkedWarnings.isEmpty ? LucianAlertTone.success : LucianAlertTone.danger,
            title: state.checkedWarnings.isEmpty
                ? l10n.kitchAllergyCheckSafeTitle
                : l10n.kitchAllergyCheckFoundTitle(state.checkedWarnings.length),
            message: state.checkedWarnings.isEmpty ? l10n.kitchAllergyCheckSafeMsg : l10n.kitchAllergyCheckFoundMsg,
            details: state.checkedWarnings.isEmpty
                ? null
                : state.checkedWarnings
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
            detailsLabel: l10n.kitchViewConflictsLabel,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (!isKitchenHelper && selectedClass != null) ...[
          AppButton(
            label: l10n.kitchBtnCreateWeeklyMenu,
            icon: Icons.add_rounded,
            onPressed: busy
                ? null
                : () => showChefMenuEditorSheet(
                    context,
                    bloc: bloc,
                    classroomId: selectedClass.id,
                    classroomName: selectedClass.name,
                    dishes: state.editorDishes,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.menus.isEmpty)
          AppCard(
            child: Text(
              l10n.kitchNoMenusForClass(selectedClass?.name ?? ''),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final menu in state.menus) ...[
            ChefWeeklyMenuCard(
              menu: menu,
              classrooms: state.classrooms,
              dishes: state.editorDishes,
              isKitchenHelper: isKitchenHelper,
              busy: busy,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _DietaryAlertBanner extends StatelessWidget {
  const _DietaryAlertBanner({required this.alerts});

  final ClassroomAllergySummary alerts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocked = alerts.blockedAllergens.map(KitchenAllergenCatalog.label).join(', ');
    final details = alerts.alerts
        .take(5)
        .map(
          (student) =>
              '• ${student.studentName}: '
              '${student.allergies.map((a) => '${KitchenAllergenCatalog.label(a.allergen)} (${a.severityLabel})').join(', ')}'
              '${student.medicalNote.isNotEmpty ? ' · ${student.medicalNote}' : ''}',
        )
        .join('\n');

    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.no_meals_rounded,
      title: l10n.kitchClassAllergyBannerTitle(alerts.classroomName, alerts.count),
      message: blocked.isEmpty
          ? l10n.kitchClassAllergyBannerGeneric(alerts.count)
          : l10n.kitchClassAllergyBannerBlocked(blocked),
      details: details.isEmpty ? null : details,
      detailsLabel: l10n.kitchAllergyStudentsListLabel,
    );
  }
}
