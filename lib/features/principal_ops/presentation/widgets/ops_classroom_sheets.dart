import 'package:flutter/material.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/principal_operations_entities.dart';
import '../bloc/principal_operations_bloc.dart';

/// Bottom sheet tạo lớp học mới (`POST /classrooms`).
Future<void> showCreateClassroomSheet(BuildContext context, {required PrincipalOperationsBloc bloc}) {
  return showAppBottomSheet<void>(context, builder: (_) => _CreateClassroomSheet(bloc: bloc));
}

/// Bottom sheet phân công / gỡ giáo viên chủ nhiệm (`PUT /classrooms/:id/homeroom-teacher`).
Future<void> showAssignHomeroomSheet(
  BuildContext context, {
  required PrincipalOperationsBloc bloc,
  required PrincipalClassroom classroom,
  required List<TeacherCandidate> candidates,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _AssignHomeroomSheet(bloc: bloc, classroom: classroom, candidates: candidates),
  );
}

class _CreateClassroomSheet extends StatefulWidget {
  const _CreateClassroomSheet({required this.bloc});

  final PrincipalOperationsBloc bloc;

  @override
  State<_CreateClassroomSheet> createState() => _CreateClassroomSheetState();
}

class _CreateClassroomSheetState extends State<_CreateClassroomSheet> {
  final _nameCtrl = TextEditingController();
  final _maxSizeCtrl = TextEditingController(text: '25');
  final _campusCtrl = TextEditingController(text: PureL10n.pPrinMainCampus());
  late final TextEditingController _yearCtrl;
  String _ageGroup = '3-4';
  String? _error;

  static const _ageGroups = ['6-12m', '1-2', '2-3', '3-4', '4-5', '5-6'];

  @override
  void initState() {
    super.initState();
    final now = SchoolTime.now();
    final startYear = now.month >= 8 ? now.year : now.year - 1;
    _yearCtrl = TextEditingController(text: '$startYear-${startYear + 1}');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _maxSizeCtrl.dispose();
    _campusCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final l10n = context.l10n;
    final name = _nameCtrl.text.trim();
    final maxSize = int.tryParse(_maxSizeCtrl.text.trim()) ?? 0;
    final schoolYear = _yearCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.prinErrClassNameRequired);
      return;
    }
    if (maxSize < 1 || maxSize > 60) {
      setState(() => _error = l10n.prinErrMaxSizeRange);
      return;
    }
    if (!RegExp(r'^\d{4}-\d{4}$').hasMatch(schoolYear)) {
      setState(() => _error = l10n.prinErrSchoolYearFormat);
      return;
    }
    widget.bloc.add(
      ClassroomCreated(
        name: name,
        ageGroup: _ageGroup,
        maxSize: maxSize,
        schoolYear: schoolYear,
        campus: _campusCtrl.text.trim(),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.prinCreateClassroomTitle,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: l10n.prinClassNameRequired,
            controller: _nameCtrl,
            hint: l10n.prinClassNameHint,
            maxLength: 80,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.prinAgeGroupLabel, style: theme.textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final g in _ageGroups)
                AppFilterChip(label: g, selected: _ageGroup == g, onSelected: (_) => setState(() => _ageGroup = g)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: l10n.prinMaxSizeRequired, controller: _maxSizeCtrl, keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.prinSchoolYearRequired, controller: _yearCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: l10n.prinCampusLabel, controller: _campusCtrl),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: AppSpacing.md),
          AppButton(label: l10n.prinCreateClassroomSubmit, icon: Icons.add_rounded, onPressed: _submit),
        ],
      ),
    );
  }
}

class _AssignHomeroomSheet extends StatelessWidget {
  const _AssignHomeroomSheet({required this.bloc, required this.classroom, required this.candidates});

  final PrincipalOperationsBloc bloc;
  final PrincipalClassroom classroom;
  final List<TeacherCandidate> candidates;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.prinAssignHomeroomTitle(classroom.name),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (classroom.homeroomTeacherId.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: AppButton(
                label: l10n.prinUnassignCurrentHomeroom,
                variant: AppButtonVariant.outlined,
                onPressed: () {
                  bloc.add(HomeroomTeacherAssigned(classroomId: classroom.id));
                  Navigator.of(context).pop();
                },
              ),
            ),
          if (candidates.isEmpty)
            Text(l10n.prinNoEligibleTeachers, style: theme.textTheme.bodyMedium)
          else
            for (final c in <String, TeacherCandidate>{
              for (final item in candidates)
                if (item.id.isNotEmpty) item.id: item,
            }.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(c.employeeCode.isNotEmpty ? '${c.fullName} (${c.employeeCode})' : c.fullName),
                subtitle: Text('${c.employeeCode.isNotEmpty ? '${c.employeeCode} · ' : ''}${c.campus}'),
                trailing: classroom.homeroomTeacherId == c.id
                    ? AppStatusChip(label: l10n.prinCurrentChip, tone: StatusTone.success, dense: true)
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  bloc.add(HomeroomTeacherAssigned(classroomId: classroom.id, teacherId: c.id));
                  Navigator.of(context).pop();
                },
              ),
        ],
      ),
    );
  }
}
