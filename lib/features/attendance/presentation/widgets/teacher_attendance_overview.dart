import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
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
    this.showSearch = false,
  });

  final TeacherAttendanceState state;
  final VoidCallback onMarkAllPresent;
  final VoidCallback onUndoBulkDraft;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<TeacherAttendanceFilter> onFilterChanged;
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < filterSpecs.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
                AppFilterChip(
                  label: filterSpecs[i].$2,
                  count: filterSpecs[i].$3,
                  selected: state.filter == filterSpecs[i].$1,
                  onSelected: (_) => onFilterChanged(filterSpecs[i].$1),
                ),
              ],
            ],
          ),
        ),
        if (showSearch) ...[
          const SizedBox(height: AppSpacing.xxs),
          AppSearchBar(hint: l10n.ptUpAttSearchHint, onChanged: onSearchChanged),
        ],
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
                  onPressed: !state.isSubmitting ? onMarkAllPresent : null,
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
      ],
    );
  }
}
