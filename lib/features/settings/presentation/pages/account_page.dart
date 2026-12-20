import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/config/app_config.dart';
import '../../../../app/di/injector.dart';
import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/app_kit_image.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/config/app_build_info.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/platform/external_link_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/hn_quick_tile_grid.dart';
import '../../../../core/widgets/lucian_copy_button.dart';
import '../../../../core/widgets/safe_diagnostics_sheet.dart';
import '../../../app_update/domain/entities/app_release_info.dart';
import '../../../app_update/presentation/bloc/app_update_bloc.dart';
import '../../../app_update/presentation/widgets/app_update_dialog.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../settings_routes.dart';
import '../bloc/settings_bloc.dart';
import '../widgets/account_preferences_card.dart';
import '../widgets/account_profile_card.dart';
import '../widgets/facebook_menu_all_shortcuts.dart';
import '../widgets/facebook_menu_cards.dart';
import '../widgets/facebook_menu_catalog.dart';
import '../widgets/facebook_menu_header.dart';

typedef _K = HoaNangKitAssets;

/// Tab Menu / Tài khoản dùng chung cho cả 7 vai trò theo kiến trúc phân việc gọn gàng, không trùng lặp:
/// 1. Thanh đầu trang (`Menu` + Tìm kiếm tức thời)
/// 2. Thẻ hồ sơ cá nhân & cơ sở đang hoạt động (chạm để mở Hồ sơ cá nhân)
/// 3. Các nhóm công việc chuyên môn tách bạch theo đúng chức danh (0 lặp lại thanh tab đáy & 0 trộn mục Tài khoản)
/// 4. Khối Cài đặt ứng dụng → Tài khoản & bảo mật → Hỗ trợ & pháp lý → Đăng xuất.
class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  static const String appVersion = AppBuildInfo.displayVersion;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _searchOpen = false;
  String _query = '';
  bool _personalHrExpanded = false;
  bool _prefsExpanded = false;
  bool _accountSecurityExpanded = false;
  bool _supportLegalExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.jumpTo(0);
    }
  }

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _query = '';
      }
    });
    _scrollToTop();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _scrollToTop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.select<AuthBloc, AuthSession?>((b) => b.state.session);
    final isSigningOut = context.select<AuthBloc, bool>((b) => b.state.isSigningOut);
    final role = session?.user.role ?? UserRole.unsupported;
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    final normalizedQuery = _query.trim().toLowerCase();
    final updateBloc = _maybeAppUpdateBloc(context);

    final scaffold = Scaffold(
      body: Column(
        children: [
          FacebookMenuTopBar(
            title: l10n.navMenu,
            searchOpen: _searchOpen,
            searchController: _searchController,
            onToggleSearch: isSigningOut ? () {} : _toggleSearch,
            onQueryChanged: _onQueryChanged,
            onOpenQuickMenu: null,
          ),
          Expanded(
            child: IgnorePointer(
              ignoring: isSigningOut,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
                  child: ListView(
                    controller: _scrollController,
                    padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, AppSpacing.xl),
                    children: [
                      if (session != null && normalizedQuery.isEmpty)
                        AccountProfileCard(session: session, onTap: () => context.push(AppPaths.personalProfile)),
                      if (updateBloc != null && normalizedQuery.isEmpty)
                        BlocBuilder<AppUpdateBloc, AppUpdateState>(
                          bloc: updateBloc,
                          buildWhen: (a, b) =>
                              a.availableRelease != b.availableRelease ||
                              a.currentVersion != b.currentVersion ||
                              a.dismissedVersion != b.dismissedVersion,
                          builder: (ctx, updateState) {
                            final release = updateState.availableRelease;
                            if (release == null || !release.isNewerThan(updateState.currentVersion)) {
                              return const SizedBox.shrink();
                            }
                            final newBadge = l10n.settingsUpdateNewBadge(
                              'v${AppReleaseInfo.normalizeVersion(release.version)}',
                            );
                            return Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.xs),
                              child: HnGroupedCard(
                                children: [
                                  HnGroupedRow(
                                    icon: Icons.system_update_alt_rounded,
                                    imageAsset: _K.moduleAppUpdate,
                                    title: '${l10n.settingsUpdateAvailableTitle} ($newBadge)',
                                    subtitle: l10n.settingsUpdateNowAction,
                                    showChevron: true,
                                    onTap: () => showAppUpdateDialog(
                                      ctx,
                                      release: release,
                                      currentVersion: updateState.currentVersion,
                                      updateBloc: updateBloc,
                                      onRemindLater: () => updateBloc.add(AppUpdateDismissed(release.version)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      FacebookAllShortcutsView(
                        role: role,
                        user: session?.user,
                        tenant: session?.tenant,
                        query: _query,
                        collapseTeacherPersonalHr: true,
                        personalHrExpanded: _personalHrExpanded,
                        onTogglePersonalHr: () => setState(() => _personalHrExpanded = !_personalHrExpanded),
                        extraSearchShortcuts: normalizedQuery.isEmpty
                            ? const []
                            : _extraAccountSearchShortcuts(context, role, session),
                      ),
                      if (normalizedQuery.isEmpty) ...[
                        SizedBox(height: role == UserRole.teacher ? AppSpacing.xs : AppSpacing.md),
                        FacebookExpandableSection(
                          icon: Icons.tune_rounded,
                          imageAsset: _K.moduleSettings,
                          title: l10n.settingsSectionPreferences,
                          expanded: _prefsExpanded,
                          onToggle: () => setState(() => _prefsExpanded = !_prefsExpanded),
                          child: BlocBuilder<SettingsBloc, SettingsState>(
                            builder: (_, settings) => AccountPreferencesCard(settings: settings),
                          ),
                        ),
                        FacebookExpandableSection(
                          icon: Icons.lock_outline_rounded,
                          imageAsset: _K.modulePrivacyLegal,
                          title: l10n.settingsSectionAccountSecurity,
                          expanded: _accountSecurityExpanded,
                          onToggle: () => setState(() => _accountSecurityExpanded = !_accountSecurityExpanded),
                          child: HnGroupedCard(children: _accountSecurityRows(context, role)),
                        ),
                        FacebookExpandableSection(
                          icon: Icons.help_outline_rounded,
                          imageAsset: _K.moduleSupport,
                          title: l10n.settingsSectionSupportLegal,
                          expanded: _supportLegalExpanded,
                          onToggle: () => setState(() => _supportLegalExpanded = !_supportLegalExpanded),
                          child: HnGroupedCard(children: _supportLegalRows(context, role, session)),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppButton(
                          label: l10n.authLogout,
                          icon: Icons.logout_rounded,
                          variant: AppButtonVariant.danger,
                          loading: isSigningOut,
                          onPressed: isSigningOut ? null : () => _confirmLogout(context),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _buildFooter(context, l10n.settingsAppVersion(AccountPage.appVersion)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final backAwareScaffold = PopScope(
      canPop: !_searchOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searchOpen) {
          _toggleSearch();
        }
      },
      child: scaffold,
    );

    if (updateBloc == null) return backAwareScaffold;
    return BlocListener<AppUpdateBloc, AppUpdateState>(
      bloc: updateBloc,
      listenWhen: (a, b) => a.manualCheckResultTick != b.manualCheckResultTick,
      listener: (ctx, updateState) => _onManualUpdateResult(ctx, updateBloc, updateState),
      child: backAwareScaffold,
    );
  }

  AppUpdateBloc? _maybeAppUpdateBloc(BuildContext context) {
    try {
      return context.read<AppUpdateBloc>();
    } on ProviderNotFoundException {
      return sl.isRegistered<AppUpdateBloc>() ? sl<AppUpdateBloc>() : null;
    }
  }

  void _onManualUpdateResult(BuildContext context, AppUpdateBloc bloc, AppUpdateState updateState) {
    final l10n = context.l10n;
    switch (updateState.manualStatus) {
      case AppUpdateManualStatus.updateAvailable:
        final release = updateState.availableRelease;
        if (release == null) return;
        unawaited(
          showAppUpdateDialog(
            context,
            release: release,
            currentVersion: updateState.currentVersion,
            updateBloc: bloc,
            onRemindLater: () => bloc.add(AppUpdateDismissed(release.version)),
          ),
        );
      case AppUpdateManualStatus.upToDate:
        final versionLabel = 'v${AppReleaseInfo.normalizeVersion(updateState.currentVersion)}';
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsUpdateUpToDate(versionLabel))));
      case AppUpdateManualStatus.failed:
        ScaffoldMessenger.maybeOf(context)
          ?..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.settingsUpdateCheckFailed)));
      case AppUpdateManualStatus.idle:
        break;
    }
  }

  Future<void> _handleCheckForUpdates(BuildContext context) async {
    final updateBloc = _maybeAppUpdateBloc(context);
    if (updateBloc != null) {
      updateBloc.add(const AppUpdateManualCheckRequested());
      return;
    }
    final l10n = context.l10n;
    await showAppInfoDialog(
      context,
      title: l10n.settingsCheckForUpdates,
      message: l10n.settingsUpdateUpToDate(AccountPage.appVersion),
      icon: Icons.system_update_alt_rounded,
    );
  }

  HnGroupedRow _act({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? imageAsset,
    String? subtitle,
    Key? key,
  }) => HnGroupedRow(
    key: key,
    icon: icon,
    imageAsset: imageAsset,
    title: title,
    subtitle: subtitle,
    showChevron: true,
    onTap: onTap,
  );

  List<FacebookMenuShortcut> _extraAccountSearchShortcuts(BuildContext c, UserRole role, AuthSession? session) {
    final l = c.l10n;
    return [
      FacebookMenuShortcut(
        title: l.settingsSectionPreferences,
        group: l.settingsSectionPreferences,
        icon: Icons.tune_rounded,
        imageAsset: _K.moduleSettings,
        accentColor: AppPalette.macawBlue,
        keywords: 'cai dat ung dung ngon ngu co chu rung phan hoi preferences language text size haptics',
        onTap: () => setState(() {
          _searchOpen = false;
          _searchController.clear();
          _query = '';
          _prefsExpanded = true;
        }),
      ),
      FacebookMenuShortcut(
        title: l.settingsDataRightsRowTitle,
        group: l.settingsSectionAccountSecurity,
        subtitle: l.settingsDataRightsRowSubtitle,
        icon: Icons.manage_accounts_outlined,
        imageAsset: _K.modulePrivacyLegal,
        accentColor: AppPalette.brandGreen,
        keywords: 'quyen du lieu ca nhan xoa tai khoan data rights',
        onTap: () => c.push(SettingsPaths.privacyFor(role)),
      ),
      FacebookMenuShortcut(
        title: l.settingsSupport,
        group: l.settingsSectionSupportLegal,
        icon: Icons.support_agent_outlined,
        imageAsset: _K.moduleSupport,
        accentColor: AppPalette.orange,
        keywords: 'ho tro lien he nha truong trung tam ho tro support contact',
        onTap: () => _showSupportDialog(c, session?.tenant, role: role),
      ),
      if (!sl.isRegistered<AppConfig>() || sl<AppConfig>().enableGitHubSelfUpdate)
        FacebookMenuShortcut(
          title: l.settingsCheckForUpdates,
          group: l.settingsSectionSupportLegal,
          icon: Icons.system_update_alt_rounded,
          imageAsset: _K.moduleAppUpdate,
          accentColor: AppPalette.macawBlue,
          keywords: 'kiem tra cap nhat phien ban moi app update',
          onTap: () => _handleCheckForUpdates(c),
        ),
      FacebookMenuShortcut(
        title: l.diagnosticsButtonLabel,
        group: l.settingsSectionSupportLegal,
        icon: Icons.fact_check_outlined,
        imageAsset: _K.moduleDiagnostics,
        accentColor: AppPalette.purple,
        keywords: 'chan doan ky thuat bao loi diagnostics',
        onTap: () => showSafeDiagnosticsSheet(
          c,
          rawRoute: '/${role.name}/account',
          channelOverride: sl.isRegistered<AppConfig>() ? sl<AppConfig>().channel.name : 'store',
        ),
      ),
      FacebookMenuShortcut(
        title: l.authLogoutAllDevices,
        group: l.settingsSectionAccountSecurity,
        icon: Icons.devices_other_outlined,
        imageAsset: _K.moduleDevicesLogout,
        accentColor: AppPalette.cardinalRed,
        keywords: 'dang xuat tat ca thiet bi logout all devices',
        onTap: () => _confirmLogout(c, allDevices: true),
      ),
    ];
  }

  List<Widget> _accountSecurityRows(BuildContext c, UserRole role) {
    final l = c.l10n;
    return [
      _act(
        icon: Icons.account_circle_outlined,
        imageAsset: _K.moduleProfile,
        title: l.settingsPersonalProfile,
        onTap: () => c.push(AppPaths.personalProfile),
      ),
      _act(
        icon: Icons.key_outlined,
        imageAsset: _K.moduleSettings,
        title: l.passwordTitle,
        onTap: () => c.push(AppPaths.changePassword),
      ),
      _act(
        key: const ValueKey<String>('account.openDataRights'),
        icon: Icons.manage_accounts_outlined,
        imageAsset: _K.modulePrivacyLegal,
        title: l.settingsDataRightsRowTitle,
        subtitle: l.settingsDataRightsRowSubtitle,
        onTap: () => c.push(SettingsPaths.privacyFor(role)),
      ),
      _act(
        icon: Icons.devices_other_outlined,
        imageAsset: _K.moduleDevicesLogout,
        title: l.authLogoutAllDevices,
        onTap: () => _confirmLogout(c, allDevices: true),
      ),
    ];
  }

  List<Widget> _supportLegalRows(BuildContext c, UserRole role, AuthSession? session) {
    final l = c.l10n;
    return [
      _act(
        icon: Icons.support_agent_outlined,
        imageAsset: _K.moduleSupport,
        title: l.settingsSupport,
        onTap: () => _showSupportDialog(c, session?.tenant, role: role),
      ),
      if (!sl.isRegistered<AppConfig>() || sl<AppConfig>().enableGitHubSelfUpdate)
        _act(
          icon: Icons.system_update_alt_rounded,
          imageAsset: _K.moduleAppUpdate,
          title: l.settingsCheckForUpdates,
          onTap: () => _handleCheckForUpdates(c),
        ),
      _act(
        key: const ValueKey<String>('account.openDiagnostics'),
        icon: Icons.fact_check_outlined,
        imageAsset: _K.moduleDiagnostics,
        title: l.diagnosticsButtonLabel,
        onTap: () => showSafeDiagnosticsSheet(
          c,
          rawRoute: '/${role.name}/account',
          channelOverride: sl.isRegistered<AppConfig>() ? sl<AppConfig>().channel.name : 'store',
        ),
      ),
      _act(
        icon: Icons.privacy_tip_outlined,
        imageAsset: _K.modulePrivacyLegal,
        title: l.settingsPrivacy,
        onTap: () => c.push(SettingsPaths.privacyFor(role)),
      ),
      _act(
        icon: Icons.gavel_outlined,
        imageAsset: _K.stickerBook,
        title: l.settingsTerms,
        onTap: () => c.push(SettingsPaths.termsFor(role)),
      ),
    ];
  }

  Widget _buildFooter(BuildContext context, String versionText) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final showMascots = context.showMascots;
    return Center(
      child: Column(
        children: [
          if (showMascots)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppKitImage(asset: _K.glassBadge, size: 42),
                const SizedBox(width: AppSpacing.sm),
                AppKitImage(asset: isDark ? _K.logoHorizontalDark : _K.glassHorizontal, height: 40),
              ],
            )
          else
            AppKitImage(asset: isDark ? _K.logoWordmarkDark : _K.logoWordmarkLight, height: 24),
          const SizedBox(height: AppSpacing.xs),
          Text(
            versionText,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupportDialog(BuildContext context, Tenant? tenant, {UserRole? role}) {
    final l = context.l10n;
    final router = GoRouter.maybeOf(context);
    final supportPath = (role != null && role != UserRole.unsupported)
        ? SettingsPaths.supportFor(role)
        : AppPaths.support;
    final supportUrl = sl.isRegistered<AppConfig>() ? sl<AppConfig>().supportUrl?.trim() : null;
    if (supportUrl == null || supportUrl.isEmpty) {
      if (router != null) {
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
                if (tenant != null) ...[
                  Text(
                    l.settingsSupportSchool(tenant.name, tenant.code),
                    style: Theme.of(dialogCtx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                Text(l.settingsSupportMessage, style: Theme.of(dialogCtx).textTheme.bodyMedium),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  router.push(supportPath);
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
          subtitle: tenant != null ? l.settingsSupportSchool(tenant.name, tenant.code) : null,
          // SECURITY/HONESTY: Không bịa số điện thoại hoặc email nhà trường khi backend chưa cung cấp.
          message: l.settingsSupportMessage,
          confirmLabel: l.commonClose,
          showCancel: false,
          icon: Icons.support_agent_rounded,
        ),
      );
    }
    return showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        final stackActions =
            MediaQuery.textScalerOf(dialogCtx).scale(1) >= 1.35 || MediaQuery.sizeOf(dialogCtx).width < 360;
        final openBtn = IconButton(
          key: const ValueKey<String>('account.openSupportLink'),
          tooltip: l.settingsOpenExternalLink,
          constraints: const BoxConstraints(minWidth: AppSizes.minTouch, minHeight: AppSizes.minTouch),
          onPressed: () async {
            final opened = await const ExternalLinkLauncher().open(supportUrl);
            if (!opened && dialogCtx.mounted) {
              ScaffoldMessenger.maybeOf(dialogCtx)
                ?..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l.settingsExternalLinkOpenFailed)));
            }
          },
          icon: const Icon(Icons.open_in_new_rounded),
        );
        final urlText = SelectableText(
          supportUrl,
          style: Theme.of(dialogCtx).textTheme.bodySmall
              ?.copyWith(color: Theme.of(dialogCtx).colorScheme.primary, fontWeight: FontWeight.w600),
        );
        return AlertDialog(
          scrollable: true,
          icon: Icon(Icons.support_agent_rounded, color: Theme.of(dialogCtx).colorScheme.primary),
          title: Text(l.settingsSupport),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tenant != null) ...[
                Text(
                  l.settingsSupportSchool(tenant.name, tenant.code),
                  style: Theme.of(dialogCtx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              Text(l.settingsSupportMessage, style: Theme.of(dialogCtx).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              if (stackActions) ...[
                urlText,
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  children: [
                    openBtn,
                    LucianCopyButton(text: supportUrl),
                  ],
                ),
              ] else
                Row(
                  children: [
                    Expanded(child: urlText),
                    const SizedBox(width: AppSpacing.xs),
                    openBtn,
                    LucianCopyButton(text: supportUrl),
                  ],
                ),
            ],
          ),
          actions: [
            if (router != null)
              TextButton(
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  router.push(supportPath);
                },
                child: Text(l.settingsOpenSupportCenter),
              ),
            TextButton(onPressed: () => Navigator.of(dialogCtx).pop(), child: Text(l.commonClose)),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context, {bool allDevices = false}) async {
    if (context.read<AuthBloc>().state.isSigningOut) return;
    final l = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: allDevices ? l.authLogoutAllDevices : l.authLogout,
      message: allDevices ? l.authLogoutAllConfirm : l.authLogoutConfirm,
      confirmLabel: allDevices ? l.authLogoutAllDevices : l.authLogout,
      destructive: true,
    );
    if (confirmed && context.mounted) context.read<AuthBloc>().add(AuthLogoutRequested(allDevices: allDevices));
  }
}
