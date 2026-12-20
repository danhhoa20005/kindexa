import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../domain/entities/chat_entities.dart';
import '../bloc/chat_contacts_bloc.dart';

/// Danh bạ nhắn tin (`/parent/contacts` và `/teacher/contacts`).
class ChatContactsPage extends StatelessWidget {
  const ChatContactsPage({super.key, this.initialQuery = '', this.initialStudentId, this.initialStudentName});

  final String initialQuery;
  final String? initialStudentId;
  final String? initialStudentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final bloc = sl<ChatContactsBloc>();
        final hasStudentScope =
            (initialStudentId != null && initialStudentId!.trim().isNotEmpty) ||
            (initialStudentName != null && initialStudentName!.trim().isNotEmpty);
        if (hasStudentScope) {
          bloc.add(ChatContactsStudentFilterChanged(initialStudentName, studentId: initialStudentId));
        }
        bloc.add(ChatContactsStarted(initialQuery: initialQuery));
        return bloc;
      },
      child: ChatContactsView(initialQuery: initialQuery),
    );
  }
}

/// Nội dung màn hình chọn người nhắn tin (tách riêng cho kiểm thử widget).
class ChatContactsView extends StatefulWidget {
  const ChatContactsView({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<ChatContactsView> createState() => _ChatContactsViewState();
}

class _ChatContactsViewState extends State<ChatContactsView> {
  late final _searchController = TextEditingController(text: widget.initialQuery);

  @override
  void didUpdateWidget(covariant ChatContactsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialQuery != oldWidget.initialQuery && _searchController.text != widget.initialQuery) {
      _searchController.value = TextEditingValue(
        text: widget.initialQuery,
        selection: TextSelection.collapsed(offset: widget.initialQuery.length),
      );
      context.read<ChatContactsBloc>().add(ChatContactsSearchChanged(widget.initialQuery));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAllFilters(ChatContactsBloc bloc, ChatContactsState state) {
    if (state.hasClassFilter) {
      bloc.add(const ChatContactsClassFilterChanged(null));
    }
    if (state.hasStudentFilter) {
      bloc.add(const ChatContactsStudentFilterChanged(null));
    }
    if (_searchController.text.isNotEmpty || state.query.isNotEmpty) {
      _searchController.clear();
      bloc.add(const ChatContactsSearchChanged(''));
    }
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ChatContactsBloc>()..add(const ChatContactsStarted());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final role = context.select<AuthBloc, UserRole>((b) => b.state.role ?? UserRole.parent);
    final isTeacher = role == UserRole.teacher;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.chatContactsTitle)),
      body: BlocConsumer<ChatContactsBloc, ChatContactsState>(
        listenWhen: (a, b) =>
            a.openStatus != b.openStatus || (b.failure != null && b.failure != a.failure && b.status.hasContent),
        listener: (context, state) {
          if (state.openStatus == SubmitStatus.success && state.openedConversationId != null) {
            context.pushReplacement(ChatPaths.threadFor(role, state.openedConversationId!));
            return;
          }
          final err = state.openStatus == SubmitStatus.failure ? state.openFailure : state.failure;
          if (err != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, err))));
          }
        },
        builder: (context, state) {
          final bloc = context.read<ChatContactsBloc>();
          final teacherClasses = isTeacher ? state.availableClasses : const <String>[];
          final parentStudentOptions = !isTeacher ? state.availableStudentOptions : const <ChatStudentFilterOption>[];

          final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                  child: AppSearchBar(
                    controller: _searchController,
                    hint: l10n.chatContactsSearchHint,
                    onChanged: (q) => bloc.add(ChatContactsSearchChanged(q)),
                  ),
                ),
              ),
              if (isTeacher && (teacherClasses.isNotEmpty || state.hasClassFilter))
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
                            onSelected: (_) => bloc.add(const ChatContactsClassFilterChanged(null)),
                          ),
                        ),
                        for (final cls in teacherClasses)
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: AppFilterChip(
                              label: cls,
                              selected: state.classFilter == cls,
                              onSelected: (_) => bloc.add(ChatContactsClassFilterChanged(cls)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              if (isTeacher && state.hasStudentFilter)
                AppResponsiveFrame(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.xxs),
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        AppFilterChip(
                          label: l10n.rdChatFilterAllChildren,
                          selected: false,
                          onSelected: (_) => _clearAllFilters(bloc, state),
                        ),
                        if (state.studentFilter != null && state.studentFilter!.trim().isNotEmpty)
                          AppFilterChip(
                            label: state.studentFilter!.trim(),
                            selected: true,
                            onSelected: (_) => _clearAllFilters(bloc, state),
                          ),
                      ],
                    ),
                  ),
                ),
              if (!isTeacher && (parentStudentOptions.length > 1 || state.hasStudentFilter))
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
                            selected: !state.hasStudentFilter,
                            onSelected: (_) => bloc.add(const ChatContactsStudentFilterChanged(null)),
                          ),
                        ),
                        for (final option in parentStudentOptions)
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: AppFilterChip(
                              label: option.label,
                              selected: state.isStudentOptionSelected(option),
                              onSelected: (_) => bloc.add(
                                ChatContactsStudentFilterChanged(option.studentName, studentId: option.studentId),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: AsyncContent(
                  status:
                      (state.status == LoadStatus.empty &&
                          (state.query.trim().isNotEmpty || state.hasActiveFilter || state.catalogContacts.isNotEmpty))
                      ? LoadStatus.success
                      : state.status,
                  failure: state.failure,
                  emptyTitle: l10n.chatContactsEmptyTitle,
                  emptyMessage: l10n.chatContactsEmptyMessage,
                  emptyIcon: Icons.contacts_outlined,
                  onRetry: () => bloc.add(const ChatContactsStarted()),
                  onRefresh: () => _refresh(context),
                  builder: (_) => AppResponsiveFrame(
                    child: _ContactsList(
                      state: state,
                      isTeacher: isTeacher,
                      onSelect: (contact) => bloc.add(ChatContactOpened(contact)),
                      onClearFilter: () => _clearAllFilters(bloc, state),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

sealed class _ContactListEntry {
  const _ContactListEntry();
}

final class _ContactClassHeader extends _ContactListEntry {
  const _ContactClassHeader(this.className, this.count);
  final String className;
  final int count;
}

final class _ContactRowEntry extends _ContactListEntry {
  const _ContactRowEntry(this.contact);
  final ChatContact contact;
}

class _ContactsList extends StatelessWidget {
  const _ContactsList({
    required this.state,
    required this.isTeacher,
    required this.onSelect,
    required this.onClearFilter,
  });

  final ChatContactsState state;
  final bool isTeacher;
  final ValueChanged<ChatContact> onSelect;
  final VoidCallback onClearFilter;

  List<_ContactListEntry> _buildEntries(List<ChatContact> visible) {
    if (!isTeacher) return [for (final c in visible) _ContactRowEntry(c)];
    final grouped = <String, List<ChatContact>>{};
    for (final c in visible) {
      grouped.putIfAbsent(c.className.trim(), () => <ChatContact>[]).add(c);
    }
    final sortedKeys = grouped.keys.toList()..sort();
    final entries = <_ContactListEntry>[];
    for (final cls in sortedKeys) {
      final list = grouped[cls]!;
      if (cls.isNotEmpty) entries.add(_ContactClassHeader(cls, list.length));
      for (final c in list) {
        entries.add(_ContactRowEntry(c));
      }
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final visible = state.visible;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    if (visible.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
        children: [
          AppEmptyState(
            title: l10n.chatSearchEmptyTitle,
            icon: Icons.search_off_rounded,
            action: (state.hasActiveFilter || state.query.trim().isNotEmpty)
                ? AppButton(
                    label: (isTeacher && !state.hasStudentFilter)
                        ? l10n.rdChatFilterAllClasses
                        : l10n.rdChatFilterAllChildren,
                    variant: AppButtonVariant.outlined,
                    expand: false,
                    onPressed: onClearFilter,
                  )
                : null,
          ),
        ],
      );
    }

    final entries = _buildEntries(visible);
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (context, index) {
        final entry = entries[index];
        return switch (entry) {
          _ContactClassHeader(:final className, :final count) => AppSectionHeader(
            title: '$className ($count)',
            topPadding: AppSpacing.xs,
          ),
          _ContactRowEntry(:final contact) => _ContactCard(
            key: ValueKey('contact-${contact.key}'),
            contact: contact,
            isTeacher: isTeacher,
            isOpening: state.openStatus == SubmitStatus.submitting && state.openingKey == contact.key,
            disabled: state.openStatus == SubmitStatus.submitting,
            onTap: () => onSelect(contact),
          ),
        };
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    super.key,
    required this.contact,
    required this.isTeacher,
    required this.isOpening,
    required this.disabled,
    required this.onTap,
  });

  final ChatContact contact;
  final bool isTeacher;
  final bool isOpening;
  final bool disabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtitle = contact.className.isNotEmpty
        ? l10n.chatStudentClass(contact.studentName, contact.className)
        : contact.studentName;
    return AppCard(
      onTap: disabled ? null : onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          AppAvatar(name: contact.fullName),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(contact.fullName, style: theme.textTheme.titleSmall),
                    if (isTeacher && contact.className.trim().isNotEmpty)
                      AppStatusChip(
                        label: contact.className.trim(),
                        tone: StatusTone.primary,
                        icon: Icons.groups_outlined,
                        dense: true,
                      ),
                    if (!isTeacher)
                      AppStatusChip(
                        label: contact.isHomeroom
                            ? l10n.chatRoleHomeroomTeacher
                            : PureL10n.pCoreRoleSupportTeacher(Localizations.maybeLocaleOf(context)?.languageCode),
                        tone: StatusTone.primary,
                        icon: Icons.school_outlined,
                        dense: true,
                      ),
                  ],
                ),
                if (subtitle.isNotEmpty)
                  Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          if (isOpening)
            const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
          else
            const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
