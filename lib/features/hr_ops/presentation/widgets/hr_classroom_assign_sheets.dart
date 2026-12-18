import 'package:flutter/material.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../domain/entities/hr_staffing_entities.dart';

/// Kết quả chọn GV chủ nhiệm (có thể null để gỡ phân công).
class HomeroomSelectionResult {
  const HomeroomSelectionResult(this.teacherId);

  final String? teacherId;
}

/// Kết quả cấu hình đầy đủ phân công giáo viên lớp (`PUT /hr/staffing/classrooms/:id`).
class ClassroomStaffSelectionResult {
  const ClassroomStaffSelectionResult({
    required this.homeroomTeacherId,
    required this.supportTeacherIds,
    required this.requiredTeachers,
    required this.teachingWeekdays,
  });

  final String? homeroomTeacherId;
  final List<String> supportTeacherIds;
  final int requiredTeachers;
  final List<int> teachingWeekdays;
}

/// Mở sheet gán hoặc gỡ GV chủ nhiệm (`PUT /classrooms/:id/homeroom-teacher`).
Future<HomeroomSelectionResult?> showHrAssignHomeroomSheet(
  BuildContext context, {
  required ClassroomStaffingItem classroom,
  required List<TeacherCandidate> candidates,
}) {
  return showAppBottomSheet<HomeroomSelectionResult>(
    context,
    builder: (_) => _HomeroomSheet(classroom: classroom, candidates: candidates),
  );
}

/// Mở sheet phân công định biên GV lớp (`PUT /hr/staffing/classrooms/:id`).
Future<ClassroomStaffSelectionResult?> showHrAssignClassroomStaffSheet(
  BuildContext context, {
  required ClassroomStaffingItem classroom,
  required List<TeacherCandidate> candidates,
}) {
  return showAppBottomSheet<ClassroomStaffSelectionResult>(
    context,
    builder: (_) => _ClassroomStaffSheet(classroom: classroom, candidates: candidates),
  );
}

List<TeacherCandidate> _dedupCandidates(List<TeacherCandidate> raw) {
  final seen = <String>{};
  return [
    for (final c in raw)
      if (c.userId.isNotEmpty && seen.add(c.userId)) c,
  ];
}

String _candidateLabel(TeacherCandidate c) {
  final tag = c.employeeCode.trim().isNotEmpty ? c.employeeCode.trim() : c.username.trim();
  if (tag.isEmpty || tag == c.fullName.trim()) return c.fullName;
  return '${c.fullName} ($tag)';
}

class _HomeroomSheet extends StatefulWidget {
  const _HomeroomSheet({required this.classroom, required this.candidates});

  final ClassroomStaffingItem classroom;
  final List<TeacherCandidate> candidates;

  @override
  State<_HomeroomSheet> createState() => _HomeroomSheetState();
}

class _HomeroomSheetState extends State<_HomeroomSheet> {
  late final List<TeacherCandidate> _uniqueCandidates = _dedupCandidates(widget.candidates);
  late String? _teacherId =
      (widget.classroom.homeroomTeacherId != null && widget.classroom.homeroomTeacherId!.isNotEmpty)
      ? widget.classroom.homeroomTeacherId
      : null;

  String _fallbackHomeroomLabel() {
    final id = widget.classroom.homeroomTeacherId;
    if (id == null || id.isEmpty) return '';
    for (final a in widget.classroom.assigned) {
      if (a.employeeId == id && a.name.isNotEmpty) return a.name;
    }
    return widget.classroom.assigned.isNotEmpty ? widget.classroom.assigned.first.name : id;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsHomeroomSheetTitle(widget.classroom.name),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _teacherId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.hrOpsHomeroomSelectLabel),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(l10n.hrOpsHomeroomUnassignOption)),
              if (widget.classroom.homeroomTeacherId != null &&
                  widget.classroom.homeroomTeacherId!.isNotEmpty &&
                  !_uniqueCandidates.any((c) => c.userId == widget.classroom.homeroomTeacherId))
                DropdownMenuItem<String?>(
                  value: widget.classroom.homeroomTeacherId,
                  child: Text(_fallbackHomeroomLabel()),
                ),
              for (final c in _uniqueCandidates)
                DropdownMenuItem<String?>(value: c.userId, child: Text(_candidateLabel(c))),
            ],
            onChanged: (v) => setState(() => _teacherId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsHomeroomSaveBtn,
            onPressed: () => Navigator.of(context).pop(HomeroomSelectionResult(_teacherId)),
          ),
        ],
      ),
    );
  }
}

class _ClassroomStaffSheet extends StatefulWidget {
  const _ClassroomStaffSheet({required this.classroom, required this.candidates});

  final ClassroomStaffingItem classroom;
  final List<TeacherCandidate> candidates;

  @override
  State<_ClassroomStaffSheet> createState() => _ClassroomStaffSheetState();
}

class _ClassroomStaffSheetState extends State<_ClassroomStaffSheet> {
  late final List<TeacherCandidate> _uniqueCandidates = _dedupCandidates(widget.candidates);
  late String? _homeroomId =
      (widget.classroom.homeroomTeacherId != null && widget.classroom.homeroomTeacherId!.isNotEmpty)
      ? widget.classroom.homeroomTeacherId
      : null;

  String _fallbackHomeroomLabel() {
    final id = widget.classroom.homeroomTeacherId;
    if (id == null || id.isEmpty) return '';
    for (final a in widget.classroom.assigned) {
      if (a.employeeId == id && a.name.isNotEmpty) return a.name;
    }
    return widget.classroom.assigned.isNotEmpty ? widget.classroom.assigned.first.name : id;
  }

  late final Set<String> _supportIds = {...widget.classroom.supportTeacherIds};
  late int _requiredTeachers = widget.classroom.requiredTeachers.clamp(1, 5);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.hrOpsClassStaffSheetTitle(widget.classroom.name),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String?>(
            initialValue: _homeroomId,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.hrOpsHomeroomLabel),
            items: [
              DropdownMenuItem<String?>(value: null, child: Text(l10n.hrOpsNotAssigned)),
              if (widget.classroom.homeroomTeacherId != null &&
                  widget.classroom.homeroomTeacherId!.isNotEmpty &&
                  !_uniqueCandidates.any((c) => c.userId == widget.classroom.homeroomTeacherId))
                DropdownMenuItem<String?>(
                  value: widget.classroom.homeroomTeacherId,
                  child: Text(_fallbackHomeroomLabel()),
                ),
              for (final c in _uniqueCandidates)
                DropdownMenuItem<String?>(value: c.userId, child: Text(_candidateLabel(c))),
            ],
            onChanged: (v) => setState(() {
              _homeroomId = v;
              if (v != null) _supportIds.remove(v);
            }),
          ),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<int>(
            initialValue: _requiredTeachers,
            decoration: InputDecoration(labelText: l10n.hrOpsQuotaPerClassLabel),
            items: [
              for (var i = 1; i <= 5; i++) DropdownMenuItem(value: i, child: Text(l10n.hrOpsTeachersCountOption(i))),
            ],
            onChanged: (v) => setState(() => _requiredTeachers = v ?? 1),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.hrOpsSupportTeachersLabel, style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final c in _uniqueCandidates.where((c) => c.userId != _homeroomId))
                FilterChip(
                  label: Text(_candidateLabel(c)),
                  selected: _supportIds.contains(c.userId),
                  onSelected: (sel) => setState(() {
                    if (sel) {
                      _supportIds.add(c.userId);
                    } else {
                      _supportIds.remove(c.userId);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: l10n.hrOpsSaveClassStaffBtn,
            onPressed: () => Navigator.of(context).pop(
              ClassroomStaffSelectionResult(
                homeroomTeacherId: _homeroomId,
                supportTeacherIds: _supportIds.toList(growable: false),
                requiredTeachers: _requiredTeachers,
                teachingWeekdays: widget.classroom.teachingWeekdays,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
