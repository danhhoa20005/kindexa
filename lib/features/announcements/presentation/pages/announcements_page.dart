import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/selection_scope.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/announcement.dart';
import '../bloc/announcements_bloc.dart';

ChildSelectorBloc? _maybeChildBloc(BuildContext context) {
  try {
    return context.read<ChildSelectorBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Màn hình danh sách thông báo lớp (`/parent/announcements`, `/teacher/announcements`).
class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.read<AuthBloc>().state.role ?? UserRole.unsupported;
    final isPrincipal = role == UserRole.principal;
    final isParent = role == UserRole.parent;
    final canManage = role == UserRole.teacher || isPrincipal;
    final requireClassScope = canManage && !isPrincipal;
    final childBloc = isParent ? _maybeChildBloc(context) : null;
    final parentChildClassroomId = childBloc?.state.selected?.classroomId;
    final initialClassroomId = requireClassScope
        ? readSelectedClassroomId(context)
        : (isParent ? parentChildClassroomId : null);

    Widget view = AnnouncementsView(
      isTeacher: canManage,
      allowAllClasses: isPrincipal,
      requireClassScope: requireClassScope,
      createPath: AnnouncementsPaths.newForRole(role),
    );
    if (isPrincipal) {
      view = BlocListener<ClassSelectorBloc, ClassSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId,
        listener: (context, classState) =>
            context.read<AnnouncementsBloc>().add(AnnouncementsClassroomChanged(classState.selectedId)),
        child: view,
      );
    } else if (isParent && childBloc != null) {
      view = BlocListener<ChildSelectorBloc, ChildSelectorState>(
        listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.classroomId != b.selected?.classroomId,
        listener: (context, childState) =>
            context.read<AnnouncementsBloc>().add(AnnouncementsParentChildChanged(childState.selected?.classroomId)),
        child: view,
      );
    }

    return BlocProvider(
      create: (_) {
        final bloc = sl<AnnouncementsBloc>();
        if (!requireClassScope || initialClassroomId != null) {
          bloc.add(
            AnnouncementsStarted(
              classroomId: initialClassroomId,
              childClassroomId: isParent ? parentChildClassroomId : null,
            ),
          );
        }
        return bloc;
      },
      child: view,
    );
  }
}

/// Nội dung danh sách thông báo lớp (tách riêng cho kiểm thử widget).
class AnnouncementsView extends StatelessWidget {
  const AnnouncementsView({
    super.key,
    required this.isTeacher,
    this.allowAllClasses = false,
    this.requireClassScope = false,
    this.createPath = AnnouncementsPaths.teacherNew,
  });

  final bool isTeacher;
  final bool allowAllClasses;
  final bool requireClassScope;
  final String createPath;

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<AnnouncementsBloc>()..add(const AnnouncementsRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _openCreate(BuildContext context) async {
    final created = await context.push<bool>(createPath);
    if (created == true && context.mounted) {
      context.read<AnnouncementsBloc>().add(const AnnouncementsRefreshed());
    }
  }

  void _navigateParentTab(BuildContext context, String path) {
    if (GoRouter.maybeOf(context) != null) {
      context.go(path);
    }
  }

  String _dateGroupLabel(
    BuildContext context,
    DateTime? publishedAt, {
    required String todayKey,
    required String yesterdayKey,
  }) {
    final l10n = context.l10n;
    if (publishedAt == null) return l10n.commonNotAvailable;
    final key = SchoolTime.dateKey(publishedAt);
    if (key == todayKey) return l10n.commonToday;
    if (key == yesterdayKey) return l10n.commonYesterday;
    final locale = Localizations.localeOf(context).languageCode;
    return Formatters.weekdayDate(SchoolTime.toSchool(publishedAt), locale);
  }

  Widget _buildFeedList(
    BuildContext context, {
    required AnnouncementsBloc bloc,
    required AnnouncementsState state,
    required bool canDailyCare,
    required bool canChat,
  }) {
    final l10n = context.l10n;
    final visibleItems = state.visibleItems;
    final now = SchoolTime.now();
    final todayKey = SchoolTime.dateKey(now);
    final yesterdayKey = SchoolTime.dateKey(DateTime(now.year, now.month, now.day - 1));
    final rows = <Widget>[
      Align(
        alignment: Alignment.centerLeft,
        child: LastUpdatedLabel(time: state.lastUpdated),
      ),
    ];

    String? previousGroupKey;
    for (final item in visibleItems) {
      final itemDateKey = item.publishedAt == null ? null : SchoolTime.dateKey(item.publishedAt!);
      final groupKey = itemDateKey;
      if (groupKey != null && groupKey != previousGroupKey) {
        previousGroupKey = groupKey;
        rows.add(
          AppSectionHeader(
            title: _dateGroupLabel(context, item.publishedAt, todayKey: todayKey, yesterdayKey: yesterdayKey),
            topPadding: rows.length == 1 ? 0 : AppSpacing.xs,
          ),
        );
      }
      final matchesChildClass =
          state.childClassroomId == null || item.classroomId.isEmpty || item.classroomId == state.childClassroomId;
      final hasSameDayCare =
          !isTeacher &&
          canDailyCare &&
          itemDateKey != null &&
          matchesChildClass &&
          state.careReportDateKeys.contains(itemDateKey);
      rows.add(
        _AnnouncementCard(
          item: item,
          isParent: !isTeacher,
          hasSameDayCareReport: hasSameDayCare,
          onOpenCareSameDay: hasSameDayCare
              ? () => _navigateParentTab(context, '${AppPaths.parentCare}?date=$itemDateKey')
              : null,
          onMessageTeacher: (!isTeacher && canChat) ? () => _navigateParentTab(context, AppPaths.parentMessages) : null,
        ),
      );
    }
    if (state.hasMoreVisible) {
      rows.add(
        AppButton(
          label: l10n.rdAnnLoadMore,
          icon: Icons.expand_more_rounded,
          variant: AppButtonVariant.outlined,
          onPressed: () => bloc.add(const AnnouncementsLoadMoreRequested()),
        ),
      );
    }

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return AppResponsiveFrame(
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, isTeacher ? 88 : AppSpacing.xl),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, index) => rows[index],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = context.l10n;
    final canDailyCare = isTenantModuleEnabled(context, TenantModules.dailyCare);
    final canChat = isTenantModuleEnabled(context, TenantModules.chat);
    return BlocConsumer<AnnouncementsBloc, AnnouncementsState>(
      listenWhen: (a, b) => b.failure != null && b.failure != a.failure && b.status.hasContent,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failureMessage(l10n, state.failure!))));
      },
      builder: (context, state) {
        final bloc = context.read<AnnouncementsBloc>();
        final content = AsyncContent(
          status: state.status,
          failure: state.failure,
          emptyTitle: l10n.announcementsEmptyTitle,
          emptyMessage: l10n.announcementsEmptyMessage,
          emptyIcon: Icons.campaign_outlined,
          onRetry: () =>
              bloc.add(AnnouncementsStarted(classroomId: state.classroomId, childClassroomId: state.childClassroomId)),
          onRefresh: () => _refresh(context),
          builder: (_) =>
              _buildFeedList(context, bloc: bloc, state: state, canDailyCare: canDailyCare, canChat: canChat),
        );
        if (allowAllClasses) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppResponsiveFrame(child: _PrincipalScopeBar(selectedClassroomId: state.classroomId)),
              Expanded(child: content),
            ],
          );
        }
        if (!isTeacher) {
          final childBloc = _maybeChildBloc(context);
          final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (childBloc != null)
                BlocSelector<ChildSelectorBloc, ChildSelectorState, bool>(
                  bloc: childBloc,
                  selector: (s) => s.hasMultiple,
                  builder: (_, hasMultiple) => hasMultiple
                      ? AppResponsiveFrame(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, 0),
                            child: const ChildSwitcher(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              AppResponsiveFrame(child: _ParentScopeBar(filterByChildClass: state.filterByChildClass)),
              Expanded(child: content),
            ],
          );
        }
        return content;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.announcementsTitle),
        actions: [
          if (isTeacher)
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Center(child: ClassSwitcher()),
            ),
        ],
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              tooltip: l10n.announcementsNewAction,
              isExtended: MediaQuery.sizeOf(context).width >= 360 && MediaQuery.textScalerOf(context).scale(1) < 1.5,
              onPressed: () => _openCreate(context),
              icon: const Icon(Icons.campaign_outlined),
              label: Text(l10n.announcementsNewAction),
            )
          : null,
      body: requireClassScope
          ? ClassScope(
              onChanged: (room) => context.read<AnnouncementsBloc>().add(AnnouncementsClassroomChanged(room.id)),
              builder: (context, _) => _buildBody(context),
            )
          : _buildBody(context),
    );
  }
}

/// Thanh lọc phạm vi thông báo dành cho Phụ huynh: "Theo lớp của bé" hoặc "Tất cả thông báo".
class _ParentScopeBar extends StatelessWidget {
  const _ParentScopeBar({required this.filterByChildClass});

  final bool filterByChildClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AnnouncementsBloc>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          AppFilterChip(
            label: l10n.rdAnnFilterMyChildClass,
            selected: filterByChildClass,
            onSelected: (_) => bloc.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: true)),
          ),
          AppFilterChip(
            label: l10n.rdAnnFilterAllAnnouncements,
            selected: !filterByChildClass,
            onSelected: (_) => bloc.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: false)),
          ),
        ],
      ),
    );
  }
}

/// Thanh lọc phạm vi lớp cho Hiệu trưởng: hỗ trợ "Tất cả lớp" (`classroomId: null`) hoặc từng lớp (PR14).
class _PrincipalScopeBar extends StatelessWidget {
  const _PrincipalScopeBar({required this.selectedClassroomId});

  final String? selectedClassroomId;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AnnouncementsBloc>();
    final useCompactHorizontal =
        MediaQuery.sizeOf(context).height < 580 || MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      builder: (context, classState) {
        final chips = <Widget>[
          AppFilterChip(
            label: context.l10n.announcementsAllClasses,
            selected: selectedClassroomId == null,
            onSelected: (_) => bloc.add(const AnnouncementsClassroomChanged(null)),
          ),
          for (final room in classState.classrooms)
            AppFilterChip(
              label: room.name,
              selected: selectedClassroomId == room.id,
              onSelected: (_) {
                // Đồng bộ lớp đang xem với ClassSelectorBloc để nút tạo thông báo gửi đúng lớp.
                if (classState.selectedId != room.id) {
                  context.read<ClassSelectorBloc>().add(ClassSelected(room.id));
                }
                bloc.add(AnnouncementsClassroomChanged(room.id));
              },
            ),
        ];
        if (useCompactHorizontal) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
            child: Row(
              children: [
                for (var i = 0; i < chips.length; i++) ...[if (i > 0) const SizedBox(width: AppSpacing.xs), chips[i]],
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
          child: Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: chips),
        );
      },
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.item,
    this.isParent = false,
    this.hasSameDayCareReport = false,
    this.onOpenCareSameDay,
    this.onMessageTeacher,
  });

  final Announcement item;
  final bool isParent;
  final bool hasSameDayCareReport;
  final VoidCallback? onOpenCareSameDay;
  final VoidCallback? onMessageTeacher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final formattedTime = item.publishedAt == null ? '' : Formatters.time(item.publishedAt);
    final meta = formattedTime.isEmpty
        ? item.createdByName
        : item.createdByName.isNotEmpty
        ? l10n.announcementsByAuthor(item.createdByName, formattedTime)
        : formattedTime;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.className.isNotEmpty) ...[
            AppStatusChip(label: item.className, tone: StatusTone.primary, icon: Icons.groups_outlined, dense: true),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(item.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          if (meta.isNotEmpty)
            Text(meta, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          Text(item.content, style: theme.textTheme.bodyMedium),
          if (isParent && (hasSameDayCareReport || onMessageTeacher != null)) ...[
            const Divider(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (hasSameDayCareReport && onOpenCareSameDay != null)
                  TextButton.icon(
                    onPressed: onOpenCareSameDay,
                    icon: const Icon(Icons.menu_book_outlined, size: AppSizes.iconSm),
                    label: Text(l10n.rdAnnOpenCareSameDay),
                  ),
                if (onMessageTeacher != null)
                  TextButton.icon(
                    onPressed: onMessageTeacher,
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: AppSizes.iconSm),
                    label: Text(l10n.rdAnnMessageTeacher),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
