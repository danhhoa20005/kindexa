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
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../domain/entities/guard_logs_entities.dart';
import '../bloc/guard_logs_bloc.dart';
import 'guard_logs_sheets.dart';

/// Phân đoạn 1 của Tab 3 (**G05** + **G06**): Sổ khách ra vào trường với tìm kiếm, lọc trạng thái
/// và mở chi tiết khách **G06** khi chạm thẻ.
class GuardVisitorsTab extends StatefulWidget {
  const GuardVisitorsTab({super.key, required this.state, required this.isToday});

  final GuardLogsState state;
  final bool isToday;

  @override
  State<GuardVisitorsTab> createState() => _GuardVisitorsTabState();
}

class _GuardVisitorsTabState extends State<GuardVisitorsTab> {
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

  bool _matchesQuery(GuardVisitor v, String needle) {
    if (needle.isEmpty) return true;
    return v.fullName.toLowerCase().contains(needle) ||
        v.organization.toLowerCase().contains(needle) ||
        v.badgeNumber.toLowerCase().contains(needle) ||
        v.phone.toLowerCase().contains(needle) ||
        v.hostName.toLowerCase().contains(needle) ||
        v.vehiclePlate.toLowerCase().contains(needle) ||
        v.purpose.toLowerCase().contains(needle);
  }

  Future<void> _confirmCheckout(BuildContext context, GuardLogsBloc bloc, GuardVisitor visitor) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.guardVisitorCheckoutConfirmTitle,
      message: l10n.guardVisitorCheckoutCampusConfirmMsg(visitor.fullName),
      confirmLabel: l10n.guardVisitorCheckoutBtn,
      icon: Icons.logout_rounded,
    );
    if (ok && context.mounted) {
      bloc.add(GuardVisitorCheckedOut(visitor.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<GuardLogsBloc>();
    final state = widget.state;
    final needle = _query.trim().toLowerCase();
    final filtered = state.visitors
        .where((v) {
          if (_filter == 'inside' && !v.isInside) return false;
          if (_filter == 'checked_out' && !v.isCheckedOut) return false;
          return _matchesQuery(v, needle);
        })
        .toList(growable: false);

    final sem = context.semantic;
    final checkedOutCount = state.visitors.where((v) => v.isCheckedOut).length;
    final hasActiveFilter = _filter != 'all' || needle.isNotEmpty;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(
              label: l10n.guardVisitorStatTotal,
              value: '${state.visitors.length}',
              accentColor: Theme.of(context).colorScheme.primary,
            ),
            HnStatItem(
              label: l10n.guardVisitorStatInside,
              value: '${state.visitorsInsideCount}',
              accentColor: sem.info,
            ),
            HnStatItem(label: l10n.guardVisitorStatOut, value: '$checkedOutCount', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (widget.isToday) ...[
          AppButton(
            label: l10n.guardVisitorLogInBtn,
            icon: Icons.person_add_alt_1_rounded,
            loading: state.isSubmitting,
            onPressed: (state.isSubmitting || state.unknownOutcome)
                ? null
                : () => showGuardCreateVisitorSheet(context, bloc: bloc),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.guardVisitorSearchHint,
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.guardFilterAll,
                count: state.visitors.length,
                selected: _filter == 'all',
                onSelected: (_) => setState(() => _filter = 'all'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardVisitorStatusInside,
                count: state.visitorsInsideCount,
                selected: _filter == 'inside',
                onSelected: (_) => setState(() => _filter = 'inside'),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppFilterChip(
                label: l10n.guardVisitorStatusCheckedOut,
                count: checkedOutCount,
                selected: _filter == 'checked_out',
                onSelected: (_) => setState(() => _filter = 'checked_out'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty && hasActiveFilter)
          AppFilterEmptyState(
            title: l10n.guardVisitorFilterEmptyTitle,
            message: l10n.guardVisitorFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearFilters,
          )
        else if (filtered.isEmpty)
          AppCard(child: Text(l10n.guardVisitorEmptyDay))
        else
          for (final visitor in filtered) ...[
            _VisitorCard(
              visitor: visitor,
              currentDateKey: state.dateKey,
              busy: state.isSubmitting || state.unknownOutcome,
              onOpenDetail: () => showGuardVisitorDetailSheet(
                context,
                visitor: visitor,
                busy: state.isSubmitting || state.unknownOutcome,
                onCheckout: visitor.isInside ? () => _confirmCheckout(context, bloc, visitor) : null,
              ),
              onCheckout: () => _confirmCheckout(context, bloc, visitor),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _VisitorCard extends StatelessWidget {
  const _VisitorCard({
    required this.visitor,
    required this.currentDateKey,
    required this.busy,
    required this.onOpenDetail,
    required this.onCheckout,
  });

  final GuardVisitor visitor;
  final String currentDateKey;
  final bool busy;
  final VoidCallback onOpenDetail;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isOverduePriorDay =
        visitor.isInside &&
        visitor.visitDate.isNotEmpty &&
        currentDateKey.isNotEmpty &&
        visitor.visitDate != currentDateKey;
    final checkInLabel = isOverduePriorDay
        ? '${Formatters.dateKeyDisplay(visitor.visitDate)} ${Formatters.time(visitor.checkInAt)}'
        : Formatters.time(visitor.checkInAt);

    return AppCard(
      onTap: onOpenDetail,
      semanticLabel: l10n.guardVisitorDetailSemantic(visitor.fullName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(visitor.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${l10n.guardHostPrefix(visitor.hostName)}${visitor.organization.isEmpty ? '' : ' · ${visitor.organization}'}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: visitor.isInside
                  ? (isOverduePriorDay
                        ? '${l10n.guardVisitorStatusInside} (${Formatters.dateKeyDisplay(visitor.visitDate)})'
                        : l10n.guardVisitorStatusInside)
                  : l10n.guardVisitorStatusCheckedOut,
              tone: visitor.isInside ? (isOverduePriorDay ? StatusTone.warning : StatusTone.info) : StatusTone.success,
              dense: true,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(visitor.purpose, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            [
              l10n.guardCheckInAt(checkInLabel),
              if (visitor.checkOutAt != null) l10n.guardCheckOutAt(Formatters.time(visitor.checkOutAt)),
              if (visitor.allowedArea.isNotEmpty) visitor.allowedArea,
              if (visitor.identityLast4.isNotEmpty) l10n.guardIdLast4Chip(visitor.identityLast4),
              if (visitor.vehiclePlate.isNotEmpty) visitor.vehiclePlate,
              if (visitor.badgeNumber.isNotEmpty) l10n.guardBadgeShortPrefix(visitor.badgeNumber),
            ].join(' · '),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (visitor.isInside) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: l10n.guardVisitorCheckoutBtn,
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
