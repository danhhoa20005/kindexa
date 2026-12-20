import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/notification_item.dart';
import '../../domain/usecases/notifications_usecases.dart';
import '../bloc/notifications_bloc.dart';
import '../widgets/push_permission_banner.dart';

/// Màn hình thông báo dùng chung cho Phụ huynh và Giáo viên (`/parent/notifications`, `/teacher/notifications`).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotificationsBloc>()..add(const NotificationsStarted()),
      child: const NotificationsView(),
    );
  }
}

/// Nội dung màn hình thông báo (tách riêng cho kiểm thử widget).
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<NotificationsBloc>()..add(const NotificationsRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  ChildSelectorState? _readChildSelectorState(BuildContext context) {
    try {
      return context.read<ChildSelectorBloc>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  ChildSelectorState? _watchChildSelectorState(BuildContext context) {
    try {
      return context.watch<ChildSelectorBloc>().state;
    } on ProviderNotFoundException {
      return null;
    }
  }

  bool _isAllowedForParent(AppNotification item, ChildSelectorState? childState, UserRole role) {
    if (role != UserRole.parent) return true;
    final studentId = item.metadata['studentId']?.trim() ?? '';
    if (studentId.isEmpty) return true;
    // NOTE: Widget dựng độc lập trong test có thể không bọc ChildSelectorBloc.
    if (childState == null) return true;
    if (childState.status != LoadStatus.success && childState.status != LoadStatus.refreshing) {
      return false;
    }
    return childState.children.any((c) => c.id == studentId);
  }

  void _syncSelectedChildIfLinked(BuildContext context, AppNotification item, UserRole role) {
    if (role != UserRole.parent) return;
    final studentId = item.metadata['studentId']?.trim() ?? '';
    if (studentId.isEmpty) return;
    try {
      final childBloc = context.read<ChildSelectorBloc>();
      final state = childBloc.state;
      if (state.selectedId != studentId && state.children.any((c) => c.id == studentId)) {
        childBloc.add(ChildSelected(studentId));
      }
    } on ProviderNotFoundException {
      // NOTE: widget dựng độc lập trong test có thể không bọc ChildSelectorBloc.
    }
  }

  void _handleOpen(BuildContext context, AppNotification item, UserRole role, {AuthUser? user}) {
    if (!_isAllowedForParent(item, _readChildSelectorState(context), role)) return;
    _syncSelectedChildIfLinked(context, item, role);
    final otpChallengeId = item.metadata['otpChallengeId']?.trim() ?? '';
    final pickupRecordId = item.metadata['pickupRecordId']?.trim() ?? '';
    if (otpChallengeId.isNotEmpty && pickupRecordId.isEmpty) {
      _showDetailSheet(context, item);
      return;
    }
    final isVp = user?.isVicePrincipal ?? false;
    final isSupport = user?.isNonSecuritySupportStaff ?? false;
    final unrestricted = resolveNotificationLink(
      item,
      role,
      isVicePrincipal: isVp,
      isNonSecuritySupportStaff: isSupport,
    );
    if (unrestricted == null) {
      _showDetailSheet(context, item);
      return;
    }
    final target = resolveNotificationLink(
      item,
      role,
      isVicePrincipal: isVp,
      isNonSecuritySupportStaff: isSupport,
      isModuleEnabled: (m) => readTenantModuleEnabled(context, m),
    );
    if (target == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.commonModuleDisabledSnack)));
      return;
    }
    if (target.action == NotificationNavAction.go) {
      context.go(target.path);
    } else {
      context.push(target.path);
    }
  }

  void _showDetailSheet(BuildContext context, AppNotification item) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(item.title, style: theme.textTheme.titleMedium)),
                  IconButton(
                    tooltip: l10n.commonClose,
                    constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                Formatters.dateTime(item.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: SingleChildScrollView(child: Text(item.message, style: theme.textTheme.bodyMedium)),
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => Navigator.of(sheetCtx).pop(), child: Text(l10n.commonClose)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = context.select<AuthBloc, AuthUser?>((b) => b.state.session?.user);
    final role = user?.role ?? UserRole.unsupported;
    return MultiBlocListener(
      listeners: [
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) =>
              (b.status == LoadStatus.success || b.status == LoadStatus.empty) &&
              (a.unreadCount != b.unreadCount || a.status != b.status),
          listener: (context, state) => syncNotificationsUnread(context, state.unreadCount),
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) => a.openSeq != b.openSeq && b.openedNotification != null,
          listener: (context, state) => _handleOpen(context, state.openedNotification!, role, user: user),
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) => a.failedMarkSeq != b.failedMarkSeq && b.failedMarkNotification != null,
          listener: (context, state) {
            final item = state.failedMarkNotification!;
            if (!_isAllowedForParent(item, _readChildSelectorState(context), role)) return;
            _showDetailSheet(context, item);
          },
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) => a.markAllStatus != b.markAllStatus && b.markAllStatus == SubmitStatus.success,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.notificationsAllMarkedRead)));
          },
        ),
        BlocListener<NotificationsBloc, NotificationsState>(
          listenWhen: (a, b) =>
              (b.actionFailure != null && b.actionFailure != a.actionFailure) ||
              (b.failure != null && b.failure != a.failure && b.status.hasContent),
          listener: (context, state) {
            final err = state.actionFailure ?? state.failure;
            if (err == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, err))));
          },
        ),
      ],
      child: BlocBuilder<NotificationsBloc, NotificationsState>(
        builder: (context, state) {
          final bloc = context.read<NotificationsBloc>();
          final childState = role == UserRole.parent ? _watchChildSelectorState(context) : null;
          final visibleItems = role == UserRole.parent && childState != null
              ? state.items.where((it) => _isAllowedForParent(it, childState, role)).toList(growable: false)
              : state.items;
          final hasChildScopedItems =
              role == UserRole.parent && state.items.any((it) => it.metadata['studentId']?.trim().isNotEmpty ?? false);
          final isChildScopePending =
              role == UserRole.parent &&
              childState != null &&
              (childState.status == LoadStatus.initial || childState.status == LoadStatus.loading);
          final isChildScopeFailed =
              role == UserRole.parent && childState != null && childState.status == LoadStatus.failure;
          if (role == UserRole.parent &&
              state.status == LoadStatus.success &&
              visibleItems.length < 4 &&
              state.hasMore &&
              !state.loadingMore &&
              !isChildScopePending &&
              !isChildScopeFailed) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                bloc.add(const NotificationsMoreRequested());
              }
            });
          }
          final LoadStatus effectiveStatus;
          if (state.status == LoadStatus.success && visibleItems.isEmpty) {
            if (isChildScopePending && hasChildScopedItems) {
              effectiveStatus = LoadStatus.loading;
            } else if (isChildScopeFailed && hasChildScopedItems) {
              effectiveStatus = LoadStatus.failure;
            } else if (state.hasMore) {
              effectiveStatus = LoadStatus.loading;
            } else {
              effectiveStatus = LoadStatus.empty;
            }
          } else {
            effectiveStatus = state.status;
          }
          final effectiveFailure = isChildScopeFailed && effectiveStatus == LoadStatus.failure
              ? (state.failure ?? childState.failure)
              : state.failure;
          final canMarkAll = state.unreadCount > 0 && state.markAllStatus != SubmitStatus.submitting;
          final isCompactBar =
              MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax ||
              MediaQuery.textScalerOf(context).scale(1) >= 1.35;
          final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.notificationsTitle),
              actions: [
                if (!isCompactBar)
                  TextButton(
                    style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
                    onPressed: canMarkAll ? () => bloc.add(const NotificationsAllMarkedRead()) : null,
                    child: Text(l10n.notificationsMarkAllRead),
                  ),
              ],
            ),
            body: Column(
              children: [
                const AppResponsiveFrame(child: PushPermissionBanner()),
                AppResponsiveFrame(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppFilterChip(
                            label: l10n.notificationsFilterAll,
                            selected: !state.unreadOnly,
                            onSelected: (_) => bloc.add(const NotificationsFilterChanged(unreadOnly: false)),
                          ),
                          AppFilterChip(
                            label: l10n.notificationsFilterUnread,
                            count: state.unreadCount,
                            selected: state.unreadOnly,
                            onSelected: (_) => bloc.add(const NotificationsFilterChanged(unreadOnly: true)),
                          ),
                          if (isCompactBar)
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                              ),
                              onPressed: canMarkAll ? () => bloc.add(const NotificationsAllMarkedRead()) : null,
                              icon: const Icon(Icons.done_all_rounded, size: AppSizes.iconSm),
                              label: Text(l10n.notificationsMarkAllRead),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: AsyncContent(
                    status: effectiveStatus,
                    failure: effectiveFailure,
                    emptyTitle: state.unreadOnly ? l10n.notificationsEmptyUnreadTitle : l10n.notificationsEmptyTitle,
                    emptyMessage: l10n.notificationsEmptyMessage,
                    emptyIcon: Icons.notifications_none_rounded,
                    onRetry: () {
                      if (isChildScopeFailed) {
                        try {
                          context.read<ChildSelectorBloc>().add(const ChildSelectorStarted());
                        } on ProviderNotFoundException {
                          // Widget test không bọc ChildSelectorBloc.
                        }
                      }
                      bloc.add(const NotificationsStarted());
                    },
                    onRefresh: () => _refresh(context),
                    builder: (_) => AppResponsiveFrame(
                      child: _NotificationsList(
                        state: state,
                        items: visibleItems,
                        onTapItem: (item) {
                          if (!_isAllowedForParent(item, _readChildSelectorState(context), role)) return;
                          if (item.isRead) {
                            _handleOpen(context, item, role, user: user);
                          } else {
                            bloc.add(NotificationMarkedRead(item));
                          }
                        },
                        onLoadMore: () => bloc.add(const NotificationsMoreRequested()),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  const _NotificationsList({
    required this.state,
    required this.items,
    required this.onTapItem,
    required this.onLoadMore,
  });

  final NotificationsState state;
  final List<AppNotification> items;
  final ValueChanged<AppNotification> onTapItem;
  final VoidCallback onLoadMore;

  static IconData _iconFor(String type) => switch (type) {
    'attendance' => Icons.fact_check_outlined,
    'leave_request' => Icons.event_busy_outlined,
    'warning' => Icons.warning_amber_rounded,
    'system' => Icons.settings_outlined,
    _ => Icons.notifications_none_rounded,
  };

  static String _dateGroupLabel(
    AppLocalizations l10n,
    DateTime? createdAt, {
    required String todayKey,
    required String yesterdayKey,
  }) {
    if (createdAt == null) return l10n.commonOther;
    final key = SchoolTime.dateKey(createdAt);
    if (key == todayKey) return l10n.commonToday;
    if (key == yesterdayKey) return l10n.commonYesterday;
    return Formatters.date(createdAt);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final now = SchoolTime.now();
    final todayKey = SchoolTime.dateKey(now);
    final yesterdayKey = SchoolTime.dateKey(DateTime(now.year, now.month, now.day - 1));

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200 &&
            state.status == LoadStatus.success &&
            state.hasMore &&
            !state.loadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
        itemCount: items.length + 1 + (state.loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Align(
              alignment: Alignment.centerLeft,
              child: LastUpdatedLabel(time: state.lastUpdated),
            );
          }
          final itemIndex = index - 1;
          if (itemIndex >= items.length) {
            return const AppLoadMoreFooter();
          }
          final item = items[itemIndex];
          final currKey = item.createdAt == null ? '' : SchoolTime.dateKey(item.createdAt!);
          final prevKey = itemIndex > 0 && items[itemIndex - 1].createdAt != null
              ? SchoolTime.dateKey(items[itemIndex - 1].createdAt!)
              : null;
          final showDateHeader = item.createdAt != null && (itemIndex == 0 || currKey != prevKey);
          final marking = state.markingIds.contains(item.id);
          final tile = Opacity(
            opacity: marking ? 0.65 : 1,
            child: NotificationTile(
              title: item.title,
              message: item.message,
              time: item.createdAt,
              isRead: item.isRead,
              icon: _iconFor(item.type),
              onTap: marking ? null : () => onTapItem(item),
            ),
          );
          if (!showDateHeader) return tile;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.only(top: itemIndex == 0 ? AppSpacing.xxs : AppSpacing.sm, bottom: AppSpacing.xs),
                child: Semantics(
                  header: true,
                  child: Text(
                    _dateGroupLabel(l10n, item.createdAt, todayKey: todayKey, yesterdayKey: yesterdayKey),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              tile,
            ],
          );
        },
      ),
    );
  }
}
