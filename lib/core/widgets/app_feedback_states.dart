import 'package:flutter/material.dart';

import '../assets/app_kit_image.dart';
import '../assets/hoa_nang_kit_assets.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';
import 'app_status_chip.dart';

/// Biểu ngữ thông báo ngữ nghĩa không tự biến mất (`HNNoticeBanner` — Manifesto §8).
///
/// NOTE: Luôn kết hợp icon + nhãn chữ + màu đạt chuẩn WCAG AA; dùng `liveRegion`
/// cho cảnh báo/nguy hiểm để TalkBack/VoiceOver đọc ngay khi xuất hiện.
class AppNoticeBanner extends StatelessWidget {
  const AppNoticeBanner({
    super.key,
    required this.message,
    required this.tone,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final String message;
  final StatusTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppStatusChip.toneColors(context, tone);
    final resolvedIcon = icon ?? AppStatusChip.defaultIcon(tone);
    final theme = Theme.of(context);
    final isAlert = tone == StatusTone.danger || tone == StatusTone.warning;

    final isDark = theme.brightness == Brightness.dark;
    final accentBorder = switch (tone) {
      StatusTone.success || StatusTone.primary => AppPalette.featherGreen,
      StatusTone.warning => AppPalette.beeGold,
      StatusTone.danger => AppPalette.cardinalRed,
      StatusTone.info => AppPalette.macawBlue,
      StatusTone.neutral => context.tactile.outlineSubtle,
    };

    return Semantics(
      liveRegion: isAlert,
      container: true,
      child: Container(
        width: double.infinity,
        // NOTE: Giữ trung điểm token (AppSpacing.sm + AppSpacing.md) / 2 (14dp) để không dùng số ma thuật +2
        // đồng thời bảo toàn 0.00% pixel diff cho ảnh golden macOS & Linux CI (components_teacher & dark gallery).
        padding: const EdgeInsets.all((AppSpacing.sm + AppSpacing.md) / 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.card,
          border: Border.all(
            color: accentBorder.withValues(alpha: isDark ? 0.72 : 0.88),
            width: AppSizes.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: accentBorder.withValues(alpha: isDark ? 0.38 : 0.55),
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(resolvedIcon, size: 20, color: fg),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null && title!.trim().isNotEmpty) ...[
                    Text(
                      title!,
                      style: theme.textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: fg,
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                        minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                      ),
                      onPressed: onAction,
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Trạng thái không tìm thấy theo bộ lọc (E02 Filter empty — Manifesto §11).
///
/// NOTE: Tách biệt rõ với "chưa có dữ liệu toàn bộ" để tránh gây hiểu nhầm dữ liệu bị mất.
class AppFilterEmptyState extends StatelessWidget {
  const AppFilterEmptyState({
    super.key,
    required this.title,
    this.message,
    required this.clearLabel,
    required this.onClearFilter,
  });

  final String title;
  final String? message;
  final String clearLabel;
  final VoidCallback onClearFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (context.showMascots)
              const AppKitImage(
                asset: HoaNangKitAssets.stateNoResults,
                size: 112,
                fallbackIcon: Icons.filter_alt_off_outlined,
              )
            else
              ExcludeSemantics(
                child: Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: context.tactile.outlineSubtle, width: 1.5),
                  ),
                  child: Icon(Icons.filter_alt_off_rounded, size: 28, color: theme.colorScheme.onSurfaceVariant),
                ),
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
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: clearLabel,
              icon: Icons.restart_alt_rounded,
              onPressed: onClearFilter,
              variant: AppButtonVariant.outlined,
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// Trạng thái xung đột phiên bản dữ liệu (E06 Conflict — Manifesto §11).
/// Không bao giờ tự ghi đè mù quáng; yêu cầu tải lại để đối chiếu.
class AppConflictState extends StatelessWidget {
  const AppConflictState({
    super.key,
    required this.title,
    required this.message,
    required this.reloadLabel,
    required this.onReload,
  });

  final String title;
  final String message;
  final String reloadLabel;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AppNoticeBanner(
          tone: StatusTone.warning,
          icon: Icons.sync_problem_rounded,
          title: title,
          message: message,
          actionLabel: reloadLabel,
          onAction: onReload,
        ),
      ),
    );
  }
}

/// Trạng thái chưa rõ kết quả thao tác ghi sau timeout (E07 Unknown write — Manifesto §11).
///
/// SECURITY: Hướng dẫn người dùng đối soát lại trạng thái từ server, không tự gửi lại mù
/// gây tạo bản ghi trùng lặp cho bàn giao trẻ / điểm danh / đơn nghỉ.
class AppUnknownWriteState extends StatelessWidget {
  const AppUnknownWriteState({
    super.key,
    required this.title,
    required this.message,
    required this.reconcileLabel,
    required this.onReconcile,
  });

  final String title;
  final String message;
  final String reconcileLabel;
  final VoidCallback onReconcile;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AppNoticeBanner(
          tone: StatusTone.warning,
          icon: Icons.help_outline_rounded,
          title: title,
          message: message,
          actionLabel: reconcileLabel,
          onAction: onReconcile,
        ),
      ),
    );
  }
}

/// Trạng thái xác nhận thành công điềm tĩnh sau khi server xác nhận thật (E08 — Manifesto §11 & §12).
/// Không dùng hiệu ứng ăn mừng/confetti trên các tác vụ an toàn.
class AppSuccessState extends StatelessWidget {
  const AppSuccessState({super.key, required this.title, this.detail, this.timestamp, this.actionLabel, this.onAction});

  final String title;
  final String? detail;
  final String? timestamp;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return Semantics(
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (context.showMascots)
                const AppKitImage(
                  asset: HoaNangKitAssets.stateSuccess,
                  size: 112,
                  fallbackIcon: Icons.check_circle_outline_rounded,
                )
              else
                ExcludeSemantics(
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: semantic.successContainer,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: semantic.success.withValues(alpha: 0.35), width: 1.5),
                    ),
                    child: Icon(Icons.check_circle_rounded, size: 28, color: semantic.success),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
              if (detail != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  detail!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
              ],
              if (timestamp != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  timestamp!,
                  style: theme.textTheme.bodySmall?.copyWith(color: semantic.muted),
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: actionLabel!, onPressed: onAction, variant: AppButtonVariant.primary, expand: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
