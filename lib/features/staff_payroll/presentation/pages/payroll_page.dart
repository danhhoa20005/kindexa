import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/privacy_mask_widgets.dart';
import '../bloc/my_payroll_bloc.dart';
import '../widgets/payroll_detail_sections.dart';

/// Màn hình phiếu lương cá nhân (`/teacher/payroll`).
///
/// SECURITY: Dữ liệu lương chỉ giữ trong bộ nhớ của BLoC (không lưu đĩa) và
/// mặc định ẩn bằng `***` theo cơ chế che thông tin nhạy cảm của nhánh Khoa.
class PayrollPage extends StatelessWidget {
  const PayrollPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = SchoolTime.now();
    return BlocProvider(
      create: (_) => sl<MyPayrollBloc>()..add(MyPayrollRequested(month: now.month, year: now.year)),
      child: const PayrollView(),
    );
  }
}

/// Nội dung màn hình phiếu lương (tách riêng cho widget test; UI toggle cục bộ).
class PayrollView extends StatefulWidget {
  const PayrollView({super.key});

  @override
  State<PayrollView> createState() => _PayrollViewState();
}

class _PayrollViewState extends State<PayrollView> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<MyPayrollBloc, MyPayrollState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.payrollTitle),
          actions: [
            PrivacyRevealButton(
              revealed: _revealed,
              onToggle: () => setState(() => _revealed = !_revealed),
              onAutoHide: () => setState(() => _revealed = false),
              showLabel: l10n.privacyShowSensitive,
              hideLabel: l10n.privacyHideSensitive,
              compact: true,
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<MyPayrollBloc, MyPayrollState>(
            builder: (context, state) {
              return Column(
                children: [
                  AppResponsiveFrame(
                    child: _MonthYearSelector(
                      month: state.month,
                      year: state.year,
                      onChanged: (month, year) =>
                          context.read<MyPayrollBloc>().add(MyPayrollRequested(month: month, year: year)),
                    ),
                  ),
                  Expanded(
                    child: AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      lastUpdated: state.lastUpdated,
                      emptyTitle: l10n.payrollEmptyTitle,
                      emptyMessage: l10n.payrollEmptyMessage,
                      emptyIcon: Icons.receipt_long_outlined,
                      onRetry: () =>
                          context.read<MyPayrollBloc>().add(MyPayrollRequested(month: state.month, year: state.year)),
                      onRefresh: () async {
                        final bloc = context.read<MyPayrollBloc>()..add(const MyPayrollRefreshed());
                        await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                      },
                      builder: (context) => AppResponsiveFrame(
                        child: PayrollDetailSections(
                          slip: state.payroll!,
                          employee: state.employee,
                          lastUpdated: state.lastUpdated,
                          revealed: _revealed,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MonthYearSelector extends StatelessWidget {
  const _MonthYearSelector({required this.month, required this.year, required this.onChanged});

  final int month;
  final int year;
  final void Function(int month, int year) onChanged;

  void _step(int delta) {
    final total = (year * 12 + (month - 1)) + delta;
    final nextYear = total ~/ 12;
    final nextMonth = (total % 12) + 1;
    if (nextYear < 2000 || nextYear > 2100) return;
    onChanged(nextMonth, nextYear);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            icon: const Icon(Icons.chevron_left),
            onPressed: () => _step(-1),
          ),
          Expanded(
            child: Center(child: Text(l10n.payrollPeriodLabel(month, year), style: theme.textTheme.titleMedium)),
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            icon: const Icon(Icons.chevron_right),
            onPressed: () => _step(1),
          ),
        ],
      ),
    );
  }
}
