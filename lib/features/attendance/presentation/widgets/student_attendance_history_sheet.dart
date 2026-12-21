import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../students/domain/entities/student.dart';
import '../../domain/entities/attendance_entities.dart';
import '../bloc/parent_attendance_bloc.dart';
import 'attendance_record_tile.dart';

/// Mở bottom sheet xem lịch sử chuyên cần 30 ngày gần nhất của một học sinh (`7b86d860`).
Future<void> showStudentAttendanceHistorySheet(BuildContext context, {required StudentSummary student}) {
  if (!sl.isRegistered<ParentAttendanceBloc>()) return Future.value();
  return showAppBottomSheet<void>(
    context,
    showCloseButton: true,
    builder: (_) => BlocProvider(
      create: (_) => sl<ParentAttendanceBloc>()..add(ParentAttendanceStarted(student.id, rollingDays: 30)),
      child: StudentAttendanceHistorySheet(student: student),
    ),
  );
}

class StudentAttendanceHistorySheet extends StatelessWidget {
  const StudentAttendanceHistorySheet({super.key, required this.student});

  final StudentSummary student;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.event_available_rounded, size: 22, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.ptUpStudentAttHistoryTitle(student.fullName),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            if (student.studentCode.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                student.studentCode,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: BlocBuilder<ParentAttendanceBloc, ParentAttendanceState>(
                builder: (context, state) {
                  if (state.status == LoadStatus.loading || state.status == LoadStatus.initial) {
                    return const AppSkeleton(itemCount: 3);
                  }
                  if (state.status == LoadStatus.failure && state.records.isEmpty && state.failure != null) {
                    return AppErrorState(
                      failure: state.failure!,
                      compact: true,
                      onRetry: () => context.read<ParentAttendanceBloc>().add(const ParentAttendanceRefreshed()),
                    );
                  }
                  final recent = state.records.take(30).toList(growable: false);
                  if (recent.isEmpty) {
                    return AppEmptyState(icon: Icons.event_note_outlined, title: l10n.attendanceEmptyMonth);
                  }
                  var present = 0;
                  var absent = 0;
                  var rfid = 0;
                  for (final r in recent) {
                    if (r.status == AttendanceStatus.present || r.status == AttendanceStatus.late) {
                      present++;
                    } else if (r.status != null) {
                      absent++;
                    }
                    final m = r.attendanceMethod.trim().toLowerCase();
                    if (m == 'card' || m == 'rfid') rfid++;
                  }
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppStatusChip(
                          label: l10n.ptUpStudentAttHistorySummary(present, absent, rfid),
                          tone: StatusTone.primary,
                          icon: Icons.insights_rounded,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var index = 0; index < recent.length; index++) ...[
                                if (index > 0) const SizedBox(height: AppSpacing.xs),
                                AttendanceRecordTile(record: recent[index]),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
