import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/care_note_severity.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../core/widgets/lucian_segmented_meter.dart';
import '../../../students/domain/entities/student.dart';
import '../../../students/presentation/bloc/child_selector_bloc.dart';
import '../../../students/presentation/widgets/child_switcher.dart';
import '../../domain/entities/care_entities.dart';
import '../bloc/parent_care_bloc.dart';
import '../widgets/parent_care_timeline.dart';

/// Tab Sổ bé (`/parent/care`, `P-04` + `PT-06`):
/// mặc định lọc `Hôm nay`, bộ lọc 4 chip (`Hôm nay / Hôm qua / Chọn ngày / Lịch sử`),
/// thanh tiến độ đúng ngày tách bạch số mục cá nhân vs sổ chung của lớp,
/// ưu tiên lưu ý riêng & nhật ký riêng trước thông tin chung của lớp, và cuộn ảo hóa bằng Slivers.
class ParentCareBookPage extends StatelessWidget {
  const ParentCareBookPage({super.key, this.initialDateKey, this.clock});

  final String? initialDateKey;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ParentCareBloc>(),
    child: ParentCareBookView(initialDateKey: initialDateKey, clock: clock),
  );
}

/// Nội dung trang Sổ bé (tách riêng để dễ kiểm thử với MockBloc).
class ParentCareBookView extends StatefulWidget {
  const ParentCareBookView({super.key, this.initialDateKey, this.clock});

  final String? initialDateKey;
  final DateTime Function()? clock;

  @override
  State<ParentCareBookView> createState() => _ParentCareBookViewState();
}

class _ParentCareBookViewState extends State<ParentCareBookView> {
  late String? _pendingDateKey = _resolveInitialDeepLink(widget.initialDateKey);

  String _todayKey() => SchoolTime.todayKey(widget.clock?.call());

  String? _resolveInitialDeepLink(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return _todayKey();
    final parsed = SchoolTime.parseDateKey(trimmed);
    return parsed == null ? _todayKey() : SchoolTime.dateKey(parsed);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncChild(context.read<ChildSelectorBloc>().state.selected);
    });
  }

  @override
  void didUpdateWidget(covariant ParentCareBookView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDateKey != oldWidget.initialDateKey) {
      final resolved = _resolveInitialDeepLink(widget.initialDateKey);
      _pendingDateKey = resolved;
      if (resolved != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _pendingDateKey == null) return;
          final bloc = context.read<ParentCareBloc>();
          if (bloc.state.studentId != null) {
            final target = _pendingDateKey!;
            _pendingDateKey = null;
            bloc.add(ParentCareFilterChanged(target));
          }
        });
      }
    }
  }

  void _syncChild(StudentSummary? child) {
    if (child == null) return;
    final canReadPersonal = readTenantModuleEnabled(context, TenantModules.students);
    final initialDate = _pendingDateKey;
    _pendingDateKey = null;
    context.read<ParentCareBloc>().add(
      ParentCareStudentChanged(
        studentId: child.id,
        classroomId: child.classroomId,
        studentsModuleEnabled: canReadPersonal,
        initialDateKey: initialDate,
      ),
    );
  }

  void _onDateFilterSelected(String? key) {
    _pendingDateKey = null;
    context.read<ParentCareBloc>().add(ParentCareFilterChanged(key));
    final router = GoRouter.maybeOf(context);
    if (router != null && router.state.uri.queryParameters.containsKey('date') && key == null) {
      context.go(AppPaths.parentCare);
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<ParentCareBloc>()..add(const ParentCareRefreshed());
    await awaitBlocIdle(bloc, (s) => s.status.isBusy);
  }

  Future<void> _pickDate(String? currentKey) async {
    final t = SchoolTime.now(widget.clock?.call());
    final picked = await pickAppDate(
      context,
      initial: SchoolTime.parseDateKey(currentKey) ?? DateTime(t.year, t.month, t.day),
      first: DateTime(t.year - 1),
      last: DateTime(t.year, t.month, t.day),
    );
    if (picked != null && mounted) {
      _onDateFilterSelected(SchoolTime.dateKey(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    final todayKey = _todayKey();

    return MultiBlocListener(
      listeners: [
        BlocListener<ChildSelectorBloc, ChildSelectorState>(
          listenWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.classroomId != b.selected?.classroomId,
          listener: (_, s) => _syncChild(s.selected),
        ),
        BlocListener<ParentCareBloc, ParentCareState>(
          listenWhen: (_, b) => _pendingDateKey != null && b.studentId != null && b.filterDateKey != _pendingDateKey,
          listener: (ctx, _) {
            final key = _pendingDateKey;
            if (key == null) return;
            _pendingDateKey = null;
            ctx.read<ParentCareBloc>().add(ParentCareFilterChanged(key));
          },
        ),
        BlocListener<ParentCareBloc, ParentCareState>(
          listenWhen: (a, b) =>
              a.status == LoadStatus.refreshing && b.status == LoadStatus.success && b.failure != null,
          listener: (ctx, s) =>
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(failureMessage(ctx.l10n, s.failure!)))),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.dailyCareParentTitle),
          actions: [
            if (isTenantModuleEnabled(context, TenantModules.chat))
              BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
                buildWhen: (a, b) => a.selectedId != b.selectedId || a.selected?.fullName != b.selected?.fullName,
                builder: (ctx, cs) {
                  final selected = cs.selected;
                  if (selected == null || GoRouter.maybeOf(ctx) == null) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: l10n.ptFastMessageTeacher,
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    onPressed: () => ctx.push(
                      '${ChatPaths.parentContacts}?studentId=${Uri.encodeComponent(selected.id)}&studentName=${Uri.encodeComponent(selected.fullName)}',
                    ),
                  );
                },
              ),
          ],
        ),
        body: BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
          builder: (context, childState) {
            final child = childState.selected;
            final String phaseKey;
            final Widget phaseChild;
            if (childState.status == LoadStatus.loading && child == null) {
              phaseKey = 'loading';
              phaseChild = AppResponsiveFrame(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.lg),
                  child: const AppSkeleton(),
                ),
              );
            } else if (childState.status == LoadStatus.failure && child == null && childState.failure != null) {
              phaseKey = 'error';
              phaseChild = AppResponsiveFrame(
                child: AppErrorState(
                  failure: childState.failure!,
                  onRetry: () => context.read<ChildSelectorBloc>().add(const ChildSelectorRefreshed()),
                ),
              );
            } else if (child == null) {
              phaseKey = 'empty';
              phaseChild = AppResponsiveFrame(
                child: AppEmptyState(title: l10n.dailyCareNoChildSelected, icon: Icons.child_care_outlined),
              );
            } else {
              phaseKey = 'child:${child.id}';
              phaseChild = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppResponsiveFrame(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(gutter, AppSpacing.xs, gutter, AppSpacing.xs),
                      child: HnContextSelectorCard(
                        leading: AppAvatar(name: child.fullName, photoUrl: child.avatarUrl, size: 38),
                        title: child.fullName,
                        subtitle: child.className.isNotEmpty ? child.className : null,
                        semanticLabel: childState.hasMultiple ? l10n.studentsSwitchChild : child.fullName,
                        onTap: childState.hasMultiple ? () => showChildPicker(context) : null,
                      ),
                    ),
                  ),
                  AppResponsiveFrame(
                    child: BlocSelector<ParentCareBloc, ParentCareState, String?>(
                      selector: (s) => s.filterDateKey,
                      builder: (_, key) => CareDateFilterStrip(
                        selectedDateKey: key,
                        clock: widget.clock,
                        onSelected: _onDateFilterSelected,
                        onPickDate: () => _pickDate(key),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: BlocBuilder<ParentCareBloc, ParentCareState>(
                      builder: (context, state) {
                        // Khi đang lọc theo ngày cụ thể (vd Hôm nay), giữ builder để hiện nút 1 chạm chuyển sang Lịch sử.
                        final effectiveStatus = state.status == LoadStatus.empty && state.filterDateKey != null
                            ? LoadStatus.success
                            : state.status;
                        return AsyncContent(
                          status: effectiveStatus,
                          failure: state.failure,
                          onRetry: () => context.read<ParentCareBloc>().add(const ParentCareRefreshed()),
                          onRefresh: _refresh,
                          emptyTitle: l10n.dailyCareEmptyTitle,
                          emptyMessage: l10n.dailyCareEmptyMessage,
                          emptyIcon: Icons.menu_book_outlined,
                          emptyIllustrationAsset: AppAssets.illustrationEmptyCare,
                          lastUpdated: state.lastUpdated,
                          builder: (_) => _CareBookList(
                            child: child,
                            state: state,
                            todayKey: todayKey,
                            onClearFilter: () => _onDateFilterSelected(null),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
            return LucianSectionSwitcher(sectionKey: ValueKey<String>(phaseKey), child: phaseChild);
          },
        ),
      ),
    );
  }
}

class _CareBookList extends StatelessWidget {
  const _CareBookList({required this.child, required this.state, required this.todayKey, required this.onClearFilter});

  final StudentSummary child;
  final ParentCareState state;
  final String todayKey;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final days = state.visibleDays;
    final isTodayFilter = state.filterDateKey == todayKey;
    void retry() => context.read<ParentCareBloc>().add(const ParentCareRefreshed());

    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);
    return AppResponsiveFrame(
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.lastUpdated != null) ...[
                    LastUpdatedLabel(time: state.lastUpdated),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  if (child.classroomId == null || child.classroomId!.isEmpty) ...[
                    LucianInlineAlert(
                      title: l10n.dailyCareParentTitle,
                      message: l10n.dailyCareNoClass,
                      tone: LucianAlertTone.info,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  for (final err in [
                    if (state.classFailure != null) (l10n.dailyCareClassSourceError, state.classFailure!),
                    if (state.personalFailure != null) (l10n.dailyCarePersonalSourceError, state.personalFailure!),
                  ]) ...[
                    LucianInlineAlert(
                      title: err.$1,
                      message: failureMessage(l10n, err.$2),
                      tone: LucianAlertTone.danger,
                      action: TextButton(onPressed: retry, child: Text(l10n.commonRetry)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (state.filterDateKey != null && days.isNotEmpty) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: AppStatusChip(
                              label: Formatters.date(SchoolTime.parseDateKey(state.filterDateKey), locale),
                              tone: StatusTone.primary,
                              icon: Icons.event_available_outlined,
                              dense: true,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: onClearFilter,
                          icon: const Icon(Icons.restart_alt_rounded, size: AppSizes.iconSm),
                          label: Text(l10n.dailyCareClearFilter),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  if (days.isNotEmpty && days.first.personal?.content.isEmpty == false) ...[
                    _buildMeter(context, days.first, locale),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ),
          if (days.isEmpty && state.filterDateKey != null)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.sm),
              sliver: SliverToBoxAdapter(
                child: isTodayFilter
                    ? AppEmptyState(
                        title: l10n.ptUpCareEmptyTodayTitle,
                        message: l10n.ptUpCareEmptyTodaySub,
                        icon: Icons.wb_sunny_outlined,
                        action: AppButton(
                          label: l10n.ptUpCareViewHistoryBtn,
                          variant: AppButtonVariant.tonal,
                          expand: false,
                          onPressed: onClearFilter,
                        ),
                      )
                    : AppEmptyState(
                        title: l10n.dailyCareEmptyFiltered,
                        icon: Icons.event_busy_outlined,
                        action: AppButton(
                          label: l10n.dailyCareClearFilter,
                          variant: AppButtonVariant.tonal,
                          expand: false,
                          onPressed: onClearFilter,
                        ),
                      ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverList.builder(
                itemCount: days.length,
                itemBuilder: (context, index) {
                  final day = days[index];
                  return KeyedSubtree(
                    key: ValueKey(day.dateKey),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _buildDay(context, day, locale),
                    ),
                  );
                },
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        ],
      ),
    );
  }

  Widget _buildMeter(BuildContext context, CareDay day, String locale) {
    final l10n = context.l10n;
    final act = context.activityColors;
    final p = day.personal?.content;
    bool filled(String? val) => val != null && val.trim().isNotEmpty;

    final entries = [
      (l10n.dailyCareMeals, filled(p?.meals), act.meal.foreground),
      (l10n.dailyCareSleep, filled(p?.sleep), act.sleep.foreground),
      (l10n.dailyCareActivities, filled(p?.activities), act.learning.foreground),
      (l10n.dailyCareHealth, filled(p?.health), act.care.foreground),
    ];
    final personalCount = entries.where((e) => e.$2).length;
    final hasClassReport = day.classReport != null && !day.classReport!.content.isEmpty;

    final parsedDate = SchoolTime.parseDateKey(day.dateKey);
    final isToday = day.dateKey == todayKey;
    final meterTitle = isToday
        ? l10n.dailyCareTodayProgressTitle
        : l10n.ptUpCareProgressDateTitle(parsedDate != null ? Formatters.date(parsedDate, locale) : day.dateKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianSegmentedMeter(
          title: meterTitle,
          summaryText: l10n.dailyCareSectionsFraction(personalCount),
          segments: [
            for (final (label, has, color) in entries)
              if (has) LucianMeterSegment(label: label, value: 1, valueText: l10n.commonRecordedShort, color: color),
            if (personalCount < 4)
              LucianMeterSegment(
                label: l10n.dailyCareNotRecorded,
                value: (4 - personalCount).toDouble(),
                valueText: l10n.dailyCareSectionsRemaining(4 - personalCount),
                color: Theme.of(context).colorScheme.outlineVariant,
                isRemainder: true,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            AppStatusChip(
              label: l10n.ptUpCarePersonalCountBadge(personalCount),
              tone: StatusTone.info,
              icon: Icons.child_care_outlined,
              dense: true,
            ),
            AppStatusChip(
              label: hasClassReport ? l10n.ptUpCareClassAvailableBadge : l10n.ptUpCareClassPendingBadge,
              tone: hasClassReport ? StatusTone.success : StatusTone.neutral,
              icon: Icons.groups_outlined,
              dense: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDay(BuildContext context, CareDay day, String locale) {
    final l = context.l10n;
    final date = SchoolTime.parseDateKey(day.dateKey);
    final header = date == null ? day.dateKey : '${Formatters.weekdayDate(date, locale)} · ${date.year}';
    final cls = day.classReport;
    final per = day.personal;
    final hasPersonal = per != null && !per.content.isEmpty;
    final hasClass = cls != null && !cls.content.isEmpty;
    final parsedPrivate = day.privateNote == null ? null : ParsedCareNote.parse(day.privateNote!.note);
    final hasPrivateNote = parsedPrivate != null && parsedPrivate.displayBody.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs, bottom: AppSpacing.xs),
          child: Semantics(header: true, child: Text(header, style: Theme.of(context).textTheme.titleSmall)),
        ),
        if (hasPrivateNote) ...[
          LucianInlineAlert(
            title: switch (parsedPrivate.severity) {
              CareNoteSeverity.severe => '${l.dailyCarePrivateNote} · ${l.dailyCareNoteSeveritySevere}',
              CareNoteSeverity.medium => '${l.dailyCarePrivateNote} · ${l.dailyCareNoteSeverityMedium}',
              CareNoteSeverity.mild => l.dailyCarePrivateNote,
            },
            message: parsedPrivate.displayBody,
            tone: switch (parsedPrivate.severity) {
              CareNoteSeverity.severe => LucianAlertTone.danger,
              CareNoteSeverity.medium => LucianAlertTone.warning,
              CareNoteSeverity.mild => LucianAlertTone.info,
            },
            icon: switch (parsedPrivate.severity) {
              CareNoteSeverity.severe => Icons.warning_amber_rounded,
              CareNoteSeverity.medium => Icons.error_outline_rounded,
              CareNoteSeverity.mild => Icons.favorite_outline_rounded,
            },
          ),
          if (hasPersonal || hasClass) const SizedBox(height: AppSpacing.xs),
        ],
        if (hasPersonal) ...[
          _reportCard(
            context,
            title: l.dailyCarePersonalReport,
            content: per.content,
            recordedBy: per.recordedByName,
            sentAt: per.sentAt,
            locale: locale,
            isSharedClass: false,
          ),
          if (hasClass) const SizedBox(height: AppSpacing.xs),
        ],
        if (hasClass)
          _reportCard(
            context,
            title: l.ptUpClassCareSharedTitle,
            content: cls.content,
            recordedBy: cls.recordedByName,
            sentAt: cls.sentAt,
            locale: locale,
            badge: cls.className,
            isSharedClass: true,
          ),
      ],
    );
  }

  Widget _reportCard(
    BuildContext context, {
    required String title,
    required CareContent content,
    required String recordedBy,
    required DateTime? sentAt,
    required String locale,
    required bool isSharedClass,
    String badge = '',
  }) {
    final l = context.l10n;
    final act = context.activityColors;
    final cleanBy = recordedBy.trim();
    final sentTime = sentAt != null ? Formatters.time(sentAt, locale) : '';

    String? subtitle;
    if (isSharedClass && cleanBy.isNotEmpty && sentTime.isNotEmpty) {
      subtitle = l.ptUpClassCareSharedBy(cleanBy, sentTime);
    } else {
      final meta = [
        if (cleanBy.isNotEmpty) l.dailyCareRecordedBy(cleanBy),
        if (sentTime.isNotEmpty) l.dailyCareSentAt(sentTime),
      ];
      subtitle = meta.isNotEmpty ? meta.join(' · ') : null;
    }

    final rows = [
      (l.dailyCareMeals, content.meals, AppAssets.careMeal, Icons.restaurant_rounded, act.meal),
      (l.dailyCareSleep, content.sleep, AppAssets.careSleep, Icons.bedtime_rounded, act.sleep),
      (l.dailyCareActivities, content.activities, AppAssets.careActivity, Icons.palette_rounded, act.learning),
      (l.dailyCareHealth, content.health, AppAssets.careHealth, Icons.health_and_safety_rounded, act.care),
    ];

    return HnGroupedCard(
      children: [
        HnGroupedRow(
          title: title,
          subtitle: subtitle,
          imageAsset: isSharedClass ? HoaNangKitAssets.moduleSchool : HoaNangKitAssets.moduleProfile,
          icon: isSharedClass ? Icons.groups_rounded : Icons.child_care_rounded,
          tintContainer: isSharedClass ? act.learning.container : act.care.container,
          tintForeground: isSharedClass ? act.learning.foreground : act.care.foreground,
          trailing: badge.isNotEmpty ? AppStatusChip(label: badge, tone: StatusTone.primary, dense: true) : null,
        ),
        for (final (label, val, asset, icon, tone) in rows)
          if (val.trim().isNotEmpty)
            HnGroupedRow(
              title: label,
              subtitle: val.trim(),
              imageAsset: asset,
              icon: icon,
              tintContainer: tone.container,
              tintForeground: tone.foreground,
            ),
      ],
    );
  }
}
