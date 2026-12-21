import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../bloc/chef_kitchen_history_bloc.dart';
import 'chef_kitchen_history_views.dart';

/// 4 nhánh tra cứu lịch sử bếp chỉ đọc (`CH11`).
enum KitchenHistoryTab {
  transactions,
  inspections,
  samples,
  reconciliation;

  String get label => switch (this) {
    KitchenHistoryTab.transactions => PureL10n.pKitchHistoryTabTx(),
    KitchenHistoryTab.inspections => PureL10n.pKitchHistoryTabInspections(),
    KitchenHistoryTab.samples => PureL10n.pKitchHistoryTabSamples(),
    KitchenHistoryTab.reconciliation => PureL10n.pKitchHistoryTabReconciliation(),
  };
}

/// Mở bottom sheet **Lịch sử bếp (`CH11`)** tách bạch hoàn toàn khỏi kho tồn đang hoạt động.
Future<void> showChefKitchenHistorySheet(
  BuildContext context, {
  KitchenHistoryTab initialTab = KitchenHistoryTab.transactions,
  String? initialDateKey,
  ChefKitchenHistoryBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) {
      final body = _ChefKitchenHistoryBody(initialTab: initialTab, initialDateKey: initialDateKey);
      if (bloc != null) {
        return BlocProvider<ChefKitchenHistoryBloc>.value(value: bloc, child: body);
      }
      return BlocProvider<ChefKitchenHistoryBloc>(create: (_) => sl<ChefKitchenHistoryBloc>(), child: body);
    },
  );
}

class _ChefKitchenHistoryBody extends StatefulWidget {
  const _ChefKitchenHistoryBody({required this.initialTab, this.initialDateKey});

  final KitchenHistoryTab initialTab;
  final String? initialDateKey;

  @override
  State<_ChefKitchenHistoryBody> createState() => _ChefKitchenHistoryBodyState();
}

class _ChefKitchenHistoryBodyState extends State<_ChefKitchenHistoryBody> {
  late KitchenHistoryTab _tab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ensureLoaded(_tab);
    });
  }

  void _ensureLoaded(KitchenHistoryTab tab) {
    final bloc = context.read<ChefKitchenHistoryBloc>();
    final s = bloc.state;
    switch (tab) {
      case KitchenHistoryTab.transactions:
        if (s.txStatus == LoadStatus.initial) bloc.add(const ChefKitchenHistoryTransactionsLoaded());
      case KitchenHistoryTab.inspections:
        if (s.inspectionsStatus == LoadStatus.initial) bloc.add(const ChefKitchenHistoryInspectionsLoaded());
      case KitchenHistoryTab.samples:
        if (s.samplesStatus == LoadStatus.initial) bloc.add(const ChefKitchenHistorySamplesLoaded());
      case KitchenHistoryTab.reconciliation:
        if (s.reconciliationStatus == LoadStatus.initial) {
          bloc.add(ChefKitchenHistoryReconciliationLoaded(dateKey: widget.initialDateKey));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.kitchHistorySheetTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.kitchHistorySheetSub,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    for (final t in KitchenHistoryTab.values)
                      AppFilterChip(
                        label: t.label,
                        selected: _tab == t,
                        onSelected: (_) {
                          setState(() => _tab = t);
                          _ensureLoaded(t);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          Flexible(
            child: BlocBuilder<ChefKitchenHistoryBloc, ChefKitchenHistoryState>(
              builder: (context, state) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
                child: switch (_tab) {
                  KitchenHistoryTab.transactions => KitchenHistoryTransactionsView(state: state),
                  KitchenHistoryTab.inspections => KitchenHistoryInspectionsView(state: state),
                  KitchenHistoryTab.samples => KitchenHistorySamplesView(state: state),
                  KitchenHistoryTab.reconciliation => KitchenHistoryReconciliationView(state: state),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
