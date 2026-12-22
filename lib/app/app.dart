import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/failure.dart';
import '../core/localization/app_locale.dart';
import '../core/localization/l10n.dart';
import '../core/network/network_info.dart';
import '../core/platform/home_screen_widget_service.dart';
import '../core/platform/native_privacy_shield.dart';
import '../core/storage/preferences_storage.dart';
import '../core/theme/app_text_scale.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_dialogs.dart';
import '../core/widgets/app_offline_banner.dart';
import '../core/widgets/app_readable_text.dart';
import '../features/app_update/presentation/bloc/app_update_bloc.dart';
import '../features/app_update/presentation/widgets/app_update_dialog.dart';
import '../features/auth/domain/entities/auth_entities.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/widgets/brand_mark.dart';
import '../features/chat/presentation/bloc/chat_draft_memory.dart';
import '../features/notifications/domain/usecases/push_payload_parser.dart';
import '../features/notifications/presentation/bloc/push_notification_bloc.dart';
import '../features/pickups/presentation/bloc/pickup_otp_reconciliation_memory.dart';
import '../features/pickups/presentation/widgets/teacher_pickup_otp_sheet.dart';
import '../features/principal_ops/presentation/widgets/internal_directive_sheet.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/gen/app_localizations_en.dart';
import '../l10n/gen/app_localizations_vi.dart';
import 'di/injector.dart';
import 'navigation/role_nav_registry.dart';
import 'router/app_router.dart';
import 'router/route_guard.dart';
import 'shell/home_widget_sync.dart';
import 'shell/session_scope.dart';
import 'shell/tenant_module_gate.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

/// Xác định có cần dựng lớp che Flutter toàn màn hình theo vòng đời ứng dụng hay không.
///
/// UX + SECURITY:
/// - Trên Android (`FLAG_SECURE`) và iOS (`NativePrivacyShieldManager`), hệ điều hành
///   đã tự bảo vệ ảnh chụp Recents/App Switcher ở tầng native.
/// - Không dựng lớp che Flutter ở trạng thái tạm `AppLifecycleState.inactive` vì Android
///   bắn `inactive` ngay lúc vừa đăng nhập (hộp thoại "Lưu mật khẩu"/Autofill, cập nhật
///   `FLAG_SECURE`, kéo thanh thông báo), gây nháy màn "Nội dung được ẩn..." rất xấu.
/// - Chỉ dựng lớp che Flutter khi ứng dụng thực sự rời foreground (`hidden` / `paused`).
bool shouldObscureAppForLifecycle(AppLifecycleState state) =>
    state == AppLifecycleState.hidden || state == AppLifecycleState.paused;

/// Xóa sạch bộ đệm ảnh, avatar, toast nổi và bản nháp tin nhắn trong RAM khi đăng xuất hoặc đổi tài khoản/trường (`HN-010`, `S-12`).
void purgeSessionImageCaches() {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  AppAvatar.clearMemoryCache();
  ChatDraftMemory.clearAll();
  PrincipalDirectiveDraftMemory.clear();
  TeacherPickupOtpSessionMemory.clear();
  PickupOtpReconciliationMemory.clear();
  clearLucianPopupToasts();
}

typedef _SessionIdentity = ({String tenantId, String userId, UserRole role, String position});

/// Kiểm tra xem phiên xác thực, định danh `(tenantId, userId)` hoặc vai trò/chức danh có thay đổi giữa 2 [AuthState].
bool didAuthSessionIdentityChange(AuthState previous, AuthState current) {
  final prevAuthed = previous.status == AuthStatus.authenticated;
  final currAuthed = current.status == AuthStatus.authenticated;
  if (prevAuthed != currAuthed) return true;
  return (
        previous.session?.tenant.id,
        previous.session?.user.id,
        previous.session?.user.role,
        previous.session?.user.position,
      ) !=
      (
        current.session?.tenant.id,
        current.session?.user.id,
        current.session?.user.role,
        current.session?.user.position,
      );
}

/// Widget gốc: theme theo vai trò, bản địa hóa, router theo phiên,
/// điều phối thông báo đẩy ngoài màn hình, kiểm tra lại phiên khi resume và màn che quyền riêng tư khi vào nền.
class SchoolApp extends StatefulWidget {
  const SchoolApp({super.key});

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  static const Duration _revalidateThrottle = Duration(seconds: 30);

  final AuthBloc _authBloc = sl<AuthBloc>();
  final AppUpdateBloc? _appUpdateBloc = sl.isRegistered<AppUpdateBloc>() ? sl<AppUpdateBloc>() : null;
  final PushNotificationBloc? _pushBloc = sl.isRegistered<PushNotificationBloc>() ? sl<PushNotificationBloc>() : null;
  final HomeScreenWidgetService? _homeWidgets = sl.isRegistered<HomeScreenWidgetService>()
      ? sl<HomeScreenWidgetService>()
      : null;
  final NativePrivacyShield _privacyShield = NativePrivacyShield();
  _SessionIdentity? _activeSessionIdentity;
  int _sessionEpoch = 0;
  late final ValueNotifier<bool> _needsOnboarding = ValueNotifier<bool>(
    sl.isRegistered<PreferencesStorage>() ? !sl<PreferencesStorage>().onboardingSeen : false,
  );
  late final StreamListenable _authRefresh = StreamListenable(_authBloc.stream);
  late final Listenable _routerRefresh = Listenable.merge([_authRefresh, _needsOnboarding]);
  late final GoRouter _router = createRouter(
    _authBloc,
    refreshListenable: _routerRefresh,
    needsOnboarding: () => _needsOnboarding.value,
    onOnboardingCompleted: _completeOnboarding,
  );
  late final AppLifecycleListener _lifecycle;
  final ValueNotifier<int> _resumeTick = ValueNotifier<int>(0);
  final ValueNotifier<bool> _lifecyclePaused = ValueNotifier<bool>(false);
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  DateTime? _lastRevalidateAt;
  bool _obscureForPrivacy = false;
  bool _updateDialogOpen = false;

  static _SessionIdentity? _sessionIdentity(AuthState state) {
    final session = state.session;
    if (state.status != AuthStatus.authenticated || session == null) return null;
    return (
      tenantId: session.tenant.id,
      userId: session.user.id,
      role: session.user.role,
      position: session.user.position,
    );
  }

  void _completeOnboarding() {
    if (!_needsOnboarding.value) return;
    _needsOnboarding.value = false;
    if (sl.isRegistered<PreferencesStorage>()) {
      unawaited(sl<PreferencesStorage>().setOnboardingSeen(true));
    }
  }

  @override
  void initState() {
    super.initState();
    _activeSessionIdentity = _sessionIdentity(_authBloc.state);
    // Khôi phục phiên và trạng thái quyền thông báo ngay sau khung hình đầu tiên, không chèn độ trễ giả (HN-022).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _authBloc.add(const AuthStarted());
      _pushBloc?.add(const PushNotificationStarted());
      if (_authBloc.state.status == AuthStatus.authenticated) {
        _appUpdateBloc?.add(const AppUpdateAutoCheckRequested());
      }
    });
    unawaited(_privacyShield.setProtected(_authBloc.state.status == AuthStatus.authenticated));
    _lifecycle = AppLifecycleListener(onResume: _onAppResumed, onStateChange: _onLifecycleChanged);
  }

  /// SECURITY: đồng bộ lại `SharedPreferences` xuyên isolate (`OPS-04`), xác thực lại phiên + `enabledModules`,
  /// đồng bộ lại quyền thông báo hệ thống và làm mới số chưa đọc khi mở lại ứng dụng từ nền.
  void _onAppResumed() {
    if (sl.isRegistered<PreferencesStorage>()) {
      unawaited(sl<PreferencesStorage>().reload());
    }
    _pushBloc?.add(const PushNotificationStatusRefreshed());
    if (_authBloc.state.status != AuthStatus.authenticated) return;
    _appUpdateBloc?.add(const AppUpdateAutoCheckRequested());
    final now = DateTime.now();
    if (_lastRevalidateAt != null) {
      final diff = now.difference(_lastRevalidateAt!);
      if (!diff.isNegative && diff < _revalidateThrottle) {
        return;
      }
    }
    _lastRevalidateAt = now;
    _authBloc.add(const AuthSessionRevalidated());
    _resumeTick.value++;
  }

  /// SECURITY (G4): che dữ liệu học sinh/y tế/lương khi ứng dụng thực sự đi vào nền
  /// (`hidden`/`paused`), tránh nháy lớp che ở các trạng thái `inactive` tạm lúc đăng nhập.
  void _onLifecycleChanged(AppLifecycleState state) {
    final shouldObscure = shouldObscureAppForLifecycle(state);
    _lifecyclePaused.value = shouldObscure;
    if (shouldObscure == _obscureForPrivacy || !mounted) return;
    setState(() => _obscureForPrivacy = shouldObscure);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    _authRefresh.dispose();
    _needsOnboarding.dispose();
    _resumeTick.dispose();
    _lifecyclePaused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final updateBloc = _appUpdateBloc;
    final pushBloc = _pushBloc;
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SettingsBloc>.value(value: sl<SettingsBloc>()),
        if (updateBloc != null) BlocProvider<AppUpdateBloc>.value(value: updateBloc),
        if (pushBloc != null) BlocProvider<PushNotificationBloc>.value(value: pushBloc),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AuthBloc, AuthState>(
            listenWhen: didAuthSessionIdentityChange,
            listener: (_, state) => _onAuthSessionChanged(state, updateBloc, pushBloc),
          ),
          BlocListener<AuthBloc, AuthState>(
            listenWhen: (a, b) =>
                !didAuthSessionIdentityChange(a, b) && didParentChildAuthorizationChange(a.session, b.session),
            listener: (_, _) {
              // Hủy điều hướng push đang chờ frame, tiện ích ngoài màn hình và cache ảnh của quyền con vừa thay đổi.
              _sessionEpoch++;
              purgeSessionImageCaches();
              unawaited(_homeWidgets?.clear());
            },
          ),
          if (updateBloc != null)
            BlocListener<AppUpdateBloc, AppUpdateState>(
              bloc: updateBloc,
              listenWhen: (a, b) => a.autoPromptTick != b.autoPromptTick && b.availableRelease != null,
              listener: (_, updateState) => _onAutoUpdatePrompt(updateBloc, updateState),
            ),
          if (pushBloc != null)
            BlocListener<PushNotificationBloc, PushNotificationState>(
              bloc: pushBloc,
              listenWhen: (a, b) => a.pendingRoute != b.pendingRoute && b.pendingRoute != null,
              listener: (_, pushState) => _handlePendingNotificationRoute(pushBloc, pushState.pendingRoute),
            ),
        ],
        child: BlocBuilder<SettingsBloc, SettingsState>(builder: _buildMaterialRouter),
      ),
    );
  }

  void _onAuthSessionChanged(AuthState state, AppUpdateBloc? updateBloc, PushNotificationBloc? pushBloc) {
    final authed = state.status == AuthStatus.authenticated;
    final nextIdentity = _sessionIdentity(state);
    final hadActiveIdentity = _activeSessionIdentity != null;
    final identityChanged = _activeSessionIdentity != nextIdentity;
    final shouldPurgeCaches = !authed || (hadActiveIdentity && identityChanged);
    if (identityChanged || shouldPurgeCaches) {
      _sessionEpoch++;
    }
    _activeSessionIdentity = nextIdentity;
    unawaited(_privacyShield.setProtected(authed));
    if (shouldPurgeCaches) {
      purgeSessionImageCaches();
      unawaited(_homeWidgets?.clear());
      _scaffoldMessengerKey.currentState?.clearSnackBars();
      // SECURITY (NEW-003 / AUD-12): Hủy tải APK & xóa pendingInstallRequest ở tầng native ngay khi kết thúc phiên.
      updateBloc?.add(const AppUpdateInstallCancelled());
      if (hadActiveIdentity || state.signedOutReason != SignedOutReason.none) {
        pushBloc?.add(const PushNotificationSessionCleared());
      } else if (state.status == AuthStatus.unauthenticated) {
        pushBloc?.add(const PushNotificationSessionUpdated(null));
      }
    }
    if (!authed) return;
    final session = state.session;
    if (session != null) {
      if (session.user.role != UserRole.parent &&
          session.user.role != UserRole.teacher &&
          session.user.role != UserRole.unsupported) {
        final lang = sl.isRegistered<SettingsBloc>() ? sl<SettingsBloc>().state.locale.languageCode : 'vi';
        final l10n = lang == 'en' ? AppLocalizationsEn() : AppLocalizationsVi();
        unawaited(
          _homeWidgets?.updateSnapshot(buildStaffHomeWidgetSnapshot(session: session, l10n: l10n, locale: lang)),
        );
      }
      pushBloc?.add(
        PushNotificationSessionUpdated(
          PushSessionContext(
            tenantId: session.tenant.id,
            userId: session.user.id,
            role: session.user.role,
            position: session.user.position,
            enabledModules: session.tenant.enabledModules.toSet(),
            moduleGateConfigured: session.tenant.moduleGateConfigured,
            childScopeVerified: session.user.role != UserRole.parent,
          ),
        ),
      );
    }
    if (_obscureForPrivacy && mounted) {
      final current = WidgetsBinding.instance.lifecycleState;
      if (current == null || !shouldObscureAppForLifecycle(current)) {
        _lifecyclePaused.value = false;
        setState(() => _obscureForPrivacy = false);
      }
    }
    updateBloc?.add(const AppUpdateAutoCheckRequested());
    if (!shouldPurgeCaches) {
      final pending = pushBloc?.state.pendingRoute;
      if (pushBloc != null && pending != null) {
        _handlePendingNotificationRoute(pushBloc, pending);
      }
    }
  }

  void _handlePendingNotificationRoute(PushNotificationBloc pushBloc, String? rawRoute) {
    final route = rawRoute?.trim();
    if (route == null || route.isEmpty) return;
    final authState = _authBloc.state;
    if (authState.status == AuthStatus.unknown) {
      // Giữ lại `pendingRoute` cho tới khi khôi phục xong phiên đăng nhập ở Splash.
      return;
    }
    pushBloc.add(const PushNotificationPendingRouteConsumed());
    if (authState.status != AuthStatus.authenticated) return;
    if (!route.startsWith('/') || route.startsWith('//') || route.contains('://') || route.contains('..')) {
      return;
    }
    // SECURITY (AUD-08): Kiểm tra chặt cả trước và NGAY TRONG post-frame callback với danh tính phiên bất biến.
    final chatEnabled = isBuildChatEnabled();
    final redirect = resolveRedirect(authState, route, chatEnabled: chatEnabled);
    if (redirect != null) return;
    final capturedIdentity = _sessionIdentity(authState);
    final capturedEpoch = _sessionEpoch;
    final capturedPushGen = pushBloc.state.sessionGeneration;
    if (capturedIdentity == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final currentAuth = _authBloc.state;
      if (currentAuth.status != AuthStatus.authenticated) return;
      if (_sessionEpoch != capturedEpoch || _sessionIdentity(currentAuth) != capturedIdentity) return;
      if (pushBloc.state.sessionGeneration != capturedPushGen) return;
      final buildChatEnabled = isBuildChatEnabled();
      if (resolveRedirect(currentAuth, route, chatEnabled: buildChatEnabled) != null) return;
      final currentRole = currentAuth.role;
      final currentUser = currentAuth.session?.user;
      final currentTenant = currentAuth.session?.tenant;
      final isShellTab =
          currentRole != null &&
          RoleNavRegistry.destinationForPath(
                currentRole,
                route,
                user: currentUser,
                tenant: currentTenant,
                onlyVisible: true,
                chatEnabled: buildChatEnabled,
              ) !=
              null;
      if (isShellTab) {
        _router.go(route);
      } else {
        unawaited(_router.push(route));
      }
    });
  }

  void _onAutoUpdatePrompt(AppUpdateBloc updateBloc, AppUpdateState updateState) {
    final release = updateState.availableRelease;
    final authState = _authBloc.state;
    if (release == null || _updateDialogOpen || authState.status != AuthStatus.authenticated) {
      return;
    }
    final capturedIdentity = _sessionIdentity(authState);
    final capturedEpoch = _sessionEpoch;
    if (capturedIdentity == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _updateDialogOpen) return;
      final currentAuth = _authBloc.state;
      if (currentAuth.status != AuthStatus.authenticated) return;
      if (_sessionEpoch != capturedEpoch || _sessionIdentity(currentAuth) != capturedIdentity) return;
      if (updateBloc.state.availableRelease?.version != release.version) return;
      final navCtx = rootNavigatorKey.currentContext;
      if (navCtx == null || !navCtx.mounted) return;
      _updateDialogOpen = true;
      unawaited(
        showAppUpdateDialog(
          navCtx,
          release: release,
          currentVersion: updateState.currentVersion,
          updateBloc: updateBloc,
          onRemindLater: () => updateBloc.add(AppUpdateDismissed(release.version)),
        ).whenComplete(() => _updateDialogOpen = false),
      );
    });
  }

  Widget _buildMaterialRouter(BuildContext context, SettingsState settings) {
    AppLocale.setLanguageCode(settings.locale.languageCode);
    final role = context.select<AuthBloc, UserRole?>((b) => b.state.role);
    final isAuthenticated = context.select<AuthBloc, bool>((b) => b.state.status == AuthStatus.authenticated);
    final maintenance = context.select<AuthBloc, Failure?>((b) => b.state.maintenanceFailure);
    final roleTheme = switch (role) {
      UserRole.parent => RoleTheme.parent,
      final r? when r.isInternalStaff => RoleTheme.teacher,
      _ => RoleTheme.neutral,
    };
    return MaterialApp.router(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(roleTheme, Brightness.light),
      themeMode: ThemeMode.light,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: _router,
      onNavigationNotification: (notification) {
        final lifecycle = WidgetsBinding.instance.lifecycleState;
        if (lifecycle != null && lifecycle != AppLifecycleState.detached) {
          final canHandle = isAuthenticated || notification.canHandlePop || _router.canPop();
          unawaited(SystemNavigator.setFrameworkHandlesBack(canHandle));
        }
        return true;
      },
      // NOTE: BLoC ngữ cảnh (con/lớp đang chọn) gắn theo phiên, nằm trên
      // Navigator để cả màn trong shell và màn toàn màn hình dùng chung;
      // AppOfflineBanner đặt toàn cục để cả ~130 route (gồm màn push) đều hiển thị khi mất mạng.
      builder: (context, child) {
        final shell = Stack(
          children: [
            Column(
              children: [
                if (sl.isRegistered<NetworkInfo>())
                  Material(
                    type: MaterialType.transparency,
                    child: AppOfflineBanner(networkInfo: sl<NetworkInfo>()),
                  ),
                Expanded(
                  child: SessionScope(
                    resumeListenable: _resumeTick,
                    pausedListenable: _lifecyclePaused,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
            if (maintenance != null && isAuthenticated) _MaintenanceOverlayBanner(failure: maintenance),
            if (_obscureForPrivacy && isAuthenticated) const _PrivacyShieldOverlay(),
          ],
        );
        return _AppTextScaleScope(factor: settings.textScale.factor, child: shell);
      },
    );
  }
}

class _AppTextScaleScope extends StatelessWidget {
  const _AppTextScaleScope({required this.factor, required this.child});

  final double factor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final effective = AppTextScale.clampToMinimum(media.textScaler, extraFactor: factor);
    if (effective == media.textScaler) {
      return child;
    }
    return MediaQuery(
      data: media.copyWith(textScaler: effective),
      child: child,
    );
  }
}

class _MaintenanceOverlayBanner extends StatelessWidget {
  const _MaintenanceOverlayBanner({required this.failure});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Material(
        color: scheme.errorContainer,
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: scheme.error, width: AppSizes.borderWidth),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
            child: Row(
              children: [
                Icon(Icons.engineering_outlined, color: scheme.onErrorContainer, size: AppSizes.icon),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppReadableText(
                    failureMessage(l10n, failure),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: scheme.onErrorContainer, fontWeight: FontWeight.w600),
                    preferSingleLine: false,
                  ),
                ),
                TextButton(
                  onPressed: () => context.read<AuthBloc>().add(const AuthSessionRevalidated()),
                  child: Text(l10n.commonRetry),
                ),
                Semantics(
                  button: true,
                  label: l10n.commonClose,
                  excludeSemantics: true,
                  onTap: () => context.read<AuthBloc>().add(const AuthMaintenanceDismissed()),
                  child: IconButton(
                    icon: Icon(Icons.close, color: scheme.onErrorContainer, size: AppSizes.iconSm),
                    onPressed: () => context.read<AuthBloc>().add(const AuthMaintenanceDismissed()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrivacyShieldOverlay extends StatelessWidget {
  const _PrivacyShieldOverlay();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Positioned.fill(
      child: Material(
        color: theme.colorScheme.surface,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 64),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.appName, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.privacyShieldHint,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
