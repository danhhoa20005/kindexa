import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/status_presentation.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_pickup_detail_sheet.dart';

/// Thẻ lịch đón đăng ký trước trong **G02** — chạm để mở **G03** trước khi vào **G04**.
class GuardScheduledPickupCard extends StatelessWidget {
  const GuardScheduledPickupCard({
    super.key,
    required this.record,
    required this.busy,
    required this.onOpenDetail,
    this.readOnly = false,
  });

  final GuardPickupRecord record;
  final bool busy;
  final bool readOnly;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final pickerDisplay =
        '${record.picker.fullName}${record.picker.relationship.isEmpty ? '' : ' (${record.picker.relationship})'}';
    return AppCard(
      onTap: busy || readOnly ? null : onOpenDetail,
      semanticLabel: l10n.guardScheduledPickupSemantic(record.studentName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(record.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text(l10n.guardPickerPrefix(pickerDisplay), style: theme.textTheme.bodySmall),
            trailing: AppStatusChip(
              label: record.expectedPickupTime.isNotEmpty ? record.expectedPickupTime : l10n.guardAwaitingHandoverChip,
              tone: record.isOtp ? StatusTone.warning : StatusTone.info,
              dense: true,
            ),
          ),
          if (record.picker.vehiclePlate.isNotEmpty || record.picker.identityCardLast4.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              [
                if (record.picker.identityCardLast4.isNotEmpty)
                  l10n.guardIdLast4ColonPrefix(record.picker.identityCardLast4),
                if (record.picker.vehiclePlate.isNotEmpty) l10n.guardVehiclePlatePrefix(record.picker.vehiclePlate),
              ].join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.guardViewDetailVerifyBtn,
            icon: Icons.verified_user_outlined,
            loading: busy,
            onPressed: busy || readOnly ? null : onOpenDetail,
          ),
        ],
      ),
    );
  }
}

/// Thẻ học sinh trong danh sách lớp **G02** — chạm để mở **G03 Chi tiết đón trẻ** trước khi sang **G04**.
class GuardRosterStudentCard extends StatelessWidget {
  const GuardRosterStudentCard({
    super.key,
    required this.item,
    required this.busy,
    required this.bloc,
    this.readOnly = false,
  });

  final GuardPickupRosterItem item;
  final bool busy;
  final GuardGatePickupBloc bloc;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semantic;
    final isDark = theme.brightness == Brightness.dark;
    final hasArrived =
        item.departed || item.isPresentToday || item.attendanceStatus == 'present' || item.attendanceStatus == 'late';
    final statusChip = item.departed
        ? AppStatusChip(label: l10n.statusConfirmed, tone: StatusTone.success, dense: true)
        : item.hasScheduledPickup
        ? AppStatusChip(label: l10n.statusScheduled, tone: StatusTone.info, dense: true)
        : !hasArrived
        ? StatusPresentation.attendance(context, item.attendanceStatus).chip(dense: true)
        : AppStatusChip(label: l10n.guardStatusWaitingPickup, tone: StatusTone.success, dense: true);

    void openDetail() => showGuardPickupDetailSheet(context, bloc: bloc, item: item, busy: busy);

    return AppCard(
      color: hasArrived
          ? Color.lerp(
              scheme.surface,
              semantic.successContainer,
              item.departed ? (isDark ? 0.42 : 0.62) : (isDark ? 0.20 : 0.30),
            )
          : Color.lerp(scheme.surface, semantic.dangerContainer, isDark ? 0.30 : 0.44),
      borderColor: hasArrived ? semantic.success : semantic.danger,
      onTap: busy ? null : openDetail,
      semanticLabel: l10n.guardRosterStudentSemantic(item.fullName),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(item.fullName, style: theme.textTheme.titleSmall),
            subtitle: Text(
              item.studentCode.isEmpty ? item.className : '${item.studentCode} · ${item.className}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: statusChip,
          ),
          if (item.departed) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.guardDepartedShortLine(
                item.departedPickerName.isEmpty ? l10n.guardParentFallback : item.departedPickerName,
                item.departedAt == null ? '' : l10n.guardAtTimeSuffix(Formatters.time(item.departedAt)),
              ),
              style: theme.textTheme.bodySmall,
            ),
            if (item.canUndo) ...[
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.guardUndoHandoverBtn,
                icon: Icons.undo_rounded,
                variant: AppButtonVariant.outlined,
                loading: busy,
                onPressed: busy || readOnly
                    ? null
                    : () async {
                        final expectedDateKey = bloc.state.dateKey;
                        final reason = await showAppReasonDialog(
                          context,
                          title: l10n.guardUndoHandoverDialogTitle,
                          label: l10n.guardUndoHandoverReasonLabel,
                          message: l10n.guardUndoHandoverDialogMsg(item.fullName),
                          confirmLabel: l10n.commonUndo,
                          required: true,
                        );
                        if (reason != null && reason.trim().isNotEmpty && context.mounted) {
                          bloc.add(
                            GuardGateUndoHandoverSubmitted(
                              pickupId: item.confirmedPickupId!,
                              reason: reason,
                              expectedDateKey: expectedDateKey,
                            ),
                          );
                        }
                      },
              ),
            ],
          ] else ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: item.hasScheduledPickup ? l10n.guardViewDetailConfirmBtn : l10n.guardViewDetailHandoverBtn,
              icon: Icons.verified_user_outlined,
              variant: item.hasScheduledPickup ? AppButtonVariant.primary : AppButtonVariant.outlined,
              loading: busy,
              onPressed: busy || readOnly ? null : openDetail,
            ),
          ],
        ],
      ),
    );
  }
}
