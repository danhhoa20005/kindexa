import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/care_note_severity.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../nutrition/domain/entities/nutrition_entities.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/teacher_care_bloc.dart';
import 'care_allergy_callout.dart';

const Map<int, int> _kViRuneToAscii = {
  0x00E0: 0x61,
  0x00E1: 0x61,
  0x1EA1: 0x61,
  0x1EA3: 0x61,
  0x00E3: 0x61,
  0x00E2: 0x61,
  0x1EA7: 0x61,
  0x1EA5: 0x61,
  0x1EAD: 0x61,
  0x1EA9: 0x61,
  0x1EAB: 0x61,
  0x0103: 0x61,
  0x1EB1: 0x61,
  0x1EAF: 0x61,
  0x1EB7: 0x61,
  0x1EB3: 0x61,
  0x1EB5: 0x61,
  0x00E8: 0x65,
  0x00E9: 0x65,
  0x1EB9: 0x65,
  0x1EBB: 0x65,
  0x1EBD: 0x65,
  0x00EA: 0x65,
  0x1EC1: 0x65,
  0x1EBF: 0x65,
  0x1EC7: 0x65,
  0x1EC3: 0x65,
  0x1EC5: 0x65,
  0x00EC: 0x69,
  0x00ED: 0x69,
  0x1ECB: 0x69,
  0x1EC9: 0x69,
  0x0129: 0x69,
  0x00F2: 0x6F,
  0x00F3: 0x6F,
  0x1ECD: 0x6F,
  0x1ECF: 0x6F,
  0x00F5: 0x6F,
  0x00F4: 0x6F,
  0x1ED3: 0x6F,
  0x1ED1: 0x6F,
  0x1ED9: 0x6F,
  0x1ED5: 0x6F,
  0x1ED7: 0x6F,
  0x01A1: 0x6F,
  0x1EDD: 0x6F,
  0x1EDB: 0x6F,
  0x1EE3: 0x6F,
  0x1EDF: 0x6F,
  0x1EE1: 0x6F,
  0x00F9: 0x75,
  0x00FA: 0x75,
  0x1EE5: 0x75,
  0x1EE7: 0x75,
  0x0169: 0x75,
  0x01B0: 0x75,
  0x1EEB: 0x75,
  0x1EE9: 0x75,
  0x1EF1: 0x75,
  0x1EED: 0x75,
  0x1EEF: 0x75,
  0x1EF3: 0x79,
  0x00FD: 0x79,
  0x1EF5: 0x79,
  0x1EF7: 0x79,
  0x1EF9: 0x79,
  0x0111: 0x64,
};

String _foldVietnamese(String input) {
  final lower = input.toLowerCase().trim();
  if (lower.isEmpty) return '';
  final out = StringBuffer();
  for (final rune in lower.runes) {
    if (rune >= 0x0300 && rune <= 0x036F) continue;
    out.writeCharCode(_kViRuneToAscii[rune] ?? rune);
  }
  return out.toString();
}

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
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            Text(
              l10n.dailyCareStudentNotesTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            AppStatusChip(
              label: l10n.dailyCareNotesCount(activeCount),
              tone: activeCount > 0 ? StatusTone.warning : StatusTone.neutral,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.lock_outline_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l10n.dailyCareStudentNotesHelp,
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Danh sách ảo hóa `SliverList.builder` + `ValueKey(student.id)` + `BlocSelector` cô lập theo từng trẻ (`PT-06`)
/// để gõ văn bản ở 4 mục chung của lớp KHÔNG rebuild lại 35 dòng học sinh.
/// Khi lớp đông (> 6 bé), mặc định hiển thị nhóm ưu tiên (đã có ghi chú / dị ứng, tối thiểu 3 bé đầu)
/// kèm nút mở rộng 1 chạm và ô tìm nhanh tên/mã bé khi mở rộng.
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
  final TextEditingController _searchCtrl = TextEditingController();
  bool _expanded = false;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _resetExpansion() {
    if (_expanded || _query.isNotEmpty) {
      _searchCtrl.clear();
      setState(() {
        _expanded = false;
        _query = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TeacherCareBloc, TeacherCareState>(
      listenWhen: (a, b) => a.classroomId != b.classroomId || a.dateKey != b.dateKey,
      listener: (_, _) => _resetExpansion(),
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
          final showSearchBar = canCollapse && _expanded;
          final foldedQuery = _foldVietnamese(_query);
          final filteredStudents = (!showSearchBar || foldedQuery.isEmpty)
              ? orderedStudents
              : [
                  for (final s in orderedStudents)
                    if (_foldVietnamese(s.fullName).contains(foldedQuery) ||
                        _foldVietnamese(s.studentCode).contains(foldedQuery))
                      s,
                ];

          final visibleCount = (!canCollapse || _expanded) ? filteredStudents.length : collapsedCount;
          final hiddenCount = orderedStudents.length - visibleCount;
          final leadingSlot = showSearchBar ? 1 : 0;
          final emptyMatchSlot = (showSearchBar && filteredStudents.isEmpty) ? 1 : 0;
          final trailingToggleSlot = canCollapse ? 1 : 0;

          return SliverList.builder(
            itemCount: leadingSlot + visibleCount + emptyMatchSlot + trailingToggleSlot,
            itemBuilder: (context, rawIndex) {
              var index = rawIndex;
              if (showSearchBar) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppSearchBar(
                      controller: _searchCtrl,
                      hint: l10n.dailyCareSearchStudentHint,
                      onChanged: (q) => setState(() => _query = q),
                    ),
                  );
                }
                index -= 1;
              }

              if (emptyMatchSlot == 1 && index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: AppCard(
                    child: Text(
                      l10n.dailyCareNoMatchingStudent,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                );
              }
              if (emptyMatchSlot == 1) index -= 1;

              if (index >= visibleCount) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const ValueKey('teacher_care_toggle_students'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, AppSizes.minTouch),
                      shape: const RoundedRectangleBorder(borderRadius: AppRadius.row),
                    ),
                    onPressed: () {
                      if (_expanded) {
                        _resetExpansion();
                      } else {
                        setState(() => _expanded = true);
                      }
                    },
                    icon: Icon(_expanded ? Icons.expand_less_rounded : Icons.person_search_rounded, size: 18),
                    label: Text(
                      _expanded
                          ? l10n.ptCalmTeacherCareCollapseStudents
                          : l10n.ptCalmTeacherCareExpandStudents(hiddenCount),
                    ),
                  ),
                );
              }

              final student = filteredStudents[index];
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

/// Một thẻ học sinh thống nhất trong màn chăm sóc lớp:
/// - Gắn tên đầy đủ của bé vào tooltip/semantics của cả nút Lưu ý riêng lẫn nút Nhật ký riêng (`PT-06`).
/// - Tích hợp khung trích dẫn lưu ý riêng ngay bên trong thẻ (không tách hộp rời bên ngoài) và tự động xuống dòng an toàn ở `320dp @ 200%`.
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
    final semantic = context.semantic;
    final act = context.activityColors;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final trimmedNote = note.trim();
    final hasNote = trimmedNote.isNotEmpty;
    final alert = dietaryAlert;
    final hasAllergyBadge =
        alert != null && (alert.allergies.isNotEmpty || alert.medicalNote.isNotEmpty || alert.medicalReviewRequired);
    final hasSevereAllergy = alert != null && alert.allergies.any((a) => a.isHighDanger);
    final noteLabel = l10n.ptUpCareNoteActionFor(student.fullName);
    final personalLogLabel = l10n.ptUpCarePersonalLogActionFor(student.fullName);

    final Color? borderColor = hasSevereAllergy
        ? semantic.danger.withValues(alpha: 0.45)
        : (hasNote ? semantic.warning.withValues(alpha: 0.55) : null);

    final badges = <Widget>[
      if (hasAllergyBadge) buildStudentAllergyBadge(alert),
      if (hasNote)
        AppStatusChip(
          label: l10n.dailyCarePrivateNote,
          tone: StatusTone.warning,
          icon: Icons.sticky_note_2_outlined,
          dense: true,
        ),
    ];

    final actions = Wrap(
      spacing: AppSpacing.xxs,
      runSpacing: AppSpacing.xxs,
      children: [
        IconButton(
          tooltip: noteLabel,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          onPressed: onEditNote,
          style: IconButton.styleFrom(
            backgroundColor: hasNote
                ? semantic.warningContainer
                : theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: Icon(
            hasNote ? Icons.edit_note_rounded : Icons.note_add_outlined,
            color: hasNote ? semantic.warning : theme.colorScheme.primary,
          ),
        ),
        IconButton(
          tooltip: personalLogLabel,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          onPressed: onOpenPersonalReport,
          style: IconButton.styleFrom(
            backgroundColor: act.learning.container.withValues(alpha: 0.65),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          icon: Icon(Icons.menu_book_outlined, color: act.learning.foreground),
        ),
      ],
    );

    return AppCard(
      borderColor: borderColor,
      onTap: onEditNote,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 295 || textScale >= 1.35;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isCompact) ...[
                Row(
                  children: [
                    AppAvatar(name: student.fullName, size: AppSizes.avatarSm),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppReadableText(
                            student.fullName,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            preferSingleLine: true,
                          ),
                          if (student.studentCode.isNotEmpty)
                            AppReadableText(
                              student.studentCode,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              preferSingleLine: false,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                ],
                const SizedBox(height: AppSpacing.xs),
                Align(alignment: Alignment.centerRight, child: actions),
              ] else ...[
                Row(
                  children: [
                    AppAvatar(name: student.fullName, size: 38),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppReadableText(
                            student.fullName,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            preferSingleLine: true,
                          ),
                          if (student.studentCode.isNotEmpty)
                            AppReadableText(
                              student.studentCode,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                              preferSingleLine: false,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    actions,
                  ],
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(spacing: AppSpacing.xxs, runSpacing: AppSpacing.xxs, children: badges),
                ],
              ],
              if (hasNote) ...[
                const SizedBox(height: AppSpacing.xs),
                Builder(
                  builder: (context) {
                    final parsed = ParsedCareNote.parse(trimmedNote);
                    final isSevere = parsed.severity == CareNoteSeverity.severe;
                    final isMedium = parsed.severity == CareNoteSeverity.medium;
                    final noteBg = isSevere ? semantic.dangerContainer : semantic.warningContainer;
                    final noteAccent = isSevere ? semantic.danger : semantic.warning;
                    final bodyText = parsed.displayBody.isEmpty ? trimmedNote : parsed.displayBody;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: noteBg.withValues(alpha: 0.72),
                        borderRadius: AppRadius.input,
                        border: Border(left: BorderSide(color: noteAccent, width: 3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (isSevere || isMedium) ...[
                            AppStatusChip(
                              label: isSevere ? l10n.dailyCareNoteSeveritySevere : l10n.dailyCareNoteSeverityMedium,
                              tone: isSevere ? StatusTone.danger : StatusTone.warning,
                              dense: true,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                          ],
                          AppReadableText(
                            bodyText,
                            preferSingleLine: false,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
