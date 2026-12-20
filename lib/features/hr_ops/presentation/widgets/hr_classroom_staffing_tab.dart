import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';
import 'hr_classroom_assign_sheets.dart';
import 'hr_classroom_staffing_cards.dart';
import 'hr_employee_profile_sheet.dart';
import 'hr_shortage_sheet.dart';
import 'hr_timetable_sheet.dart';

/// Phân đoạn 1 của Tab 2 (`HR02`) — Phân công lớp học ưu tiên thiếu định biên lên đầu,
/// tìm kiếm nhanh, ca trực hỗ trợ (`overview.duties`), cùng lối tắt `HR09` / `HR10` / `HR03`.
class HrClassroomStaffingTab extends StatefulWidget {
  const HrClassroomStaffingTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  State<HrClassroomStaffingTab> createState() => _HrClassroomStaffingTabState();
}

class _HrClassroomStaffingTabState extends State<HrClassroomStaffingTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final l10n = context.l10n;
    final state = widget.state;
    final overview = state.overview;
    final q = _query.trim().toLowerCase();
    final hasQuery = q.isNotEmpty;

    final sortedClasses = [...(overview?.classrooms ?? const <ClassroomStaffingItem>[])]..sort(_compareClassrooms);
    final classrooms = hasQuery
        ? sortedClasses.where((c) => _matchesClassroom(c, q)).toList(growable: false)
        : sortedClasses;

    final sortedDuties = [...(overview?.duties ?? const <StaffShiftItem>[])]
      ..sort((a, b) => (b.uncovered ? 1 : 0).compareTo(a.uncovered ? 1 : 0));
    final duties = hasQuery ? sortedDuties.where((d) => _matchesDuty(d, q)).toList(growable: false) : sortedDuties;
    final dateKey = SchoolTime.dateKey(state.date);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppDateSelector(
          date: state.date,
          onChanged: (d) {
            bloc
              ..add(HrStaffingDateChanged(d))
              ..add(HrTeacherContinuityRequested(date: d));
          },
        ),
        if (state.continuityReport != null && state.continuityReport!.hasActionableAlert) ...[
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: state.continuityReport!.criticalUnassignedCount > 0
                ? LucianAlertTone.danger
                : LucianAlertTone.warning,
            title: l10n.hrOpsContinuityAlertTitle(state.continuityReport!.alertCount),
            message: l10n.hrOpsContinuityAlertMsg(
              state.continuityReport!.criticalUnassignedCount,
              state.continuityReport!.absentTeacherClassCount,
              state.continuityReport!.orphanReferenceClassCount,
            ),
            action: AppButton(
              label: l10n.hrOpsContinuityReconcileBtn,
              icon: Icons.sync_rounded,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: () => bloc.add(const HrTeacherContinuityReconciled(autoPromoteSupport: true)),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (overview != null) ...[
          HnStatStrip(
            items: [
              HnStatItem(
                label: l10n.hrOpsStaffingTotalClasses,
                value: '${overview.totalClassrooms}',
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              HnStatItem(
                label: l10n.hrOpsTeacherShortageLabel,
                value: '${overview.missingTeacherTotal}',
                accentColor: overview.missingTeacherTotal > 0 ? context.semantic.danger : context.semantic.success,
                onTap: () => _openShortages(context, bloc: bloc, dateKey: dateKey, overview: overview),
              ),
              HnStatItem(
                label: l10n.hrOpsUncoveredShiftsLabel,
                value: '${overview.uncoveredShifts}',
                accentColor: overview.uncoveredShifts > 0 ? context.semantic.warning : context.semantic.info,
                onTap: () => _openShortages(context, bloc: bloc, dateKey: dateKey, overview: overview),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: l10n.hrOpsStaffingShortageBtn,
                  icon: Icons.warning_amber_rounded,
                  variant: overview.missingTeacherTotal > 0 || overview.uncoveredShifts > 0
                      ? AppButtonVariant.primary
                      : AppButtonVariant.outlined,
                  onPressed: () => _openShortages(context, bloc: bloc, dateKey: dateKey, overview: overview),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppButton(
                  label: l10n.hrOpsStaffingSchedule7dBtn,
                  icon: Icons.calendar_month_rounded,
                  variant: AppButtonVariant.outlined,
                  onPressed: () => showHrTimetableSheet(context, initialDate: state.date),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsStaffingSearchHint,
          onChanged: (v) => setState(() => _query = v),
        ),
        if (hasQuery && classrooms.isEmpty && duties.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          AppFilterEmptyState(
            title: l10n.hrOpsStaffingFilterEmptyTitle,
            message: l10n.hrOpsStaffingFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: _clearSearch,
          ),
        ] else ...[
          AppSectionHeader(title: l10n.hrOpsStaffingClassesHeader),
          if (classrooms.isEmpty)
            AppEmptyState(icon: Icons.school_outlined, title: l10n.hrOpsStaffingClassesEmpty)
          else
            for (final cls in classrooms) ...[
              HrClassroomStaffingCard(
                item: cls,
                onAssignHomeroom: () => _openHomeroom(context, bloc, cls),
                onAssignStaff: () => _openClassroomStaff(context, bloc, cls),
                onTapStaff: (ref) => _openEmployeeProfile(context, employeeId: ref.employeeId, fallbackName: ref.name),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          if (duties.isNotEmpty) ...[
            AppSectionHeader(title: l10n.hrOpsStaffingDutiesHeader(duties.length), topPadding: AppSpacing.md),
            for (final duty in duties) ...[
              HrSupportDutyCard(
                duty: duty,
                onTap: () => _openEmployeeProfile(
                  context,
                  employeeId: duty.employeeId,
                  fallbackName: duty.employeeName,
                  fallbackRole: duty.role,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ],
      ],
    );
  }

  static int _compareClassrooms(ClassroomStaffingItem a, ClassroomStaffingItem b) {
    final shortageCmp = (b.hasShortage ? 1 : 0).compareTo(a.hasShortage ? 1 : 0);
    if (shortageCmp != 0) return shortageCmp;
    final missingCmp = b.missingTeachers.compareTo(a.missingTeachers);
    if (missingCmp != 0) return missingCmp;
    return a.name.compareTo(b.name);
  }

  static bool _matchesClassroom(ClassroomStaffingItem cls, String q) {
    return cls.name.toLowerCase().contains(q) ||
        cls.assigned.any((t) => t.name.toLowerCase().contains(q)) ||
        cls.replacements.any((t) => t.name.toLowerCase().contains(q));
  }

  static bool _matchesDuty(StaffShiftItem duty, String q) {
    return duty.name.toLowerCase().contains(q) ||
        duty.employeeName.toLowerCase().contains(q) ||
        HrHierarchyGuard.roleLabel(duty.role).toLowerCase().contains(q) ||
        (duty.replacementName?.toLowerCase().contains(q) ?? false);
  }

  void _openShortages(
    BuildContext context, {
    required HrStaffingBloc bloc,
    required String dateKey,
    required StaffingOverview overview,
  }) {
    showHrShortageSheet(
      context,
      dateKey: dateKey,
      overview: overview,
      employees: widget.state.activeEmployees,
      onCreateReplacement: (draft) => bloc.add(
        HrReplacementCreated(
          date: dateKey,
          kind: draft.kind,
          absentEmployeeId: draft.absentEmployeeId,
          replacementEmployeeId: draft.replacementEmployeeId,
          classroomId: draft.classroomId,
          shiftId: draft.shiftId,
          note: draft.note,
        ),
      ),
    );
  }

  void _openEmployeeProfile(
    BuildContext context, {
    required String employeeId,
    required String fallbackName,
    String fallbackRole = 'teacher',
  }) {
    final matched = widget.state.activeEmployees.where((e) => e.id == employeeId).firstOrNull;
    final emp =
        matched ??
        HrEmployee(
          id: employeeId,
          employeeCode: '',
          fullName: fallbackName,
          position: fallbackRole,
          payrollRole: fallbackRole,
          status: 'active',
        );
    final ov = widget.state.overview;
    showHrEmployeeProfileSheet(
      context,
      employee: emp,
      classrooms: ov?.classrooms ?? const [],
      shifts: ov?.duties.isNotEmpty == true ? ov!.duties : (ov?.shifts ?? const []),
    );
  }

  Future<void> _openHomeroom(BuildContext context, HrStaffingBloc bloc, ClassroomStaffingItem cls) async {
    final result = await showHrAssignHomeroomSheet(context, classroom: cls, candidates: widget.state.teacherCandidates);
    if (result != null && context.mounted) {
      bloc.add(HrHomeroomAssigned(classroomId: cls.id, teacherId: result.teacherId));
    }
  }

  Future<void> _openClassroomStaff(BuildContext context, HrStaffingBloc bloc, ClassroomStaffingItem cls) async {
    final result = await showHrAssignClassroomStaffSheet(
      context,
      classroom: cls,
      candidates: widget.state.teacherCandidates,
    );
    if (result != null && context.mounted) {
      bloc.add(
        HrClassroomStaffAssigned(
          classroomId: cls.id,
          homeroomTeacherId: result.homeroomTeacherId,
          supportTeacherIds: result.supportTeacherIds,
          requiredTeachers: result.requiredTeachers,
          teachingWeekdays: result.teachingWeekdays,
        ),
      );
    }
  }
}
