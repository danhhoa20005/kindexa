import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_quick_action_bloc.dart';
import 'hr_shared_widgets.dart';
import 'hr_shift_replacement_sheets.dart';

export 'hr_correction_detail_sheet.dart';

/// Mở bottom sheet xem chi tiết đơn nghỉ phép nhân sự (`HR07` — CHỈ XEM cho HR).
///
/// SECURITY: Quyền duyệt thuộc Hiệu trưởng — tuyệt đối KHÔNG hiển thị nút Phê duyệt / Từ chối.
/// Nếu đơn đã được duyệt (`approved`), HR có lối tắt điều động người thay thế.
Future<void> showHrLeaveDetailSheet(
  BuildContext context, {
  required HrLeaveRequestItem request,
  LeaveOverviewReport? overview,
  String? fallbackDateKey,
  HrQuickActionBloc? quickBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrLeaveDetailSheet(
      request: request,
      overview: overview,
      fallbackDateKey: fallbackDateKey,
      quickBloc: quickBloc,
    ),
  );
}

class _HrLeaveDetailSheet extends StatefulWidget {
  const _HrLeaveDetailSheet({required this.request, this.overview, this.fallbackDateKey, this.quickBloc});

  final HrLeaveRequestItem request;
  final LeaveOverviewReport? overview;
  final String? fallbackDateKey;
  final HrQuickActionBloc? quickBloc;

  @override
  State<_HrLeaveDetailSheet> createState() => _HrLeaveDetailSheetState();
}

class _HrLeaveDetailSheetState extends State<_HrLeaveDetailSheet> {
  HrQuickActionBloc? _ownedBloc;
  bool _pendingOpenForm = false;

  HrQuickActionBloc get _bloc => widget.quickBloc ?? (_ownedBloc ??= sl<HrQuickActionBloc>());

  @override
  void dispose() {
    _ownedBloc?.close();
    super.dispose();
  }

  String _effectiveDateKey() {
    final activeCandidate = widget.overview?.date ?? widget.fallbackDateKey;
    if (activeCandidate != null && activeCandidate.isNotEmpty) {
      if (widget.request.workDates.contains(activeCandidate)) return activeCandidate;
      final start = widget.request.startDate != null ? SchoolTime.dateKey(widget.request.startDate!) : null;
      final end = widget.request.endDate != null ? SchoolTime.dateKey(widget.request.endDate!) : start;
      if (start != null &&
          end != null &&
          activeCandidate.compareTo(start) >= 0 &&
          activeCandidate.compareTo(end) <= 0) {
        return activeCandidate;
      }
    }
    if (widget.request.workDates.isNotEmpty) return widget.request.workDates.first;
    if (widget.request.startDate != null) return SchoolTime.dateKey(widget.request.startDate!);
    return activeCandidate ?? SchoolTime.dateKey(SchoolTime.now());
  }

  Future<void> _openReplacementForm(HrQuickActionState state) async {
    final dateKey = _effectiveDateKey();
    final draft = await showHrCreateReplacementSheet(
      context,
      date: dateKey,
      employees: state.activeEmployees,
      classrooms: state.staffingOverview?.classrooms ?? const [],
      shifts: state.staffingOverview?.shifts ?? const [],
      initialAbsentEmployeeId: widget.request.employeeId,
    );
    if (draft != null && mounted) {
      _bloc.add(
        HrQuickReplacementSubmitted(
          date: dateKey,
          kind: draft.kind,
          absentEmployeeId: draft.absentEmployeeId,
          replacementEmployeeId: draft.replacementEmployeeId,
          classroomId: draft.classroomId,
          shiftId: draft.shiftId,
          note: draft.note,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final req = widget.request;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.leaveStatus(req.status);
    final daysStr = req.totalDays == req.totalDays.roundToDouble() ? '${req.totalDays.round()}' : '${req.totalDays}';
    final empSummary = widget.overview?.employees.where((e) => e.employeeId == req.employeeId).firstOrNull;
    final empUncoveredShifts =
        widget.overview?.uncoveredShifts
            .where((s) => s.employeeName.toLowerCase() == req.employeeName.toLowerCase())
            .toList(growable: false) ??
        const <UncoveredShiftImpact>[];
    final shortageClasses = widget.overview?.shortageClassroomNames ?? const <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCardHeader(
            title: Text(req.employeeName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${req.employeeCode}'
              '${req.departmentName.isNotEmpty ? ' · ${req.departmentName}' : ''}'
              ' · ${HrStatusDisplay.leaveTypeLabel(req.leaveType)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.verified_user_outlined,
            title: l10n.hrOpsLeaveDetailPrincipalTitle,
            message: l10n.hrOpsLeaveDetailPrincipalMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HrInfoLine(
                  icon: Icons.date_range_outlined,
                  label: l10n.hrOpsLeaveDateRangeLabel,
                  value: l10n.hrOpsLeaveDateRangeValue(
                    Formatters.date(req.startDate),
                    Formatters.date(req.endDate),
                    daysStr,
                  ),
                ),
                HrInfoLine(
                  icon: Icons.notes_rounded,
                  label: l10n.hrOpsLeaveReasonLabel,
                  value: req.reason.isNotEmpty ? req.reason : l10n.hrOpsNoReason,
                ),
                if (req.approvedByName.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.person_outline,
                    label: l10n.hrOpsLeaveApproverLabel,
                    value: req.approvedByName,
                  ),
                if (empSummary != null)
                  HrInfoLine(
                    icon: Icons.calendar_today_outlined,
                    label: l10n.hrOpsLeaveYearlyTotalLabel,
                    value: l10n.hrOpsLeaveYearlyTotalValue(empSummary.approvedDays, empSummary.pendingDays),
                  ),
                if (req.workDates.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.hrOpsLeaveWorkDatesLabel(req.workDates.length),
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xxs,
                    children: [
                      for (final day in req.workDates)
                        AppStatusChip(label: Formatters.dateKeyDisplay(day), tone: StatusTone.neutral, dense: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (req.rejectionReason.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.danger,
              icon: Icons.cancel_outlined,
              title: l10n.hrOpsLeaveRejectionTitle,
              message: req.rejectionReason,
            ),
          ],
          if (empUncoveredShifts.isNotEmpty || shortageClasses.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              icon: Icons.warning_amber_rounded,
              title: l10n.hrOpsLeaveImpactTitle,
              message: [
                if (empUncoveredShifts.isNotEmpty)
                  l10n.hrOpsLeaveImpactShifts(empUncoveredShifts.map((s) => s.shiftName).join(', ')),
                if (shortageClasses.isNotEmpty) l10n.hrOpsLeaveImpactClasses(shortageClasses.join(', ')),
              ].join('\n'),
            ),
          ],
          if (req.status == 'approved') ...[
            const SizedBox(height: AppSpacing.md),
            BlocConsumer<HrQuickActionBloc, HrQuickActionState>(
              bloc: _bloc,
              listener: (context, qState) {
                if (qState.actionMessage != null || qState.actionFailure != null) {
                  showHrFeedbackToast(context, message: qState.actionMessage, failure: qState.actionFailure);
                  _bloc.add(const HrQuickActionFeedbackCleared());
                }
                if (_pendingOpenForm && qState.replacementDataStatus == LoadStatus.success) {
                  _pendingOpenForm = false;
                  _openReplacementForm(qState);
                } else if (_pendingOpenForm && qState.replacementDataStatus == LoadStatus.failure) {
                  _pendingOpenForm = false;
                  showHrFeedbackToast(context, failure: qState.failure);
                }
              },
              builder: (context, qState) {
                final busy =
                    qState.replacementDataStatus == LoadStatus.loading ||
                    qState.submitStatus == SubmitStatus.submitting;
                return AppButton(
                  label: l10n.hrOpsAssignReplacement,
                  icon: Icons.swap_horiz_rounded,
                  loading: busy,
                  onPressed: () {
                    _pendingOpenForm = true;
                    _bloc.add(HrQuickReplacementDataRequested(_effectiveDateKey()));
                  },
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
