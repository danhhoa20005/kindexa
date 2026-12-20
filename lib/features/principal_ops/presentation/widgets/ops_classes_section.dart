import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_feedback_states.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/principal_operations_entities.dart';
import 'principal_approval_labels.dart';
import 'principal_kpi_widgets.dart';

/// Mục Lớp học & Học sinh trong tab Điều hành trường sử dụng thẻ nhóm [HnGroupedCard].
class OpsClassesSection extends StatelessWidget {
  const OpsClassesSection({
    super.key,
    required this.classrooms,
    required this.students,
    required this.selectedClassroomId,
    required this.searchController,
    required this.busy,
    required this.onSelectClassroomFilter,
    required this.onSearchChanged,
    required this.onClearStudentFilters,
    required this.onAssignHomeroom,
    required this.onChangeStudentStatus,
    required this.onTransferStudent,
    this.searchQuery = '',
  });

  final List<PrincipalClassroom> classrooms;
  final List<PrincipalStudent> students;
  final String? selectedClassroomId;
  final TextEditingController searchController;
  final bool busy;
  final ValueChanged<String?> onSelectClassroomFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearStudentFilters;
  final ValueChanged<PrincipalClassroom> onAssignHomeroom;
  final ValueChanged<PrincipalStudent> onChangeStudentStatus;
  final ValueChanged<PrincipalStudent> onTransferStudent;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (pBg, pFg) = AppStatusChip.toneColors(context, StatusTone.primary);
    final (iBg, iFg) = AppStatusChip.toneColors(context, StatusTone.info);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: l10n.prinClassListHeader(classrooms.length), topPadding: AppSpacing.xs),
        if (classrooms.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyClassList, icon: Icons.meeting_room_outlined)
        else
          HnGroupedCard(
            children: [
              for (final cls in classrooms)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HnGroupedRow(
                        title: cls.name,
                        subtitle: l10n.prinClassRowSubtitle(
                          PrincipalApprovalLabels.ageGroupDisplay(cls.ageGroup, l10n.prinAgeYears),
                          cls.schoolYear,
                          cls.homeroomTeacherName.isEmpty ? l10n.prinUnassignedLabel : cls.homeroomTeacherName,
                        ),
                        icon: Icons.meeting_room_rounded,
                        tintContainer: pBg,
                        tintForeground: pFg,
                        trailing: AppStatusChip(
                          label: l10n.prinRatioChildren(cls.currentStudents, cls.maxSize),
                          tone: cls.currentStudents >= cls.maxSize ? StatusTone.warning : StatusTone.primary,
                          dense: true,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton(
                          label: cls.homeroomTeacherName.isEmpty
                              ? l10n.prinAssignHomeroomBtn
                              : l10n.prinChangeHomeroomBtn,
                          icon: Icons.person_add_alt_1_rounded,
                          variant: AppButtonVariant.outlined,
                          expand: false,
                          onPressed: busy ? null : () => onAssignHomeroom(cls),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        AppSectionHeader(title: l10n.prinStudentListHeader(students.length), topPadding: AppSpacing.md),
        AppSearchBar(controller: searchController, hint: l10n.prinStudentSearchHint, onChanged: onSearchChanged),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: l10n.prinAllClassesChip,
                selected: selectedClassroomId == null,
                onSelected: (_) => onSelectClassroomFilter(null),
              ),
              const SizedBox(width: AppSpacing.xs),
              for (final cls in classrooms) ...[
                AppFilterChip(
                  label: cls.name,
                  selected: selectedClassroomId == cls.id,
                  onSelected: (_) => onSelectClassroomFilter(cls.id),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (students.isEmpty &&
            (selectedClassroomId != null || searchQuery.trim().isNotEmpty || searchController.text.trim().isNotEmpty))
          AppFilterEmptyState(
            title: l10n.prinNoMatchingStudentsTitle,
            message: l10n.prinNoMatchingStudentsMsg,
            clearLabel: l10n.prinClearFilters,
            onClearFilter: onClearStudentFilters,
          )
        else if (students.isEmpty)
          PrincipalEmptyQueueCard(message: l10n.prinEmptyStudentList, icon: Icons.child_care_outlined)
        else
          HnGroupedCard(
            children: [
              for (final st in students)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HnGroupedRow(
                        title: st.fullName,
                        subtitle:
                            '${st.studentCode} · ${st.className.isEmpty ? l10n.prinUnassignedClassLabel : st.className}',
                        icon: Icons.child_care_rounded,
                        tintContainer: iBg,
                        tintForeground: iFg,
                        trailing: _studentStatusChip(l10n, st.status),
                      ),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          AppButton(
                            label: l10n.prinChangeStatusBtn,
                            icon: Icons.swap_horiz_rounded,
                            variant: AppButtonVariant.outlined,
                            expand: false,
                            onPressed: busy ? null : () => onChangeStudentStatus(st),
                          ),
                          AppButton(
                            label: l10n.prinTransferClassBtn,
                            icon: Icons.drive_file_move_outlined,
                            variant: AppButtonVariant.tonal,
                            expand: false,
                            onPressed: (busy || classrooms.length < 2) ? null : () => onTransferStudent(st),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }

  static AppStatusChip _studentStatusChip(AppLocalizations l10n, String status) => switch (status) {
    'enrolled' => AppStatusChip(label: l10n.prinStudentStatusEnrolled, tone: StatusTone.success, dense: true),
    'temporarily_absent' => AppStatusChip(
      label: l10n.prinStudentStatusTempAbsent,
      tone: StatusTone.warning,
      dense: true,
    ),
    'pending_admission' => AppStatusChip(label: l10n.prinStudentStatusPending, tone: StatusTone.info, dense: true),
    'transferred' => AppStatusChip(label: l10n.prinStudentStatusTransferred, tone: StatusTone.neutral, dense: true),
    'graduated' => AppStatusChip(label: l10n.prinStudentStatusGraduated, tone: StatusTone.primary, dense: true),
    _ => AppStatusChip(label: l10n.prinStudentStatusWithdrawn, tone: StatusTone.danger, dense: true),
  };
}
