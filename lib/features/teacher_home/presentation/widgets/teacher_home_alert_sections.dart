import 'package:flutter/material.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/constants/preschool_enums.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/teacher_home_entities.dart';
import '../../teacher_home_routes.dart';
import 'teacher_home_sections.dart';

/// Cảnh báo dị ứng / lưu ý dinh dưỡng độc lập (dùng cho màn chi tiết dinh dưỡng / kiểm thử thành phần).
///
/// SAFETY: Luôn kiểm tra `slice.failure != null` TRƯỚC `data.count <= 0` để khi làm mới lỗi
/// không bao giờ hiển thị nhầm thẻ xanh `"Không có cảnh báo dị ứng trong lớp."`.
class DietaryAlertsSection extends StatelessWidget {
  const DietaryAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<DietaryAlertsOverview> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final semantic = context.semantic;
    final failure = slice.failure;
    final data = slice.data;

    if (failure != null) {
      final message = slice.hasData
          ? l10n.ptUpTeacherDietaryStaleWarning
          : l10n.teacherHomeDietaryLoadFailedWithError(failureMessage(l10n, failure));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            icon: Icons.warning_amber_rounded,
            title: l10n.teacherHomeDietaryAlertsTitle,
            message: message,
            action: Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: l10n.commonRetry,
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.tonal,
                expand: false,
                onPressed: onRetry,
              ),
            ),
          ),
          if (data != null && data.count > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            _buildAllergyDangerAlert(context, data),
          ],
        ],
      );
    }

    return TeacherSectionFrame<DietaryAlertsOverview>(
      slice: slice,
      onRetry: onRetry,
      builder: (context, loaded) {
        if (loaded.count <= 0) {
          return HnGroupedCard(
            children: [
              HnGroupedRow(
                icon: Icons.restaurant_outlined,
                imageAsset: HoaNangKitAssets.moduleMeal,
                tintContainer: semantic.successContainer,
                tintForeground: semantic.success,
                title: l10n.teacherHomeNoDietaryAlerts,
                subtitle: l10n.teacherHomeNoDietaryAlertsSubtitle,
                showChevron: true,
                onTap: () => pushFromTeacherHome(context, TeacherHomePaths.menu),
              ),
            ],
          );
        }
        return _buildAllergyDangerAlert(context, loaded);
      },
    );
  }

  Widget _buildAllergyDangerAlert(BuildContext context, DietaryAlertsOverview data) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final blockedLocalized = data.blockedAllergens.map((a) => PreschoolEnums.allergenLabel(a, locale)).toList();
    final allergensText = blockedLocalized.isEmpty
        ? l10n.teacherHomeDietaryCheckPortions
        : l10n.teacherHomeDietaryAvoid(blockedLocalized.join(', '));
    final detailsLines = [
      for (final student in data.alerts)
        '• ${student.hasHighDanger ? '${student.studentName} (${PreschoolEnums.allergySeverityLabel(student.maxSeverity, locale)})' : student.studentName}: ${[...student.allergens.map((a) => PreschoolEnums.allergenEntryLabel(a, locale)), if (student.medicalNote.isNotEmpty) student.medicalNote].join(', ')}',
    ];

    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.warning_amber_rounded,
      title: l10n.teacherHomeDietaryAlertsCount(data.count),
      message: allergensText,
      details: detailsLines.isEmpty ? null : detailsLines.join('\n'),
      detailsLabel: l10n.teacherHomeDietaryDetailsLabel,
      action: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
            minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
          ),
          onPressed: () => pushFromTeacherHome(context, TeacherHomePaths.menu),
          icon: const Icon(Icons.restaurant_menu_rounded, size: 16),
          label: Text(l10n.teacherHomeOpenMenu),
        ),
      ),
    );
  }
}

/// (e) Nhắc việc vận hành từ `/reports/dashboard` → `operationalAlerts` dùng [LucianInlineAlert] (#072).
class OperationalAlertsSection extends StatelessWidget {
  const OperationalAlertsSection({super.key, required this.slice, required this.onRetry});

  final SectionSlice<List<OperationalAlert>> slice;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TeacherSectionFrame<List<OperationalAlert>>(
      slice: slice,
      onRetry: onRetry,
      emptyMessage: l10n.teacherHomeNoTasks,
      builder: (context, alerts) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < alerts.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              _OperationalAlertBanner(alert: alerts[i]),
            ],
          ],
        );
      },
    );
  }
}

class _OperationalAlertBanner extends StatelessWidget {
  const _OperationalAlertBanner({required this.alert});

  final OperationalAlert alert;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tone, icon) = switch (alert.severity) {
      'critical' => (LucianAlertTone.danger, Icons.error_outline_rounded),
      'warning' => (LucianAlertTone.warning, Icons.warning_amber_rounded),
      _ => (LucianAlertTone.info, Icons.task_alt_rounded),
    };
    final destination = switch (alert.type) {
      'attendance' when isTenantModuleEnabled(context, TenantModules.attendance) => TeacherHomePaths.attendance,
      'leave_request' when isTenantModuleEnabled(context, TenantModules.attendance) => TeacherHomePaths.leaveRequests,
      'nutrition' when isTenantModuleEnabled(context, TenantModules.nutrition) => TeacherHomePaths.menu,
      _ => null,
    };

    final isLeaveCrossCheck = alert.type == 'leave_request';
    final effectiveMessage = isLeaveCrossCheck
        ? l10n.ptUpTeacherLeaveAlertCrossCheckMsg
        : (alert.message.isNotEmpty ? alert.message : l10n.teacherHomeOperationalFallbackBody);
    final actionLabel = isLeaveCrossCheck
        ? l10n.ptUpTeacherLeaveAlertCrossCheckBtn
        : l10n.teacherHomeOperationalOpenAction;

    return LucianInlineAlert(
      tone: isLeaveCrossCheck ? LucianAlertTone.info : tone,
      icon: isLeaveCrossCheck ? Icons.fact_check_outlined : icon,
      title: alert.title.isNotEmpty ? alert.title : l10n.teacherHomeOperationalFallbackTitle,
      message: effectiveMessage,
      action: destination == null
          ? null
          : Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                ),
                onPressed: () => pushFromTeacherHome(context, destination),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: Text(actionLabel),
              ),
            ),
    );
  }
}
