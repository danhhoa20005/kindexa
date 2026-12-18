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
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/hr_directory_entities.dart';
import '../../domain/entities/hr_guards.dart';
import '../bloc/hr_directory_bloc.dart';
import 'hr_account_form_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 2 của Tab 1 — Quản lý tài khoản nội bộ tuân thủ giới hạn phân cấp HR.
class HrAccountsTab extends StatefulWidget {
  const HrAccountsTab({super.key, required this.state, this.currentUserId});

  final HrDirectoryState state;
  final String? currentUserId;

  @override
  State<HrAccountsTab> createState() => _HrAccountsTabState();
}

class _HrAccountsTabState extends State<HrAccountsTab> {
  static const int _initialCap = 5;
  final TextEditingController _searchCtrl = TextEditingController();
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.state.accountSearchQuery;
  }

  @override
  void didUpdateWidget(covariant HrAccountsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.accountSearchQuery != _searchCtrl.text && widget.state.accountSearchQuery.isEmpty) {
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
    final currentUserId = widget.currentUserId;
    final items = state.filteredAccounts;
    final busy = state.submitStatus == SubmitStatus.submitting;
    final hasSearch = state.accountSearchQuery.trim().isNotEmpty;
    final canCap = !hasSearch && items.length > _initialCap;
    final visibleItems = (canCap && !_showAll) ? items.take(_initialCap).toList(growable: false) : items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianInlineAlert(tone: LucianAlertTone.info, title: l10n.hrOpsAccLimitTitle, message: l10n.hrOpsAccLimitMsg),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.hrOpsAccSyncBtn,
                icon: Icons.sync_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: () => bloc.add(const HrAccountsSyncRequested()),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: l10n.hrOpsCreateAccount,
                icon: Icons.person_add_outlined,
                loading: busy,
                onPressed: () => _openCreateAccount(context, bloc),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppSearchBar(
          controller: _searchCtrl,
          hint: l10n.hrOpsAccSearchHint,
          onChanged: (q) => bloc.add(HrDirectorySearchChanged(q)),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (items.isEmpty)
          hasSearch
              ? AppFilterEmptyState(
                  title: l10n.hrOpsAccEmptyTitle,
                  message: l10n.hrOpsAccEmptyMsg,
                  clearLabel: l10n.commonClearFilter,
                  onClearFilter: () {
                    _searchCtrl.clear();
                    bloc.add(const HrDirectorySearchChanged(''));
                  },
                )
              : AppEmptyState(
                  title: l10n.hrOpsAccEmptyTitle,
                  message: l10n.hrOpsAccEmptyMsg,
                  icon: Icons.manage_accounts_outlined,
                )
        else ...[
          for (final acc in visibleItems) ...[
            _AccountCard(
              account: acc,
              revealed: state.privacyRevealed,
              currentUserId: currentUserId,
              onEdit: () => _openEditAccount(context, bloc, acc),
              onChangeRole: () => _openChangeRole(context, bloc, acc),
              onDeactivate: () => _confirmDeactivate(context, bloc, acc),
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

  Future<void> _openCreateAccount(BuildContext context, HrDirectoryBloc bloc) async {
    final input = await showHrCreateAccountSheet(context);
    if (input != null && context.mounted) {
      bloc.add(HrAccountCreated(input));
    }
  }

  Future<void> _openEditAccount(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final input = await showHrEditAccountSheet(context, account: acc);
    if (input != null && context.mounted) {
      bloc.add(HrAccountUpdated(account: acc, input: input, currentUserId: widget.currentUserId));
    }
  }

  Future<void> _openChangeRole(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final result = await showHrChangeAccountRoleSheet(context, account: acc);
    if (result != null && context.mounted) {
      bloc.add(
        HrAccountRoleChanged(
          account: acc,
          role: result.role,
          position: result.position,
          releaseClassroomAssignments: result.releaseClassrooms,
          currentUserId: widget.currentUserId,
        ),
      );
    }
  }

  Future<void> _confirmDeactivate(BuildContext context, HrDirectoryBloc bloc, InternalAccount acc) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.hrOpsAccDeactivateTitle,
      message: l10n.hrOpsAccDeactivateMsg(acc.username, acc.fullName),
      confirmLabel: l10n.hrOpsDeactivate,
      destructive: true,
    );
    if (confirmed && context.mounted) {
      bloc.add(HrAccountDeactivated(account: acc, currentUserId: widget.currentUserId));
    }
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.revealed,
    required this.currentUserId,
    required this.onEdit,
    required this.onChangeRole,
    required this.onDeactivate,
  });

  final InternalAccount account;
  final bool revealed;
  final String? currentUserId;
  final VoidCallback onEdit;
  final VoidCallback onChangeRole;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.accountStatus(account.status);
    final restriction = HrHierarchyGuard.accountRestrictionReason(
      targetId: account.id,
      targetRole: account.role,
      targetPosition: account.position,
      currentUserId: currentUserId,
    );
    final posLabel = account.position.isNotEmpty
        ? PreschoolEnums.positionLabel(account.position)
        : HrHierarchyGuard.roleLabel(account.role);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(account.fullName, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '@${account.username} · $posLabel'
              '${account.employeeCode.isNotEmpty ? ' · ${account.employeeCode}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.hrOpsAccContactLine(
              PrivacyMask.phone(account.phone, revealed: revealed),
              PrivacyMask.email(account.email, revealed: revealed),
            ),
            style: theme.textTheme.bodySmall,
          ),
          if (restriction != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(restriction, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              OutlinedButton.icon(
                onPressed: restriction == null ? onEdit : null,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(l10n.hrOpsUpdate),
              ),
              OutlinedButton.icon(
                onPressed: restriction == null ? onChangeRole : null,
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: Text(l10n.hrOpsChangeRole),
              ),
              TextButton.icon(
                onPressed: (restriction == null && account.status != 'inactive') ? onDeactivate : null,
                icon: const Icon(Icons.block_rounded, size: 16),
                label: Text(l10n.hrOpsDeactivate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
