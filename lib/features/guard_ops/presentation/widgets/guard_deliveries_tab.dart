import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_logs_bloc.dart';
import 'guard_logs_sheets.dart';

/// Phân đoạn 2 của Tab 3 (**G05** + **G06**): Đơn mua hàng chờ giao, sổ xe giao hàng nhà cung cấp
/// kèm tìm kiếm, lọc trạng thái và mở chi tiết **G06** khi chạm thẻ.
class GuardDeliveriesTab extends StatefulWidget {
  const GuardDeliveriesTab({super.key, required this.state, required this.isToday});

  final GuardLogsState state;
  final bool isToday;

  @override
  State<GuardDeliveriesTab> createState() => _GuardDeliveriesTabState();
}

class _GuardDeliveriesTabState extends State<GuardDeliveriesTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _filter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _filter = 'all';
    });
  }

  bool _matchesQuery(GuardSupplierDelivery d, String needle) {
    if (needle.isEmpty) return true;
    return d.supplierName.toLowerCase().contains(needle) ||
        d.driverName.toLowerCase().contains(needle) ||
        d.orderCode.toLowerCase().contains(needle) ||
        d.phone.toLowerCase().contains(needle) ||
        d.recipientName.toLowerCase().contains(needle) ||
        d.vehiclePlate.toLowerCase().contains(needle) ||
        d.itemsDescription.toLowerCase().contains(needle);
  }

  Future<void> _confirmCheckout(BuildContext context, GuardLogsBloc bloc, GuardSupplierDelivery delivery) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.guardDeliveryCheckoutTitle,
      message: l10n.guardDeliveryCheckoutMsg(delivery.supplierName),
      confirmLabel: l10n.guardDeliveryCheckoutBtn,
      icon: Icons.logout_rounded,
    );
    if (ok && context.mounted) {
      bloc.add(GuardDeliveryCheckedOut(delivery.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardLogsBloc>();
    final theme = Theme.of(context);
    final state = widget.state;
    final sem = context.semantic;
    final needle = _query.trim().toLowerCase();
    final completedCount = state.deliveries.where((d) => !d.isInside).length;
    final filtered = state.deliveries
        .where((d) {
          if (_filter == 'inside' && !d.isInside) return false;
          if (_filter == 'completed' && d.isInside) return false;
          return _matchesQuery(d, needle);
        })
        .toList(growable: false);
    final hasActiveFilter = _filter != 'all' || needle.isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardDeliveryStatExpectedPo,
              value: '${state.expectedOrders.length}',
              accentColor: sem.info,
            ),
            HnStatItem(
              label: l10n.guardDeliveryStatTodayVehicles,
              value: '${state.deliveries.length}',
              accentColor: theme.colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.guardDeliveryStatusInside,
              value: '${state.deliveriesInsideCount}',
              accentColor: state.deliveriesInsideCount > 0 ? sem.warning : sem.success,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (widget.isToday) ...[
          AppButton(
            label: l10n.guardDeliveryLogInBtn,
            icon: Icons.local_shipping_outlined,
            loading: state.isSubmitting,
            onPressed: (state.isSubmitting || state.unknownOutcome)
                ? null
                : () => showGuardCreateDeliverySheet(context, bloc: bloc, expectedOrders: state.expectedOrders),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.expectedOrders.isNotEmpty) ...[
          AppSectionHeader(title: l10n.guardDeliveryExpectedOrdersHeader(state.expectedOrders.length)),
          for (final po in state.expectedOrders) ...[
            _ExpectedOrderCard(
              order: po,
              isToday: widget.isToday,
              busy: state.isSubmitting || state.unknownOutcome,
              onReceive: () => showGuardCreateDeliverySheet(
                context,
                bloc: bloc,
                expectedOrders: state.expectedOrders,
                initialOrder: po,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
        AppSectionHeader(title: l10n.guardDeliveryLogHeader(state.deliveries.length, state.deliveriesInsideCount)),
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.guardDeliverySearchHint,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppFilterChip(
              label: l10n.guardFilterAll,
              count: state.deliveries.length,
              selected: _filter == 'all',
              onSelected: (_) => setState(() => _filter = 'all'),
            ),
            AppFilterChip(
              label: l10n.guardDeliveryStatusInside,
              count: state.deliveriesInsideCount,
              selected: _filter == 'inside',
              onSelected: (_) => setState(() => _filter = 'inside'),
            ),
            AppFilterChip(
              label: l10n.guardDeliveryStatusDeparted,
              count: completedCount,
              selected: _filter == 'completed',
              onSelected: (_) => setState(() => _filter = 'completed'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty && hasActiveFilter)
          AppFilterEmptyState(
            title: l10n.guardDeliveryFilterEmptyTitle,
            message: l10n.guardDeliveryFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearFilters,
          )
        else if (filtered.isEmpty)
          AppCard(child: Text(l10n.guardDeliveryEmptyDay))
        else
          for (final delivery in filtered) ...[
            _DeliveryCard(
              delivery: delivery,
              busy: state.isSubmitting || state.unknownOutcome,
              onOpenDetail: () => showGuardDeliveryDetailSheet(
                context,
                delivery: delivery,
                busy: state.isSubmitting || state.unknownOutcome,
                onCheckout: delivery.isInside ? () => _confirmCheckout(context, bloc, delivery) : null,
              ),
              onCheckout: () => _confirmCheckout(context, bloc, delivery),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _ExpectedOrderCard extends StatelessWidget {
  const _ExpectedOrderCard({required this.order, required this.isToday, required this.busy, required this.onReceive});

  final GuardExpectedOrder order;
  final bool isToday;
  final bool busy;
  final VoidCallback onReceive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('${order.orderCode} · ${order.supplierName}', style: theme.textTheme.titleSmall),
            subtitle: order.itemsSummary.isEmpty
                ? null
                : AppReadableText(order.itemsSummary, preferSingleLine: false, style: theme.textTheme.bodySmall),
            trailing: order.expectedDelivery == null
                ? null
                : AppStatusChip(label: Formatters.date(order.expectedDelivery), tone: StatusTone.info, dense: true),
          ),
          if (isToday) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: l10n.guardDeliveryReceiveByPoBtn,
              icon: Icons.add_task_rounded,
              variant: AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy ? null : onReceive,
            ),
          ],
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({
    required this.delivery,
    required this.busy,
    required this.onOpenDetail,
    required this.onCheckout,
  });

  final GuardSupplierDelivery delivery;
  final bool busy;
  final VoidCallback onOpenDetail;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final platePart = delivery.vehiclePlate.isEmpty ? '' : ' · ${delivery.vehiclePlate}';
    return AppCard(
      onTap: onOpenDetail,
      semanticLabel: l10n.guardDeliveryDetailSemantic(delivery.supplierName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(delivery.supplierName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              l10n.guardDeliveryCardSubtitle(delivery.driverName, platePart, delivery.recipientName),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: delivery.isInside ? l10n.guardDeliveryStatusInside : l10n.guardDeliveryStatusDeparted,
              tone: delivery.isInside ? StatusTone.warning : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(delivery.itemsDescription, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            [
              if (delivery.orderCode.isNotEmpty) l10n.guardDeliveryPoCodePrefix(delivery.orderCode),
              l10n.guardCheckInAt(Formatters.time(delivery.checkInAt)),
              if (delivery.checkOutAt != null) l10n.guardCheckOutAt(Formatters.time(delivery.checkOutAt)),
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (delivery.isInside) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardDeliveryCheckoutBtn,
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy ? null : onCheckout,
            ),
          ],
        ],
      ),
    );
  }
}
