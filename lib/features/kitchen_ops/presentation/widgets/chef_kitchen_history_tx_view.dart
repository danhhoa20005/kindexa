import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_inventory_entities.dart';
import '../bloc/chef_kitchen_history_bloc.dart';

/// Tab 1 của `CH11`: Lịch sử xuất/nhập/hoàn trả/hủy kho theo loại & khoảng ngày.
class KitchenHistoryTransactionsView extends StatelessWidget {
  const KitchenHistoryTransactionsView({super.key, required this.state});

  final ChefKitchenHistoryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ChefKitchenHistoryBloc>();
    final theme = Theme.of(context);
    final typeOptions = <(String?, String)>[
      (null, l10n.kitchFilterAll),
      ('import', l10n.kitchBtnImportStock),
      ('export', l10n.kitchFilterExportShort),
      ('return', l10n.kitchFilterReturnShort),
      ('spoilage', l10n.kitchBtnDisposeLot),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (code, label) in typeOptions) ...[
                AppFilterChip(
                  label: label,
                  selected: state.txTypeFilter == code,
                  onSelected: (_) => bloc.add(
                    ChefKitchenHistoryTransactionsLoaded(
                      type: code,
                      startDate: state.txStartDate,
                      endDate: state.txEndDate,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _DateFilterButton(
              label: state.txStartDate == null
                  ? l10n.kitchFromDate
                  : l10n.kitchFromDateValue(Formatters.dateKeyDisplay(state.txStartDate)),
              onTap: () => _pickRangeDate(context, bloc, isStart: true),
            ),
            _DateFilterButton(
              label: state.txEndDate == null
                  ? l10n.kitchToDate
                  : l10n.kitchToDateValue(Formatters.dateKeyDisplay(state.txEndDate)),
              onTap: () => _pickRangeDate(context, bloc, isStart: false),
            ),
            if (state.txStartDate != null || state.txEndDate != null)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
                onPressed: () => bloc.add(ChefKitchenHistoryTransactionsLoaded(type: state.txTypeFilter)),
                child: Text(l10n.kitchClearDates),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.txStatus == LoadStatus.loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: AppSkeleton(itemCount: 3, showAvatar: false),
          )
        else if (state.txStatus == LoadStatus.failure && state.txFailure != null)
          AppErrorState(
            failure: state.txFailure!,
            onRetry: () => bloc.add(
              ChefKitchenHistoryTransactionsLoaded(
                type: state.txTypeFilter,
                startDate: state.txStartDate,
                endDate: state.txEndDate,
              ),
            ),
          )
        else if (state.transactions.isEmpty)
          (state.txTypeFilter != null || state.txStartDate != null || state.txEndDate != null)
              ? AppFilterEmptyState(
                  title: l10n.kitchHistoryTxFilterEmptyTitle,
                  message: l10n.kitchHistoryTxFilterEmptyMsg,
                  clearLabel: l10n.kitchClearFilter,
                  onClearFilter: () => bloc.add(const ChefKitchenHistoryTransactionsLoaded()),
                )
              : AppEmptyState(
                  title: l10n.kitchHistoryTxEmptyTitle,
                  message: l10n.kitchHistoryTxEmptyMsg,
                  icon: Icons.receipt_long_outlined,
                )
        else
          for (final tx in state.transactions) ...[
            _HistoryTxCard(tx: tx, theme: theme),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _pickRangeDate(BuildContext context, ChefKitchenHistoryBloc bloc, {required bool isStart}) async {
    final initial = SchoolTime.parseDateKey(isStart ? state.txStartDate : state.txEndDate) ?? SchoolTime.now();
    final picked = await pickAppDate(context, initial: initial);
    if (picked == null || !context.mounted) return;
    final key = SchoolTime.dateKey(picked);
    var start = isStart ? key : (state.txStartDate ?? key);
    var end = isStart ? (state.txEndDate ?? key) : key;
    if (start.compareTo(end) > 0) {
      if (isStart) {
        end = start;
      } else {
        start = end;
      }
    }
    bloc.add(ChefKitchenHistoryTransactionsLoaded(type: state.txTypeFilter, startDate: start, endDate: end));
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
      onPressed: onTap,
      icon: const Icon(Icons.calendar_today_rounded, size: 16),
      label: Text(label),
    );
  }
}

class _HistoryTxCard extends StatelessWidget {
  const _HistoryTxCard({required this.tx, required this.theme});

  final KitchenInventoryTransaction tx;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = switch (tx.type) {
      'import' || 'return' => StatusTone.success,
      'export' => StatusTone.info,
      'spoilage' => StatusTone.danger,
      _ => StatusTone.neutral,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          '${tx.ingredientName} (${tx.quantity} ${KitchenIngredient.unitLabel(tx.unit)})',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        subtitle: AppReadableText(
          [
            Formatters.dateTime(tx.createdAt),
            if (tx.batchNumber.isNotEmpty) l10n.kitchLotPrefix(tx.batchNumber),
            if (tx.performedByName.isNotEmpty) tx.performedByName,
            if (tx.reason.isNotEmpty) tx.reason,
          ].join(' · '),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          preferSingleLine: false,
        ),
        trailing: AppStatusChip(label: tx.typeLabel, tone: tone, dense: true),
      ),
    );
  }
}
