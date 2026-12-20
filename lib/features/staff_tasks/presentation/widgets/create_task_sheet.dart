import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/lucian_morph_action_button.dart';
import '../../domain/entities/principal_task.dart';
import '../bloc/staff_tasks_bloc.dart';

/// Bottom sheet giao việc mới từ Hiệu trưởng / Ban Giám hiệu xuống bộ phận (**Lucian #438**).
Future<void> showCreatePrincipalTaskSheet(BuildContext context, {required StaffTasksBloc bloc}) {
  bloc.add(const StaffTasksDepartmentStaffLoaded(department: 'teacher'));
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider.value(value: bloc, child: const _CreateTaskSheet()),
  );
}

class _CreateTaskSheet extends StatefulWidget {
  const _CreateTaskSheet();

  @override
  State<_CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<_CreateTaskSheet> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _dedupSlot = IdempotencyKeySlot();
  String _department = 'teacher';
  String? _assignedTo;
  PrincipalTaskPriority _priority = PrincipalTaskPriority.normal;
  DateTime? _dueDate;
  LucianActionButtonPhase _phase = LucianActionButtonPhase.idle;
  bool _submitted = false;
  bool _allowPop = false;

  static const _departments = ['teacher', 'chef', 'accountant', 'hr', 'guard'];

  bool get _isDirty =>
      _title.text.trim().isNotEmpty || _description.text.trim().isNotEmpty || _dueDate != null || _assignedTo != null;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _requestClose() async {
    final hasUnknownWrite = context.read<StaffTasksBloc>().state.hasUnknownWrite;
    if (_phase == LucianActionButtonPhase.busy || hasUnknownWrite) return;
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final l10n = context.l10n;
    final discard = await showAppConfirmDialog(
      context,
      title: l10n.commonDiscardTitle,
      message: l10n.commonDiscardMessage,
      confirmLabel: l10n.commonDiscard,
      destructive: true,
    );
    if (discard && mounted) {
      setState(() => _allowPop = true);
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickDueDate() async {
    final now = SchoolTime.now();
    final picked = await pickAppDate(
      context,
      initial: _dueDate ?? now.add(const Duration(days: 2)),
      first: now,
      last: now.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  void _submit() {
    final hasUnknownWrite = context.read<StaffTasksBloc>().state.hasUnknownWrite;
    final cleanTitle = _title.text.trim();
    if (hasUnknownWrite || cleanTitle.isEmpty || _phase == LucianActionButtonPhase.busy) return;
    final cleanDesc = _description.text.trim();
    final dueKey = _dueDate == null ? '' : SchoolTime.dateKey(_dueDate!);
    final dedupKey = _dedupSlot.resolveForPayload(
      '$cleanTitle|$_department|${_assignedTo ?? ''}|${_priority.name}|$dueKey|$cleanDesc',
    );
    setState(() {
      _submitted = true;
      _phase = LucianActionButtonPhase.busy;
    });
    context.read<StaffTasksBloc>().add(
      StaffTaskCreated(
        title: cleanTitle,
        description: cleanDesc,
        department: _department,
        assignedTo: _assignedTo,
        dueDate: _dueDate,
        priority: _priority,
        deduplicationKey: dedupKey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final rawStaff = context.select<StaffTasksBloc, List<DepartmentStaffOption>>((b) => b.state.staffOptions);
    final seenStaffIds = <String>{};
    final staff = [
      for (final s in rawStaff)
        if (s.id.isNotEmpty && seenStaffIds.add(s.id)) s,
    ];
    final staffFailure = context.select<StaffTasksBloc, Failure?>((b) => b.state.staffFailure);
    final submitFailure = context.select<StaffTasksBloc, Failure?>((b) => b.state.submitFailure);
    final hasUnknownWrite = context.select<StaffTasksBloc, bool>((b) => b.state.hasUnknownWrite);
    final selectedAssigned = staff.any((s) => s.id == _assignedTo) ? _assignedTo : null;
    final locked = hasUnknownWrite || _phase == LucianActionButtonPhase.busy;
    final canSubmit = !locked && _title.text.trim().isNotEmpty;

    return BlocListener<StaffTasksBloc, StaffTasksState>(
      listenWhen: (a, b) => a.submitStatus != b.submitStatus,
      listener: (context, state) {
        if (!_submitted) return;
        if (state.submitStatus == SubmitStatus.success) {
          setState(() => _allowPop = true);
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() => _phase = LucianActionButtonPhase.idle);
        }
      },
      child: PopScope(
        canPop: _allowPop || (!_isDirty && !locked),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !locked) unawaited(_requestClose());
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.staffTasksCreateTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.commonClose,
                      onPressed: locked ? null : _requestClose,
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (hasUnknownWrite) ...[
                  AppUnknownWriteState(
                    title: l10n.acctUnknownWriteTitle,
                    message: l10n.acctUnknownWriteFallback,
                    reconcileLabel: l10n.attendanceReloadStatus,
                    onReconcile: () {
                      setState(() => _allowPop = true);
                      context.read<StaffTasksBloc>().add(const StaffTasksRefreshed());
                      Navigator.of(context).pop();
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ] else if (_submitted && submitFailure != null) ...[
                  AppInlineErrorText(message: failureMessage(l10n, submitFailure)),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppTextField(
                  label: l10n.staffTasksCreateTitleLabel,
                  hint: l10n.staffTasksCreateTitleHint,
                  controller: _title,
                  maxLength: 160,
                  counterOnFocus: true,
                  enabled: !locked,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  key: ValueKey('dept-$_department'),
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: _department,
                  decoration: InputDecoration(labelText: l10n.staffTasksCreateDepartmentLabel),
                  items: [
                    for (final dept in _departments)
                      DropdownMenuItem(value: dept, child: Text(PrincipalTask.departmentLabel(dept))),
                  ],
                  onChanged: locked
                      ? null
                      : (v) {
                          if (v == null) return;
                          setState(() {
                            _department = v;
                            _assignedTo = null;
                          });
                          context.read<StaffTasksBloc>().add(StaffTasksDepartmentStaffLoaded(department: v));
                        },
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String?>(
                  key: ValueKey('assignee-$_department-$selectedAssigned'),
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: selectedAssigned,
                  decoration: InputDecoration(
                    labelText: l10n.staffTasksCreateAssigneeLabel,
                    helperText: staffFailure != null ? failureMessage(l10n, staffFailure) : null,
                    helperMaxLines: 2,
                  ),
                  items: [
                    DropdownMenuItem<String?>(value: null, child: Text(l10n.staffTasksCreateWholeDepartment)),
                    for (final item in staff) DropdownMenuItem<String?>(value: item.id, child: Text(item.displayLabel)),
                  ],
                  onChanged: locked ? null : (v) => setState(() => _assignedTo = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<PrincipalTaskPriority>(
                  key: ValueKey('priority-$_priority'),
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: _priority,
                  decoration: InputDecoration(labelText: l10n.staffTasksCreatePriorityLabel),
                  items: [
                    for (final p in PrincipalTaskPriority.values) DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: locked
                      ? null
                      : (v) {
                          if (v != null) setState(() => _priority = v);
                        },
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(AppSizes.minTouch)),
                  onPressed: locked ? null : _pickDueDate,
                  icon: const Icon(Icons.event_outlined, size: AppSizes.iconSm),
                  label: Text(
                    _dueDate == null
                        ? l10n.staffTasksCreatePickDueDate
                        : l10n.staffTasksCreateDueDateValue(Formatters.date(_dueDate)),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: l10n.staffTasksCreateDescriptionLabel,
                  hint: l10n.staffTasksCreateDescriptionHint,
                  controller: _description,
                  enabled: !locked,
                  onChanged: (_) => setState(() {}),
                  maxLines: 3,
                  maxLength: 500,
                ),
                const SizedBox(height: AppSpacing.md),
                LucianMorphActionButton(
                  label: l10n.staffTasksCreateSubmitAction,
                  icon: Icons.send_outlined,
                  phase: _phase,
                  onPressed: canSubmit ? _submit : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
