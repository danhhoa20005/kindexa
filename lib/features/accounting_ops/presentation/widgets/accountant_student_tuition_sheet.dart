import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/tuition_ops_entities.dart';
import '../bloc/accountant_invoice_detail_bloc.dart';
import 'accounting_shared_widgets.dart';

/// Bottom sheet Hồ sơ học phí trẻ (`AC03`) qua `GET /finance/tuition/student/:studentId`.
///
/// SECURITY: Chỉ hiển thị định danh tối thiểu học sinh/lớp và lịch sử học phí đa kỳ;
/// TUYỆT ĐỐI KHÔNG chứa dữ liệu sức khỏe, dị ứng hay chăm sóc trẻ.
Future<void> showAccountantStudentTuitionSheet(
  BuildContext context, {
  required String studentId,
  required String studentName,
  required String className,
  ValueChanged<AccountantInvoice>? onSelectInvoice,
  AccountantInvoiceDetailBloc? bloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => bloc != null
        ? BlocProvider.value(
            value: bloc..add(AccountantStudentTuitionLoaded(studentId)),
            child: _StudentTuitionBody(
              studentId: studentId,
              studentName: studentName,
              className: className,
              onSelectInvoice: onSelectInvoice,
            ),
          )
        : BlocProvider(
            create: (_) => sl<AccountantInvoiceDetailBloc>()..add(AccountantStudentTuitionLoaded(studentId)),
            child: _StudentTuitionBody(
              studentId: studentId,
              studentName: studentName,
              className: className,
              onSelectInvoice: onSelectInvoice,
            ),
          ),
  );
}

class _StudentTuitionBody extends StatelessWidget {
  const _StudentTuitionBody({
    required this.studentId,
    required this.studentName,
    required this.className,
    this.onSelectInvoice,
  });

  final String studentId;
  final String studentName;
  final String className;
  final ValueChanged<AccountantInvoice>? onSelectInvoice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return BlocBuilder<AccountantInvoiceDetailBloc, AccountantInvoiceDetailState>(
      builder: (context, state) {
        final resolvedName = studentName.isNotEmpty
            ? studentName
            : (state.studentInvoices.firstOrNull?.studentName ?? l10n.acctStudentFallback);
        final resolvedClass = className.isNotEmpty ? className : (state.studentInvoices.firstOrNull?.className ?? '');

        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.xl),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCardHeader(
                  title: Text(
                    l10n.acctStudentTuitionTitle,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '$resolvedName${resolvedClass.isNotEmpty ? ' · $resolvedClass' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  ),
                  trailing: AppStatusChip(
                    dense: true,
                    label: l10n.acctTuitionScopeChip,
                    tone: StatusTone.info,
                    icon: Icons.school_outlined,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.studentStatus == LoadStatus.loading || state.studentStatus == LoadStatus.initial)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                    child: AppSkeleton(itemCount: 3, showAvatar: false),
                  )
                else if (state.studentStatus == LoadStatus.failure && state.studentFailure != null)
                  AppErrorState(
                    failure: state.studentFailure!,
                    onRetry: () =>
                        context.read<AccountantInvoiceDetailBloc>().add(AccountantStudentTuitionLoaded(studentId)),
                  )
                else if (state.studentInvoices.isEmpty)
                  AppEmptyState(
                    title: l10n.acctNoTuitionInvoicesTitle,
                    message: l10n.acctStudentNoInvoicesMsg,
                    icon: Icons.receipt_long_outlined,
                  )
                else ...[
                  AppCard(
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppCardHeader(
                          title: Text(
                            l10n.acctMultiPeriodSummary(state.studentInvoices.length),
                            style: theme.textTheme.titleSmall,
                          ),
                          trailing: AppStatusChip(
                            dense: true,
                            label: state.studentOverdueCount > 0
                                ? l10n.acctOverdueCountChip(state.studentOverdueCount)
                                : (state.studentTotalRemaining > 0 ? l10n.acctHasBalanceChip : l10n.acctFullyPaidChip),
                            tone: state.studentOverdueCount > 0
                                ? StatusTone.danger
                                : (state.studentTotalRemaining > 0 ? StatusTone.warning : StatusTone.success),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        MoneyRow(label: l10n.acctTotalBilledMulti, value: Formatters.money(state.studentTotalBilled)),
                        MoneyRow(
                          label: l10n.acctTotalCollected,
                          value: Formatters.money(state.studentTotalPaid),
                          valueColor: semantic.success,
                        ),
                        MoneyRow(
                          label: l10n.acctTotalRemainingDebt,
                          value: Formatters.money(state.studentTotalRemaining),
                          emphasize: true,
                          valueColor: state.studentTotalRemaining > 0 ? semantic.danger : semantic.success,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.acctInvoiceHistoryByPeriod, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  for (final inv in state.studentInvoices) ...[
                    _StudentInvoiceRow(
                      invoice: inv,
                      onTap: onSelectInvoice == null
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              onSelectInvoice!(inv);
                            },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StudentInvoiceRow extends StatelessWidget {
  const _StudentInvoiceRow({required this.invoice, this.onTap});

  final AccountantInvoice invoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final semantic = context.semantic;
    final statusPres = StatusPresentation.invoice(context, invoice.status);
    final overdue = invoice.isOverdue();

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.acctPeriodBadge(invoice.period), style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${invoice.className}${invoice.dueDate != null ? l10n.acctDueDatePrefix(Formatters.date(invoice.dueDate)) : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
            ),
            trailing: Wrap(
              spacing: AppSpacing.xxs,
              children: [
                statusPres.chip(dense: true),
                if (overdue) AppStatusChip(dense: true, label: l10n.acctOverdueChip, tone: StatusTone.danger),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          MoneyRow(label: l10n.acctKpiTotalBilled, value: Formatters.money(invoice.totalAmount)),
          MoneyRow(
            label: l10n.acctPaidSlashRemaining,
            value: '${Formatters.money(invoice.paidAmount)} / ${Formatters.money(invoice.remainingAmount)}',
            valueColor: invoice.remainingAmount > 0 ? semantic.danger : semantic.success,
          ),
          if (onTap != null)
            Text(
              l10n.acctTapToOpenInvoiceDetail,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary),
            ),
        ],
      ),
    );
  }
}
