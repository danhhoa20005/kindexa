import 'package:flutter/material.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_mascot.dart';
import '../../../../core/widgets/lucian_copy_button.dart';

/// Trang thông tin quyền riêng tư, quyền dữ liệu & xóa tài khoản trung thực (HN-007 / HN-008 / HN9-014).
///
/// Truy cập được cả TRƯỚC đăng nhập (`/privacy`) và SAU đăng nhập (`/<role>/privacy`).
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key, this.configOverride, this.linkLauncher = const ExternalLinkLauncher()});

  /// Tùy chọn truyền [AppConfig] trong kiểm thử widget mà không phụ thuộc GetIt.
  final AppConfig? configOverride;

  final ExternalLinkLauncher linkLauncher;

  AppConfig? _resolveConfig() {
    if (configOverride != null) return configOverride;
    return sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final config = _resolveConfig();

    final sections = [
      (Icons.lock_outline_rounded, act.care, l10n.settingsPrivacyStorageTitle, l10n.settingsPrivacyStorageBody),
      (Icons.no_sim_outlined, act.learning, l10n.settingsPrivacyNoCacheTitle, l10n.settingsPrivacyNoCacheBody),
      (Icons.verified_user_outlined, act.attendance, l10n.settingsPrivacyAccessTitle, l10n.settingsPrivacyAccessBody),
      (
        Icons.manage_accounts_outlined,
        act.emotion,
        l10n.settingsPrivacyDeletionTitle,
        l10n.settingsPrivacyDeletionBody,
      ),
      (
        Icons.phonelink_lock_outlined,
        act.attendance,
        l10n.settingsPrivacyLockOutcomeTitle,
        l10n.settingsPrivacyLockOutcomeBody,
      ),
      (
        Icons.delete_outline_rounded,
        act.care,
        l10n.settingsPrivacyEraseOutcomeTitle,
        l10n.settingsPrivacyEraseOutcomeBody,
      ),
      (Icons.support_agent_outlined, act.sleep, l10n.settingsPrivacyContactTitle, l10n.settingsPrivacyContactBody),
    ];

    final configuredLinks = <(String, String)>[
      if (config?.privacyPolicyUrl != null) (l10n.settingsLinkPrivacyPolicy, config!.privacyPolicyUrl!),
      if (config?.termsUrl != null) (l10n.settingsLinkTerms, config!.termsUrl!),
      if (config?.supportUrl != null) (l10n.settingsLinkSupport, config!.supportUrl!),
      if (config?.accountDeletionUrl != null) (l10n.settingsLinkAccountDeletion, config!.accountDeletionUrl!),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacy)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (context.showMascots)
                  const Center(child: HnMascot(pose: HnMascotPose.privacy, size: 104))
                else
                  Center(
                    child: ExcludeSemantics(
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(Icons.verified_user_outlined, size: 28, color: theme.colorScheme.primary),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.settingsPrivacyIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final section in sections) ...[
                  _LegalInfoCard(icon: section.$1, tone: section.$2, title: section.$3, body: section.$4),
                  const SizedBox(height: AppSpacing.sm),
                ],
                _OfficialLinksCard(
                  title: l10n.settingsOfficialLinksTitle,
                  emptyNotice: l10n.settingsOfficialLinksNotConfigured,
                  links: configuredLinks,
                  linkLauncher: linkLauncher,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegalInfoCard extends StatelessWidget {
  const _LegalInfoCard({required this.icon, required this.tone, required this.title, required this.body});

  final IconData icon;
  final ActivityTone tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.container,
              borderRadius: AppRadius.input,
              border: Border.all(color: tone.foreground.withValues(alpha: 0.24), width: 1.5),
            ),
            child: Icon(icon, color: tone.foreground, size: 22),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.xxs),
                Text(body, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OfficialLinksCard extends StatelessWidget {
  const _OfficialLinksCard({
    required this.title,
    required this.emptyNotice,
    required this.links,
    required this.linkLauncher,
  });

  final String title;
  final String emptyNotice;
  final List<(String, String)> links;
  final ExternalLinkLauncher linkLauncher;

  Future<void> _openLink(BuildContext context, String url) async {
    final opened = await linkLauncher.open(url);
    if (!opened && context.mounted) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.l10n.settingsExternalLinkOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = context.activityColors.learning;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tone.container,
                  borderRadius: AppRadius.input,
                  border: Border.all(color: tone.foreground.withValues(alpha: 0.24), width: 1.5),
                ),
                child: Icon(Icons.public_outlined, color: tone.foreground, size: 22),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (links.isEmpty)
            Text(emptyNotice, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant))
          else
            for (var i = 0; i < links.length; i++) ...[
              if (i > 0) const Divider(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(links[i].$1, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: AppSpacing.xxs),
                        SelectableText(
                          links[i].$2,
                          style: theme.textTheme.bodySmall?.copyWith(color: context.tactile.linkText),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    key: ValueKey<String>('privacy.openLink.$i'),
                    tooltip: context.l10n.settingsOpenExternalLink,
                    constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
                    onPressed: () => _openLink(context, links[i].$2),
                    icon: const Icon(Icons.open_in_new_rounded),
                  ),
                  LucianCopyButton(text: links[i].$2),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
