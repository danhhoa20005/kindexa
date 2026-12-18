import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_tuition_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Phân mục 1 của Tab Học phí: Hóa đơn, bộ lọc lớp/trạng thái, tìm kiếm & lập hàng loạt.
class TuitionInvoicesTab extends StatelessWidget {
  const TuitionInvoicesTab({
    super.key,
    required this.state,
    required this.searchController,
    required this.onClassroomChanged,
    required this.onStatusChanged,
    required this.onSearchChanged,
    required this.onClearFilters,
    required this.onOpenBulkCreate,
    required this.onOpenInvoiceActions,
    this.onLoadMoreInvoices,
  });

  final AccountantTuitionState state;
  final TextEditingController searchController;
  final ValueChanged<String?> onClassroomChanged;
  final ValueChanged<String?> onStatusChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearFilters;
  final VoidCallback onOpenBulkCreate;
  final ValueChanged<AccountantInvoice> onOpenInvoiceActions;
  final VoidCallback? onLoadMoreInvoices;

  List<(String?, String)> _statusChoices(BuildContext context) {
    final l10n = context.l10n;
    return [
      (null, l10n.acctFilterAll),
      ('unpaid', l10n.acctStatusUnpaidFilter),
      ('partial', l10n.acctStatusPartialFilter),
      ('paid', l10n.acctStatusPaidFilter),
      ('overdue', l10n.acctOverdueChip),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isClosed = state.isPeriodClosed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.acctInvoiceListCount(state.invoiceTotal > 0 ? state.invoiceTotal : state.invoices.length),
                style: theme.textTheme.titleMedium,
              ),
            ),
            AppButton(
              label: l10n.acctBulkCreateBtn,
              icon: Icons.library_add_outlined,
              variant: AppButtonVariant.tonal,
              expand: false,
              onPressed: (isClosed || !state.canMutate) ? null : onOpenBulkCreate,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(controller: searchController, hint: l10n.acctInvoiceSearchHint, onChanged: onSearchChanged),
        const SizedBox(height: AppSpacing.sm),
        if (state.classrooms.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppFilterChip(
                  label: l10n.acctAllClassesFilter,
                  selected: state.classroomFilter == null,
                  onSelected: (_) => onClassroomChanged(null),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final cls in state.classrooms) ...[
                  AppFilterChip(
                    label: cls.name,
                    selected: state.classroomFilter == cls.id,
                    onSelected: (_) => onClassroomChanged(cls.id),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (code, label) in _statusChoices(context)) ...[
                AppFilterChip(
                  label: label,
                  selected: state.statusFilter == code,
                  onSelected: (_) => onStatusChanged(code),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.invoices.isEmpty && state.hasActiveFilters)
          AppFilterEmptyState(
            title: l10n.acctNoMatchingInvoicesTitle,
            message: l10n.acctNoMatchingInvoicesMsg,
            clearLabel: l10n.acctClearFilters,
            onClearFilter: onClearFilters,
          )
        else if (state.invoices.isEmpty)
          AppEmptyState(
            title: l10n.acctNoInvoicesInPeriodTitle,
            message: l10n.acctNoInvoicesInPeriodMsg,
            icon: Icons.receipt_long_outlined,
          )
        else
          for (final invoice in state.invoices) ...[
            _InvoiceCard(invoice: invoice, onTap: () => onOpenInvoiceActions(invoice)),
            const SizedBox(height: AppSpacing.sm),
          ],
        if (state.hasMoreInvoices || state.loadingMoreInvoices) ...[
          if (state.invoices.isEmpty) const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.acctShowingInvoicesPage(
                      state.invoices.length,
                      state.invoiceTotal,
                      state.invoicePage,
                      state.invoiceTotalPages,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.muted),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AppButton(
                  label: l10n.acctLoadMore,
                  icon: Icons.expand_more_rounded,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  loading: state.loadingMoreInvoices,
                  onPressed: state.loadingMoreInvoices ? null : onLoadMoreInvoices,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({required this.invoice, required this.onTap});

  final AccountantInvoice invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final statusPres = StatusPresentation.invoice(context, invoice.status);
    final overdue = invoice.isOverdue();

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(invoice.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              l10n.acctClassPeriodSubtitle(invoice.className, invoice.period),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: Wrap(
              spacing: AppSpacing.xxs,
              runSpacing: AppSpacing.xxs,
              children: [
                statusPres.chip(dense: true),
                if (overdue)
                  AppStatusChip(
                    dense: true,
                    label: l10n.acctOverdueChip,
                    tone: StatusTone.danger,
                    icon: Icons.warning_amber_rounded,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          MoneyRow(label: l10n.acctKpiTotalBilled, value: Formatters.money(invoice.totalAmount)),
          MoneyRow(
            label: l10n.acctCollectedShort,
            value: Formatters.money(invoice.paidAmount),
            valueColor: semantic.success,
          ),
          MoneyRow(
            label: l10n.acctRemainingToCollect,
            value: Formatters.money(invoice.remainingAmount),
            emphasize: true,
            valueColor: invoice.remainingAmount > 0 ? semantic.danger : semantic.success,
          ),
          if (invoice.dueDate != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              l10n.acctDueAndTapHint(Formatters.date(invoice.dueDate)),
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
          ],
        ],
      ),
    );
  }
}
