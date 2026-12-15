import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/leave_request.dart';
import '../bloc/leave_request_list_bloc.dart';
import '../widgets/leave_request_card.dart';

String? _readCurrentUserId(BuildContext context) {
  try {
    return context.select<AuthBloc, String?>((b) => b.state.session?.user.id);
  } on ProviderNotFoundException {
    return null;
  }
}

/// `/parent/leave-requests` (P12) — danh sách đơn xin nghỉ của con đang chọn:
/// [HnPageHeading], lưu ý thời gian duyệt (**Lucian #072**), dải chỉ số (**Lucian #098**),
/// lọc theo trạng thái/tháng và hủy đơn chờ duyệt.
class ParentLeaveRequestsPage extends StatelessWidget {
  const ParentLeaveRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      lazy: false,
      create: (_) {
        final bloc = sl<LeaveRequestListBloc>();
        if (selectedId != null) bloc.add(LeaveRequestListStarted(studentId: selectedId));
        return bloc;
      },
      child: const _ParentLeaveRequestsView(),
    );
  }
}

class _ParentLeaveRequestsView extends StatelessWidget {
  const _ParentLeaveRequestsView();

  Future<void> _create(BuildContext context) async {
    if (GoRouter.maybeOf(context) == null) return;
    final created = await context.push<bool>(LeaveRequestsPaths.parentNew);
    if (created == null || !context.mounted) return;
    context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed());
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<LeaveRequestListBloc>()..add(const LeaveRequestListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _confirmCancel(BuildContext context, LeaveRequest item, String fallbackStudentName) async {
    final l10n = context.l10n;
    final studentName = item.studentName.trim().isNotEmpty ? item.studentName.trim() : fallbackStudentName;
    final dateRange = formatLeaveDateRange(context, item);
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.rdLeaveCancelConfirmTitle,
      message: l10n.rdLeaveCancelConfirmBody(studentName, dateRange, item.reason),
      confirmLabel: l10n.rdLeaveCancelBtn,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      context.read<LeaveRequestListBloc>().add(LeaveRequestCancelRequested(item.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final hasChild = context.select<ChildSelectorBloc, bool>((b) => b.state.selected != null);
    final currentUserId = _readCurrentUserId(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.leaveRequestsTitle)),
      floatingActionButton: hasChild
          ? FloatingActionButton.extended(
              tooltip: l10n.leaveRequestsNewAction,
              isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
              onPressed: () => _create(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.leaveRequestsNewAction),
            )
          : null,
      body: ChildScope(
        onChanged: (child) => context.read<LeaveRequestListBloc>().add(LeaveRequestListStarted(studentId: child.id)),
        builder: (context, selectedChild) => MultiBlocListener(
          listeners: [
            BlocListener<LeaveRequestListBloc, LeaveRequestListState>(
              listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
              listener: (context, state) =>
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
            ),
            BlocListener<LeaveRequestListBloc, LeaveRequestListState>(
              listenWhen: (a, b) => a.cancelSuccessTick != b.cancelSuccessTick,
              listener: (context, _) => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.rdLeaveCancelSuccess))),
            ),
            BlocListener<LeaveRequestListBloc, LeaveRequestListState>(
              listenWhen: (a, b) =>
                  a.cancelTick != b.cancelTick &&
                  b.cancelFailure != null &&
                  b.cancelFailure is! TimeoutFailure &&
                  b.cancelFailure is! NetworkFailure,
              listener: (context, state) => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(leaveCancelFailureMessage(l10n, state.cancelFailure!)))),
            ),
          ],
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                child: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                  buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
                  builder: (ctx, childState) {
                    final child = childState.selected;
                    if (child == null) return const SizedBox.shrink();
                    return HnContextSelectorCard(
                      leading: AppAvatar(name: child.fullName, size: 38),
                      title: child.fullName,
                      subtitle: child.className.isNotEmpty ? child.className : null,
                      semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                      onTap: childState.hasMultiple ? () => showChildPicker(ctx) : null,
                    );
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<LeaveRequestListBloc, LeaveRequestListState>(
                  builder: (context, state) => AsyncContent(
                    status: (state.status == LoadStatus.empty && state.allItems.isNotEmpty)
                        ? LoadStatus.success
                        : state.status,
                    failure: state.failure,
                    lastUpdated: state.lastUpdated,
                    onRetry: () => context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed()),
                    onRefresh: () => _refresh(context),
                    emptyTitle: l10n.leaveRequestsEmptyTitle,
                    emptyMessage: l10n.leaveRequestsEmptyParentMessage,
                    emptyIcon: Icons.event_busy_outlined,
                    builder: (_) => _LeaveRequestList(
                      state: state,
                      currentUserId: currentUserId,
                      onCancelRequest: (item) => _confirmCancel(context, item, selectedChild.fullName),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LeaveRequestList extends StatelessWidget {
  const _LeaveRequestList({required this.state, required this.currentUserId, required this.onCancelRequest});

  final LeaveRequestListState state;
  final String? currentUserId;
  final ValueChanged<LeaveRequest> onCancelRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final items = state.visibleItems;
    final approved = state.countFor('approved');
    final pending = state.countFor('pending');
    final months = state.availableMonths;

    final hasUnknownCancel = state.cancelFailure is TimeoutFailure || state.cancelFailure is NetworkFailure;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl * 3),
      children: [
        if (hasUnknownCancel) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: () => context.read<LeaveRequestListBloc>().add(const LeaveRequestListRefreshed()),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        HnPageHeading(
          eyebrow: l10n.leaveRequestsHeroEyebrow,
          title: l10n.leaveRequestsHeroTitle,
          subtitle: l10n.leaveRequestsHeroSubtitle,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        LucianInlineAlert(
          title: l10n.leaveRequestsCutoffTitle,
          message: l10n.leaveRequestsCutoffMessage,
          tone: LucianAlertTone.info,
          icon: Icons.schedule_rounded,
          dismissible: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.leaveRequestsStatTotal, value: '${state.allItems.length}'),
            HnStatItem(label: l10n.statusApproved, value: '$approved', accentColor: sem.success),
            HnStatItem(label: l10n.statusPending, value: '$pending', accentColor: sem.warning),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LastUpdatedLabel(time: state.lastUpdated),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (String? key, String label) in [
                (null, '${l10n.leaveRequestsFilterAll} (${state.countFor(null)})'),
                ('pending', '${l10n.statusPending} (${state.countFor('pending')})'),
                ('approved', '${l10n.statusApproved} (${state.countFor('approved')})'),
                ('rejected', '${l10n.statusRejected} (${state.countFor('rejected')})'),
                ('cancelled', '${l10n.rdLeaveFilterCancelled} (${state.countFor('cancelled')})'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: label,
                    selected: state.statusFilter == key,
                    onSelected: (_) => context.read<LeaveRequestListBloc>().add(LeaveRequestStatusFilterChanged(key)),
                  ),
                ),
            ],
          ),
        ),
        if (months.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: AppFilterChip(
                    label: l10n.rdLeaveFilterAllMonths,
                    selected: state.monthFilter == null,
                    onSelected: (_) =>
                        context.read<LeaveRequestListBloc>().add(const LeaveRequestMonthFilterChanged(null)),
                  ),
                ),
                for (final month in months)
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.xs),
                    child: AppFilterChip(
                      label: Formatters.period(month),
                      selected: state.monthFilter == month,
                      onSelected: (_) =>
                          context.read<LeaveRequestListBloc>().add(LeaveRequestMonthFilterChanged(month)),
                    ),
                  ),
              ],
            ),
          ),
        ],
        AppSectionHeader(title: l10n.leaveRequestsSubmittedHeader, topPadding: AppSpacing.sm),
        if (items.isEmpty)
          AppFilterEmptyState(
            title: l10n.leaveRequestsEmptyFilterTitle,
            message: l10n.leaveRequestsEmptyFilterMessage,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () {
              final bloc = context.read<LeaveRequestListBloc>()..add(const LeaveRequestStatusFilterChanged(null));
              if (state.monthFilter != null) {
                bloc.add(const LeaveRequestMonthFilterChanged(null));
              }
            },
          )
        else
          HnGroupedCard(
            children: [
              for (final item in items)
                _LeaveRequestGroupedRow(
                  item: item,
                  cancelling: state.cancellingId == item.id,
                  showContactSchoolNotice: !state.canCancelPendingLeave && item.status == 'pending',
                  onCancel:
                      (state.canCancelPendingLeave &&
                          item.status == 'pending' &&
                          (item.requesterId.isEmpty || item.requesterId == currentUserId))
                      ? () => onCancelRequest(item)
                      : null,
                ),
            ],
          ),
      ],
    );
  }
}

class _LeaveRequestGroupedRow extends StatelessWidget {
  const _LeaveRequestGroupedRow({
    required this.item,
    this.cancelling = false,
    this.showContactSchoolNotice = false,
    this.onCancel,
  });

  final LeaveRequest item;
  final bool cancelling;
  final bool showContactSchoolNotice;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final act = context.activityColors;
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HnIconPod.fromTone(
            asset: HoaNangKitAssets.moduleCalendar,
            tone: act.attendance,
            size: 38,
            iconSize: 22,
            borderRadius: AppRadius.sm,
            elevated: false,
            fallbackIcon: Icons.calendar_today_outlined,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    Text(
                      formatLeaveDateRange(context, item),
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    buildLeaveStatusChip(context, item.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(item.reason, style: theme.textTheme.bodyMedium),
                if (item.hasReview) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.45),
                      borderRadius: AppRadius.input,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.leaveRequestsReviewSection, style: theme.textTheme.labelLarge),
                        if (item.reviewNote.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(item.reviewNote, style: theme.textTheme.bodyMedium),
                        ],
                        if (item.reviewerName.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Text(l10n.leaveRequestsReviewer(item.reviewerName), style: muted),
                        ],
                      ],
                    ),
                  ),
                ],
                if (onCancel != null && item.status == 'pending') ...[
                  const SizedBox(height: AppSpacing.xs),
                  AppButton(
                    label: l10n.rdLeaveCancelBtn,
                    icon: Icons.cancel_outlined,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    loading: cancelling,
                    onPressed: onCancel,
                  ),
                ] else if (showContactSchoolNotice) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.ptUpLeaveContactSchoolToCancel, style: muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
