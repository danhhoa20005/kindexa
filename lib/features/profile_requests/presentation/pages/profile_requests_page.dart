import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/profile_change_request.dart';
import '../bloc/profile_requests_bloc.dart';
import '../widgets/profile_change_display_helper.dart';

/// Màn hình lịch sử yêu cầu cập nhật hồ sơ (`/parent/profile-requests`, `P-10`).
class ProfileRequestsPage extends StatelessWidget {
  const ProfileRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      create: (_) {
        final bloc = sl<ProfileRequestsBloc>();
        if (selectedId != null) bloc.add(ProfileRequestsLoaded(selectedId));
        return bloc;
      },
      child: const ProfileRequestsView(),
    );
  }
}

/// Nội dung danh sách yêu cầu cập nhật hồ sơ (tách riêng cho widget test).
class ProfileRequestsView extends StatelessWidget {
  const ProfileRequestsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId && b.selectedId == null,
          listener: (context, _) => context.read<ProfileRequestsBloc>().add(const ProfileRequestsCleared()),
        ),
        BlocListener<ProfileRequestsBloc, ProfileRequestsState>(
          listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.profileReqTitle)),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
          tooltip: l10n.profileReqNewButton,
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(l10n.profileReqNewButton),
        ),
        body: SafeArea(
          child: Column(
            children: [
              AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                    AppSpacing.xs,
                    AppSpacing.screenGutter(MediaQuery.sizeOf(context).width),
                    AppSpacing.xs,
                  ),
                  child: const ChildSwitcher(),
                ),
              ),
              Expanded(
                child: ChildScope(
                  onChanged: (child) => context.read<ProfileRequestsBloc>().add(ProfileRequestsLoaded(child.id)),
                  builder: (context, child) {
                    return BlocBuilder<ProfileRequestsBloc, ProfileRequestsState>(
                      builder: (context, state) {
                        final synced = state.studentId == null || state.studentId == child.id;
                        return AsyncContent(
                          status: synced ? state.status : LoadStatus.loading,
                          failure: state.failure,
                          lastUpdated: state.lastUpdated,
                          emptyTitle: l10n.profileReqEmptyTitle,
                          emptyMessage: l10n.profileReqEmptyMessage,
                          emptyIcon: Icons.assignment_outlined,
                          onRetry: () => context.read<ProfileRequestsBloc>().add(ProfileRequestsLoaded(child.id)),
                          onRefresh: () async {
                            final bloc = context.read<ProfileRequestsBloc>();
                            bloc.add(ProfileRequestsRefreshed(child.id));
                            await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                          },
                          builder: (context) => _RequestList(
                            studentId: child.id,
                            requests: state.requests,
                            currentStudent: state.currentStudent,
                            lastUpdated: state.lastUpdated,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final bloc = context.read<ProfileRequestsBloc>();
    final created = await context.push<bool>(ProfileRequestsPaths.create);
    if (created == true && context.mounted) {
      final studentId = context.read<ChildSelectorBloc>().state.selectedId;
      if (studentId != null) bloc.add(ProfileRequestsRefreshed(studentId));
    }
  }
}

class _RequestList extends StatefulWidget {
  const _RequestList({
    required this.studentId,
    required this.requests,
    required this.currentStudent,
    required this.lastUpdated,
  });

  final String studentId;
  final List<ProfileChangeRequest> requests;
  final StudentDetail? currentStudent;
  final DateTime? lastUpdated;

  @override
  State<_RequestList> createState() => _RequestListState();
}

class _RequestListState extends State<_RequestList> {
  String? _statusFilter;

  @override
  void didUpdateWidget(covariant _RequestList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) {
      _statusFilter = null;
    }
  }

  int _countByStatus(String status) => widget.requests.where((r) => r.status.trim().toLowerCase() == status).length;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final visible = _statusFilter == null
        ? widget.requests
        : widget.requests.where((r) => r.status.trim().toLowerCase() == _statusFilter).toList(growable: false);

    final chips = [
      (null, l10n.dailyCareFilterAll, widget.requests.length, 'profile_req_filter_all'),
      ('pending', l10n.statusPending, _countByStatus('pending'), 'profile_req_filter_pending'),
      ('approved', l10n.statusApproved, _countByStatus('approved'), 'profile_req_filter_approved'),
      ('rejected', l10n.statusRejected, _countByStatus('rejected'), 'profile_req_filter_rejected'),
    ];

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final chipWidgets = [
      for (var i = 0; i < chips.length; i++)
        AppFilterChip(
          key: ValueKey(chips[i].$4),
          label: chips[i].$2,
          count: chips[i].$3,
          selected: _statusFilter == chips[i].$1,
          onSelected: (_) => setState(() => _statusFilter = chips[i].$1),
        ),
    ];
    final useCompactHorizontal =
        MediaQuery.sizeOf(context).height < 580 || MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: useCompactHorizontal
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                  child: Row(
                    children: [
                      for (var i = 0; i < chipWidgets.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xs),
                        chipWidgets[i],
                      ],
                    ],
                  ),
                )
              : Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.xs),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: chipWidgets,
                  ),
                ),
        ),
        const Divider(height: 1),
        Expanded(
          child: AppResponsiveFrame(
            child: visible.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                    child: AppEmptyState(
                      title: l10n.profileReqEmptyTitle,
                      icon: Icons.filter_list_off_rounded,
                      action: AppButton(
                        label: l10n.commonClearFilter,
                        variant: AppButtonVariant.tonal,
                        expand: false,
                        onPressed: () => setState(() => _statusFilter = null),
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      AppSpacing.xs,
                      gutter,
                      AppSpacing.sectionLarge + AppSpacing.xl,
                    ),
                    itemCount: visible.length + (widget.lastUpdated != null ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      if (widget.lastUpdated != null && index == 0) {
                        return LastUpdatedLabel(time: widget.lastUpdated);
                      }
                      final itemIndex = widget.lastUpdated != null ? index - 1 : index;
                      final item = visible[itemIndex];
                      return _ProfileRequestCard(request: item, currentStudent: widget.currentStudent, locale: locale);
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _ProfileRequestCard extends StatelessWidget {
  const _ProfileRequestCard({required this.request, required this.currentStudent, required this.locale});

  final ProfileChangeRequest request;
  final StudentDetail? currentStudent;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final status = StatusPresentation.request(context, request.status);
    final hasReviewerMeta = request.reviewerName.trim().isNotEmpty || request.reviewedAt != null;
    final reviewerLabel = request.reviewerName.trim().isNotEmpty
        ? request.reviewerName.trim()
        : l10n.commonNotAvailable;
    final reviewedTimeLabel = request.reviewedAt != null
        ? Formatters.dateTime(request.reviewedAt, locale)
        : l10n.commonNotAvailable;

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
                    Text(
                      request.studentName.isEmpty ? l10n.profileReqTitle : request.studentName,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (request.createdAt != null)
                      Text(
                        Formatters.dateTime(request.createdAt, locale),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
              status.chip(dense: true),
            ],
          ),
          if (request.changes.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            Text(
              l10n.profileReqChangesHeader,
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.xs),
            for (final change in request.changes)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Builder(
                  builder: (context) {
                    final labelText = ProfileChangeDisplayHelper.fieldLabel(context, change.field);
                    final compareText = l10n.rdProfReqCompare(
                      ProfileChangeDisplayHelper.currentValueForField(
                        context,
                        field: change.field,
                        student: currentStudent,
                        locale: locale,
                      ),
                      ProfileChangeDisplayHelper.proposedValueForEntry(
                        context,
                        field: change.field,
                        rawDisplayValue: change.displayValue,
                        locale: locale,
                      ),
                    );
                    final stackVertically =
                        MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax ||
                        MediaQuery.textScalerOf(context).scale(1) >= 1.5;
                    if (stackVertically) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            labelText,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(compareText, style: theme.textTheme.bodyMedium),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Text(
                            labelText,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          flex: 3,
                          child: Text(compareText, style: theme.textTheme.bodyMedium, textAlign: TextAlign.end),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
          if (hasReviewerMeta || request.reviewNote.isNotEmpty) ...[
            const Divider(height: AppSpacing.md),
            if (hasReviewerMeta)
              Text(
                l10n.ptUpProfileReviewerMeta(reviewerLabel, reviewedTimeLabel),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (hasReviewerMeta && request.reviewNote.isNotEmpty) const SizedBox(height: AppSpacing.xs),
            if (request.reviewNote.isNotEmpty) ...[
              Text(
                l10n.profileReqReviewNote,
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(request.reviewNote, style: theme.textTheme.bodyMedium),
            ],
          ],
        ],
      ),
    );
  }
}
