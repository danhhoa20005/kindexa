import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/shell/unread_badges_bloc.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../notifications/presentation/widgets/push_permission_banner.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../domain/entities/chat_entities.dart';
import '../bloc/conversations_bloc.dart';
import '../widgets/chat_safety_dialog.dart';
import '../widgets/conversation_tile.dart';

typedef _ParentChildFilterOption = ({String filterKey, String label});

List<_ParentChildFilterOption> _readParentChildOptions(BuildContext context, List<String> fromConversations) {
  try {
    final childState = context.select<ChildSelectorBloc, (LoadStatus, List<({String id, String name, String cls})>)>(
      (b) => (
        b.state.status,
        b.state.children
            .map((c) => (id: c.id.trim(), name: c.fullName.trim(), cls: c.className.trim()))
            .where((c) => c.name.isNotEmpty)
            .toList(growable: false),
      ),
    );
    if (childState.$1 == LoadStatus.success || childState.$1 == LoadStatus.empty) {
      final nameCounts = <String, int>{};
      for (final c in childState.$2) {
        nameCounts[c.name] = (nameCounts[c.name] ?? 0) + 1;
      }
      final seenKeys = <String>{};
      final options = <_ParentChildFilterOption>[];
      for (final c in childState.$2) {
        final duplicateName = (nameCounts[c.name] ?? 0) > 1;
        final filterKey = (duplicateName && c.id.isNotEmpty) ? c.id : c.name;
        if (!seenKeys.add(filterKey)) continue;
        final label = (duplicateName && c.cls.isNotEmpty) ? '${c.name} (${c.cls})' : c.name;
        options.add((filterKey: filterKey, label: label));
      }
      options.sort((a, b) => a.label.compareTo(b.label));
      return options;
    }
    final combined = <String>{...fromConversations, ...childState.$2.map((c) => c.name)}.toList()..sort();
    return [for (final name in combined) (filterKey: name, label: name)];
  } on ProviderNotFoundException {
    // Cho phép chạy độc lập trong widget test không bọc ChildSelectorBloc.
    final fallback = fromConversations.toSet().toList()..sort();
    return [for (final name in fallback) (filterKey: name, label: name)];
  }
}

/// Tab tin nhắn dùng chung cho cả Phụ huynh (`/parent/messages`) và Giáo viên (`/teacher/messages`).
class ConversationsPage extends StatelessWidget {
  const ConversationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ConversationsBloc>()..add(const ConversationsStarted()),
      child: const ConversationsView(),
    );
  }
}

/// Nội dung màn hình danh sách hội thoại (tách riêng để kiểm thử widget với MockBloc).
class ConversationsView extends StatefulWidget {
  const ConversationsView({super.key});

  @override
  State<ConversationsView> createState() => _ConversationsViewState();
}

class _ConversationsViewState extends State<ConversationsView> {
  final _searchController = TextEditingController();
  late final AppLifecycleListener _lifecycleListener;
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<ConversationsBloc>().state.query;
    if (initialQuery.isNotEmpty) {
      _searchController.text = initialQuery;
      _showSearch = true;
    }
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!mounted) return;
        context.read<ConversationsBloc>().add(const ConversationsRefreshed());
        refreshUnreadBadges(context);
      },
    );
  }

  void _closeSearch() {
    setState(() => _showSearch = false);
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
    }
    final bloc = context.read<ConversationsBloc>();
    if (bloc.state.query.isNotEmpty) {
      bloc.add(const ConversationsSearchChanged(''));
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _searchController.dispose();
    super.dispose();
  }

  UnreadBadgesBloc? _maybeUnreadBloc(BuildContext context) {
    try {
      return context.read<UnreadBadgesBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ConversationsBloc>()..add(const ConversationsRefreshed());
    refreshUnreadBadges(context);
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openRoute(BuildContext context, String path) async {
    await context.push(path);
    if (!context.mounted) return;
    setState(() {});
    context.read<ConversationsBloc>().add(const ConversationsRefreshed());
    refreshUnreadBadges(context);
  }

  Future<void> _confirmArchive(BuildContext context, String conversationId) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.chatArchiveConfirmTitle,
      message: l10n.chatArchiveConfirmMessage,
      confirmLabel: l10n.chatArchiveAction,
      icon: Icons.archive_outlined,
    );
    if (confirmed && context.mounted) {
      context.read<ConversationsBloc>().add(ConversationArchiveRequested(conversationId));
    }
  }

  void _unarchive(BuildContext context, String conversationId) {
    context.read<ConversationsBloc>().add(ConversationArchiveRequested(conversationId, archived: false));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.parent);
    final unreadBloc = _maybeUnreadBloc(context);

    final hasActiveSearch = context.select<ConversationsBloc, bool>((b) => b.state.query.trim().isNotEmpty);
    final showArchived = context.select<ConversationsBloc, bool>((b) => b.state.showArchived);
    final searchOpen = _showSearch || hasActiveSearch;

    return PopScope(
      canPop: !searchOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && searchOpen) {
          _closeSearch();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.navMessages),
          actions: [
            IconButton(
              tooltip: l10n.commonSearch,
              onPressed: () {
                if (searchOpen) {
                  _closeSearch();
                } else {
                  setState(() => _showSearch = true);
                }
              },
              icon: Icon(searchOpen ? Icons.close_rounded : Icons.search_rounded),
            ),
            IconButton(
              tooltip: showArchived ? l10n.rdChatFilterInbox : l10n.rdChatFilterArchived,
              onPressed: () => context.read<ConversationsBloc>().add(ConversationsArchiveFilterChanged(!showArchived)),
              icon: Icon(showArchived ? Icons.inbox_rounded : Icons.inventory_2_outlined),
            ),
            IconButton(
              tooltip: l10n.chatSafetyAction,
              onPressed: () => showChatSafetyDialog(context),
              icon: const Icon(Icons.shield_outlined),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          tooltip: l10n.chatNewMessage,
          isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
          onPressed: () => _openRoute(context, ChatPaths.contactsFor(role)),
          icon: const Icon(Icons.edit_outlined),
          label: Text(l10n.chatNewMessage),
        ),
        body: MultiBlocListener(
          listeners: [
            BlocListener<ConversationsBloc, ConversationsState>(
              listenWhen: (a, b) =>
                  (b.failure != null && b.failure != a.failure && b.status.hasContent) ||
                  (b.actionFailure != null && b.actionFailure != a.actionFailure) ||
                  (b.actionFailure != null && b.actionTick != a.actionTick),
              listener: (context, state) {
                final err = state.actionFailure ?? state.failure;
                if (err == null) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, err))));
              },
            ),
            BlocListener<ConversationsBloc, ConversationsState>(
              listenWhen: (a, b) => a.archiveSuccessTick != b.archiveSuccessTick,
              listener: (context, state) {
                refreshUnreadBadges(context);
                final notice = state.lastArchivedState == false
                    ? l10n.rdChatUnarchivedNotice
                    : l10n.chatArchivedSuccess;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(notice)));
              },
            ),
            if (unreadBloc != null)
              BlocListener<UnreadBadgesBloc, UnreadBadgesState>(
                bloc: unreadBloc,
                listenWhen: (a, b) => a.chatChangeTick != b.chatChangeTick,
                listener: (context, _) {
                  final convBloc = context.read<ConversationsBloc>();
                  if (!convBloc.state.status.isBusy) {
                    convBloc.add(const ConversationsRefreshed());
                  }
                },
              ),
          ],
          child: BlocBuilder<ConversationsBloc, ConversationsState>(
            builder: (context, state) {
              final bloc = context.read<ConversationsBloc>();
              final childOptions = role == UserRole.parent
                  ? _readParentChildOptions(context, state.availableStudentNames)
                  : const <_ParentChildFilterOption>[];
              final teacherClasses = role == UserRole.teacher ? state.availableClasses : const <String>[];
              final unreadConvCount = state.unreadConversationsCount;

              final showFilterStrip =
                  state.items.isNotEmpty ||
                  state.showArchived ||
                  state.lastArchivedState != null ||
                  state.unreadOnly ||
                  state.studentFilter != null ||
                  state.classFilter != null ||
                  state.query.trim().isNotEmpty;

              final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppResponsiveFrame(child: PushPermissionBanner()),
                  AppResponsiveFrame(
                    child: AppExpandableBar(
                      expanded: _showSearch || state.query.trim().isNotEmpty,
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                      child: AppSearchBar(
                        controller: _searchController,
                        autofocus: _showSearch,
                        hint: l10n.chatSearchHint,
                        onChanged: (q) => bloc.add(ConversationsSearchChanged(q)),
                      ),
                    ),
                  ),
                  if (showFilterStrip)
                    AppResponsiveFrame(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xxs),
                        child: Row(
                          children: [
                            AppFilterChip(
                              label: l10n.rdChatFilterInbox,
                              selected: !state.showArchived && !state.unreadOnly,
                              onSelected: (_) {
                                if (state.showArchived) {
                                  bloc.add(const ConversationsArchiveFilterChanged(false));
                                } else if (state.unreadOnly) {
                                  bloc.add(const ConversationsUnreadOnlyChanged(false));
                                }
                              },
                            ),
                            if (!state.showArchived && (unreadConvCount > 0 || state.unreadOnly)) ...[
                              const SizedBox(width: AppSpacing.xs),
                              AppFilterChip(
                                label: l10n.chatFilterUnread(unreadConvCount),
                                selected: state.unreadOnly,
                                onSelected: (_) => bloc.add(ConversationsUnreadOnlyChanged(!state.unreadOnly)),
                              ),
                            ],
                            const SizedBox(width: AppSpacing.xs),
                            AppFilterChip(
                              label: l10n.rdChatFilterArchived,
                              selected: state.showArchived,
                              onSelected: (_) => bloc.add(const ConversationsArchiveFilterChanged(true)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (role == UserRole.parent && childOptions.length > 1)
                    AppResponsiveFrame(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xxs),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.xs),
                              child: AppFilterChip(
                                label: l10n.rdChatFilterAllChildren,
                                selected: state.studentFilter == null,
                                onSelected: (_) => bloc.add(const ConversationsStudentFilterChanged(null)),
                              ),
                            ),
                            for (final opt in childOptions)
                              Padding(
                                padding: const EdgeInsets.only(right: AppSpacing.xs),
                                child: AppFilterChip(
                                  label: opt.label,
                                  selected: state.studentFilter == opt.filterKey,
                                  onSelected: (_) => bloc.add(ConversationsStudentFilterChanged(opt.filterKey)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (role == UserRole.teacher && teacherClasses.isNotEmpty)
                    AppResponsiveFrame(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xxs),
                        child: Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: AppSpacing.xs),
                              child: AppFilterChip(
                                label: l10n.rdChatFilterAllClasses,
                                selected: state.classFilter == null,
                                onSelected: (_) => bloc.add(const ConversationsClassFilterChanged(null)),
                              ),
                            ),
                            for (final cls in teacherClasses)
                              Padding(
                                padding: const EdgeInsets.only(right: AppSpacing.xs),
                                child: AppFilterChip(
                                  label: cls,
                                  selected: state.classFilter == cls,
                                  onSelected: (_) => bloc.add(ConversationsClassFilterChanged(cls)),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  Expanded(
                    child: AsyncContent(
                      status: state.status,
                      failure: state.failure,
                      emptyTitle: state.showArchived ? l10n.rdChatEmptyArchivedTitle : l10n.chatEmptyTitle,
                      emptyMessage: state.showArchived ? null : l10n.chatEmptyMessage,
                      emptyIcon: state.showArchived ? Icons.inventory_2_outlined : Icons.chat_bubble_outline_rounded,
                      emptyIllustrationAsset: state.showArchived ? null : AppAssets.illustrationEmptyChat,
                      onRetry: () => bloc.add(const ConversationsRefreshed()),
                      onRefresh: () => _refresh(context),
                      builder: (_) => AppResponsiveFrame(
                        child: _ConversationList(
                          state: state,
                          role: role,
                          onOpenThread: (id) => _openRoute(context, ChatPaths.threadFor(role, id)),
                          onOpenContacts: () => _openRoute(context, ChatPaths.contactsFor(role)),
                          onArchive: (id) => _confirmArchive(context, id),
                          onUnarchive: (id) => _unarchive(context, id),
                          onOpenSafety: () => showChatSafetyDialog(context),
                          onLoadMore: () => bloc.add(const ConversationsMoreRequested()),
                          onClearFilters: () {
                            _searchController.clear();
                            if (state.query.isNotEmpty) bloc.add(const ConversationsSearchChanged(''));
                            if (state.unreadOnly) bloc.add(const ConversationsUnreadOnlyChanged(false));
                            if (state.studentFilter != null) bloc.add(const ConversationsStudentFilterChanged(null));
                            if (state.classFilter != null) bloc.add(const ConversationsClassFilterChanged(null));
                          },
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

sealed class _ConversationListEntry {
  const _ConversationListEntry();
}

final class _ClassHeaderEntry extends _ConversationListEntry {
  const _ClassHeaderEntry(this.className);
  final String className;
}

final class _ConversationItemEntry extends _ConversationListEntry {
  const _ConversationItemEntry(this.conversation);
  final Conversation conversation;
}

class _ConversationList extends StatelessWidget {
  const _ConversationList({
    required this.state,
    required this.role,
    required this.onOpenThread,
    required this.onOpenContacts,
    required this.onArchive,
    required this.onUnarchive,
    required this.onOpenSafety,
    required this.onLoadMore,
    required this.onClearFilters,
  });

  final ConversationsState state;
  final UserRole role;
  final ValueChanged<String> onOpenThread;
  final VoidCallback onOpenContacts;
  final ValueChanged<String> onArchive;
  final ValueChanged<String> onUnarchive;
  final VoidCallback onOpenSafety;
  final VoidCallback onLoadMore;
  final VoidCallback onClearFilters;

  List<_ConversationListEntry> _buildEntries(List<Conversation> visible) {
    if (role != UserRole.teacher) {
      return [for (final c in visible) _ConversationItemEntry(c)];
    }
    final grouped = <String, List<Conversation>>{};
    for (final c in visible) {
      final key = c.className.trim();
      grouped.putIfAbsent(key, () => <Conversation>[]).add(c);
    }
    if (grouped.length <= 1 && (grouped.keys.firstOrNull ?? '').isEmpty) {
      return [for (final c in visible) _ConversationItemEntry(c)];
    }
    final sortedKeys = grouped.keys.toList()..sort();
    final entries = <_ConversationListEntry>[];
    for (final cls in sortedKeys) {
      if (cls.isNotEmpty) entries.add(_ClassHeaderEntry(cls));
      for (final c in grouped[cls]!) {
        entries.add(_ConversationItemEntry(c));
      }
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = state.visible;
    final hasFilter =
        state.query.trim().isNotEmpty || state.unreadOnly || state.studentFilter != null || state.classFilter != null;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    if (visible.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
        children: [
          AppEmptyState(
            title: hasFilter
                ? l10n.chatSearchEmptyTitle
                : (state.showArchived ? l10n.rdChatEmptyArchivedTitle : l10n.chatEmptyTitle),
            message: (hasFilter || state.showArchived) ? null : l10n.chatEmptyMessage,
            icon: state.showArchived ? Icons.inventory_2_outlined : Icons.chat_bubble_outline_rounded,
            illustrationAsset: state.showArchived ? null : AppAssets.illustrationEmptyChat,
            action: hasFilter
                ? Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    alignment: WrapAlignment.center,
                    children: [
                      AppButton(
                        label: l10n.commonClearFilter,
                        icon: Icons.filter_alt_off_outlined,
                        variant: AppButtonVariant.outlined,
                        onPressed: onClearFilters,
                        expand: false,
                      ),
                      // Bộ lọc chạy trên dữ liệu đã tải: cho tải thêm trang cũ để không bỏ sót hội thoại.
                      if (state.hasMore)
                        AppButton(
                          label: l10n.rdAnnLoadMore,
                          icon: Icons.expand_more_rounded,
                          variant: AppButtonVariant.tonal,
                          loading: state.loadingMore,
                          onPressed: state.loadingMore ? null : onLoadMore,
                          expand: false,
                        ),
                    ],
                  )
                : state.showArchived
                ? null
                : AppButton(
                    label: l10n.chatNewMessage,
                    icon: Icons.edit_outlined,
                    onPressed: onOpenContacts,
                    expand: false,
                  ),
          ),
        ],
      );
    }

    final entries = _buildEntries(visible);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200 && state.hasMore && !state.loadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: ListView.separated(
        key: PageStorageKey<String>('conversations-list-${state.showArchived ? 'archived' : 'inbox'}'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 104),
        itemCount: entries.length + 1 + (state.loadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Align(
              alignment: Alignment.centerLeft,
              child: LastUpdatedLabel(time: state.lastUpdated),
            );
          }
          final itemIndex = index - 1;
          if (itemIndex >= entries.length) {
            return const AppLoadMoreFooter();
          }
          final entry = entries[itemIndex];
          return switch (entry) {
            _ClassHeaderEntry(:final className) => AppSectionHeader(title: className, topPadding: AppSpacing.xs),
            _ConversationItemEntry(:final conversation) => ConversationTile(
              key: ValueKey('conv-${conversation.id}'),
              conversation: conversation,
              isParentViewer: role == UserRole.parent,
              isArchived: state.showArchived,
              archiving: state.archivingIds.contains(conversation.id),
              onTap: () => onOpenThread(conversation.id),
              onArchive: state.showArchived ? null : () => onArchive(conversation.id),
              onUnarchive: state.showArchived ? () => onUnarchive(conversation.id) : null,
              onOpenSafety: onOpenSafety,
            ),
          };
        },
      ),
    );
  }
}
