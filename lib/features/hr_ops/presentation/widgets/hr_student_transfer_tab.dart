import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_staffing_bloc.dart';
import 'hr_student_transfer_sheets.dart';

export 'hr_student_transfer_sheets.dart';

/// Phân đoạn 3 của Tab 2 — Tìm học sinh, xem lịch sử chuyển lớp và chuyển lớp (`Idempotency-Key`).
class HrStudentTransferTab extends StatefulWidget {
  const HrStudentTransferTab({super.key, required this.state});

  final HrStaffingState state;

  @override
  State<HrStudentTransferTab> createState() => _HrStudentTransferTabState();
}

class _HrStudentTransferTabState extends State<HrStudentTransferTab> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.state.studentSearch;
  }

  @override
  void didUpdateWidget(covariant HrStudentTransferTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.studentSearch != _searchCtrl.text && widget.state.studentSearch.isEmpty) {
      _searchCtrl.clear();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrStaffingBloc>();
    final l10n = context.l10n;
    final state = widget.state;
    final hasSearch = state.studentSearch.trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsTransferSearchHint,
          onChanged: (q) => bloc.add(HrStudentSearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.studentsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: AppSkeleton(itemCount: 3),
          )
        else if (state.students.isEmpty)
          hasSearch
              ? AppFilterEmptyState(
                  title: l10n.hrOpsTransferEmptyTitle,
                  message: l10n.hrOpsTransferEmptyMsg,
                  clearLabel: l10n.commonClearFilter,
                  onClearFilter: () {
                    _searchCtrl.clear();
                    bloc.add(const HrStudentSearchChanged(''));
                  },
                )
              : AppEmptyState(
                  icon: Icons.child_care_outlined,
                  title: l10n.hrOpsTransferEmptyTitle,
                  message: l10n.hrOpsTransferEmptyMsg,
                )
        else
          for (final student in state.students) ...[
            _StudentTransferCard(
              student: student,
              onTransfer: () => _openTransferSheet(context, bloc, student),
              onHistory: () => _openHistorySheet(context, bloc, student),
              onAssignRfid: () => _openRfidSheet(context, bloc, student),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  Future<void> _openTransferSheet(BuildContext context, HrStaffingBloc bloc, HrStudentItem student) async {
    final targetOptions = widget.state.classrooms.where((c) => c.id != student.classroomId).toList(growable: false);
    if (targetOptions.isEmpty) {
      showLucianPopupToast(context, message: context.l10n.hrOpsTransferNoOtherClass, tone: LucianToastTone.warning);
      return;
    }
    await showHrTransferStudentSheet(context, bloc: bloc, student: student, classrooms: targetOptions);
  }

  void _openHistorySheet(BuildContext context, HrStaffingBloc bloc, HrStudentItem student) {
    bloc.add(HrStudentTransferHistoryRequested(student.id));
    showHrTransferHistorySheet(context, bloc: bloc, student: student);
  }

  Future<void> _openRfidSheet(BuildContext context, HrStaffingBloc bloc, HrStudentItem student) async {
    final ctrl = TextEditingController(text: student.attendanceCardId);
    try {
      final result = await showAppBottomSheet<String>(
        context,
        builder: (sheetCtx) {
          final l10n = sheetCtx.l10n;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              MediaQuery.viewInsetsOf(sheetCtx).bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.hrOpsRfidSheetTitle(student.fullName),
                  style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.hrOpsRfidInputLabel,
                  hint: l10n.hrOpsRfidInputHint,
                  controller: ctrl,
                  prefixIcon: Icons.credit_card_rounded,
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  label: l10n.hrOpsRfidSaveBtn,
                  icon: Icons.check_rounded,
                  onPressed: () => Navigator.of(sheetCtx).pop(ctrl.text.trim()),
                ),
              ],
            ),
          );
        },
      );
      if (result != null && context.mounted) {
        bloc.add(HrStudentRfidCardUpdated(studentId: student.id, attendanceCardId: result));
      }
    } finally {
      ctrl.dispose();
    }
  }
}

class _StudentTransferCard extends StatelessWidget {
  const _StudentTransferCard({
    required this.student,
    required this.onTransfer,
    required this.onHistory,
    required this.onAssignRfid,
  });

  final HrStudentItem student;
  final VoidCallback onTransfer;
  final VoidCallback onHistory;
  final VoidCallback onAssignRfid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(student.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              l10n.hrOpsTransferCurrentClassLine(
                student.studentCode,
                student.className.isEmpty ? l10n.hrOpsTransferNoClass : student.className,
              ),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: student.schoolYear.isEmpty ? l10n.hrOpsTransferEnrolled : student.schoolYear,
              tone: StatusTone.primary,
              dense: true,
            ),
          ),
          if (student.attendanceCardId.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            AppStatusChip(
              label: l10n.studentRfidBadgeAssigned(student.attendanceCardId),
              tone: StatusTone.info,
              icon: Icons.credit_card_rounded,
              dense: true,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: onTransfer,
                icon: const Icon(Icons.compare_arrows_rounded, size: 16),
                label: Text(l10n.hrOpsSegTransfers),
              ),
              OutlinedButton.icon(
                onPressed: onAssignRfid,
                icon: const Icon(Icons.credit_card_rounded, size: 16),
                label: Text(l10n.hrOpsRfidAssignBtn),
              ),
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Icons.history_rounded, size: 16),
                label: Text(l10n.hrOpsTransferHistoryBtn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
