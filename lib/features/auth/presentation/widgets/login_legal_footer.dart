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
    final supportUrl = _resolveConfig()?.supportUrl?.trim();
    if (supportUrl == null || supportUrl.isEmpty) {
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
        actions: [TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l.commonClose))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final linkStyle = TextButton.styleFrom(
      minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs),
      foregroundColor: theme.colorScheme.onSurfaceVariant,
      textStyle: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xxs,
      runSpacing: AppSpacing.xxs,
      children: [
        TextButton(
          style: linkStyle,
          onPressed: () => context.push(AppPaths.privacy),
          child: Text(l10n.settingsPrivacy),
        ),
        TextButton(style: linkStyle, onPressed: () => context.push(AppPaths.terms), child: Text(l10n.settingsTerms)),
        TextButton(style: linkStyle, onPressed: () => _showSupportDialog(context), child: Text(l10n.authSupportShort)),
      ],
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
