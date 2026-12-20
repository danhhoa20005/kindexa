import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/hn_mascot.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../widgets/legal_support_sections.dart';

/// Trang thông tin quyền riêng tư, bảo vệ dữ liệu trẻ em, quyền dữ liệu & xóa tài khoản
/// chuẩn yêu cầu nhà phát hành Apple App Store & Google Play (HN-007 / HN-008 / HN9-014).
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
      (
        Icons.fact_check_outlined,
        act.learning,
        l10n.settingsPrivacyCategoriesTitle,
        l10n.settingsPrivacyCategoriesBody,
      ),
      (Icons.child_care_outlined, act.care, l10n.settingsPrivacyChildrenTitle, l10n.settingsPrivacyChildrenBody),
      (Icons.lock_outline_rounded, act.care, l10n.settingsPrivacyStorageTitle, l10n.settingsPrivacyStorageBody),
      (Icons.no_sim_outlined, act.learning, l10n.settingsPrivacyNoCacheTitle, l10n.settingsPrivacyNoCacheBody),
      (Icons.tune_rounded, act.attendance, l10n.settingsPrivacyPermissionsTitle, l10n.settingsPrivacyPermissionsBody),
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

    final termsTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.terms) : AppPaths.terms;
    final supportTarget = hasValidRole ? AppPaths.forRole(role, AppPaths.support) : AppPaths.support;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPrivacy)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.md, gutter, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (context.showMascots)
                  const Center(child: HnMascot(pose: HnMascotPose.privacy, size: 104))
                else
                  Center(
                    child: ExcludeSemantics(
                      child: Container(
                        width: AppSizes.fabMinSize,
                        height: AppSizes.fabMinSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: AppRadius.dialog,
                        ),
                        child: Icon(Icons.verified_user_outlined, size: 28, color: theme.colorScheme.primary),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                LegalComplianceBadge(label: l10n.settingsPrivacySummaryBadge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.settingsPrivacyIntro,
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final section in sections) ...[
                  LegalSectionCard(icon: section.$1, tone: section.$2, title: section.$3, body: section.$4),
                  const SizedBox(height: AppSpacing.sm),
                ],
                LegalCrossLinksCard(
                  items: [
                    (icon: Icons.gavel_outlined, label: l10n.settingsTerms, path: termsTarget),
                    (icon: Icons.support_agent_outlined, label: l10n.settingsSupportPageTitle, path: supportTarget),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                OfficialLegalLinksCard(
                  keyPrefix: 'privacy',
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
