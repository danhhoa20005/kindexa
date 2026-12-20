import 'package:flutter/material.dart';

import '../../../../app/di/injector.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/home_screen_widget_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_icon_pod.dart';

/// Dòng cài đặt mở ngăn ghim & hướng dẫn thêm tiện ích Kindexa ra màn hình chính điện thoại.
class HomeWidgetPreferencesTile extends StatelessWidget {
  const HomeWidgetPreferencesTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final tone = context.activityColors.learning;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1, thickness: 1, indent: 66, endIndent: AppSpacing.md),
        ListTile(
          minTileHeight: AppSizes.minTouch + 8,
          contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
          leading: HnIconPod(
            asset: HoaNangKitAssets.moduleHome,
            tintContainer: tone.container,
            tintForeground: tone.foreground,
            size: 38,
            iconSize: 26,
            borderRadius: 12,
            elevated: false,
            fallbackIcon: Icons.widgets_outlined,
          ),
          title: AppReadableText(
            l10n.settingsHomeWidgetsTitle,
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: AppReadableText(l10n.settingsHomeWidgetsSubtitle),
          trailing: Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
          onTap: () => showHomeWidgetPinSheet(context),
        ),
      ],
    );
  }
}

/// Hiển thị bảng chọn ghim tiện ích màn hình chính (**Thẻ Hôm nay 4×2** & **Ô Gọn nhẹ 2×2**).
Future<void> showHomeWidgetPinSheet(BuildContext context) {
  final service = sl.isRegistered<HomeScreenWidgetService>() ? sl<HomeScreenWidgetService>() : null;
  return showAppBottomSheet<void>(context, builder: (sheetCtx) => _HomeWidgetPinSheetBody(service: service));
}

class _HomeWidgetPinSheetBody extends StatefulWidget {
  const _HomeWidgetPinSheetBody({required this.service});

  final HomeScreenWidgetService? service;

  @override
  State<_HomeWidgetPinSheetBody> createState() => _HomeWidgetPinSheetBodyState();
}

class _HomeWidgetPinSheetBodyState extends State<_HomeWidgetPinSheetBody> {
  bool _pinSupported = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _checkPinSupport();
  }

  Future<void> _checkPinSupport() async {
    final svc = widget.service;
    if (svc == null) return;
    final supported = await svc.isPinSupported();
    if (mounted) {
      setState(() => _pinSupported = supported);
    }
  }

  Future<void> _requestPin(HomeWidgetKind kind) async {
    final svc = widget.service;
    if (svc == null || _busy) return;
    setState(() => _busy = true);
    final ok = await svc.requestPinWidget(kind);
    if (!mounted) return;
    setState(() => _busy = false);
    final l10n = context.l10n;
    showLucianPopupToast(
      context,
      message: ok ? l10n.settingsHomeWidgetPinSent : l10n.settingsHomeWidgetManualGuide,
      tone: ok ? LucianToastTone.success : LucianToastTone.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppReadableText(
              l10n.settingsHomeWidgetsTitle,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppReadableText(
              l10n.settingsHomeWidgetsSheetIntro,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            _WidgetOptionCard(
              icon: Icons.view_agenda_outlined,
              title: l10n.settingsHomeWidgetTodayTitle,
              description: l10n.settingsHomeWidgetTodayDesc,
              pinLabel: _pinSupported ? l10n.settingsHomeWidgetPinBtn : null,
              busy: _busy,
              onPin: _pinSupported ? () => _requestPin(HomeWidgetKind.todayCard) : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _WidgetOptionCard(
              icon: Icons.grid_view_rounded,
              title: l10n.settingsHomeWidgetCompactTitle,
              description: l10n.settingsHomeWidgetCompactDesc,
              pinLabel: _pinSupported ? l10n.settingsHomeWidgetPinBtn : null,
              busy: _busy,
              onPin: _pinSupported ? () => _requestPin(HomeWidgetKind.compactTile) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: AppRadius.card,
                border: Border.all(color: context.tactile.outlineSubtle),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: AppReadableText(
                      l10n.settingsHomeWidgetManualGuide,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WidgetOptionCard extends StatelessWidget {
  const _WidgetOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.busy,
    this.pinLabel,
    this.onPin,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool busy;
  final String? pinLabel;
  final VoidCallback? onPin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSizes.avatarSm,
                height: AppSizes.avatarSm,
                decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, borderRadius: AppRadius.input),
                child: Icon(icon, size: 20, color: theme.colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppReadableText(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppReadableText(
            description,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          if (pinLabel != null && onPin != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: pinLabel!,
              icon: Icons.add_to_home_screen_rounded,
              variant: AppButtonVariant.tonal,
              loading: busy,
              onPressed: busy ? null : onPin,
            ),
          ],
        ],
      ),
    );
  }
}
