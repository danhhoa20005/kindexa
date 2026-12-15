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
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/parent_feedback.dart';
import '../bloc/feedback_list_bloc.dart';
import '../widgets/feedback_card.dart';

/// `/parent/feedback` (P07) — lịch sử góp ý + phản hồi của nhà trường cho con đang chọn:
/// [HnPageHeading], thông báo cam kết phản hồi (**Lucian #072**), dải chỉ số (**Lucian #098**) và thẻ nhóm trắng.
class FeedbackListPage extends StatelessWidget {
  const FeedbackListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedId = context.read<ChildSelectorBloc>().state.selectedId;
    return BlocProvider(
      // NOTE: lazy=false để event đầu tiên dùng đúng con đang chọn; đổi con
      // sau đó được ChildScope chuyển thành event (restartable).
      lazy: false,
      create: (_) {
        final bloc = sl<FeedbackListBloc>();
        if (selectedId != null) bloc.add(FeedbackListStarted(selectedId));
        return bloc;
      },
      child: const _FeedbackListView(),
    );
  }
}

class _FeedbackListView extends StatelessWidget {
  const _FeedbackListView();

  Future<void> _create(BuildContext context) async {
    final created = await context.push<bool>(FeedbackPaths.parentNew);
    if (created == null || !context.mounted) return;
    context.read<FeedbackListBloc>().add(const FeedbackListRefreshed());
    if (created) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.feedbackSubmitted)));
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<FeedbackListBloc>()..add(const FeedbackListRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final hasChild = context.select<ChildSelectorBloc, bool>((b) => b.state.selected != null);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      floatingActionButton: hasChild
          ? FloatingActionButton.extended(
              tooltip: l10n.feedbackNewAction,
              isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
              onPressed: () => _create(context),
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(l10n.feedbackNewAction),
            )
          : null,
      body: ChildScope(
        onChanged: (child) => context.read<FeedbackListBloc>().add(FeedbackListStarted(child.id)),
        builder: (context, _) => Column(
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
              child: BlocConsumer<FeedbackListBloc, FeedbackListState>(
                listenWhen: (a, b) => b.failure != null && a.failure != b.failure && b.status == LoadStatus.success,
                listener: (context, state) =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!)))),
                builder: (context, state) => AsyncContent(
                  status: state.status,
                  failure: state.failure,
                  lastUpdated: state.lastUpdated,
                  onRetry: () => context.read<FeedbackListBloc>().add(const FeedbackListRefreshed()),
                  onRefresh: () => _refresh(context),
                  emptyTitle: l10n.feedbackEmptyTitle,
                  emptyMessage: l10n.feedbackEmptyMessage,
                  emptyIcon: Icons.forum_outlined,
                  builder: (_) => _FeedbackList(state: state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeedbackList extends StatelessWidget {
  const _FeedbackList({required this.state});

  final FeedbackListState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semantic;
    final respondedCount = state.items.where((e) => e.hasResponse || e.status == 'responded').length;
    final pendingCount = state.items.length - respondedCount;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      // NOTE: chừa chỗ cho FAB để thẻ cuối không bị che.
      padding: AppSpacing.page.copyWith(bottom: AppSpacing.xxl * 3),
      children: [
        HnPageHeading(
          eyebrow: l10n.feedbackHeroEyebrow,
          title: l10n.feedbackHeroTitle,
          subtitle: l10n.feedbackHeroSubtitle,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        LucianInlineAlert(
          title: l10n.feedbackPrivacyAlertTitle,
          message: l10n.feedbackPrivacyAlertMessage,
          tone: LucianAlertTone.info,
          icon: Icons.verified_user_outlined,
          dismissible: true,
        ),
        const SizedBox(height: AppSpacing.sm),
        HnStatStrip(
          items: [
            HnStatItem(label: l10n.feedbackStatTotal, value: '${state.items.length}'),
            HnStatItem(label: l10n.feedbackStatResponded, value: '$respondedCount', accentColor: sem.success),
            HnStatItem(label: l10n.feedbackStatInProgress, value: '$pendingCount', accentColor: sem.warning),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LastUpdatedLabel(time: state.lastUpdated),
        AppSectionHeader(title: l10n.feedbackHistoryHeader, topPadding: AppSpacing.sm),
        HnGroupedCard(children: [for (final item in state.items) _FeedbackGroupedRow(item: item)]),
      ],
    );
  }
}

class _FeedbackGroupedRow extends StatelessWidget {
  const _FeedbackGroupedRow({required this.item});

  final ParentFeedback item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              feedbackStatus(context, item.status).chip(dense: true),
              AppStatusChip(
                label: feedbackCategoryLabel(context, item.category),
                tone: StatusTone.neutral,
                icon: Icons.label_outline_rounded,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.subject, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.xxs),
          Text(item.message, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.feedbackSentAt(Formatters.dateTime(item.createdAt)), style: muted),
          if (item.hasResponse) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.feedbackSchoolResponse, style: theme.textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(item.response, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.feedbackResponder(
                      item.responderName.isEmpty ? l10n.commonNotAvailable : item.responderName,
                      Formatters.dateTime(item.respondedAt),
                    ),
                    style: muted,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
