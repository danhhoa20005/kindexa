import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/privacy_mask.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_directory_bloc.dart';
import 'hr_employee_form_sheet.dart';
import 'hr_employee_history_sheet.dart';
import 'hr_employee_profile_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 1 của Tab 1 — Danh bạ hồ sơ nhân sự kèm PrivacyMask và bảo vệ phân cấp HR (**Lucian #072**).
class HrEmployeesTab extends StatefulWidget {
  const HrEmployeesTab({super.key, required this.state, this.currentUserId});

  final HrDirectoryState state;
  final String? currentUserId;

  @override
  State<HrEmployeesTab> createState() => _HrEmployeesTabState();
}

class _HrEmployeesTabState extends State<HrEmployeesTab> {
  static const int _initialCap = 5;
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.state.searchQuery;
  }

  @override
  void didUpdateWidget(covariant HrEmployeesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.searchQuery != _searchCtrl.text && widget.state.searchQuery.isEmpty) {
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
    final bloc = context.read<HrDirectoryBloc>();
    final l10n = context.l10n;
    final state = widget.state;
    final items = state.filteredEmployees;
    final hasActiveFilter =
        state.searchQuery.trim().isNotEmpty ||
        state.statusFilter != 'all' ||
        (state.departmentFilter != null && state.departmentFilter!.isNotEmpty);
    final canCap = !hasActiveFilter && items.length > _initialCap;
    final visibleItems = (canCap && !_showAll) ? items.take(_initialCap).toList(growable: false) : items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsEmpSearchHint,
          onChanged: (q) => bloc.add(HrDirectorySearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.xs),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final opt in [
                ('all', l10n.hrOpsAll),
                ('active', l10n.hrOpsActiveShort),
                ('on_leave', l10n.hrOpsOnLeave),
                ('resigned', l10n.hrOpsResignedShort),
              ]) ...[
                AppFilterChip(
                  label: opt.$2,
                  selected: state.statusFilter == opt.$1,
                  onSelected: (_) => bloc.add(HrDirectoryStatusFilterChanged(opt.$1)),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ],
          ),
        ),
        if (state.departments.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xxs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppFilterChip(
                  label: l10n.hrOpsEmpAllDepts,
                  selected: state.departmentFilter == null,
                  onSelected: (_) => bloc.add(const HrDirectoryDepartmentFilterChanged(null)),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final d in state.departments) ...[
                  AppFilterChip(
                    label: d.name,
                    selected: state.departmentFilter == d.id,
                    onSelected: (_) => bloc.add(HrDirectoryDepartmentFilterChanged(d.id)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.hrOpsEmpAddBtn,
          icon: Icons.person_add_alt_1_outlined,
          loading: state.submitStatus == SubmitStatus.submitting,
          onPressed: () => _openEmployeeForm(context, bloc, state.departments),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty && hasActiveFilter)
          AppFilterEmptyState(
            title: l10n.hrOpsEmpFilterEmptyTitle,
            message: l10n.hrOpsEmpFilterEmptyMsg,
            clearLabel: l10n.commonClearFilter,
            onClearFilter: () {
              _searchCtrl.clear();
              bloc.add(const HrDirectorySearchChanged('', resetFilters: true));
            },
          )
        else if (items.isEmpty)
          AppEmptyState(title: l10n.hrOpsEmpEmptyTitle, message: l10n.hrOpsEmpEmptyMsg, icon: Icons.badge_outlined)
        else ...[
          for (final emp in visibleItems) ...[
            _EmployeeCard(
              employee: emp,
              revealed: state.privacyRevealed,
              currentUserId: widget.currentUserId,
              onTap: () => showHrEmployeeProfileSheet(
                context,
                employee: emp,
                revealed: state.privacyRevealed,
                onOpenHistory: () => _openHistory(context, bloc, emp),
              ),
              onEdit: () => _openEmployeeForm(context, bloc, state.departments, initial: emp),
              onResign: () => _confirmResign(context, bloc, emp),
              onHistory: () => _openHistory(context, bloc, emp),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (canCap)
            AppButton(
              label: _showAll ? l10n.mobileCollapseItems : l10n.mobileShowAllItems(items.length),
              icon: _showAll ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: () => setState(() => _showAll = !_showAll),
            ),
        ],
      ],
    );
  }

  Future<void> _openEmployeeForm(
    BuildContext context,
    HrDirectoryBloc bloc,
    List<HrDepartment> departments, {
    HrEmployee? initial,
  }) async {
    final input = await showHrEmployeeFormSheet(context, departments: departments, initial: initial);
    if (input != null && context.mounted) {
      bloc.add(HrEmployeeSaved(employeeId: initial?.id, input: input, existingTarget: initial));
    }
  }

  Future<void> _confirmResign(BuildContext context, HrDirectoryBloc bloc, HrEmployee emp) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.hrOpsEmpResignTitle,
      message: l10n.hrOpsEmpResignMsg(emp.fullName, emp.employeeCode),
      confirmLabel: l10n.hrOpsEmpResignBtn,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      bloc.add(HrEmployeeResigned(employee: emp, currentUserId: widget.currentUserId));
    }
  }

  void _openHistory(BuildContext context, HrDirectoryBloc bloc, HrEmployee emp) {
    bloc.add(HrEmployeeHistoryRequested(emp.id));
    showHrEmployeeHistorySheet(context, bloc: bloc, employee: emp);
  }
}

class _EmployeeCard extends StatelessWidget {
  const _EmployeeCard({
    required this.employee,
    required this.revealed,
    required this.currentUserId,
    required this.onTap,
    required this.onEdit,
    required this.onResign,
    required this.onHistory,
  });

  final HrEmployee employee;
  final bool revealed;
  final String? currentUserId;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onResign;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.employeeStatus(employee.status);
    final editRestriction = HrHierarchyGuard.employeeRestrictionReason(
      position: employee.position,
      payrollRole: employee.payrollRole,
      linkedRole: employee.linkedRole,
      linkedUserId: employee.linkedUserId,
      currentUserId: currentUserId,
    );
    final resignRestriction = HrHierarchyGuard.employeeRestrictionReason(
      position: employee.position,
      payrollRole: employee.payrollRole,
      linkedRole: employee.linkedRole,
      linkedUserId: employee.linkedUserId,
      currentUserId: currentUserId,
      forResign: true,
    );

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(employee.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${employee.employeeCode} · ${PreschoolEnums.positionLabel(employee.position)}'
              '${employee.departmentName.isNotEmpty ? ' · ${employee.departmentName}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          // SECURITY (HR03): Chỉ hiện liên hệ công việc tối thiểu trên danh sách;
          // CCCD, STK ngân hàng và lương cơ bản giữ chặt trong biểu mẫu hồ sơ.
          _InfoLine(
            label: l10n.hrOpsPhoneShort,
            value: PrivacyMask.phone(employee.phone, revealed: revealed),
          ),
          _InfoLine(
            label: l10n.hrOpsEmail,
            value: PrivacyMask.email(employee.email, revealed: revealed),
          ),
          if (employee.contractType.isNotEmpty)
            _InfoLine(label: l10n.hrOpsContractLabel, value: PreschoolEnums.contractTypeLabel(employee.contractType)),
          if (editRestriction != null) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              icon: Icons.lock_outline_rounded,
              title: editRestriction,
              message: l10n.hrOpsEmpRestrictedMsg,
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: editRestriction == null ? onEdit : null,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(l10n.hrOpsEmpEditBtn),
              ),
              OutlinedButton.icon(
                onPressed: (!employee.isResigned && resignRestriction == null) ? onResign : null,
                icon: const Icon(Icons.person_off_outlined, size: 16),
                label: Text(l10n.hrOpsEmpResignBtn),
              ),
              TextButton.icon(
                onPressed: onHistory,
                icon: const Icon(Icons.history_rounded, size: 16),
                label: Text(l10n.hrOpsEmpHistoryBtn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final labelWidget = Text(
      label,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
    );
    final valueWidget = AppReadableText(
      value,
      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      preferSingleLine: true,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 260 || textScale >= 1.45) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [labelWidget, valueWidget],
            );
          }
          final labelWidth = (constraints.maxWidth * 0.36).clamp(84.0, 108.0);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: valueWidget),
            ],
          );
        },
      ),
    );
  }
}
