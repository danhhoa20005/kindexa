import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_responsive_frame.dart';
import '../../../../core/widgets/hn_card_grid.dart';
import '../../../../core/widgets/lucian_live_capsule.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/teacher_attendance_bloc.dart';

/// Khối thống kê nhanh, thanh tiến độ gọn, tìm kiếm, bộ lọc và chọn nhanh "Có mặt" trên màn điểm danh lớp.
class TeacherAttendanceOverview extends StatelessWidget {
  const TeacherAttendanceOverview({
    super.key,
    required this.state,
    required this.onMarkAllPresent,
    required this.onUndoBulkDraft,
    required this.onSearchChanged,
    required this.onFilterChanged,
    this.onOpenKitchenMeals,
    this.showSearch = false,
    this.searchController,
  });

  final TeacherAttendanceState state;
  final VoidCallback onMarkAllPresent;
  final VoidCallback onUndoBulkDraft;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<TeacherAttendanceFilter> onFilterChanged;
  final VoidCallback? onOpenKitchenMeals;
  final bool showSearch;
  final TextEditingController? searchController;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    var present = 0;
    var late = 0;
    var absent = 0;
    var permission = 0;
    for (final r in state.rows) {
      switch (r.draftStatus) {
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.late:
          late++;
        case AttendanceStatus.absent:
          absent++;
        case AttendanceStatus.absentPermission:
          permission++;
        case null:
          break;
      }
    }
    final total = state.rows.length;
    final arrivedAll = present + late;
    final absentAll = absent + permission;
    final hasUndo = state.bulkUndoSnapshot != null && state.bulkUndoSnapshot!.isNotEmpty;

    final filterSpecs = <(TeacherAttendanceFilter, String, int?)>[
      (TeacherAttendanceFilter.all, l10n.classroomsFilterAll, total),
      (TeacherAttendanceFilter.absent, l10n.statusAbsent, absentAll),
      (TeacherAttendanceFilter.unmarked, l10n.ptUpAttFilterUnmarked(state.unmarkedCount), null),
      (TeacherAttendanceFilter.present, l10n.statusPresent, arrivedAll),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xs),
        HnCardGrid(
          columns: MediaQuery.sizeOf(context).width >= 800 ? 4 : 2,
          compactWidth: 280,
          compactTextScale: 1.45,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final (filter, label, count) in filterSpecs)
              Semantics(
                selected: state.filter == filter,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppSizes.minTouch),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                    backgroundColor: state.filter == filter ? scheme.primaryContainer : scheme.surface,
                    foregroundColor: state.filter == filter ? scheme.onPrimaryContainer : scheme.onSurface,
                    side: BorderSide(
                      color: state.filter == filter ? scheme.primary : scheme.outlineVariant,
                      width: state.filter == filter ? 2 : 1,
                    ),
                    shape: const RoundedRectangleBorder(borderRadius: AppRadius.row),
                    textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  onPressed: () {
                    AppHaptics.selection();
                    onFilterChanged(filter);
                  },
                  child: Text(count == null ? label : '$label ($count)', textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
        AppExpandableBar(
          expanded: showSearch,
          padding: const EdgeInsets.only(top: AppSpacing.xxs),
          child: AppSearchBar(controller: searchController, hint: l10n.ptUpAttSearchHint, onChanged: onSearchChanged),
        ),
        if (state.unmarkedCount > 0 || hasUndo) ...[
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (state.unmarkedCount > 0)
                AppButton(
                  label: l10n.ptUpAttMarkUnmarkedPresent(state.unmarkedCount),
                  icon: Icons.done_all_rounded,
                  variant: AppButtonVariant.tonal,
                  expand: false,
                  onPressed: !state.isSubmitting && !(state.lastOutcome?.hasUnknown ?? false) ? onMarkAllPresent : null,
                ),
              if (hasUndo)
                AppButton(
                  label: l10n.ptUpAttUndoBulkDraft,
                  icon: Icons.undo_rounded,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: !state.isSubmitting ? onUndoBulkDraft : null,
                ),
            ],
          ),
        ],
        if (onOpenKitchenMeals != null) ...[
          const SizedBox(height: AppSpacing.xs),
          LucianLiveCapsule(
            progress: total <= 0 ? 0.0 : (total - state.unmarkedCount) / total,
            primaryMetric: '${l10n.statusPresent} $arrivedAll/$total',
            expandedDetail: '${l10n.statusAbsent}: $absentAll · ${l10n.ptUpAttFilterUnmarked(state.unmarkedCount)}',
            actionLabel: l10n.ptUpAttKitchenShortcut,
            actionKey: const ValueKey<String>('teacher_att_open_kitchen_meals'),
            onActionPressed: !state.isSubmitting ? onOpenKitchenMeals : null,
          ),
        ],
      ],
    );
  }
}
