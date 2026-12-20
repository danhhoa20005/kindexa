import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/lucian_copy_button.dart';

/// Chân trang pháp lý & hỗ trợ hiển thị trước đăng nhập trên `LoginPage` (HN-007 / HN-008).
///
/// Cho phép truy cập trực tiếp Quyền riêng tư (`/privacy`), Điều khoản (`/terms`) và Hỗ trợ
/// trước khi nhập tài khoản để đáp ứng tiêu chuẩn App Store / Play Store.
class LoginLegalFooter extends StatelessWidget {
  const LoginLegalFooter({super.key, this.configOverride, this.linkLauncher = const ExternalLinkLauncher()});

  /// Tùy chọn truyền [AppConfig] trong kiểm thử widget mà không phụ thuộc GetIt.
  final AppConfig? configOverride;

  final ExternalLinkLauncher linkLauncher;

  AppConfig? _resolveConfig() {
    if (configOverride != null) return configOverride;
    return sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
  }

  Future<void> _showSupportDialog(BuildContext context) {
    final l = context.l10n;
    final router = GoRouter.maybeOf(context);
    final supportUrl = _resolveConfig()?.supportUrl?.trim();
    if (supportUrl == null || supportUrl.isEmpty) {
      if (router != null) {
        return showDialog<void>(
          context: context,
          builder: (dialogCtx) => AlertDialog(
            scrollable: true,
            icon: Icon(Icons.support_agent_rounded, color: Theme.of(dialogCtx).colorScheme.primary),
            title: Text(l.settingsSupport),
            content: Text(l.settingsSupportMessage, style: Theme.of(dialogCtx).textTheme.bodyMedium),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  router.push(AppPaths.support);
                },
                child: Text(l.settingsOpenSupportCenter),
              ),
              TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l.commonClose)),
            ],
          ),
        );
      }
      return showLucianDialog<void>(
        context: context,
        builder: (_) => LucianConfirmDialog(
          title: l.settingsSupport,
          message: l.settingsSupportMessage,
          confirmLabel: l.commonClose,
          showCancel: false,
          icon: Icons.support_agent_rounded,
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        scrollable: true,
        icon: Icon(Icons.support_agent_rounded, color: Theme.of(dialogCtx).colorScheme.primary),
        title: Text(l.settingsSupport),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.settingsSupportMessage, style: Theme.of(dialogCtx).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            _SupportUrlRow(url: supportUrl, linkLauncher: linkLauncher),
          ],
        ),
        actions: [
          if (router != null)
            TextButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                router.push(AppPaths.support);
              },
              child: Text(l.settingsOpenSupportCenter),
            ),
          TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l.commonClose)),
        ],
      ),
    );
  }

  static double _measureWidth(
    String text, {
    required TextStyle? style,
    required TextScaler scaler,
    required TextDirection direction,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final textStyle = theme.textTheme.bodySmall?.copyWith(color: muted, fontWeight: FontWeight.w700);
    const hPad = AppSpacing.xxs + 2;
    final linkStyle = TextButton.styleFrom(
      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
      padding: const EdgeInsets.symmetric(horizontal: hPad),
      foregroundColor: muted,
      textStyle: textStyle,
    );
    final dot = ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Text('·', style: textStyle?.copyWith(color: muted.withValues(alpha: 0.55))),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final scaler = MediaQuery.textScalerOf(context);
        final dir = Directionality.of(context);
        double btnWidth(String label) {
          final w = _measureWidth(label, style: textStyle, scaler: scaler, direction: dir) + hPad * 2 + 2;
          return w < AppSizes.minTouch ? AppSizes.minTouch : w;
        }

        final dotWidth = _measureWidth('·', style: textStyle, scaler: scaler, direction: dir) + 6;
        final totalSingleLine =
            btnWidth(l10n.settingsPrivacy) +
            btnWidth(l10n.settingsTerms) +
            btnWidth(l10n.authSupportShort) +
            dotWidth * 2;
        final stacked = scaler.scale(1) >= 1.35 || totalSingleLine > constraints.maxWidth;
        if (stacked) {
          return Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              TextButton(
                style: linkStyle,
                onPressed: () => context.push(AppPaths.privacy),
                child: Text(l10n.settingsPrivacy),
              ),
              TextButton(
                style: linkStyle,
                onPressed: () => context.push(AppPaths.terms),
                child: Text(l10n.settingsTerms),
              ),
              TextButton(
                style: linkStyle,
                onPressed: () => _showSupportDialog(context),
                child: Text(l10n.authSupportShort),
              ),
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              style: linkStyle,
              onPressed: () => context.push(AppPaths.privacy),
              child: Text(l10n.settingsPrivacy),
            ),
            dot,
            TextButton(
              style: linkStyle,
              onPressed: () => context.push(AppPaths.terms),
              child: Text(l10n.settingsTerms),
            ),
            dot,
            TextButton(
              style: linkStyle,
              onPressed: () => _showSupportDialog(context),
              child: Text(l10n.authSupportShort),
            ),
          ],
        );
      },
    );
  }
}

class _SupportUrlRow extends StatelessWidget {
  const _SupportUrlRow({required this.url, required this.linkLauncher});

  final String url;
  final ExternalLinkLauncher linkLauncher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppRadius.input,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: SelectableText(
              url,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            key: const ValueKey<String>('login.openSupportLink'),
            tooltip: context.l10n.settingsOpenExternalLink,
            constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
            onPressed: () async {
              final opened = await linkLauncher.open(url);
              if (!opened && context.mounted) {
                ScaffoldMessenger.maybeOf(context)
                  ?..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(context.l10n.settingsExternalLinkOpenFailed)));
              }
            },
            icon: const Icon(Icons.open_in_new_rounded),
          ),
          LucianCopyButton(text: url),
        ],
      ),
    );
  }
}
