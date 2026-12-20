import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/tuition_entities.dart';
import '../bloc/tuition_list_bloc.dart';
import '../widgets/tuition_cards.dart';

/// `/parent/tuition` (P05) — danh sách hóa đơn học phí của bé đang chọn (CHỈ ĐỌC):
/// thẻ tổng dư nợ pastel nắng ấm ([HnStatusHeroCard]), dải chỉ số **Lucian #098**,
/// danh sách hóa đơn nhóm trắng ([HnGroupedCard]) và khối giải thích/chi tiết khoản thu **Lucian #044**.
class TuitionListPage extends StatelessWidget {
  const TuitionListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<TuitionListBloc>();
        if (selectedId != null) bloc.add(TuitionListStarted(selectedId));
        return bloc;
      },
      child: const _TuitionListView(),
    );
  }
}

class _TuitionListView extends StatelessWidget {
  const _TuitionListView();

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<TuitionListBloc>()..add(const TuitionListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tuitionTitle)),
      body: ChildScope(
        onChanged: (child) => context.read<TuitionListBloc>().add(TuitionListStarted(child.id)),
        builder: (context, _) => Column(
          children: [
            AppResponsiveFrame(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                  buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                  builder: (ctx, childState) {
                    final child = childState.selected;
                    if (child == null) return const SizedBox.shrink();
                    return HnContextSelectorCard(
                      leading: AppAvatar(name: child.fullName, photoUrl: child.avatarUrl, size: 38),
                      title: child.fullName,
                      subtitle: child.className.isNotEmpty ? child.className : null,
                      semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                      onTap: childState.hasMultiple ? () => showChildPicker(ctx) : null,
                    );
                  },
                ),
              ),
            ),
            Expanded(
              child: BlocConsumer<TuitionListBloc, TuitionListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<TuitionListBloc>().add(const TuitionListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.tuitionEmptyTitle,
                  emptyMessage: l10n.tuitionEmptyMessage,
                  emptyIcon: Icons.receipt_long_outlined,
                  builder: (_) => AppResponsiveFrame(child: _InvoiceList(state: state)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceList extends StatefulWidget {
  const _InvoiceList({required this.state});

  final TuitionListState state;

  @override
  State<_InvoiceList> createState() => _InvoiceListState();
}

class _InvoiceListState extends State<_InvoiceList> {
  bool _explicitAllPeriods = false;
  late String? _selectedPeriod =
      widget.state.selectedPeriod ??
      TuitionListState.resolveDefaultPeriod(widget.state.invoices, widget.state.lastUpdated);
  late TuitionStatusFilter _statusFilter = widget.state.statusFilter;

  @override
  void didUpdateWidget(covariant _InvoiceList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.studentId != oldWidget.state.studentId) {
      _explicitAllPeriods = false;
      _selectedPeriod =
          widget.state.selectedPeriod ??
          TuitionListState.resolveDefaultPeriod(widget.state.invoices, widget.state.lastUpdated);
      _statusFilter = widget.state.statusFilter;
      return;
    }
    if (widget.state.selectedPeriod != oldWidget.state.selectedPeriod) {
      _selectedPeriod = _explicitAllPeriods && widget.state.selectedPeriod == null
          ? null
          : (widget.state.selectedPeriod ??
                TuitionListState.resolveDefaultPeriod(widget.state.invoices, widget.state.lastUpdated));
    }
    if (widget.state.statusFilter != oldWidget.state.statusFilter) {
      _statusFilter = widget.state.statusFilter;
    }
  }

  void _selectPeriod(String? period) {
    setState(() {
      _explicitAllPeriods = period == null;
      _selectedPeriod = period;
    });
    context.read<TuitionListBloc>().add(TuitionPeriodSelected(period));
  }

  void _selectStatusFilter(TuitionStatusFilter filter) {
    setState(() => _statusFilter = filter);
    context.read<TuitionListBloc>().add(TuitionStatusFilterChanged(filter));
  }

  void _clearAllFilters() {
    setState(() {
      _explicitAllPeriods = true;
      _selectedPeriod = null;
      _statusFilter = TuitionStatusFilter.all;
    });
    context.read<TuitionListBloc>()
      ..add(const TuitionPeriodSelected(null))
      ..add(const TuitionStatusFilterChanged(TuitionStatusFilter.all));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final state = widget.state;
    final locale = Localizations.localeOf(context).languageCode;
    final periods = state.availablePeriods;
    final scopedInvoices = state.periodInvoices(_selectedPeriod);
    final visible = state.filteredInvoicesFor(period: _selectedPeriod, filter: _statusFilter);
    final activeFiltered = visible.where((inv) => !inv.isCancelled).toList(growable: false);
    final summaryTotal = activeFiltered.fold(0, (sum, inv) => sum + inv.totalAmount);
    final summaryPaid = activeFiltered.fold(0, (sum, inv) => sum + inv.paidAmount);
    final summaryRemaining = activeFiltered.fold(0, (sum, inv) => sum + inv.remainingAmount);
    final unpaidCount = scopedInvoices.where((inv) => inv.isOutstanding).length;
    final paidCount = scopedInvoices.where((inv) => inv.status == 'paid').length;
    final filteredUnpaidCount = activeFiltered.where((inv) => inv.isOutstanding).length;
    final hasDue = summaryRemaining > 0 && filteredUnpaidCount > 0;
    final allPaid =
        activeFiltered.isNotEmpty &&
        state.invoices
            .where((inv) => !inv.isCancelled)
            .every((inv) => inv.status == 'paid' && inv.remainingAmount == 0);
    final latest = scopedInvoices.isNotEmpty
        ? scopedInvoices.first
        : (state.invoices.isNotEmpty ? state.invoices.first : null);
    final mutedBody = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45);

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      children: [
        if (activeFiltered.isNotEmpty) ...[
          HnStatusHeroCard(
            eyebrow: hasDue
                ? l10n.tuitionHeroNeedsReconcile
                : allPaid
                ? l10n.tuitionHeroSettled
                : l10n.tuitionHeroTitle,
            headline: Formatters.money(summaryRemaining, locale),
            subtitle: _statusFilter == TuitionStatusFilter.all ? l10n.tuitionSummaryDueLabel : l10n.tuitionHeroSubtitle,
            tone: hasDue
                ? HnHeroTone.warm
                : allPaid
                ? HnHeroTone.mint
                : HnHeroTone.info,
            // SECURITY/UX (Spec §11.5): không đặt linh vật bên cạnh số tiền còn nợ.
            mascotAsset: allPaid ? HoaNangKitAssets.mascotCelebrate : null,
            footer: unpaidCount > 0
                ? Text(
                    l10n.tuitionSummaryUnpaidCount(unpaidCount),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                  )
                : allPaid
                ? AppStatusChip(
                    label: l10n.tuitionSummaryAllPaid,
                    tone: StatusTone.success,
                    icon: Icons.check_circle_outline,
                    dense: true,
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          HnStatStrip(
            fitPair: true,
            items: [
              HnStatItem(label: l10n.tuitionTotalAmount, value: Formatters.money(summaryTotal, locale)),
              HnStatItem(
                label: l10n.rdTuitionPaidAmount,
                value: Formatters.money(summaryPaid, locale),
                accentColor: sem.success,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        LastUpdatedLabel(time: state.lastUpdated),
        if (periods.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    compact: true,
                    label: l10n.ptUpTuitionAllPeriods,
                    selected: _selectedPeriod == null,
                    onSelected: (_) => _selectPeriod(null),
                  ),
                ),
                for (final period in periods)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppFilterChip(
                      compact: true,
                      label: Formatters.period(period),
                      selected: _selectedPeriod == period,
                      onSelected: (_) => _selectPeriod(period),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          runSpacing: AppSpacing.xxs,
          children: [
            for (final (f, label) in [
              (TuitionStatusFilter.all, l10n.tuitionFilterAllCount(scopedInvoices.length)),
              (TuitionStatusFilter.unpaid, l10n.tuitionFilterUnpaidCount(unpaidCount)),
              (TuitionStatusFilter.paid, l10n.tuitionFilterPaidCount(paidCount)),
            ])
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.xs),
                child: AppFilterChip(
                  compact: true,
                  label: label,
                  selected: _statusFilter == f,
                  onSelected: (_) => _selectStatusFilter(f),
                ),
              ),
          ],
        ),
        AppSectionHeader(title: l10n.tuitionInvoiceListHeader, topPadding: AppSpacing.sm),
        if (visible.isEmpty)
          AppFilterEmptyState(
            title: l10n.tuitionEmptyFilterTitle,
            message: l10n.tuitionEmptyFilterMessage,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearAllFilters,
          )
        else
          HnGroupedCard(
            children: [
              for (final invoice in visible)
                _InvoiceGroupedRow(
                  invoice: invoice,
                  locale: locale,
                  onTap: () => context.push(TuitionPaths.parentDetail(invoice.id), extra: invoice),
                ),
            ],
          ),
        AppSectionHeader(title: l10n.tuitionGuideSectionHeader, topPadding: AppSpacing.md),
        LucianAccordion(
          initialOpenIndex: null,
          items: [
            if (latest != null)
              LucianAccordionItem(
                title: l10n.tuitionBreakdownAccordionTitle(l10n.tuitionPeriod(Formatters.period(latest.period))),
                subtitle: l10n.tuitionBreakdownTotalSubtitle(Formatters.money(latest.totalAmount, locale)),
                body: _buildBreakdown(context, latest, locale),
              ),
            LucianAccordionItem(
              title: l10n.tuitionPaymentGuideTitle,
              subtitle: l10n.tuitionPaymentGuideSubtitle,
              body: Text(l10n.tuitionReadOnlyNotice, style: mutedBody),
            ),
            LucianAccordionItem(
              title: l10n.tuitionDueDateNoteTitle,
              subtitle: l10n.tuitionDueDateNoteSubtitle,
              body: Text(l10n.tuitionDueDateNoteBody, style: mutedBody),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBreakdown(BuildContext context, TuitionInvoice invoice, String locale) {
    final l10n = context.l10n;
    String money(int v) => Formatters.money(v, locale);
    final rows = <(IconData, String, String)>[
      if (invoice.tuitionBase > 0) (Icons.school_outlined, l10n.tuitionBaseFee, money(invoice.tuitionBase)),
      if (invoice.mealFee > 0) (Icons.restaurant_outlined, l10n.tuitionMealFee, money(invoice.mealFee)),
      if (invoice.busFee > 0) (Icons.directions_bus_outlined, l10n.tuitionBusFee, money(invoice.busFee)),
      if (invoice.extraFee > 0) (Icons.add_circle_outline, l10n.tuitionExtraFee, money(invoice.extraFee)),
      for (final e in invoice.additionalItems) (Icons.receipt_outlined, e.name, money(e.amount)),
      if (invoice.discount > 0) (Icons.local_offer_outlined, l10n.tuitionDiscount, '-${money(invoice.discount)}'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final (icon, label, value) in rows) InfoRow(icon: icon, label: label, value: value)],
    );
  }
}

class _InvoiceGroupedRow extends StatelessWidget {
  const _InvoiceGroupedRow({required this.invoice, required this.locale, required this.onTap});

  final TuitionInvoice invoice;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final act = context.activityColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.input,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxs / 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HnIconPod.fromTone(
                asset: HoaNangKitAssets.moduleFees,
                tone: act.learning,
                size: AppSizes.avatarSm,
                iconSize: AppSizes.icon,
                borderRadius: AppRadius.sm,
                elevated: false,
                fallbackIcon: Icons.receipt_long_rounded,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.tuitionPeriod(Formatters.period(invoice.period)),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TuitionStatusChips(invoice: invoice),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${l10n.tuitionRemainingAmount}: ${Formatters.money(invoice.remainingAmount, locale)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: invoice.isOutstanding ? context.semantic.warning : context.semantic.success,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    AppReadableText(
                      '${l10n.tuitionTotalAmount}: ${Formatters.money(invoice.totalAmount, locale)}'
                      ' · ${l10n.rdTuitionPaidAmount}: ${Formatters.money(invoice.paidAmount, locale)}'
                      '${invoice.dueDate != null ? ' · ${l10n.tuitionDueDate}: ${Formatters.date(invoice.dueDate, locale)}' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      preferSingleLine: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.chevron_right_rounded, size: AppSizes.iconSm, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
