import 'package:flutter/material.dart';

import '../assets/app_assets.dart';
import '../assets/app_svg.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../errors/failure.dart';
import '../localization/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'lucian_state_motion.dart';
import 'safe_diagnostics_sheet.dart';

export 'app_feedback_states.dart';

/// Trạng thái rỗng có thông điệp, minh họa SVG tùy chọn và hành động chính.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.illustrationAsset,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final String? illustrationAsset;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final showMascot = context.showMascots;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showMascot)
              LucianEmptyFloatMotion(
                child: AppStateIllustration(
                  asset: illustrationAsset ?? AppAssets.illustrationEmptyChat,
                  fallbackIcon: icon,
                ),
              )
            else
              _CleanStateIconPod(
                icon: icon,
                foreground: scheme.primary,
                background: scheme.primaryContainer.withValues(alpha: isDark ? 0.34 : 0.68),
                borderColor: scheme.primary.withValues(alpha: 0.28),
              ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: AppSpacing.md), action!],
          ],
        ),
      ),
    );
  }
}

/// Trạng thái lỗi từ [Failure], phân biệt quyền/module/mạng — không bao giờ
/// hiển thị như "không có dữ liệu".
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.failure,
    this.onRetry,
    this.compact = false,
    this.showDiagnostics = false,
    this.routePattern,
  });

  final Failure failure;
  final VoidCallback? onRetry;
  final bool compact;
  final bool showDiagnostics;
  final String? routePattern;

  IconData get _icon => switch (failure) {
    NetworkFailure() || TimeoutFailure() => Icons.wifi_off_rounded,
    ForbiddenFailure() || UnauthorizedFailure() => Icons.lock_outline,
    VersionIncompatibleFailure() => Icons.system_update_outlined,
    ModuleUnavailableFailure() || MaintenanceFailure() => Icons.construction_outlined,
    NotFoundFailure() => Icons.search_off_rounded,
    _ => Icons.error_outline,
  };

  bool get _retryable => switch (failure) {
    ForbiddenFailure() || NotFoundFailure() || ModuleUnavailableFailure() || VersionIncompatibleFailure() => false,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final message = failureMessage(l10n, failure);
    final retry = (onRetry != null && _retryable)
        ? AppButton(
            label: l10n.commonRetry,
            icon: Icons.refresh,
            onPressed: onRetry,
            variant: AppButtonVariant.tonal,
            expand: false,
          )
        : null;
    if (compact) {
      return Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Icon(_icon, color: theme.colorScheme.error),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
            if (retry != null) TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
          ],
        ),
      );
    }
    final isOffline = failure is NetworkFailure || failure is TimeoutFailure;
    final isNotFound = failure is NotFoundFailure;
    final isAuthBlocked = failure is ForbiddenFailure || failure is UnauthorizedFailure;
    final showMascot = context.showMascots;
    final semantic = context.semantic;
    final errorIllustration = isOffline
        ? AppAssets.illustrationOffline
        : isNotFound
        ? HoaNangKitAssets.stateNoResults
        : AppAssets.illustrationError;
    return Semantics(
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isAuthBlocked)
                LucianErrorPlugMotion(child: Icon(_icon, size: 40, color: theme.colorScheme.error))
              else if (!showMascot)
                LucianErrorPlugMotion(
                  child: _CleanStateIconPod(
                    icon: _icon,
                    foreground: semantic.danger,
                    background: semantic.dangerContainer,
                    borderColor: semantic.danger.withValues(alpha: 0.34),
                  ),
                )
              else
                LucianErrorPlugMotion(
                  child: AppStateIllustration(asset: errorIllustration, fallbackIcon: _icon),
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
              if (retry != null) ...[const SizedBox(height: AppSpacing.md), retry],
              if (showDiagnostics || failure.requestId != null) ...[
                const SizedBox(height: AppSpacing.xs),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                  child: TextButton.icon(
                    key: const ValueKey<String>('errorState.openDiagnostics'),
                    onPressed: () => showSafeDiagnosticsSheet(context, failure: failure, rawRoute: routePattern),
                    icon: const Icon(Icons.fact_check_outlined, size: AppSizes.iconSm),
                    label: Text(l10n.diagnosticsButtonLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Thông báo lỗi nội tuyến chuẩn Micro Standard (`14/20` semantic + biểu tượng lỗi + `liveRegion`):
/// luôn kết hợp icon và chữ (không dùng màu làm tín hiệu duy nhất — WCAG 2.2 / MIC-007).
class AppInlineErrorText extends StatelessWidget {
  const AppInlineErrorText({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: ExcludeSemantics(
              child: Icon(Icons.error_outline_rounded, size: AppSizes.iconSm, color: errorColor),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: errorColor, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _CleanStateIconPod extends StatelessWidget {
  const _CleanStateIconPod({
    required this.icon,
    required this.foreground,
    required this.background,
    required this.borderColor,
  });

  final IconData icon;
  final Color foreground;
  final Color background;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Icon(icon, size: 28, color: foreground),
      ),
    );
  }
}
