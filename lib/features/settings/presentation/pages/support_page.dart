import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/safe_diagnostics_sheet.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../widgets/legal_support_sections.dart';

/// Trang Trung tâm hỗ trợ chuẩn yêu cầu nhà phát hành App Store & Google Play.
///
/// Truy cập được cả TRƯỚC đăng nhập (`/support`) và SAU đăng nhập (`/<role>/support`),
/// cung cấp hướng dẫn tài khoản, an toàn đón trả, báo cáo nội dung UGC, quyền dữ liệu
/// và công cụ chẩn đoán kỹ thuật không chứa PII.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key, this.configOverride, this.linkLauncher = const ExternalLinkLauncher()});

  final AppConfig? configOverride;
  final ExternalLinkLauncher linkLauncher;

  AppConfig? _resolveConfig() {
    if (configOverride != null) return configOverride;
    return sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
  }

  AuthSession? _maybeSession(BuildContext context) {
    try {
      return context.select<AuthBloc, AuthSession?>((b) => b.state.session);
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
    final session = _maybeSession(context);
    final tenant = session?.tenant;
    final role = session?.user.role;
    final hasValidRole = role != null && role != UserRole.unsupported;

    final sections = [
      (Icons.manage_accounts_outlined, act.learning, l10n.settingsSupportAccountTitle, l10n.settingsSupportAccountBody),
      (
        Icons.verified_user_outlined,
        act.attendance,
        l10n.settingsSupportSafetyPickupTitle,
        l10n.settingsSupportSafetyPickupBody,
      ),
      (Icons.shield_outlined, act.emotion, l10n.settingsSupportUgcTitle, l10n.settingsSupportUgcBody),
      (Icons.fact_check_outlined, act.care, l10n.settingsSupportDataRightsTitle, l10n.settingsSupportDataRightsBody),
    ];

    final configuredLinks = <(String, String)>[
      if (config?.supportUrl != null) (l10n.settingsLinkSupport, config!.supportUrl!),
      if (config?.accountDeletionUrl != null) (l10n.settingsLinkAccountDeletion, config!.accountDeletionUrl!),
      if (config?.privacyPolicyUrl != null) (l10n.settingsLinkPrivacyPolicy, config!.privacyPolicyUrl!),
      if (config?.termsUrl != null) (l10n.settingsLinkTerms, config!.termsUrl!),
    ];

    final privacyTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.privacy) : AppPaths.privacy;
    final termsTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.terms) : AppPaths.terms;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSupportPageTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LegalComplianceBadge(label: l10n.settingsPrivacySummaryBadge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.settingsSupportIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.apartment_rounded, color: theme.colorScheme.primary, size: 22),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              tenant != null
                                  ? l10n.settingsSupportSchool(tenant.name, tenant.code)
                                  : l10n.settingsSupport,
                              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        tenant != null ? l10n.settingsSupportMessage : l10n.settingsSupportPublicSchoolNotice,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final section in sections) ...[
                  LegalSectionCard(icon: section.$1, tone: section.$2, title: section.$3, body: section.$4),
                  const SizedBox(height: AppSpacing.sm),
                ],
                AppButton(
                  key: const ValueKey<String>('support.openDiagnostics'),
                  label: l10n.diagnosticsButtonLabel,
                  icon: Icons.fact_check_outlined,
                  variant: AppButtonVariant.tonal,
                  onPressed: () => showSafeDiagnosticsSheet(
                    context,
                    rawRoute: hasValidRole ? AppPaths.forRole(role, AppPaths.support) : AppPaths.support,
                    channelOverride: config?.channel.name ?? 'store',
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                LegalCrossLinksCard(
                  items: [
                    (icon: Icons.privacy_tip_outlined, label: l10n.settingsPrivacy, path: privacyTarget),
                    (icon: Icons.gavel_outlined, label: l10n.settingsTerms, path: termsTarget),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                OfficialLegalLinksCard(
                  keyPrefix: 'support',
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
