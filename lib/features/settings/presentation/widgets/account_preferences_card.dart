import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/shell/tenant_module_gate.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/fcm_push_messaging_adapter.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_scale.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_icon_pod.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../../core/widgets/lucian_stretchy_switch.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../notifications/presentation/bloc/push_notification_bloc.dart';
import '../bloc/settings_bloc.dart';
import 'home_widget_pin_sheet.dart';

/// Khối cài đặt giao diện, cỡ chữ, ngôn ngữ và rung phản hồi trên màn hình Tài khoản.
class AccountPreferencesCard extends StatelessWidget {
  const AccountPreferencesCard({super.key, required this.settings});

  final SettingsState settings;

  String _textScaleLabel(BuildContext context, AppTextScale scale) {
    final l10n = context.l10n;
    return switch (scale) {
      AppTextScale.small => l10n.settingsTextSizeSmall,
      AppTextScale.medium => l10n.settingsTextSizeMedium,
      AppTextScale.large => l10n.settingsTextSizeLarge,
    };
  }

  void _selectTextScale(BuildContext context, SettingsBloc bloc, AppTextScale next) {
    final l10n = context.l10n;
    bloc.add(SettingsTextScaleChanged(next));
    showLucianPopupToast(
      context,
      message: '${l10n.settingsTextSize}: ${_textScaleLabel(context, next)}',
      tone: LucianToastTone.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<SettingsBloc>();
    final langLabel = settings.locale.languageCode == 'en' ? l10n.settingsLanguageEn : l10n.settingsLanguageVi;
    final textScaleLabel = _textScaleLabel(context, settings.textScale);

    final theme = Theme.of(context);
    final act = context.activityColors;
    Widget pod(String asset, IconData fallback, ActivityTone tone) => HnIconPod(
      asset: asset,
      tintContainer: tone.container,
      tintForeground: tone.foreground,
      size: 38,
      iconSize: 26,
      borderRadius: 12,
      elevated: false,
      fallbackIcon: fallback,
    );

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            minTileHeight: AppSizes.minTouch + 8,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            leading: pod(HoaNangKitAssets.moduleTextSize, Icons.format_size_rounded, act.meal),
            title: AppReadableText(
              l10n.settingsTextSize,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: AppReadableText(textScaleLabel),
            trailing: Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
            onTap: () => _pickTextSize(context, bloc),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HnSegmentedTabs<AppTextScale>(
                  selected: settings.textScale,
                  onChanged: (next) => _selectTextScale(context, bloc, next),
                  options: [
                    HnSegmentOption(value: AppTextScale.small, label: l10n.settingsTextSizeSmall),
                    HnSegmentOption(value: AppTextScale.medium, label: l10n.settingsTextSizeMedium),
                    HnSegmentOption(value: AppTextScale.large, label: l10n.settingsTextSizeLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLowest,
                    borderRadius: AppRadius.input,
                    border: Border.all(color: context.tactile.outlineSubtle),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Aa',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppReadableText(
                          l10n.settingsTextSizePreview,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          preferSingleLine: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, indent: 66, endIndent: AppSpacing.md),
          ListTile(
            minTileHeight: AppSizes.minTouch + 8,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
            leading: pod(HoaNangKitAssets.moduleLanguage, Icons.language_rounded, act.care),
            title: AppReadableText(
              l10n.settingsLanguage,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            subtitle: AppReadableText(langLabel),
            trailing: Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
            onTap: () => _pickLanguage(context, bloc),
          ),
          const Divider(height: 1, thickness: 1, indent: 66, endIndent: AppSpacing.md),
          Semantics(
            toggled: settings.hapticsEnabled,
            child: ListTile(
              minTileHeight: AppSizes.minTouch + 8,
              contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
              leading: pod(HoaNangKitAssets.moduleHaptics, Icons.vibration_rounded, act.sleep),
              title: AppReadableText(
                l10n.settingsHaptics,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: AppReadableText(l10n.settingsHapticsSubtitle),
              trailing: ExcludeSemantics(
                child: LucianStretchySwitch(
                  value: settings.hapticsEnabled,
                  semanticLabel: l10n.settingsHaptics,
                  onChanged: (enabled) => bloc.add(SettingsHapticsToggled(enabled)),
                ),
              ),
              onTap: () => bloc.add(SettingsHapticsToggled(!settings.hapticsEnabled)),
            ),
          ),
          const HomeWidgetPreferencesTile(),
          const _AccountPushPreferencesSection(),
        ],
      ),
    );
  }

  Future<void> _pickTextSize(BuildContext context, SettingsBloc bloc) {
    final l10n = context.l10n;
    final options = [
      (AppTextScale.small, l10n.settingsTextSizeSmall),
      (AppTextScale.medium, l10n.settingsTextSizeMedium),
      (AppTextScale.large, l10n.settingsTextSizeLarge),
    ];
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) {
        final baseScale = MediaQuery.textScalerOf(sheetCtx).scale(14) / 14;
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
                  child: AppReadableText(l10n.settingsTextSize, style: Theme.of(sheetCtx).textTheme.titleMedium),
                ),
                for (final opt in options)
                  Builder(
                    builder: (_) {
                      final optionScaler = TextScaler.linear(
                        (baseScale * opt.$1.factor).clamp(AppTextScale.minAllowedFactor, 2.4),
                      );
                      return ListTile(
                        minTileHeight: AppSizes.minTouch + 4,
                        leading: ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 38),
                          child: Text(
                            'Aa',
                            textAlign: TextAlign.center,
                            textScaler: optionScaler,
                            style: Theme.of(sheetCtx).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        title: AppReadableText(opt.$2, textScaler: optionScaler),
                        subtitle: AppReadableText(
                          l10n.settingsTextSizePreview,
                          textScaler: optionScaler,
                          preferSingleLine: false,
                        ),
                        trailing: settings.textScale == opt.$1 ? const Icon(Icons.check_circle_rounded) : null,
                        selected: settings.textScale == opt.$1,
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          _selectTextScale(context, bloc, opt.$1);
                        },
                      );
                    },
                  ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickLanguage(BuildContext context, SettingsBloc bloc) {
    final l10n = context.l10n;
    final options = [('vi', l10n.settingsLanguageVi), ('en', l10n.settingsLanguageEn)];
    return showAppBottomSheet<void>(
      context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
              child: Text(l10n.settingsLanguage, style: Theme.of(sheetCtx).textTheme.titleMedium),
            ),
            for (final opt in options)
              ListTile(
                minTileHeight: AppSizes.minTouch + 4,
                leading: const AppKitImage(
                  asset: HoaNangKitAssets.moduleLanguage,
                  size: 24,
                  fallbackIcon: Icons.translate_rounded,
                ),
                title: Text(opt.$2),
                trailing: settings.locale.languageCode == opt.$1 ? const Icon(Icons.check_circle_rounded) : null,
                selected: settings.locale.languageCode == opt.$1,
                onTap: () {
                  bloc.add(SettingsLocaleChanged(opt.$1));
                  Navigator.of(sheetCtx).pop();
                  showLucianPopupToast(
                    context,
                    message: '${l10n.settingsLanguage}: ${opt.$2}',
                    tone: LucianToastTone.info,
                  );
                },
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}

class _AccountPushPreferencesSection extends StatelessWidget {
  const _AccountPushPreferencesSection();

  PushNotificationBloc? _maybePushBloc(BuildContext context) {
    try {
      return context.read<PushNotificationBloc>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = _maybePushBloc(context);
    if (bloc == null) return const SizedBox.shrink();

    return BlocConsumer<PushNotificationBloc, PushNotificationState>(
      bloc: bloc,
      listenWhen: (a, b) => a.grantedTick != b.grantedTick,
      listener: (ctx, _) {
        showLucianPopupToast(ctx, message: ctx.l10n.pushGrantedToast, tone: LucianToastTone.success);
      },
      builder: (context, state) {
        final l10n = context.l10n;
        final theme = Theme.of(context);
        final act = context.activityColors;
        final statusText = switch (state.permission) {
          final p when p.isGranted => switch (state.pushEnabled) {
            false => l10n.settingsPushStatusDisabledApp,
            true when state.isServerPushConnected => l10n.settingsPushStatusServerConnected,
            true
                when state.configStatus == PushConfigStatus.devReady &&
                    state.sdkRegistrationStatus == PushSdkRegistrationStatus.registered =>
              l10n.settingsPushStatusDevTransportReady,
            true => l10n.settingsPushStatusGranted,
          },
          final p when p.needsSystemSettings => l10n.settingsPushStatusDeniedOs,
          final p when p.canRequestDialog => l10n.settingsPushStatusNotRequested,
          _ => l10n.settingsPushStatusUnsupported,
        };
        final showRemoteServerPendingNote =
            state.isEffectivelyActive && state.backendBindingStatus == PushBackendBindingStatus.unavailable;
        final canInteract =
            state.permission.isGranted || state.permission.canRequestDialog || state.permission.needsSystemSettings;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(height: 1, thickness: 1, indent: 66, endIndent: AppSpacing.md),
            Semantics(
              toggled: state.isEffectivelyActive,
              child: ListTile(
                minTileHeight: AppSizes.minTouch + 8,
                contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
                leading: HnIconPod(
                  asset: HoaNangKitAssets.moduleNotifications,
                  tintContainer: act.attendance.container,
                  tintForeground: act.attendance.foreground,
                  size: 38,
                  iconSize: 26,
                  borderRadius: 12,
                  elevated: false,
                  fallbackIcon: Icons.notifications_active_outlined,
                ),
                title: AppReadableText(
                  l10n.settingsPushTitle,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: AppReadableText(statusText, preferSingleLine: false),
                trailing: canInteract
                    ? ExcludeSemantics(
                        child: LucianStretchySwitch(
                          value: state.isEffectivelyActive,
                          semanticLabel: l10n.settingsPushTitle,
                          onChanged: state.requesting
                              ? null
                              : (enabled) => bloc.add(PushNotificationMasterToggled(enabled)),
                        ),
                      )
                    : null,
                onTap: !canInteract || state.requesting
                    ? null
                    : () => bloc.add(PushNotificationMasterToggled(!state.isEffectivelyActive)),
              ),
            ),
            if (state.permission.canRequestDialog || state.permission.needsSystemSettings)
              Padding(
                padding: const EdgeInsets.fromLTRB(66, 0, AppSpacing.md, AppSpacing.sm),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: state.requesting
                        ? null
                        : () => bloc.add(
                            state.permission.needsSystemSettings
                                ? const PushNotificationOpenSettingsRequested()
                                : const PushNotificationPermissionRequested(),
                          ),
                    icon: Icon(
                      state.permission.needsSystemSettings ? Icons.open_in_new_rounded : Icons.notifications_outlined,
                      size: AppSizes.iconSm,
                    ),
                    label: Text(
                      state.permission.needsSystemSettings ? l10n.settingsPushOpenOsBtn : l10n.settingsPushGrantBtn,
                    ),
                  ),
                ),
              ),
            if (showRemoteServerPendingNote)
              Padding(
                padding: const EdgeInsets.fromLTRB(66, 0, AppSpacing.md, AppSpacing.xs),
                child: AppReadableText(
                  l10n.settingsPushRemoteUnavailableNote,
                  preferSingleLine: false,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            if (state.isEffectivelyActive) ...[
              if (_canUseChatPushChannel(context))
                Semantics(
                  toggled: state.chatPushEnabled,
                  child: ListTile(
                    dense: true,
                    minTileHeight: AppSizes.minTouch,
                    contentPadding: const EdgeInsets.fromLTRB(66, 0, AppSpacing.md, 0),
                    title: AppReadableText(
                      l10n.settingsPushChatChannel,
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    subtitle: AppReadableText(l10n.settingsPushChatChannelSub, preferSingleLine: false),
                    trailing: ExcludeSemantics(
                      child: LucianStretchySwitch(
                        value: state.chatPushEnabled,
                        semanticLabel: l10n.settingsPushChatChannel,
                        onChanged: (v) => bloc.add(PushNotificationChannelToggled(chatEnabled: v)),
                      ),
                    ),
                    onTap: () => bloc.add(PushNotificationChannelToggled(chatEnabled: !state.chatPushEnabled)),
                  ),
                ),
              Semantics(
                toggled: state.schoolPushEnabled,
                child: ListTile(
                  dense: true,
                  minTileHeight: AppSizes.minTouch,
                  contentPadding: const EdgeInsets.fromLTRB(66, 0, AppSpacing.md, AppSpacing.xs),
                  title: AppReadableText(
                    l10n.settingsPushSchoolChannel,
                    style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: AppReadableText(l10n.settingsPushSchoolChannelSub, preferSingleLine: false),
                  trailing: ExcludeSemantics(
                    child: LucianStretchySwitch(
                      value: state.schoolPushEnabled,
                      semanticLabel: l10n.settingsPushSchoolChannel,
                      onChanged: (v) => bloc.add(PushNotificationChannelToggled(schoolEnabled: v)),
                    ),
                  ),
                  onTap: () => bloc.add(PushNotificationChannelToggled(schoolEnabled: !state.schoolPushEnabled)),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  bool _canUseChatPushChannel(BuildContext context) {
    if (!isTenantModuleEnabled(context, TenantModules.chat)) return false;
    try {
      return context.select<AuthBloc, bool>((b) => b.state.session?.user.role.canUseChat ?? true);
    } on ProviderNotFoundException {
      return true;
    }
  }
}
