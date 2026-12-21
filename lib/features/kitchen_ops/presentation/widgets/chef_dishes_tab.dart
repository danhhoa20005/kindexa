import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_dish_editor_sheet.dart';
import 'chef_meal_dish_detail_sheet.dart';

/// Nhánh 2 của Tab 2: Danh mục món ăn tìm kiếm được, gắn thẻ dị nguyên & dinh dưỡng (`CH02`/`CH03`).
class ChefDishesTab extends StatefulWidget {
  const ChefDishesTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefMenusState state;
  final bool isKitchenHelper;

  @override
  State<ChefDishesTab> createState() => _ChefDishesTabState();
}

class _ChefDishesTabState extends State<ChefDishesTab> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ChefMenusBloc>();
    final busy = widget.state.submitStatus == SubmitStatus.submitting;
    final hasFilter = _searchCtrl.text.trim().isNotEmpty || widget.state.dishCategory != null;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.kitchSearchDishesHint,
          onChanged: (q) => bloc.add(ChefDishesFiltered(search: q, category: widget.state.dishCategory)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            AppFilterChip(
              label: l10n.kitchFilterAll,
              selected: widget.state.dishCategory == null,
              onSelected: (_) => bloc.add(ChefDishesFiltered(search: _searchCtrl.text)),
            ),
            for (final code in KitchenDishCategoryCatalog.codes)
              AppFilterChip(
                label: KitchenDishCategoryCatalog.label(code),
                selected: widget.state.dishCategory == code,
                onSelected: (_) => bloc.add(ChefDishesFiltered(search: _searchCtrl.text, category: code)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!widget.isKitchenHelper) ...[
          AppButton(
            label: l10n.kitchAddDishTitle,
            icon: Icons.add_rounded,
            onPressed: busy ? null : () => showChefDishEditorSheet(context, bloc: bloc),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.state.dishesFailure != null) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.commonStaleData,
            message: failureMessage(l10n, widget.state.dishesFailure!),
            action: AppButton(
              label: l10n.kitchRetry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: () =>
                  bloc.add(ChefDishesFiltered(search: _searchCtrl.text, category: widget.state.dishCategory)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (widget.state.dishes.isEmpty)
          hasFilter
              ? AppFilterEmptyState(
                  title: l10n.kitchDishesFilterEmptyTitle,
                  message: l10n.kitchDishesFilterEmptyMsg,
                  clearLabel: l10n.kitchClearFilter,
                  onClearFilter: () {
                    _searchCtrl.clear();
                    bloc.add(const ChefDishesFiltered());
                  },
                )
              : AppEmptyState(title: l10n.kitchDishesEmptyTitle, icon: Icons.restaurant_menu_rounded)
        else
          for (final dish in widget.state.dishes) ...[
            _DishCard(dish: dish, isKitchenHelper: widget.isKitchenHelper, busy: busy),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard({required this.dish, required this.isKitchenHelper, required this.busy});

  final KitchenDish dish;
  final bool isKitchenHelper;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<ChefMenusBloc>();
    return AppCard(
      onTap: () => showChefDishDetailSheet(context, dish: dish),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(dish.name, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${l10n.kitchDishCardSubtitle(KitchenDishCategoryCatalog.label(dish.category), dish.servingSizeGram.round())}'
              '${dish.ingredients.isNotEmpty ? l10n.kitchDishIngCountSuffix(dish.ingredients.length) : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: dish.calories > 0
                ? AppStatusChip(label: '${dish.calories.round()} kcal', tone: StatusTone.primary, dense: true)
                : AppStatusChip(label: l10n.kitchDetails, tone: StatusTone.neutral, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (!dish.hasNutritionData)
                AppStatusChip(label: l10n.kitchNoNutritionData, tone: StatusTone.neutral, dense: true)
              else ...[
                if (dish.protein > 0)
                  AppStatusChip(label: l10n.kitchMacroProtein(dish.protein), tone: StatusTone.info, dense: true),
                if (dish.fat > 0)
                  AppStatusChip(label: l10n.kitchMacroFat(dish.fat), tone: StatusTone.warning, dense: true),
                if (dish.carbs > 0)
                  AppStatusChip(label: l10n.kitchMacroCarbs(dish.carbs), tone: StatusTone.neutral, dense: true),
              ],
              for (final a in dish.allergens)
                AppStatusChip(
                  label: KitchenAllergenCatalog.label(a),
                  tone: StatusTone.danger,
                  icon: Icons.warning_amber_rounded,
                  dense: true,
                ),
            ],
          ),
          if (!isKitchenHelper) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppButton(
                  label: l10n.kitchEdit,
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy ? null : () => showChefDishEditorSheet(context, bloc: bloc, existing: dish),
                ),
                AppButton(
                  label: l10n.kitchDelete,
                  icon: Icons.delete_outline_rounded,
                  variant: AppButtonVariant.danger,
                  expand: false,
                  onPressed: busy ? null : () => _confirmDelete(context, bloc),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ChefMenusBloc bloc) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.kitchDeleteDishConfirmTitle(dish.name),
      message: l10n.kitchDeleteDishConfirmMsg,
      confirmLabel: l10n.kitchConfirmDelete,
      destructive: true,
    );
    if (ok && context.mounted) bloc.add(ChefDishDeleted(dish.id));
  }
}
