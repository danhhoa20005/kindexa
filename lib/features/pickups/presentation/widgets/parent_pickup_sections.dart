import 'package:flutter/material.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../students/domain/entities/student.dart';
import '../bloc/parent_pickup_bloc.dart';
import 'pickup_record_card.dart';

/// Nội dung màn Đón trẻ của phụ huynh theo đúng thứ tự ưu tiên nghiệp vụ (P-07):
/// (1) Lịch đón & bàn giao hôm nay -> (2) CTA đăng ký người đón hộ ->
/// (3) Lịch sử bàn giao gần đây -> (4) Người được phép đón (theo module).
class ParentPickupSections extends StatelessWidget {
  const ParentPickupSections({
    super.key,
    required this.state,
    required this.onRequestChangePickers,
    required this.onDateChanged,
    required this.onPickDate,
    required this.onCancelPickup,
    required this.onRetry,
    this.onSchedulePickup,
    this.onQuickAddPicker,
  });

  final ParentPickupState state;
  final VoidCallback onRequestChangePickers;
  final ValueChanged<String?> onDateChanged;
  final VoidCallback onPickDate;
  final ValueChanged<String> onCancelPickup;
  final VoidCallback onRetry;
  final VoidCallback? onSchedulePickup;
  final VoidCallback? onQuickAddPicker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final todayKey = state.todayKey.isNotEmpty ? state.todayKey : SchoolTime.todayKey();
    final todayDate = SchoolTime.parseDateKey(todayKey) ?? SchoolTime.now();
    final tomorrowKey = SchoolTime.dateKey(DateTime(todayDate.year, todayDate.month, todayDate.day + 1));
    final canProfileRequest = isAnyTenantModuleEnabled(context, TenantModules.profileRequestsAnyOf);

    // Mục 1: ưu tiên cả lịch sắp tới VÀ bàn giao đã hoàn tất trong ngày hôm nay (Chờ đón ở trên -> Đã đón Xanh ở dưới).
    final todayAndUpcoming = [
      for (final r in state.records)
        if ((todayKey.isNotEmpty && r.pickupDate == todayKey && !r.isCancelled) ||
            (r.isScheduled && (todayKey.isEmpty || r.pickupDate.compareTo(todayKey) >= 0)))
          r,
    ]..sort((a, b) => (a.isConfirmed ? 1 : 0).compareTo(b.isConfirmed ? 1 : 0));
    final todayShownIds = {for (final r in todayAndUpcoming) r.id};
    final history = [
      for (final r in state.historyRecords)
        if (!todayShownIds.contains(r.id)) r,
    ];

    final customDate = state.selectedDate != null && state.selectedDate != todayKey && state.selectedDate != tomorrowKey
        ? SchoolTime.parseDateKey(state.selectedDate)
        : null;

    final hasUnknownCancel = state.hasUnknownCancel || state.hasUnknownPickerSave;
    final cancelLocked = state.isCancelLocked;
    final activePickers = state.authorizedPickers.where((p) => p.isActive).toList(growable: false);
    final showDateFilters =
        state.records.isNotEmpty ||
        state.historyRecords.isNotEmpty ||
        state.selectedDate != null ||
        state.recordsFailure != null;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        if (hasUnknownCancel) ...[
          AppUnknownWriteState(
            title: l10n.acctUnknownWriteTitle,
            message: l10n.acctUnknownWriteFallback,
            reconcileLabel: l10n.attendanceReloadStatus,
            onReconcile: onRetry,
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (showDateFilters)
          Wrap(
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xxs,
            children: [
              AppFilterChip(
                compact: true,
                label: l10n.pickupsSectionUpcoming,
                selected: state.selectedDate == null,
                onSelected: cancelLocked ? null : (_) => onDateChanged(null),
              ),
              AppFilterChip(
                compact: true,
                label: l10n.commonToday,
                selected: state.selectedDate == todayKey,
                onSelected: cancelLocked ? null : (_) => onDateChanged(todayKey),
              ),
              AppFilterChip(
                compact: true,
                label: l10n.pickupsTomorrow,
                selected: state.selectedDate == tomorrowKey,
                onSelected: cancelLocked ? null : (_) => onDateChanged(tomorrowKey),
              ),
              AppFilterChip(
                compact: true,
                label: customDate == null ? l10n.pickupsPickDate : Formatters.date(customDate),
                selected: customDate != null,
                onSelected: cancelLocked ? null : (_) => onPickDate(),
              ),
            ],
          ),
        if (state.recordsFailure != null) ...[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            color: context.semantic.dangerContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pickupsRecordsLoadError, style: theme.textTheme.labelLarge),
                const SizedBox(height: AppSpacing.xxs),
                AppErrorState(failure: state.recordsFailure!, compact: true, onRetry: onRetry),
              ],
            ),
          ),
        ],
        // (1) Lịch đón & bàn giao hôm nay
        AppSectionHeader(title: l10n.ptUpPickupSectionToday),
        if (todayAndUpcoming.isEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.pickupsUpcomingEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (onSchedulePickup != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppButton(
                    label: l10n.pickupsRegisterAction,
                    icon: Icons.person_add_alt_1_rounded,
                    variant: AppButtonVariant.tonal,
                    onPressed: onSchedulePickup,
                  ),
                ],
              ],
            ),
          )
        else ...[
          for (final rec in todayAndUpcoming) ...[
            PickupRecordCard(
              record: rec,
              cancelling: state.isCancelling && state.cancellingId == rec.id,
              cancelEnabled: !cancelLocked,
              onCancel: () => onCancelPickup(rec.id),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          // (2) CTA đăng ký người đón hộ gọn 1 nút khi hôm nay đã có bản ghi
          if (onSchedulePickup != null) ...[
            AppButton(
              label: l10n.pickupsRegisterAction,
              icon: Icons.person_add_alt_1_rounded,
              variant: AppButtonVariant.tonal,
              onPressed: onSchedulePickup,
            ),
          ],
        ],
        // (3) Lịch sử bàn giao nhiều ngày gần đây (chỉ hiển thị khi đã có lịch sử thực tế để tránh hộp rỗng làm ngợp người mới)
        if (history.isNotEmpty) ...[
          AppSectionHeader(title: l10n.ptUpPickupSectionHistory),
          for (final rec in history) ...[PickupRecordCard(record: rec), const SizedBox(height: AppSpacing.xs)],
        ],
        // (4) Danh sách người được phép đón (đã xác minh)
        AppSectionHeader(title: l10n.pickupsAuthorizedTitle),
        _AuthorizedPickersCard(
          pickers: activePickers,
          failure: state.pickersFailure,
          savingPicker: state.isSavingPicker,
          locked: cancelLocked,
          onRetry: onRetry,
          onQuickAdd: onQuickAddPicker,
          onRequestChange: canProfileRequest ? onRequestChangePickers : null,
        ),
      ],
    );
  }
}

class _AuthorizedPickersCard extends StatelessWidget {
  const _AuthorizedPickersCard({
    required this.pickers,
    required this.failure,
    required this.onRetry,
    this.savingPicker = false,
    this.locked = false,
    this.onQuickAdd,
    this.onRequestChange,
  });

  final List<AuthorizedPicker> pickers;
  final Failure? failure;
  final VoidCallback onRetry;
  final bool savingPicker;
  final bool locked;
  final VoidCallback? onQuickAdd;
  final VoidCallback? onRequestChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    return AppCard(
      padding: EdgeInsets.zero,
      child: AppPatternOverlay(
        patternAsset: HoaNangKitAssets.patternCloud,
        opacity: 0.14,
        scale: 3.6,
        child: Padding(
          padding: AppSpacing.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (failure != null)
                AppErrorState(failure: failure!, compact: true, onRetry: onRetry)
              else if (pickers.isEmpty)
                Text(
                  l10n.pickupsAuthorizedEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                )
              else
                for (var i = 0; i < pickers.length; i++) ...[
                  if (i > 0) const Divider(height: AppSpacing.md),
                  _AuthorizedPickerRow(picker: pickers[i], locale: locale),
                ],
              if (onQuickAdd != null || onRequestChange != null) ...[
                const Divider(height: AppSpacing.lg),
                if (onQuickAdd != null) ...[
                  AppButton(
                    label: l10n.ptUpQuickAddPickerBtn,
                    icon: Icons.person_add_alt_1_rounded,
                    loading: savingPicker,
                    onPressed: locked ? null : onQuickAdd,
                  ),
                  if (onRequestChange != null) const SizedBox(height: AppSpacing.xs),
                ],
                if (onRequestChange != null)
                  AppButton(
                    label: l10n.pickupsRequestChangePickers,
                    icon: Icons.edit_note_rounded,
                    variant: AppButtonVariant.outlined,
                    onPressed: locked ? null : onRequestChange,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AuthorizedPickerRow extends StatelessWidget {
  const _AuthorizedPickerRow({required this.picker, required this.locale});

  final AuthorizedPicker picker;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final relation = PreschoolEnums.pickerRelationLabel(formatPickerRelationLabel(picker.relationship, 'vi'), locale);
    final vehicleParts = [
      if (picker.vehicleType.trim().isNotEmpty) formatPickerVehicleLabel(picker.vehicleType, locale),
      if (picker.vehiclePlate.trim().isNotEmpty) picker.vehiclePlate.trim(),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppAvatar(name: picker.fullName, photoUrl: picker.photoUrl, size: AppSizes.avatarSm),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(picker.fullName, style: theme.textTheme.titleSmall),
                  AppStatusChip(
                    label: l10n.rdPickupSchoolVerified,
                    tone: StatusTone.success,
                    icon: Icons.verified_outlined,
                    dense: true,
                  ),
                  if (picker.hasIdentityCard)
                    AppStatusChip(
                      label: l10n.ptUpIdCardOnFileBadge,
                      tone: StatusTone.info,
                      icon: Icons.badge_outlined,
                      dense: true,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                [if (relation.isNotEmpty) relation, if (picker.phone.isNotEmpty) picker.phone].join(' · '),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (vehicleParts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.pickupsVehicleInfo(vehicleParts.join(' - ')),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
