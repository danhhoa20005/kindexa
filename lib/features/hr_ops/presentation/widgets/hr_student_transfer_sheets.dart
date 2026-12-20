import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/idempotency.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';

/// Bottom sheet chuyển lớp học sinh HR (`POST /students/:id/transfer` kèm `Idempotency-Key` ghim suốt phiên modal).
Future<void> showHrTransferStudentSheet(
  BuildContext context, {
  required HrStaffingBloc bloc,
  required HrStudentItem student,
  required List<ClassroomOption> classrooms,
  String? pinnedIdempotencyKey,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _TransferStudentSheet(
      bloc: bloc,
      student: student,
      classrooms: classrooms,
      pinnedIdempotencyKey: pinnedIdempotencyKey,
    ),
  );
}

/// Bottom sheet xem lịch sử chuyển lớp của học sinh.
Future<void> showHrTransferHistorySheet(
  BuildContext context, {
  required HrStaffingBloc bloc,
  required HrStudentItem student,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<HrStaffingBloc>.value(
      value: bloc,
      child: _TransferHistorySheet(student: student),
    ),
  );
}

class _TransferStudentSheet extends StatefulWidget {
  const _TransferStudentSheet({
    required this.bloc,
    required this.student,
    required this.classrooms,
    this.pinnedIdempotencyKey,
  });

  final HrStaffingBloc bloc;
  final HrStudentItem student;
  final List<ClassroomOption> classrooms;
  final String? pinnedIdempotencyKey;

  @override
  State<_TransferStudentSheet> createState() => _TransferStudentSheetState();
}

class _TransferStudentSheetState extends State<_TransferStudentSheet> {
  late final IdempotencyKeySlot _idempotencySlot;
  late String _toClassroomId = widget.classrooms.first.id;
  final _reasonCtrl = TextEditingController();
  String? _error;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _idempotencySlot = IdempotencyKeySlot(pinnedKey: widget.pinnedIdempotencyKey);
  }

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = context.l10n.hrOpsTransferReasonErr);
      return;
    }
    setState(() {
      _error = null;
      _submitted = true;
    });
    widget.bloc.add(
      HrStudentTransferred(
        studentId: widget.student.id,
        toClassroomId: _toClassroomId,
        reason: reason,
        idempotencyKey: _idempotencySlot.resolveForPayload('${widget.student.id}|$_toClassroomId|$reason'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocConsumer<HrStaffingBloc, HrStaffingState>(
      bloc: widget.bloc,
      listenWhen: (a, b) =>
          a.submitStatus != b.submitStatus ||
          (b.submitStatus == SubmitStatus.failure && a.actionFailure != b.actionFailure),
      listener: (context, state) {
        if (!_submitted || !mounted) return;
        if (state.submitStatus == SubmitStatus.success) {
          Navigator.of(context).pop();
        } else if (state.submitStatus == SubmitStatus.failure) {
          setState(() {
            _error = state.actionFailure != null
                ? failureMessage(context.l10n, state.actionFailure!)
                : context.l10n.hrOpsTransferFailedFallback;
          });
        }
      },
      builder: (context, state) {
        final submitting = _submitted && state.submitStatus == SubmitStatus.submitting;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.hrOpsTransferSheetTitle(widget.student.fullName),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.hrOpsTransferCurrentClass(widget.student.className),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_error != null) ...[
                Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                const SizedBox(height: AppSpacing.xs),
              ],
              DropdownButtonFormField<String>(
                initialValue: _toClassroomId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.hrOpsTransferTargetLabel),
                items: [
                  for (final cls in widget.classrooms)
                    DropdownMenuItem(
                      value: cls.id,
                      child: Text(
                        l10n.hrOpsTransferClassOption(cls.name, cls.currentStudents, cls.maxSize, cls.schoolYear),
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _toClassroomId = v ?? widget.classrooms.first.id),
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextField(label: l10n.hrOpsTransferReasonLabel, controller: _reasonCtrl, maxLines: 2),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: submitting ? l10n.hrOpsTransferSubmitting : l10n.hrOpsTransferConfirmBtn,
                icon: Icons.compare_arrows_rounded,
                onPressed: submitting ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TransferHistorySheet extends StatelessWidget {
  const _TransferHistorySheet({required this.student});

  final HrStudentItem student;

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
            l10n.hrOpsTransferHistoryTitle(student.fullName),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          BlocBuilder<HrStaffingBloc, HrStaffingState>(
            buildWhen: (p, c) =>
                p.transferHistoryStatus != c.transferHistoryStatus || p.transferHistory != c.transferHistory,
            builder: (context, state) {
              if (state.transferHistoryStatus == LoadStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: AppSkeleton(itemCount: 2, showAvatar: false),
                );
              }
              if (state.transferHistoryStatus == LoadStatus.failure) {
                return AppErrorState(
                  failure: state.actionFailure ?? state.failure ?? const UnknownFailure(),
                  onRetry: () => context.read<HrStaffingBloc>().add(HrStudentTransferHistoryRequested(student.id)),
                );
              }
              if (state.transferHistory.isEmpty) {
                return AppEmptyState(icon: Icons.history_rounded, title: l10n.hrOpsTransferHistoryEmpty);
              }
              return Column(
                children: [
                  for (final rec in state.transferHistory) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${rec.fromClassName} → ${rec.toClassName}',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            l10n.hrOpsTransferEffectiveBy(Formatters.date(rec.effectiveDate), rec.transferredByName),
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                          if (rec.reason.isNotEmpty)
                            Text(l10n.hrOpsReasonPrefix(rec.reason), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
