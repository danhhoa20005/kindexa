import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/shell/session_scope.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/system_notification_service.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/lucian_section_switcher.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../notifications/presentation/bloc/push_notification_bloc.dart';
import '../bloc/chat_thread_bloc.dart';
import '../widgets/chat_composer.dart';
import '../widgets/chat_message_actions.dart';
import '../widgets/chat_message_item.dart';
import '../widgets/chat_safety_dialog.dart';

/// Màn hình chi tiết cuộc trò chuyện (`/parent/messages/:id`, `/teacher/messages/:id`).
class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final myUserId = context.read<AuthBloc>().state.session?.user.id ?? '';
    return BlocProvider(
      create: (_) => sl<ChatThreadBloc>()..add(ChatThreadStarted(conversationId: conversationId, myUserId: myUserId)),
      child: ChatThreadView(conversationId: conversationId),
    );
  }
}

/// Nội dung màn hình luồng tin nhắn (lắng nghe vòng đời app để dừng/tiếp tục polling và đồng bộ thông báo hệ thống).
class ChatThreadView extends StatefulWidget {
  const ChatThreadView({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ChatThreadView> createState() => _ChatThreadViewState();
}

class _ChatThreadViewState extends State<ChatThreadView> {
  late final AppLifecycleListener _lifecycle;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToBottom = false;
  int _unreadArrivedWhileScrolled = 0;
  String? _lastSeenNewestId;
  ThreadItem? _editingItem;

  SystemNotificationService? get _notifService =>
      sl.isRegistered<SystemNotificationService>() ? sl<SystemNotificationService>() : null;

  PushNotificationBloc? _maybePushBloc(BuildContext context) {
    try {
      return context.read<PushNotificationBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _activateSystemThreadSuppression();
    _scrollController.addListener(_onScrollChanged);
    // PERFORMANCE: Dừng polling ngay khi app xuống nền và tiếp tục khi quay lại.
    _lifecycle = AppLifecycleListener(
      onPause: () => _setVisible(false),
      onHide: () => _setVisible(false),
      onInactive: () => _setVisible(false),
      onDetach: () => _setVisible(false),
      onResume: () => _setVisible(true),
    );
  }

  void _activateSystemThreadSuppression() {
    final service = _notifService;
    if (service == null || widget.conversationId.isEmpty) return;
    service.activeConversationId = widget.conversationId;
    unawaited(service.cancelByTag('chat:${widget.conversationId}'));
  }

  void _clearSystemThreadSuppression() {
    final service = _notifService;
    if (service != null && service.activeConversationId == widget.conversationId) {
      service.activeConversationId = null;
    }
  }

  void _onScrollChanged() {
    if (!_scrollController.hasClients) return;
    final scrolledUp = _scrollController.offset > 220;
    if (scrolledUp != _showScrollToBottom) {
      setState(() {
        _showScrollToBottom = scrolledUp;
        if (!scrolledUp) {
          _unreadArrivedWhileScrolled = 0;
        }
      });
    }
  }

  void _jumpToLatest() {
    if (!_scrollController.hasClients) return;
    if (context.shouldReduceMotion) {
      _scrollController.jumpTo(0);
    } else {
      _scrollController.animateTo(0, duration: AppDurations.page, curve: AppCurves.spatialPush);
    }
    if (_unreadArrivedWhileScrolled > 0) {
      setState(() => _unreadArrivedWhileScrolled = 0);
    }
  }

  Future<void> _confirmDiscardInlineEdit() async {
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (discard && mounted) {
      setState(() => _editingItem = null);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
  }

  void _setVisible(bool visible) {
    if (!mounted) return;
    if (visible) {
      _activateSystemThreadSuppression();
    } else {
      _clearSystemThreadSuppression();
    }
    context.read<ChatThreadBloc>().add(ChatThreadVisibilityChanged(visible: visible));
  }

  Future<void> _confirmArchive(BuildContext context, ChatThreadBloc bloc) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.chatArchiveConfirmTitle,
      message: l10n.chatArchiveConfirmMessage,
      confirmLabel: l10n.chatArchiveAction,
      icon: Icons.archive_outlined,
    );
    if (confirmed && mounted) {
      bloc.add(const ChatConversationArchived());
    }
  }

  @override
  void dispose() {
    _clearSystemThreadSuppression();
    _lifecycle.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pushBloc = _maybePushBloc(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (a, b) =>
              a.status != b.status ||
              a.role != b.role ||
              a.session?.tenant.isModuleEnabled(TenantModules.chat) !=
                  b.session?.tenant.isModuleEnabled(TenantModules.chat),
          listener: (_, authState) {
            final chatAllowed =
                authState.status == AuthStatus.authenticated &&
                (authState.role?.canUseChat ?? false) &&
                (authState.session?.tenant.isModuleEnabled(TenantModules.chat) ?? true);
            if (!chatAllowed) {
              _setVisible(false);
            }
          },
        ),
        if (pushBloc != null)
          BlocListener<PushNotificationBloc, PushNotificationState>(
            bloc: pushBloc,
            listenWhen: (a, b) => a.chatInvalidationTick != b.chatInvalidationTick,
            listener: (context, pushState) {
              context.read<ChatThreadBloc>().add(
                ChatThreadExternalInvalidated(conversationId: pushState.lastInvalidatedConversationId),
              );
            },
          ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => !a.archived && b.archived,
          listener: (context, _) {
            refreshUnreadBadges(context, clearedConversationId: widget.conversationId);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.chatArchivedSuccess)));
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => a.unarchivedTick != b.unarchivedTick,
          listener: (context, _) {
            refreshUnreadBadges(context);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.rdChatUnarchivedNotice)));
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => a.markReadTick != b.markReadTick,
          listener: (context, _) => refreshUnreadBadges(context, clearedConversationId: widget.conversationId),
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => a.newestServerId != b.newestServerId && b.newestServerId != null,
          listener: (_, state) {
            final newestId = state.newestServerId;
            if (_lastSeenNewestId == null) {
              _lastSeenNewestId = newestId;
              return;
            }
            if (newestId != null && newestId != _lastSeenNewestId) {
              _lastSeenNewestId = newestId;
              final newestItem = state.items.lastOrNull;
              if (_showScrollToBottom && newestItem != null && !state.isMine(newestItem.message)) {
                setState(() => _unreadArrivedWhileScrolled++);
              }
            }
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => a.actionStatus != b.actionStatus && b.actionStatus == SubmitStatus.success,
          listener: (_, _) {
            if (_editingItem != null) {
              setState(() => _editingItem = null);
            }
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.actionStatus == SubmitStatus.failure && b.actionFailure != a.actionFailure,
          listener: (context, state) {
            if (state.actionFailure == null) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.actionFailure!))));
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.failure != null && b.failure != a.failure && b.status != LoadStatus.failure,
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.reportSubmittedTick != a.reportSubmittedTick,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.chatReportSubmittedToast)));
          },
        ),
        BlocListener<ChatThreadBloc, ChatThreadState>(
          listenWhen: (a, b) => b.blockUpdatedTick != a.blockUpdatedTick,
          listener: (context, _) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.chatBlockUpdatedToast)));
          },
        ),
      ],
      child: BlocBuilder<ChatThreadBloc, ChatThreadState>(
        builder: (context, state) {
          final bloc = context.read<ChatThreadBloc>();
          final conv = state.conversation;
          final subtitle = conv == null
              ? null
              : (conv.className.isNotEmpty
                    ? l10n.chatStudentClass(conv.studentName, conv.className)
                    : conv.studentName);
          final canCompose = state.status.hasContent || state.status == LoadStatus.empty;
          final isConvArchived = conv?.archived ?? false;

          return PopScope(
            canPop: _editingItem == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && _editingItem != null) {
                unawaited(_confirmDiscardInlineEdit());
              }
            },
            child: Scaffold(
              appBar: AppBar(
                toolbarHeight:
                    (subtitle != null && subtitle.isNotEmpty && MediaQuery.textScalerOf(context).scale(1) > 1.25)
                    ? 76
                    : null,
                titleSpacing: 0,
                title: Row(
                  children: [
                    if (conv != null && conv.otherName.isNotEmpty) ...[
                      AppAvatar(name: conv.otherName, size: 34),
                      const SizedBox(width: AppSpacing.xs + 2),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AppReadableText(conv?.otherName ?? l10n.navMessages, singleLineOnly: true),
                          if (subtitle != null && subtitle.isNotEmpty)
                            AppReadableText(
                              subtitle,
                              singleLineOnly: true,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: l10n.chatRefreshTooltip,
                    onPressed: state.status.isBusy ? null : () => bloc.add(const ChatThreadRefreshed()),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l10n.chatMoreOptions,
                    enabled: !state.archiving,
                    onSelected: (choice) {
                      if (choice == 'archive') {
                        _confirmArchive(context, bloc);
                      } else if (choice == 'unarchive') {
                        bloc.add(const ChatConversationArchived(archived: false));
                      } else if (choice == 'safety') {
                        showChatSafetyDialog(
                          context,
                          bloc: bloc,
                          counterpartUserId: conv?.otherUserId,
                          isBlocked: state.isConversationBlocked,
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      if (isConvArchived)
                        PopupMenuItem(
                          value: 'unarchive',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.unarchive_outlined),
                            title: Text(l10n.rdChatUnarchiveAction),
                          ),
                        )
                      else
                        PopupMenuItem(
                          value: 'archive',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.archive_outlined),
                            title: Text(l10n.chatArchiveAction),
                          ),
                        ),
                      PopupMenuItem(
                        value: 'safety',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.shield_outlined),
                          title: Text(l10n.chatSafetyAction),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              body: Column(
                children: [
                  if (isConvArchived)
                    _ArchivedThreadBanner(
                      archiving: state.archiving,
                      onUnarchive: () => bloc.add(const ChatConversationArchived(archived: false)),
                    ),
                  if (state.isConversationBlocked)
                    _BlockedThreadBanner(
                      busy: state.actionStatus == SubmitStatus.submitting,
                      onUnblock: (!state.isBlockedByMe || conv == null || conv.otherUserId.isEmpty)
                          ? null
                          : () => bloc.add(ChatUserBlockToggled(blockedUserId: conv.otherUserId, blocked: false)),
                    ),
                  if (conv != null && conv.studentAllergies.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
                      color: context.semantic.dangerContainer,
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, size: AppSizes.iconSm, color: context.semantic.danger),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.chatStudentAllergyContext(
                                conv.studentAllergies
                                    .map(
                                      (a) => PreschoolEnums.allergenCsvLabel(
                                        a,
                                        Localizations.localeOf(context).languageCode,
                                      ),
                                    )
                                    .where((s) => s.isNotEmpty)
                                    .join(', '),
                              ),
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: context.semantic.danger, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                        child: Stack(
                          children: [
                            _ThreadBody(
                              state: state,
                              scrollController: _scrollController,
                              onRetryLoad: () {
                                final myUserId = context.read<AuthBloc>().state.session?.user.id ?? '';
                                bloc.add(ChatThreadStarted(conversationId: widget.conversationId, myUserId: myUserId));
                              },
                              onLoadOlder: () => bloc.add(const ChatOlderRequested()),
                              onLongPress: (item, canEditOrDelete, isIncoming) => showChatMessageActions(
                                context,
                                item: item,
                                bloc: bloc,
                                canEditOrDelete: canEditOrDelete,
                                isIncoming: isIncoming,
                                onStartInlineEdit: (target) => setState(() => _editingItem = target),
                              ),
                              onCheckDelivery: () => bloc.add(const ChatThreadRefreshed()),
                              onRetrySend: (key) => bloc.add(ChatMessageRetried(key)),
                              onDiscardFailed: (key) => bloc.add(ChatFailedMessageDiscarded(key)),
                            ),
                            if (_showScrollToBottom)
                              Positioned(
                                right: AppSpacing.md,
                                bottom: AppSpacing.sm,
                                child: _JumpToLatestButton(
                                  unreadCount: _unreadArrivedWhileScrolled,
                                  onPressed: _jumpToLatest,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (canCompose && !state.isConversationBlocked)
                    DecoratedBox(
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
                      child: AppResponsiveFrame(
                        child: ChatComposer(
                          conversationId: widget.conversationId,
                          sending: state.isSending || state.actionStatus == SubmitStatus.submitting,
                          editingMessageId: _editingItem?.message.id,
                          editingInitialBody: _editingItem?.message.body,
                          enableQuickTemplates: true,
                          isTeacher: context.select<AuthBloc, bool>((b) => b.state.role != UserRole.parent),
                          onCancelEdit: () => setState(() => _editingItem = null),
                          onSubmitEdit: (messageId, body) => bloc.add(ChatMessageEdited(messageId, body)),
                          onSubmit: (text) {
                            bloc.add(ChatMessageSubmitted(text));
                            _jumpToLatest();
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BlockedThreadBanner extends StatelessWidget {
  const _BlockedThreadBanner({required this.busy, required this.onUnblock});

  final bool busy;
  final VoidCallback? onUnblock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      key: const ValueKey<String>('chat.thread.blockedBanner'),
      color: scheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(Icons.block_rounded, size: 18, color: scheme.onErrorContainer),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppReadableText(
              l10n.chatBlockedThreadBanner,
              preferSingleLine: false,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
            ),
          ),
          if (onUnblock != null) TextButton(onPressed: busy ? null : onUnblock, child: Text(l10n.chatUnblockUserBtn)),
        ],
      ),
    );
  }
}

class _ArchivedThreadBanner extends StatelessWidget {
  const _ArchivedThreadBanner({required this.archiving, required this.onUnarchive});

  final bool archiving;
  final VoidCallback onUnarchive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Icon(Icons.inventory_2_outlined, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: AppReadableText(
              l10n.chatArchivedThreadBanner,
              preferSingleLine: false,
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          TextButton(onPressed: archiving ? null : onUnarchive, child: Text(l10n.rdChatUnarchiveAction)),
        ],
      ),
    );
  }
}

class _JumpToLatestButton extends StatelessWidget {
  const _JumpToLatestButton({required this.unreadCount, required this.onPressed});

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final tactile = context.tactile;
    final hasUnread = unreadCount > 0;
    final bgColor = hasUnread ? scheme.primary : scheme.surface;
    final fgColor = hasUnread ? scheme.onPrimary : scheme.onSurface;
    final borderColor = hasUnread ? scheme.primary : tactile.outlineSubtle;
    final lipColor = hasUnread ? tactile.brandDepth : tactile.secondaryDepth;
    final label = hasUnread ? l10n.chatJumpToNewCount(unreadCount) : l10n.chatJumpToLatest;
    return HnSpringScale(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.chip,
          border: Border.all(color: borderColor, width: AppSizes.borderWidth),
          boxShadow: [BoxShadow(color: lipColor, offset: const Offset(0, 2))],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.chip,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: AppRadius.chip,
            onTap: () {
              AppHaptics.selection();
              onPressed();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_downward_rounded, size: 16, color: fgColor),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: fgColor, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThreadBody extends StatelessWidget {
  const _ThreadBody({
    required this.state,
    required this.scrollController,
    required this.onRetryLoad,
    required this.onLoadOlder,
    required this.onLongPress,
    required this.onCheckDelivery,
    required this.onRetrySend,
    required this.onDiscardFailed,
  });

  final ChatThreadState state;
  final ScrollController scrollController;
  final VoidCallback onRetryLoad;
  final VoidCallback onLoadOlder;
  final void Function(ThreadItem item, bool canEditOrDelete, bool isIncoming) onLongPress;
  final VoidCallback onCheckDelivery;
  final ValueChanged<String> onRetrySend;
  final ValueChanged<String> onDiscardFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final String phaseKey;
    final Widget phaseChild;
    if (state.status == LoadStatus.initial || state.status == LoadStatus.loading) {
      phaseKey = 'loading';
      phaseChild = Padding(
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
        child: const AppSkeleton(lines: 2, showAvatar: false, itemCount: 5),
      );
    } else if (state.status == LoadStatus.failure && state.failure != null) {
      phaseKey = 'error';
      phaseChild = LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: AppErrorState(failure: state.failure!, onRetry: onRetryLoad),
          ),
        ),
      );
    } else if (state.items.isEmpty) {
      phaseKey = 'empty';
      phaseChild = LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: AppEmptyState(
              title: l10n.chatThreadEmptyTitle,
              message: l10n.chatThreadEmptyMessage,
              icon: Icons.chat_outlined,
            ),
          ),
        ),
      );
    } else {
      phaseKey = 'list';
      final totalCount = state.items.length + (state.hasMore ? 1 : 0);
      final now = SchoolTime.now();
      final todayKey = SchoolTime.dateKey(now);
      final yesterdayKey = SchoolTime.dateKey(DateTime(now.year, now.month, now.day - 1));
      var latestConfirmedMineIndex = -1;
      for (var i = state.items.length - 1; i >= 0; i--) {
        final candidate = state.items[i];
        if (!candidate.isLocal && state.isMine(candidate.message) && !candidate.message.deleted) {
          latestConfirmedMineIndex = i;
          break;
        }
      }

      phaseChild = NotificationListener<ScrollNotification>(
        onNotification: (n) {
          // NOTE: ListView reverse=true nên cuộn lên đầu là tiến tới maxScrollExtent.
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 160 && state.hasMore && !state.loadingOlder) {
            onLoadOlder();
          }
          return false;
        },
        child: ListView.builder(
          key: PageStorageKey<String>('chat-thread-${state.conversationId}'),
          controller: scrollController,
          reverse: true,
          padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.sm),
          itemCount: totalCount,
          itemBuilder: (context, index) {
            if (state.hasMore && index == state.items.length) {
              return state.loadingOlder
                  ? const AppLoadMoreFooter(compact: true, showAvatar: false)
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                      child: Center(
                        child: TextButton(onPressed: onLoadOlder, child: Text(l10n.chatLoadOlder)),
                      ),
                    );
            }
            final chronoIndex = state.items.length - 1 - index;
            final item = state.items[chronoIndex];
            final currAt = item.message.createdAt;
            final currKey = currAt == null ? null : SchoolTime.dateKey(currAt);
            final prevAt = chronoIndex > 0 ? state.items[chronoIndex - 1].message.createdAt : null;
            final prevKey = prevAt == null ? null : SchoolTime.dateKey(prevAt);
            final showDateChip = currKey != null && (chronoIndex == 0 || currKey != prevKey);
            final showUnreadDivider =
                state.initialFirstUnreadId != null && !item.isLocal && item.message.id == state.initialFirstUnreadId;
            final isMine = state.isMine(item.message);
            final canEditOrDelete = !item.isLocal && isMine && !item.message.deleted;
            final canCopy = !item.message.deleted;

            final messageWidget = ChatMessageItem(
              key: ValueKey('msg-${item.key}'),
              item: item,
              isMine: isMine,
              showSentConfirmed: chronoIndex == latestConfirmedMineIndex,
              onLongPress: canCopy ? () => onLongPress(item, canEditOrDelete, !isMine && !item.isLocal) : null,
              onCheckDelivery: item.delivery == DeliveryState.unknown ? onCheckDelivery : null,
              onRetry: item.delivery == DeliveryState.failed ? () => onRetrySend(item.key) : null,
              onDiscard: item.isFailedOrUnknown ? () => onDiscardFailed(item.key) : null,
            );
            if (!showDateChip && !showUnreadDivider) return messageWidget;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showDateChip)
                  _ChatDateSeparator(
                    label: currKey == todayKey
                        ? l10n.commonToday
                        : (currKey == yesterdayKey ? l10n.commonYesterday : Formatters.date(currAt)),
                  ),
                if (showUnreadDivider) _ChatUnreadDivider(label: l10n.chatUnreadDivider),
                messageWidget,
              ],
            );
          },
        ),
      );
    }
    return LucianSectionSwitcher(sectionKey: ValueKey<String>(phaseKey), child: phaseChild);
  }
}

/// Nhãn ngăn cách ngày nằm giữa các tin nhắn khác ngày trong cuộc trò chuyện (P21/T15).
class _ChatDateSeparator extends StatelessWidget {
  const _ChatDateSeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xxs + 1),
          decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest, borderRadius: AppRadius.chip),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Vạch đánh dấu mốc tin nhắn chưa đọc đầu tiên khi mở cuộc trò chuyện.
class _ChatUnreadDivider extends StatelessWidget {
  const _ChatUnreadDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Divider(color: scheme.primary.withValues(alpha: 0.35), thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: AppRadius.chip),
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(child: Divider(color: scheme.primary.withValues(alpha: 0.35), thickness: 1)),
        ],
      ),
    );
  }
}
