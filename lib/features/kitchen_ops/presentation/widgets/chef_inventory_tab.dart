import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_ingredient_detail_sheet.dart';
import 'chef_ingredient_sheet.dart';
import 'chef_inventory_import_export_sheets.dart';
import 'chef_inventory_lot_card.dart';
import 'chef_kitchen_history_sheet.dart';

enum _InventoryFilter { all, lowStock, expiring, expired }

/// Nhánh 2 của Tab 3: Kho FEFO tìm kiếm/lọc được (`CH06`), drill-down nguyên liệu (`CH07`) & lối mở Lịch sử bếp (`CH11`).
class ChefInventoryTab extends StatefulWidget {
  const ChefInventoryTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefSafetyInventoryState state;
  final bool isKitchenHelper;

  @override
  State<ChefInventoryTab> createState() => _ChefInventoryTabState();
}

class _ChefInventoryTabState extends State<ChefInventoryTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _InventoryFilter _filter = _InventoryFilter.all;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesQuery(KitchenInventoryLot lot, KitchenIngredient? ing) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return lot.ingredientName.toLowerCase().contains(q) ||
        lot.batchNumber.toLowerCase().contains(q) ||
        lot.supplierName.toLowerCase().contains(q) ||
        (ing?.code.toLowerCase().contains(q) ?? false) ||
        (ing?.name.toLowerCase().contains(q) ?? false);
  }

  List<KitchenInventoryLot> _filterLots(Map<String, KitchenIngredient> ingById) {
    final alerts = widget.state.inventoryAlerts;
    final lowIds = alerts.lowStockAlerts.map((a) => a.ingredientId).toSet();
    final expiringIds = alerts.expiringItems.map((l) => l.id).toSet();
    final expiredIds = alerts.expiredItems.map((l) => l.id).toSet();
    return widget.state.inventoryLots
        .where((lot) {
          if (!_matchesQuery(lot, ingById[lot.ingredientId])) return false;
          return switch (_filter) {
            _InventoryFilter.all => true,
            _InventoryFilter.lowStock => lowIds.contains(lot.ingredientId),
            _InventoryFilter.expiring => lot.status == 'near_expiry' || expiringIds.contains(lot.id),
            _InventoryFilter.expired => lot.status == 'expired' || expiredIds.contains(lot.id),
          };
        })
        .toList(growable: false);
  }

  List<KitchenLowStockAlert> _zeroLotLowStocks(Map<String, KitchenIngredient> ingById) {
    if (_filter != _InventoryFilter.lowStock) return const [];
    final lotIngIds = widget.state.inventoryLots.map((l) => l.ingredientId).toSet();
    final q = _query.trim().toLowerCase();
    return widget.state.inventoryAlerts.lowStockAlerts
        .where((a) {
          if (lotIngIds.contains(a.ingredientId)) return false;
          if (q.isEmpty) return true;
          final ing = ingById[a.ingredientId];
          return a.name.toLowerCase().contains(q) ||
              a.code.toLowerCase().contains(q) ||
              (ing?.code.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final busy = state.submitStatus == SubmitStatus.submitting || state.hasUnknownWrite;
    final alerts = state.inventoryAlerts;
    final ingById = {for (final i in state.ingredients) i.id: i};
    final filteredLots = _filterLots(ingById);
    final zeroLotLows = _zeroLotLowStocks(ingById);
    final hasFilter = _query.trim().isNotEmpty || _filter != _InventoryFilter.all;
    final hasAnySourceData = state.inventoryLots.isNotEmpty || alerts.lowStockAlerts.isNotEmpty;
    final filterChips = [
      (_InventoryFilter.all, l10n.kitchFilterAll),
      (_InventoryFilter.lowStock, l10n.kitchFilterLowStock),
      (_InventoryFilter.expiring, l10n.kitchFilterExpiring),
      (_InventoryFilter.expired, l10n.kitchFilterExpired),
    ];

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.kitchStatLots,
              value: '${state.inventoryLots.length}',
              accentColor: theme.colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.kitchStatAlerts,
              value: '${alerts.totalCount}',
              accentColor: alerts.expiredItems.isNotEmpty
                  ? sem.danger
                  : (alerts.totalCount > 0 ? sem.warning : sem.success),
            ),
            HnStatItem(label: l10n.kitchStatIngredients, value: '${state.ingredients.length}', accentColor: sem.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.hasPartialLoadErrors) ...[
          LucianInlineAlert(
            tone: LucianAlertTone.warning,
            title: l10n.kitchPartialInventoryTitle,
            message: l10n.kitchPartialLoadListMsg(state.partialLoadErrors.join(', ')),
            action: AppButton(
              label: l10n.kitchRetry,
              icon: Icons.refresh_rounded,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: () => bloc.add(const ChefSafetyInventoryRefreshed()),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (alerts.totalCount > 0) ...[ChefInventoryAlertsStrip(alerts: alerts), const SizedBox(height: AppSpacing.sm)],
        if (!widget.isKitchenHelper) ...[
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: l10n.kitchBtnImportStock,
                icon: Icons.move_to_inbox_rounded,
                expand: false,
                onPressed: busy || state.ingredients.isEmpty
                    ? null
                    : () => showImportInventorySheet(
                        context,
                        bloc: bloc,
                        ingredients: state.ingredients,
                        suppliers: state.suppliers,
                      ),
              ),
              AppButton(
                label: l10n.kitchBtnExportFefo,
                icon: Icons.outbox_rounded,
                variant: AppButtonVariant.tonal,
                expand: false,
                onPressed: busy || state.ingredients.isEmpty
                    ? null
                    : () => showExportInventorySheet(
                        context,
                        bloc: bloc,
                        ingredients: state.ingredients,
                        inventoryLots: state.inventoryLots,
                      ),
              ),
              AppButton(
                label: l10n.kitchBtnAddIngredient,
                icon: Icons.egg_alt_outlined,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: busy ? null : () => showCreateIngredientSheet(context, bloc: bloc),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.kitchSearchInventoryHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (f, label) in filterChips) ...[
                AppFilterChip(label: label, selected: _filter == f, onSelected: (_) => setState(() => _filter = f)),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        AppSectionHeader(title: l10n.kitchInventoryLotsHeader(filteredLots.length)),
        if (filteredLots.isEmpty && zeroLotLows.isEmpty)
          hasFilter && hasAnySourceData
              ? AppFilterEmptyState(
                  title: l10n.kitchInvFilterEmptyTitle,
                  message: l10n.kitchInvFilterEmptyMsg,
                  clearLabel: l10n.kitchClearFilter,
                  onClearFilter: () {
                    _searchCtrl.clear();
                    setState(() {
                      _query = '';
                      _filter = _InventoryFilter.all;
                    });
                  },
                )
              : AppEmptyState(title: l10n.kitchInvEmptyTitle, icon: Icons.inventory_2_outlined)
        else ...[
          for (final lot in filteredLots) ...[
            ChefInventoryLotCard(
              lot: lot,
              ingredient: ingById[lot.ingredientId],
              state: state,
              isKitchenHelper: widget.isKitchenHelper,
              busy: busy,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          for (final low in zeroLotLows) ...[
            AppCard(
              onTap: () => showChefIngredientDetailSheet(
                context,
                ingredientId: low.ingredientId,
                fallbackName: low.name,
                ingredient: ingById[low.ingredientId],
                state: state,
              ),
              child: AppCardHeader(
                title: Text(low.name, style: theme.textTheme.titleMedium),
                subtitle: Text(
                  l10n.kitchZeroLotLowStockSub(
                    low.currentStock,
                    KitchenIngredient.unitLabel(low.unit),
                    low.minStockAlert,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(label: l10n.kitchFilterLowStock, tone: StatusTone.warning, dense: true),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          onTap: () => showChefKitchenHistorySheet(
            context,
            initialTab: KitchenHistoryTab.transactions,
            initialDateKey: state.dateKey,
          ),
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: sem.info),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.kitchKitchenHistoryCardTitle,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      l10n.kitchKitchenHistoryCardSub,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ],
    );
  }
}
