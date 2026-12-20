import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_skeleton.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../../domain/entities/hr_staffing_entities.dart';
import '../bloc/hr_quick_action_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet hồ sơ điều hành nhân sự (`HR03` — CHỈ XEM, an toàn quyền riêng tư).
///
/// SECURITY: Tuyệt đối KHÔNG hiển thị CCCD, tài khoản ngân hàng hay lương cơ bản.
/// Chỉ hiển thị thông tin công việc tối thiểu, phân công lớp/ca trực và lối tắt lịch sử biến động.
Future<void> showHrEmployeeProfileSheet(
  BuildContext context, {
  required HrEmployee employee,
  bool revealed = false,
  List<ClassroomStaffingItem> classrooms = const [],
  List<StaffShiftItem> shifts = const [],
  VoidCallback? onOpenHistory,
  HrQuickActionBloc? quickBloc,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => _HrEmployeeProfileSheet(
      employee: employee,
      revealed: revealed,
      classrooms: classrooms,
      shifts: shifts,
      onOpenHistory: onOpenHistory,
      quickBloc: quickBloc,
    ),
  );
}

class _HrEmployeeProfileSheet extends StatefulWidget {
  const _HrEmployeeProfileSheet({
    required this.employee,
    required this.revealed,
    required this.classrooms,
    required this.shifts,
    this.onOpenHistory,
    this.quickBloc,
  });

  final HrEmployee employee;
  final bool revealed;
  final List<ClassroomStaffingItem> classrooms;
  final List<StaffShiftItem> shifts;
  final VoidCallback? onOpenHistory;
  final HrQuickActionBloc? quickBloc;

  @override
  State<_HrEmployeeProfileSheet> createState() => _HrEmployeeProfileSheetState();
}

class _HrEmployeeProfileSheetState extends State<_HrEmployeeProfileSheet> {
  HrQuickActionBloc? _ownedBloc;
  bool _showInlineHistory = false;

  @override
  void dispose() {
    _ownedBloc?.close();
    super.dispose();
  }

  void _handleHistoryTap() {
    if (widget.onOpenHistory != null) {
      Navigator.of(context).pop();
      widget.onOpenHistory!();
      return;
    }
    setState(() => _showInlineHistory = true);
    final bloc = widget.quickBloc ?? (_ownedBloc ??= sl<HrQuickActionBloc>());
    bloc.add(HrQuickEmployeeProfileRequested(widget.employee.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final emp = widget.employee;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.employeeStatus(emp.status);
    final assignedClasses = widget.classrooms
        .where(
          (c) =>
              c.assigned.any((a) => a.employeeId == emp.id) ||
              c.replacements.any((r) => r.employeeId == emp.id) ||
              (emp.linkedUserId != null && c.homeroomTeacherId == emp.linkedUserId),
        )
        .map((c) => c.name)
        .toList(growable: false);
    final assignedShifts = widget.shifts
        .where((s) => s.employeeId == emp.id)
        .map((s) => '${s.name} (${s.startTime}–${s.endTime})')
        .toList(growable: false);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppAvatar(name: emp.fullName, size: 48),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(emp.fullName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    Text(
                      '${emp.employeeCode.isNotEmpty ? '${emp.employeeCode} · ' : ''}'
                      '${PreschoolEnums.positionLabel(emp.position)}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.hrOpsProfileWorkInfo,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                HrInfoLine(
                  icon: Icons.badge_outlined,
                  label: l10n.hrOpsProfileRoleGroup,
                  value: HrHierarchyGuard.roleLabel(emp.payrollRole),
                ),
                HrInfoLine(
                  icon: Icons.apartment_outlined,
                  label: l10n.hrOpsDepartmentLabel,
                  value: emp.departmentName.isNotEmpty ? emp.departmentName : l10n.hrOpsProfileNoDept,
                ),
                if (emp.campus.isNotEmpty)
                  HrInfoLine(icon: Icons.location_city_outlined, label: l10n.hrOpsProfileCampus, value: emp.campus),
                if (emp.contractType.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.description_outlined,
                    label: l10n.hrOpsContractLabel,
                    value: PreschoolEnums.contractTypeLabel(emp.contractType),
                  ),
                if (emp.phone.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.phone_outlined,
                    label: l10n.hrOpsProfileWorkPhone,
                    value: PrivacyMask.phone(emp.phone, revealed: widget.revealed),
                  ),
                if (emp.email.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.email_outlined,
                    label: l10n.hrOpsProfileWorkEmail,
                    value: PrivacyMask.email(emp.email, revealed: widget.revealed),
                  ),
                if (assignedClasses.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.school_outlined,
                    label: l10n.hrOpsProfileClasses,
                    value: assignedClasses.join(', '),
                  ),
                if (assignedShifts.isNotEmpty)
                  HrInfoLine(
                    icon: Icons.schedule_outlined,
                    label: l10n.hrOpsProfileShifts,
                    value: assignedShifts.join(', '),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.info,
            icon: Icons.verified_user_outlined,
            title: l10n.hrOpsProfilePrivacyTitle,
            message: l10n.hrOpsProfilePrivacyMsg,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.hrOpsProfileViewHistoryBtn,
            icon: Icons.history_rounded,
            variant: AppButtonVariant.outlined,
            onPressed: emp.id.isNotEmpty ? _handleHistoryTap : null,
          ),
          if (_showInlineHistory) ...[
            const SizedBox(height: AppSpacing.sm),
            _InlineHistorySection(bloc: widget.quickBloc ?? _ownedBloc!),
          ],
        ],
      ),
    );
  }
}

class _InlineHistorySection extends StatelessWidget {
  const _InlineHistorySection({required this.bloc});

  final HrQuickActionBloc bloc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return BlocBuilder<HrQuickActionBloc, HrQuickActionState>(
      bloc: bloc,
      builder: (context, state) {
        if (state.profileStatus == LoadStatus.loading) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: AppSkeleton(itemCount: 2, showAvatar: false),
          );
        }
        if (state.profileStatus == LoadStatus.failure) {
          return AppErrorState(failure: state.failure ?? const UnknownFailure(), compact: true);
        }
        if (state.history.isEmpty) {
          return AppEmptyState(icon: Icons.history_rounded, title: l10n.hrOpsNoHistoryTitle);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final entry in state.history.take(5)) ...[
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xs + 2),
                child: AppCardHeader(
                  title: Text(
                    HrStatusDisplay.employeeHistoryAction(entry.action).$1,
                    style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    l10n.hrOpsByActorAt(entry.actorUsername, Formatters.dateTime(entry.occurredAt)),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        );
      },
    );
  }
}
