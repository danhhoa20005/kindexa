import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/home_quick_action.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_rolling_metric.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import '../bloc/teacher_home_bloc.dart';
import 'teacher_home_sections.dart';

/// Khối sĩ số phẳng gộp thanh đo phân đoạn (`T-02` / `T-03`) và danh sách đầu việc đã xác minh (`T-01`).
class TeacherTodayBentoGrid extends StatelessWidget {
  const TeacherTodayBentoGrid({super.key, required this.state, required this.onRetryOverview});

  final TeacherHomeState state;
  final VoidCallback onRetryOverview;

  @override
  Widget build(BuildContext context) {
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final canReports = isTenantModuleEnabled(context, TenantModules.reports);
    final showOverview = canAttendance || canReports;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isTenantModuleEnabled(context, TenantModules.nutrition) &&
            (state.dietaryAlerts.failure != null || (state.dietaryAlerts.data?.count ?? 0) > 0)) ...[
          _DietaryNotice(slice: state.dietaryAlerts),
          const SizedBox(height: AppSpacing.xs + 2),
        ],
        if (showOverview) ...[
          _AttendanceHeroAndMeter(
            slice: state.classOverview,
            pickupSlice: isTenantModuleEnabled(context, TenantModules.pickups) ? state.pickup : null,
            canOpenAttendance: canAttendance,
            onRetry: onRetryOverview,
          ),
          const SizedBox(height: AppSpacing.xs + 2),
        ],
        const _TeacherHeroQuickPills(),
        const SizedBox(height: AppSpacing.sm),
        _TeacherDailyChecklist(state: state),
      ],
    );
  }
}

class _DietaryNotice extends StatelessWidget {
  const _DietaryNotice({required this.slice});
  final SectionSlice<DietaryAlertsOverview> slice;

  @override
  Widget build(BuildContext context) {
    final failed = slice.failure != null;
    final highDanger = !failed && (slice.data?.hasHighDanger ?? false);
    final isUrgent = failed || highDanger;
    final sem = context.semantic;
    return HomeQuickAction(
      key: const ValueKey('teacher_dietary_notice'),
      label: failed
          ? context.l10n.teacherHomeDietaryLoadFailed
          : (highDanger
                ? context.l10n.teacherHomeDietaryHighDangerCount(slice.data!.count)
                : context.l10n.teacherHomeDietaryAlertsCount(slice.data!.count)),
      icon: failed
          ? Icons.refresh_rounded
          : (highDanger ? Icons.warning_amber_rounded : Icons.medical_services_outlined),
      bg: isUrgent ? sem.dangerContainer : sem.warningContainer,
      fg: isUrgent ? sem.danger : sem.warning,
      onTap: failed
          ? () => context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts))
          : () => pushFromTeacherHome(context, TeacherHomePaths.menu),
    );
  }
}

/// Cặp 2 nút thao tác ngón cái cỡ lớn ngay đầu Trang chủ Giáo viên mầm non:
/// 1 chạm vào thẳng Điểm danh sáng hoặc Bàn giao trả trẻ chiều khi một tay đang dắt trẻ.
class _TeacherHeroQuickPills extends StatelessWidget {
  const _TeacherHeroQuickPills();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canAttendance = isTenantModuleEnabled(context, TenantModules.attendance);
    final canPickups = isTenantModuleEnabled(context, TenantModules.pickups);
    if (!canAttendance && !canPickups) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final tactile = context.tactile;
    final pills = <Widget>[
      if (canAttendance)
        HomeQuickAction(
          key: const ValueKey('teacher_hero_pill_attendance'),
          label: l10n.attendanceTeacherTitle,
          icon: Icons.fact_check_rounded,
          bg: tactile.brandFace,
          fg: tactile.onBrandFace,
          borderColor: tactile.brandDepth,
          lipColor: tactile.brandDepth,
          elevated3d: true,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.attendance),
        ),
      if (canPickups)
        HomeQuickAction(
          key: const ValueKey('teacher_hero_pill_pickup'),
          label: l10n.menuShortcutStudentPickups,
          icon: Icons.directions_walk_rounded,
          bg: scheme.surface,
          fg: scheme.primary,
          borderColor: tactile.outlineSubtle,
          lipColor: tactile.secondaryDepth,
          elevated3d: true,
          onTap: () => pushFromTeacherHome(context, TeacherHomePaths.pickups),
        ),
    ];

    return HomeActionRow(actions: pills);
  }
}

class _AttendanceHeroAndMeter extends StatelessWidget {
  const _AttendanceHeroAndMeter({
    required this.slice,
    required this.pickupSlice,
    required this.canOpenAttendance,
    required this.onRetry,
  });

  final SectionSlice<ClassOverview> slice;
  final SectionSlice<PickupOverview>? pickupSlice;
  final bool canOpenAttendance;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final semantic = context.semantic;
    final showProgressRing =
        MediaQuery.sizeOf(context).width >= 350 && MediaQuery.textScalerOf(context).scale(16) <= 20;

    return TeacherSectionFrame<ClassOverview>(
      slice: slice,
      onRetry: onRetry,
      skeletonLines: 3,
      builder: (context, data) {
        final attended = data.present + data.late;
        final absentTotal = data.absent + data.absentPermission;
        final allDone = data.hasExactHeadcount && data.totalStudents > 0 && data.notRecordedCount == 0;
        final pickupData = (pickupSlice != null && pickupSlice!.failure == null) ? pickupSlice!.data : null;

        final String? heroSubtitle = (data.hasExactHeadcount && data.totalStudents <= 0)
            ? l10n.teacherHomeNoStudentsYet
            : null;

        final chips = <Widget>[
          if (absentTotal > 0)
            AppStatusChip(
              label: '${l10n.statusAbsent}: $absentTotal',
              tone: StatusTone.danger,
              icon: Icons.cancel_outlined,
              dense: true,
            ),
          if (pickupData != null)
            AppStatusChip(
              label: l10n.ptUpTeacherDepartedBadge(pickupData.departedCount),
              tone: StatusTone.success,
              icon: Icons.directions_walk_rounded,
              dense: true,
            ),
        ];

        // Điểm danh đang thực hiện là tiến độ công việc. Giữ màu đỏ cho cảnh báo và trạng thái vắng.
        final needsAttention = data.hasExactHeadcount && data.totalStudents > 0 && !allDone;
        final accent = allDone ? semantic.success : scheme.primary;
        final heroCardColor = Color.lerp(
          scheme.surface,
          allDone ? semantic.successContainer : scheme.primaryContainer,
          isDark ? 0.34 : 0.38,
        )!;
        final heroBorderColor = Color.lerp(heroCardColor, accent, 0.22)!;

        return AppCard(
          elevated3d: true,
          color: heroCardColor,
          borderColor: heroBorderColor,
          padding: const EdgeInsets.all(AppSpacing.sm),
          onTap: canOpenAttendance ? () => pushFromTeacherHome(context, TeacherHomePaths.attendance) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AppReadableText(
                                  l10n.teacherHomeTodayAttendanceEyebrow.toUpperCase(),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                    fontSize: 12,
                                  ),
                                  preferSingleLine: true,
                                ),
                              ),
                              if (allDone)
                                AppStatusChip(
                                  label: l10n.teacherHomeCompleteBadge,
                                  tone: StatusTone.success,
                                  dense: true,
                                ),
                              if (canOpenAttendance) ...[
                                const SizedBox(width: AppSpacing.xxs),
                                Icon(Icons.chevron_right_rounded, size: 20, color: scheme.onSurfaceVariant),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          if (data.hasExactHeadcount)
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xxs,
                              children: [
                                LucianRollingMetric(
                                  value: '$attended/${data.totalStudents}',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontSize: 23,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    color: scheme.onSurface,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Text(
                                  l10n.teacherHomePresentSuffix,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            )
                          else
                            AppReadableText(
                              l10n.ptUpTeacherHeadcountRecordedOnly(data.recordedCount),
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              preferSingleLine: false,
                            ),
                          if (data.hasExactHeadcount && data.totalStudents > 0) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            AppReadableText(
                              l10n.teacherHomeStudentsFraction(data.recordedCount, data.totalStudents),
                              style: theme.textTheme.bodyMedium?.copyWith(color: accent, fontWeight: FontWeight.w700),
                            ),
                          ],
                          if (heroSubtitle != null) ...[
                            const SizedBox(height: 2),
                            AppReadableText(
                              heroSubtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                              preferSingleLine: false,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (showProgressRing) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Column(
                        children: [
                          ExcludeSemantics(
                            child: _AttendanceProgressRing(
                              recordedCount: data.recordedCount,
                              totalStudents: data.totalStudents,
                              hasExactHeadcount: data.hasExactHeadcount,
                              allDone: allDone,
                              needsAttention: needsAttention,
                              accentColor: accent,
                            ),
                          ),
                          if (needsAttention) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              l10n.teacherHomeOpenAttendance,
                              style: theme.textTheme.labelSmall?.copyWith(color: accent, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (chips.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xxs, children: chips),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AttendanceProgressRing extends StatelessWidget {
  const _AttendanceProgressRing({
    required this.recordedCount,
    required this.totalStudents,
    required this.hasExactHeadcount,
    required this.allDone,
    required this.needsAttention,
    required this.accentColor,
  });

  final int recordedCount;
  final int totalStudents;
  final bool hasExactHeadcount;
  final bool allDone;
  final bool needsAttention;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (!hasExactHeadcount || totalStudents <= 0) {
      return Container(
        width: 46,
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: isDark ? 0.20 : 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.how_to_reg_rounded, size: 22, color: accentColor),
      );
    }

    final progress = (recordedCount / totalStudents).clamp(0.0, 1.0);
    final percent = ((recordedCount * 100) / totalStudents).round().clamp(0, 100);
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 4.5,
              strokeCap: StrokeCap.round,
              backgroundColor: accentColor.withValues(alpha: isDark ? 0.22 : 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          if (allDone)
            Icon(Icons.check_rounded, size: 22, color: accentColor)
          else
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$percent%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: needsAttention ? accentColor : theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

enum _ChecklistVerifyState { done, todo, unverified, neutral }

class _ChecklistEntry {
  const _ChecklistEntry({required this.item, required this.verifyState});

  final LucianChecklistItem item;
  final _ChecklistVerifyState verifyState;
}

class _TeacherDailyChecklist extends StatelessWidget {
  const _TeacherDailyChecklist({required this.state});

  final TeacherHomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = <_ChecklistEntry>[
      if (isTenantModuleEnabled(context, TenantModules.attendance)) _buildAttendanceEntry(context),
      if (isTenantModuleEnabled(context, TenantModules.dailyCare)) _buildCareEntry(context),
      if (isTenantModuleEnabled(context, TenantModules.pickups)) _buildPickupEntry(context),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();

    final items = [
      for (final e in entries)
        if (!e.item.completed) e.item,
      for (final e in entries)
        if (e.item.completed) e.item,
    ];
    final doneCount = entries.where((e) => e.verifyState == _ChecklistVerifyState.done).length;
    final todoEntries = entries.where((e) => e.verifyState == _ChecklistVerifyState.todo).toList(growable: false);
    final unverifiedCount = entries.where((e) => e.verifyState == _ChecklistVerifyState.unverified).length;
    final todoCount = todoEntries.length;

    final String summary;
    if (doneCount == entries.length) {
      summary = l10n.commonChecklistAllDone;
    } else if (unverifiedCount > 0) {
      summary = l10n.ptUpTeacherChecklistPartialSummary(todoCount, unverifiedCount);
    } else {
      summary = l10n.teacherHomeChecklistRemaining(todoCount);
    }

    return LucianChecklistCard(title: l10n.teacherHomeChecklistTitle, subtitle: summary, items: items);
  }

  _ChecklistEntry _buildAttendanceEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.classOverview;
    final overview = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.classOverview));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      pushFromTeacherHome(context, TeacherHomePaths.attendance);
    }

    if (overview == null || slice.failure != null || !overview.hasExactHeadcount) {
      final sub = (overview != null && !overview.hasExactHeadcount && slice.failure == null)
          ? l10n.ptUpTeacherHeadcountRecordedOnly(overview.recordedCount)
          : l10n.ptUpTeacherChecklistUnverifiedSub;
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'attendance',
          title: l10n.teacherHomeChecklistAttendanceTitle,
          subtitle: sub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (overview.totalStudents <= 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'attendance',
          title: l10n.teacherHomeChecklistAttendanceTitle,
          subtitle: l10n.teacherHomeNoStudentsYet,
          completed: false,
          tag: l10n.teacherHomeTagOpen,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    final done = overview.notRecordedCount == 0;
    return _ChecklistEntry(
      verifyState: done ? _ChecklistVerifyState.done : _ChecklistVerifyState.todo,
      item: LucianChecklistItem(
        id: 'attendance',
        title: l10n.teacherHomeChecklistAttendanceTitle,
        completed: done,
        tag: done ? l10n.teacherHomeTagDone : l10n.teacherHomeTagRemaining(overview.notRecordedCount),
        tagColor: done ? semantic.success : semantic.warning,
        onTap: onTap,
      ),
    );
  }

  _ChecklistEntry _buildCareEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.todayCare;
    final care = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.todayCare));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      context.go(TeacherHomePaths.careTab);
    }

    if (care == null || slice.failure != null) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'care',
          title: l10n.ptUpTeacherChecklistCareTitle,
          subtitle: l10n.ptUpTeacherChecklistUnverifiedSub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    final done = care.hasSentClassReport;
    return _ChecklistEntry(
      verifyState: done ? _ChecklistVerifyState.done : _ChecklistVerifyState.todo,
      item: LucianChecklistItem(
        id: 'care',
        title: l10n.ptUpTeacherChecklistCareTitle,
        subtitle: done && care.sentAt != null ? Formatters.time(care.sentAt) : null,
        completed: done,
        tag: done ? l10n.teacherHomeTagDone : l10n.teacherHomeTagTodo,
        tagColor: done ? semantic.success : semantic.warning,
        onTap: onTap,
      ),
    );
  }

  _ChecklistEntry _buildPickupEntry(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final slice = state.pickup;
    final pickup = slice.data;
    void onTap() {
      if (slice.failure != null) {
        try {
          context.read<TeacherHomeBloc>().add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup));
        } on ProviderNotFoundException {
          // NOTE: widget dựng độc lập trong test.
        }
      }
      pushFromTeacherHome(context, TeacherHomePaths.pickups);
    }

    if (pickup == null || slice.failure != null) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.unverified,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          subtitle: l10n.ptUpTeacherChecklistUnverifiedSub,
          completed: false,
          tag: l10n.ptUpTeacherTagUnverified,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (pickup.isAllHandedOver) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.done,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          completed: true,
          tag: l10n.teacherHomeTagDone,
          tagColor: semantic.success,
          onTap: onTap,
        ),
      );
    }

    if (pickup.totalStudents <= 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          completed: false,
          tag: l10n.teacherHomeTagOpen,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    if (pickup.unmarkedCount > 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.todo,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          completed: false,
          subtitle: l10n.teacherHomeNotRecordedCount(pickup.unmarkedCount),
          tag: pickup.waitingCount > 0 ? l10n.teacherHomeTagWaiting(pickup.waitingCount) : l10n.teacherHomeTagOpen,
          tagColor: semantic.warning,
          onTap: onTap,
        ),
      );
    }

    if (pickup.presentCount == 0) {
      return _ChecklistEntry(
        verifyState: _ChecklistVerifyState.neutral,
        item: LucianChecklistItem(
          id: 'pickup',
          title: l10n.teacherHomeChecklistPickupTitle,
          completed: false,
          tag: l10n.ptUpTeacherTagAllAbsent,
          tagColor: semantic.info,
          onTap: onTap,
        ),
      );
    }

    return _ChecklistEntry(
      verifyState: _ChecklistVerifyState.todo,
      item: LucianChecklistItem(
        id: 'pickup',
        title: l10n.teacherHomeChecklistPickupTitle,
        completed: false,
        tag: pickup.waitingCount > 0 ? l10n.teacherHomeTagWaiting(pickup.waitingCount) : l10n.teacherHomeTagOpen,
        tagColor: pickup.waitingCount > 0 ? semantic.danger : semantic.info,
        onTap: onTap,
      ),
    );
  }
}
