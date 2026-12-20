import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/staff_payroll_entities.dart';
import '../bloc/staff_leave_list_bloc.dart';

/// Màn hình lịch sử đơn xin nghỉ phép nhân sự (`/<role>/staff-leave`).
///
/// SECURITY: Backend (`hrController.js:1250`) chặn `principal` tự tạo đơn xin nghỉ
/// (403) — ẩn FAB tạo đơn khi vai trò là Hiệu trưởng/Phó Hiệu trưởng.
class StaffLeaveListPage extends StatelessWidget {
  const StaffLeaveListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.unsupported);
    return BlocProvider(
      create: (_) => sl<StaffLeaveListBloc>()..add(const StaffLeaveListLoaded()),
      child: StaffLeaveListView(
        canCreate: role.canSubmitStaffLeave,
        createPath: StaffPayrollPaths.staffLeaveNewFor(role),
      ),
    );
  }
}

/// Nội dung danh sách đơn nghỉ phép nhân sự (tách riêng cho widget test).
class StaffLeaveListView extends StatelessWidget {
  const StaffLeaveListView({super.key, this.canCreate = true, this.createPath = StaffPayrollPaths.staffLeaveNew});

  final bool canCreate;
  final String createPath;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<StaffLeaveListBloc, StaffLeaveListState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.staffLeaveTitle)),
        floatingActionButton: canCreate
            ? FloatingActionButton.extended(
                tooltip: l10n.staffLeaveNewButton,
                isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
                onPressed: () => _openCreate(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.staffLeaveNewButton),
              )
            : null,
        body: SafeArea(
          child: BlocBuilder<StaffLeaveListBloc, StaffLeaveListState>(
            builder: (context, state) {
              return AsyncContent(
                status: state.status,
                failure: state.failure,
                lastUpdated: state.lastUpdated,
                emptyTitle: l10n.staffLeaveEmptyTitle,
                emptyMessage: l10n.staffLeaveEmptyMessage,
                emptyIcon: Icons.event_busy_outlined,
                onRetry: () => context.read<StaffLeaveListBloc>().add(const StaffLeaveListLoaded()),
                onRefresh: () async {
                  final bloc = context.read<StaffLeaveListBloc>()..add(const StaffLeaveListRefreshed());
                  await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                },
                builder: (context) => _StaffLeaveListBody(requests: state.requests, lastUpdated: state.lastUpdated),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final bloc = context.read<StaffLeaveListBloc>();
    final created = await context.push<bool>(createPath);
    if (created == true && context.mounted) {
      bloc.add(const StaffLeaveListRefreshed());
    }
  }
}

class _StaffLeaveListBody extends StatelessWidget {
  const _StaffLeaveListBody({required this.requests, required this.lastUpdated});

  final List<StaffLeaveRequest> requests;
  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return AppResponsiveFrame(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 88),
        itemCount: requests.length + (lastUpdated != null ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          if (lastUpdated != null && index == 0) return LastUpdatedLabel(time: lastUpdated);
          final item = requests[lastUpdated != null ? index - 1 : index];
          return _LeaveCard(request: item, locale: locale);
        },
      ),
    );
  }
}

class _LeaveCard extends StatelessWidget {
  const _LeaveCard({required this.request, required this.locale});

  final StaffLeaveRequest request;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = StatusPresentation.request(context, request.status);
    final daysText = request.totalDays == request.totalDays.roundToDouble()
        ? request.totalDays.toInt().toString()
        : request.totalDays.toStringAsFixed(1);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(staffLeaveTypeLabel(context, request.leaveType), style: theme.textTheme.titleSmall),
                    Text(
                      '${Formatters.date(request.startDate, locale)} – ${Formatters.date(request.endDate, locale)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              status.chip(dense: true),
            ],
          ),
          if (request.totalDays > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.staffLeaveDaysCount(daysText),
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
            ),
          ],
          if (request.reason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(request.reason, style: theme.textTheme.bodyMedium),
          ],
          if (request.approvedByName.isNotEmpty || request.rejectionReason.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            if (request.approvedByName.isNotEmpty)
              Text(
                '${l10n.staffLeaveApprovedBy}: ${request.approvedByName}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            if (request.rejectionReason.isNotEmpty)
              Text(
                '${l10n.staffLeaveRejectionReason}: ${request.rejectionReason}',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
          ],
        ],
      ),
    );
  }
}

/// Nhãn tiếng Việt/Anh cho loại đơn xin nghỉ phép giáo viên.
String staffLeaveTypeLabel(BuildContext context, StaffLeaveType type) {
  final l10n = context.l10n;
  return switch (type) {
    StaffLeaveType.annual => l10n.staffLeaveTypeAnnual,
    StaffLeaveType.sick => l10n.staffLeaveTypeSick,
    StaffLeaveType.maternity => l10n.staffLeaveTypeMaternity,
    StaffLeaveType.personal => l10n.staffLeaveTypePersonal,
    StaffLeaveType.unpaid => l10n.staffLeaveTypeUnpaid,
    StaffLeaveType.compensatory => l10n.staffLeaveTypeCompensatory,
    StaffLeaveType.unknown => l10n.statusUnknown,
  };
}
