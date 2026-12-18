import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/domain_cards.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/teacher_care_bloc.dart';
import 'care_allergy_callout.dart';

/// Tiêu đề khối lưu ý riêng từng bé trong màn soạn sổ chăm sóc lớp.
class TeacherCareStudentsHeader extends StatelessWidget {
  const TeacherCareStudentsHeader({super.key, required this.activeCount});

  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.dailyCareStudentNotesTitle, style: theme.textTheme.titleMedium)),
            AppStatusChip(
              label: l10n.dailyCareNotesCount(activeCount),
              tone: activeCount > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.dailyCareStudentNotesHelp,
          style: theme.textTheme.bodySmall?.copyWith(color: context.semantic.warning),
        ),
      ],
    );
  }
}

/// Danh sách ảo hóa `SliverList.builder` + `ValueKey(student.id)` + `BlocSelector` cô lập theo từng trẻ (`PT-06`)
/// để gõ văn bản ở 4 mục chung của lớp KHÔNG rebuild lại 35 dòng học sinh.
/// Khi lớp đông (> 6 bé), mặc định hiển thị nhóm ưu tiên (đã có ghi chú / dị ứng, tối thiểu 3 bé đầu)
/// kèm nút mở rộng 1 chạm để cô giáo mới không tưởng phải nhập tay cho tất cả học sinh.
class TeacherCareStudentsSliver extends StatefulWidget {
  const TeacherCareStudentsSliver({
    super.key,
    required this.onRetryStudents,
    required this.onEditNote,
    required this.onOpenPersonalReport,
  });

  final VoidCallback onRetryStudents;
  final ValueChanged<StudentSummary> onEditNote;
  final ValueChanged<StudentSummary> onOpenPersonalReport;

  @override
  State<TeacherCareStudentsSliver> createState() => _TeacherCareStudentsSliverState();
}

class _TeacherCareRosterSlice extends Equatable {
  const _TeacherCareRosterSlice({required this.students, required this.failure, required this.priorityIds});

  final List<StudentSummary> students;
  final Failure? failure;
  final List<String> priorityIds;

  @override
  List<Object?> get props => [students, failure, priorityIds];
}

class _TeacherCareStudentsSliverState extends State<TeacherCareStudentsSliver> {
  static const int _collapseThreshold = 6;
  static const int _minInitialPreview = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeacherCareBloc, TeacherCareState>(
      listenWhen: (a, b) => a.classroomId != b.classroomId || a.dateKey != b.dateKey,
      listener: (_, _) {
        if (_expanded) setState(() => _expanded = false);
      },
      child: BlocSelector<TeacherCareBloc, TeacherCareState, _TeacherCareRosterSlice>(
        selector: (s) {
          final priority = <String>{
            for (final entry in s.dietaryAlertsByStudent.entries)
              if (entry.value.allergies.isNotEmpty ||
                  entry.value.medicalNote.isNotEmpty ||
                  entry.value.medicalReviewRequired)
                entry.key,
            if (s.draft != null)
              for (final entry in s.draft!.notes.entries)
                if (entry.value.trim().isNotEmpty) entry.key,
          }.toList()..sort();
          return _TeacherCareRosterSlice(students: s.students, failure: s.studentsFailure, priorityIds: priority);
        },
        builder: (context, roster) {
          final l10n = context.l10n;
          final theme = Theme.of(context);
          if (roster.failure != null) {
            return SliverToBoxAdapter(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.dailyCareStudentsError, style: theme.textTheme.labelLarge),
                    const SizedBox(height: AppSpacing.xs),
                    AppErrorState(failure: roster.failure!, compact: true, onRetry: widget.onRetryStudents),
                  ],
                ),
              ),
            );
          }
          if (roster.students.isEmpty) {
            return SliverToBoxAdapter(
              child: AppCard(
                child: Text(
                  l10n.dailyCareNoStudents,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            );
          }
          final prioritySet = roster.priorityIds.toSet();
          final orderedStudents = prioritySet.isEmpty
              ? roster.students
              : [
                  for (final s in roster.students)
                    if (prioritySet.contains(s.id)) s,
                  for (final s in roster.students)
                    if (!prioritySet.contains(s.id)) s,
                ];
          final initialCount = prioritySet.length >= _minInitialPreview ? prioritySet.length : _minInitialPreview;
          final collapsedCount = initialCount.clamp(1, orderedStudents.length);
          final canCollapse = orderedStudents.length > _collapseThreshold && collapsedCount < orderedStudents.length;
          final visibleCount = (!canCollapse || _expanded) ? orderedStudents.length : collapsedCount;
          final hiddenCount = orderedStudents.length - visibleCount;

          return SliverList.builder(
            itemCount: visibleCount + (canCollapse ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= visibleCount) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const ValueKey('teacher_care_toggle_students'),
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(_expanded ? Icons.expand_less_rounded : Icons.person_search_rounded, size: 18),
                    label: Text(
                      _expanded
                          ? l10n.ptCalmTeacherCareCollapseStudents
                          : l10n.ptCalmTeacherCareExpandStudents(hiddenCount),
                    ),
                  ),
                );
              }
              final student = orderedStudents[index];
              return Padding(
                key: ValueKey(student.id),
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: _IsolatedStudentCareTile(
                  student: student,
                  onEditNote: () => widget.onEditNote(student),
                  onOpenPersonalReport: () => widget.onOpenPersonalReport(student),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _IsolatedStudentCareTile extends StatelessWidget {
  const _IsolatedStudentCareTile({required this.student, required this.onEditNote, required this.onOpenPersonalReport});

  final StudentSummary student;
  final VoidCallback onEditNote;
  final VoidCallback onOpenPersonalReport;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<TeacherCareBloc, TeacherCareState, ({String note, StudentDietaryAlert? alert})>(
      selector: (s) => (note: s.draft?.notes[student.id] ?? '', alert: s.dietaryAlertsByStudent[student.id]),
      builder: (context, slice) => StudentCareTile(
        student: student,
        note: slice.note,
        dietaryAlert: slice.alert,
        onEditNote: onEditNote,
        onOpenPersonalReport: onOpenPersonalReport,
      ),
    );
  }
}

/// Danh sách học sinh của lớp dạng khối hộp độc lập (dùng cho preview/widget test cô lập).
class TeacherCareStudentsSection extends StatelessWidget {
  const TeacherCareStudentsSection({
    super.key,
    required this.students,
    required this.notes,
    required this.studentsFailure,
    required this.onRetryStudents,
    required this.onEditNote,
    required this.onOpenPersonalReport,
    this.dietaryAlertsByStudent = const {},
  });

  final List<StudentSummary> students;
  final Map<String, String> notes;
  final Failure? studentsFailure;
  final VoidCallback onRetryStudents;
  final ValueChanged<StudentSummary> onEditNote;
  final ValueChanged<StudentSummary> onOpenPersonalReport;
  final Map<String, StudentDietaryAlert> dietaryAlertsByStudent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final activeCount = notes.values.where((v) => v.trim().isNotEmpty).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TeacherCareStudentsHeader(activeCount: activeCount),
        const SizedBox(height: AppSpacing.sm),
        if (studentsFailure != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.dailyCareStudentsError, style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                AppErrorState(failure: studentsFailure!, compact: true, onRetry: onRetryStudents),
              ],
            ),
          )
        else if (students.isEmpty)
          AppCard(
            child: Text(
              l10n.dailyCareNoStudents,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final student in students)
            Padding(
              key: ValueKey(student.id),
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: StudentCareTile(
                student: student,
                note: notes[student.id] ?? '',
                dietaryAlert: dietaryAlertsByStudent[student.id],
                onEditNote: () => onEditNote(student),
                onOpenPersonalReport: () => onOpenPersonalReport(student),
              ),
            ),
      ],
    );
  }
}

/// Một dòng học sinh trong màn chăm sóc lớp — gắn tên đầy đủ của bé vào tooltip/semantics
/// của cả nút Lưu ý riêng lẫn nút Nhật ký chăm sóc riêng (`PT-06`).
class StudentCareTile extends StatelessWidget {
  const StudentCareTile({
    super.key,
    required this.student,
    required this.note,
    required this.dietaryAlert,
    required this.onEditNote,
    required this.onOpenPersonalReport,
  });

  final StudentSummary student;
  final String note;
  final StudentDietaryAlert? dietaryAlert;
  final VoidCallback onEditNote;
  final VoidCallback onOpenPersonalReport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hasNote = note.trim().isNotEmpty;
    final alert = dietaryAlert;
    final hasAllergyBadge =
        alert != null && (alert.allergies.isNotEmpty || alert.medicalNote.isNotEmpty || alert.medicalReviewRequired);
    final noteLabel = l10n.ptUpCareNoteActionFor(student.fullName);
    final personalLogLabel = l10n.ptUpCarePersonalLogActionFor(student.fullName);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentCard(
          name: student.fullName,
          subtitle: student.studentCode.isEmpty ? null : student.studentCode,
          badges: [
            if (hasAllergyBadge) buildStudentAllergyBadge(alert),
            if (hasNote)
              AppStatusChip(
                label: l10n.dailyCarePrivateNote,
                tone: StatusTone.warning,
                icon: Icons.sticky_note_2_outlined,
                dense: true,
              ),
          ],
          trailing: Wrap(
            spacing: AppSpacing.xxs,
            children: [
              IconButton(
                tooltip: noteLabel,
                onPressed: onEditNote,
                icon: Icon(
                  hasNote ? Icons.edit_note_rounded : Icons.note_add_outlined,
                  color: hasNote ? context.semantic.warning : theme.colorScheme.primary,
                ),
              ),
              IconButton(
                tooltip: personalLogLabel,
                onPressed: onOpenPersonalReport,
                icon: Icon(Icons.menu_book_outlined, color: theme.colorScheme.primary),
              ),
            ],
          ),
          onTap: onEditNote,
        ),
        if (hasNote)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xxs, AppSpacing.sm, AppSpacing.xs),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              decoration: BoxDecoration(color: context.semantic.warningContainer, borderRadius: AppRadius.input),
              child: AppReadableText(note.trim(), preferSingleLine: false, style: theme.textTheme.bodySmall),
            ),
          ),
      ],
    );
  }
}
