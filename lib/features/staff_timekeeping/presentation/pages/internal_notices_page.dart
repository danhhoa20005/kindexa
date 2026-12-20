import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/staff_timekeeping_entities.dart';
import '../bloc/internal_notices_bloc.dart';

/// Màn hình thông báo nội bộ nhân sự (`/teacher/internal-notices`).
class InternalNoticesPage extends StatelessWidget {
  const InternalNoticesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<InternalNoticesBloc>()..add(const InternalNoticesLoaded()),
      child: const InternalNoticesView(),
    );
  }
}

/// Nội dung thông báo nội bộ (tách riêng cho widget test).
class InternalNoticesView extends StatelessWidget {
  const InternalNoticesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<InternalNoticesBloc, InternalNoticesState>(
      listenWhen: (a, b) => b.failure != null && b.status == LoadStatus.success && a.failure != b.failure,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.timekeepingNoticesTitle)),
        body: SafeArea(
          child: BlocBuilder<InternalNoticesBloc, InternalNoticesState>(
            builder: (context, state) {
              return AsyncContent(
                status: state.status,
                failure: state.failure,
                lastUpdated: state.lastUpdated,
                emptyTitle: l10n.timekeepingNoticesEmpty,
                emptyIcon: Icons.campaign_outlined,
                onRetry: () => context.read<InternalNoticesBloc>().add(const InternalNoticesLoaded()),
                onRefresh: () async {
                  final bloc = context.read<InternalNoticesBloc>()..add(const InternalNoticesRefreshed());
                  await awaitBlocIdle(bloc, (s) => s.status.isBusy);
                },
                builder: (context) {
                  final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
                  return AppResponsiveFrame(
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
                      itemCount: state.items.length + (state.lastUpdated != null ? 1 : 0) + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        var cursor = index;
                        if (state.lastUpdated != null) {
                          if (cursor == 0) return LastUpdatedLabel(time: state.lastUpdated);
                          cursor -= 1;
                        }
                        if (cursor >= state.items.length) {
                          return AppButton(
                            label: l10n.timekeepingLoadMore,
                            variant: AppButtonVariant.outlined,
                            loading: state.loadingMore,
                            onPressed: () => context.read<InternalNoticesBloc>().add(const InternalNoticesLoadMore()),
                          );
                        }
                        return _NoticeCard(notice: state.items[cursor]);
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notice});

  final InternalNotice notice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final categoryLabel = switch (notice.category) {
      'shift' => l10n.timekeepingNoticeCategoryShift,
      'meeting' => l10n.timekeepingNoticeCategoryMeeting,
      'directive' => l10n.timekeepingNoticeCategoryDirective,
      _ => l10n.timekeepingNoticeCategoryGeneral,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppStatusChip(label: categoryLabel, tone: StatusTone.primary, dense: true),
              if (notice.priority == 'urgent')
                AppStatusChip(
                  label: l10n.timekeepingNoticePriorityUrgent,
                  tone: StatusTone.danger,
                  icon: Icons.priority_high_rounded,
                  dense: true,
                )
              else if (notice.priority == 'high')
                AppStatusChip(label: l10n.timekeepingNoticePriorityHigh, tone: StatusTone.warning, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(notice.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(notice.message, style: theme.textTheme.bodyMedium),
          if (notice.eventAt != null)
            InfoRow(
              icon: Icons.event_outlined,
              label: l10n.timekeepingNoticeEventTime,
              value: Formatters.dateTime(notice.eventAt, locale),
            ),
          if (notice.location.isNotEmpty)
            InfoRow(icon: Icons.place_outlined, label: l10n.timekeepingNoticeLocation, value: notice.location),
          if (notice.targetRoles.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final role in notice.targetRoles)
                  AppStatusChip(
                    label: _targetRoleLabel(context, role),
                    tone: StatusTone.neutral,
                    icon: Icons.groups_outlined,
                    dense: true,
                  ),
              ],
            ),
          ],
          if (notice.createdAt != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              Formatters.dateTime(notice.createdAt, locale),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  static String _targetRoleLabel(BuildContext context, String role) {
    final l10n = context.l10n;
    return switch (role.trim().toLowerCase()) {
      'all' => l10n.timekeepingRoleAll,
      'teacher' => l10n.timekeepingRoleTeacher,
      'principal' => l10n.timekeepingRolePrincipal,
      'hr' => l10n.timekeepingRoleHr,
      'accountant' => l10n.timekeepingRoleAccountant,
      'chef' => l10n.timekeepingRoleChef,
      'guard' => l10n.timekeepingRoleGuard,
      'parent' => l10n.timekeepingRoleParent,
      'admin' => l10n.timekeepingRoleAdmin,
      _ => role,
    };
  }
}
