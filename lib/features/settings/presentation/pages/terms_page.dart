import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../widgets/legal_support_sections.dart';

/// Trang Điều khoản sử dụng, quy tắc an toàn trẻ em, kiểm duyệt UGC & miễn trừ y tế
/// chuẩn yêu cầu nhà phát hành App Store & Google Play (HN-007 / HN-008 / GPL-06).
///
/// Truy cập được cả TRƯỚC đăng nhập (`/terms`) và SAU đăng nhập (`/<role>/terms`).
class TermsPage extends StatelessWidget {
  const TermsPage({super.key, this.configOverride, this.linkLauncher = const ExternalLinkLauncher()});

  /// Tùy chọn truyền [AppConfig] trong kiểm thử widget mà không phụ thuộc GetIt.
  final AppConfig? configOverride;

  final ExternalLinkLauncher linkLauncher;

  AppConfig? _resolveConfig() {
    if (configOverride != null) return configOverride;
    return sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
  }

  UserRole? _maybeRole(BuildContext context) {
    try {
      return context.select<AuthBloc, UserRole?>((b) => b.state.role);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final act = context.activityColors;
    final config = _resolveConfig();
    final role = _maybeRole(context);
    final hasValidRole = role != null && role != UserRole.unsupported;

    final sections = [
      (Icons.badge_outlined, act.care, l10n.settingsTermsAccountsTitle, l10n.settingsTermsAccountsBody),
      (
        Icons.verified_user_outlined,
        act.attendance,
        l10n.settingsTermsPickupSafetyTitle,
        l10n.settingsTermsPickupSafetyBody,
      ),
      (Icons.forum_outlined, act.learning, l10n.settingsTermsMessagingTitle, l10n.settingsTermsMessagingBody),
      (Icons.receipt_long_outlined, act.meal, l10n.settingsTermsTuitionTitle, l10n.settingsTermsTuitionBody),
      (
        Icons.health_and_safety_outlined,
        act.emotion,
        l10n.settingsTermsHealthDisclaimerTitle,
        l10n.settingsTermsHealthDisclaimerBody,
      ),
      (Icons.gavel_outlined, act.learning, l10n.settingsTermsLiabilityTitle, l10n.settingsTermsLiabilityBody),
      (Icons.support_agent_outlined, act.sleep, l10n.settingsTermsSupportTitle, l10n.settingsTermsSupportBody),
    ];

    final configuredLinks = <(String, String)>[
      if (config?.termsUrl != null) (l10n.settingsLinkTerms, config!.termsUrl!),
      if (config?.supportUrl != null) (l10n.settingsLinkSupport, config!.supportUrl!),
      if (config?.privacyPolicyUrl != null) (l10n.settingsLinkPrivacyPolicy, config!.privacyPolicyUrl!),
      if (config?.accountDeletionUrl != null) (l10n.settingsLinkAccountDeletion, config!.accountDeletionUrl!),
    ];

    final privacyTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.privacy) : AppPaths.privacy;
    final supportTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.support) : AppPaths.support;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTerms)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LegalComplianceBadge(label: l10n.settingsPrivacySummaryBadge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.settingsTermsIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final section in sections) ...[
                  LegalSectionCard(icon: section.$1, tone: section.$2, title: section.$3, body: section.$4),
                  const SizedBox(height: AppSpacing.sm),
                ],
                LegalCrossLinksCard(
                  items: [
                    (icon: Icons.privacy_tip_outlined, label: l10n.settingsPrivacy, path: privacyTarget),
                    (icon: Icons.support_agent_outlined, label: l10n.settingsSupportPageTitle, path: supportTarget),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                OfficialLegalLinksCard(
                  keyPrefix: 'terms',
                  title: l10n.settingsOfficialLinksTitle,
                  emptyNotice: l10n.settingsOfficialLinksNotConfigured,
                  links: configuredLinks,
                  linkLauncher: linkLauncher,
                  hideWhenEmpty: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
