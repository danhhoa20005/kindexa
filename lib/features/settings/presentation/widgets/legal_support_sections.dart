import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/lucian_copy_button.dart';

/// Huy hiệu tóm tắt cam kết tuân thủ nhà phát hành (Không quảng cáo · Không theo dõi · Bảo vệ dữ liệu trẻ em).
class LegalComplianceBadge extends StatelessWidget {
  const LegalComplianceBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semantic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: semantic.successContainer.withValues(alpha: 0.6),
        borderRadius: AppRadius.input,
        border: Border.all(color: semantic.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, size: AppSizes.iconSm, color: semantic.success),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: semantic.success, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thẻ mục điều khoản / quyền riêng tư / hỗ trợ chuẩn token thiết kế, tự xuống dòng mượt ở `320dp @ 200%`.
class LegalSectionCard extends StatelessWidget {
  const LegalSectionCard({super.key, required this.icon, required this.tone, required this.title, required this.body});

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
            width: AppSpacing.xxxl,
            height: AppSpacing.xxxl,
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

/// Thẻ liên kết chéo giữa Quyền riêng tư, Điều khoản sử dụng và Trung tâm hỗ trợ (chỉ hiện khi có GoRouter).
class LegalCrossLinksCard extends StatelessWidget {
  const LegalCrossLinksCard({super.key, required this.items});

  final List<({IconData icon, String label, String path})> items;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null || items.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsLegalCrossLinksTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final item in items)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  ),
                  onPressed: () => router.push(item.path),
                  icon: Icon(item.icon, size: AppSizes.iconSm),
                  label: Text(item.label),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Thẻ danh sách liên kết HTTPS công khai chính thức (mở trình duyệt ngoài + nút sao chép nhanh).
class OfficialLegalLinksCard extends StatelessWidget {
  const OfficialLegalLinksCard({
    super.key,
    required this.keyPrefix,
    required this.title,
    required this.emptyNotice,
    required this.links,
    required this.linkLauncher,
    this.hideWhenEmpty = false,
  });

  final String keyPrefix;
  final String title;
  final String emptyNotice;
  final List<(String, String)> links;
  final ExternalLinkLauncher linkLauncher;
  final bool hideWhenEmpty;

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
    if (hideWhenEmpty && links.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = context.activityColors.learning;
    final stackActions =
        MediaQuery.textScalerOf(context).scale(1) >= 1.35 ||
        MediaQuery.sizeOf(context).width < AppBreakpoints.compactMax;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.xxxl,
                height: AppSpacing.xxxl,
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
              _buildLinkRow(context, index: i, stackActions: stackActions),
            ],
        ],
      ),
    );
  }

  Widget _buildLinkRow(BuildContext context, {required int index, required bool stackActions}) {
    final theme = Theme.of(context);
    final label = links[index].$1;
    final url = links[index].$2;
    final openBtn = IconButton(
      key: ValueKey<String>('$keyPrefix.openLink.$index'),
      tooltip: context.l10n.settingsOpenExternalLink,
      constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
      onPressed: () => _openLink(context, url),
      icon: const Icon(Icons.open_in_new_rounded),
    );
    final infoCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.xxs),
        SelectableText(url, style: theme.textTheme.bodySmall?.copyWith(color: context.tactile.linkText)),
      ],
    );

    if (stackActions) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          infoCol,
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              openBtn,
              LucianCopyButton(text: url),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: infoCol),
        const SizedBox(width: AppSpacing.xs),
        openBtn,
        LucianCopyButton(text: url),
      ],
    );
  }
}
