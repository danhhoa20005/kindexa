import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locale.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/platform/fcm_push_messaging_adapter.dart';
import '../../../../core/platform/system_notification_service.dart';
import '../../../../core/session/tenant_modules.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/usecases/push_payload_parser.dart';

part 'push_notification_event.dart';
part 'push_notification_state.dart';

/// Điều phối vòng đời thông báo đẩy theo phiên xác thực (`MF-16..MF-24` / `AUD-05`, `AUD-06`, `AUD-10`):
/// - Tách độc lập 5 trục trạng thái: Cấu hình FCM, Quyền OS, Đăng ký FID SDK, Liên kết Backend và Thế hệ phiên.
/// - Tuần tự hóa toàn bộ side-effect SDK (`registerInstallation`/`unregisterInstallation`) và Backend binding
///   (`upsertCurrentDevice`/`revokeCurrentDevice`) qua hàng đợi single-flight `_lifecycleChain` kèm `_sdkOpEpoch`
///   để callback trễ của phiên A không bao giờ ghi đè hoặc thu hồi nhầm phiên B.
/// - Chỉ giữ FID trong RAM riêng tư (`_registeredFid`), không lưu vào `SharedPreferences`, state hay log.
/// - Mọi sự kiện push đều xác thực schema `v=1`, TTL, phạm vi `tenantId`/`recipientUserId`/`studentId`, khử trùng
///   `eventId` theo phiên và chỉ kích hoạt làm mới REST chuẩn xác (tuyệt đối không tự cộng badge `+1`).
class PushNotificationBloc extends Bloc<PushNotificationEvent, PushNotificationState> {
  PushNotificationBloc({
    required SystemNotificationService notificationService,
    required PreferencesStorage preferences,
    PushMessagingAdapter messagingAdapter = const NoopPushMessagingAdapter(),
    PushDeviceBindingGateway bindingGateway = const UnavailablePushDeviceBindingGateway(),
    PushConversationAccessVerifier? verifyConversationAccess,
    PushDevFidClipboardWriter? copyDevFidToClipboard,
    DateTime Function()? clock,
    Duration bindingTimeout = const Duration(seconds: 6),
  }) : _service = notificationService,
       _prefs = preferences,
       _messaging = messagingAdapter,
       _bindingGateway = bindingGateway,
       _lastBackendBindingStatus = _defaultBindingStatusFor(bindingGateway),
       _verifyConversationAccess = verifyConversationAccess,
       _copyDevFid = copyDevFidToClipboard,
       _clock = clock ?? DateTime.now,
       _bindingTimeout = bindingTimeout,
       super(
         PushNotificationState.fromPrefs(
           preferences,
           configStatus: messagingAdapter.initialConfigStatus,
           backendBindingStatus: bindingGateway.isBackendSupported
               ? PushBackendBindingStatus.unlinked
               : PushBackendBindingStatus.unavailable,
         ),
       ) {
    on<PushNotificationStarted>(_onStarted, transformer: restartable());
    on<PushNotificationStatusRefreshed>(_onStatusRefreshed, transformer: restartable());
    on<PushNotificationPermissionRequested>(_onPermissionRequested, transformer: concurrent());
    on<PushNotificationOpenSettingsRequested>((_, _) => _service.openNotificationSettings(), transformer: droppable());
    on<PushNotificationPromptDismissed>(_onPromptDismissed, transformer: sequential());
    on<PushNotificationMasterToggled>(_onMasterToggled, transformer: sequential());
    on<PushNotificationChannelToggled>(_onChannelToggled, transformer: sequential());
    on<PushNotificationPendingRouteConsumed>((_, emit) => emit(state.copyWith(clearPendingRoute: true)));
    on<PushNotificationSessionUpdated>(_onSessionUpdated, transformer: sequential());
    on<PushNotificationSessionCleared>(_onSessionCleared, transformer: sequential());
    on<PushTransportEvent>(_onTransportEvent, transformer: sequential());

    _tapSub = _service.onNotificationTapRoute.listen((route) {
      if (!isClosed) add(PushLocalRouteTapReceived(route));
    });
    _regSub = _messaging.onRegisteredFid.listen((fid) {
      final observedGen = _activeRegisterGen >= 0 ? _activeRegisterGen : -1;
      final observedEpoch = _lastRegisterEpoch;
      if (!isClosed) {
        add(PushRegistrationChanged(fid: fid, observedGeneration: observedGen, observedSdkEpoch: observedEpoch));
      }
    });
    _unregSub = _messaging.onUnregisteredFid.listen((_) {
      final observedGen = _deduplicator.generation;
      final observedEpoch = _lastUnregisterEpoch;
      if (!isClosed) {
        add(PushRegistrationChanged(fid: null, observedGeneration: observedGen, observedSdkEpoch: observedEpoch));
      }
    });
    _fgSub = _messaging.onForegroundMessage.listen((msg) {
      if (!isClosed) add(PushForegroundMessageReceived(msg));
    });
    _openSub = _messaging.onMessageOpenedApp.listen((msg) {
      if (!isClosed) add(PushRemoteTapReceived(msg));
    });
  }

  static final RegExp _unsafeLocalRoutePattern = RegExp(
    r'(?:://|^//|\.\.|%2e%2e|%2f%2f|^javascript:|^data:|/admin\b|/superadmin\b)',
    caseSensitive: false,
  );
  static final RegExp _localChatThreadRoutePattern = RegExp(r'^/(?:parent|teacher)/messages/([^/?#]+)$');

  final SystemNotificationService _service;
  final PreferencesStorage _prefs;
  final PushMessagingAdapter _messaging;
  final PushDeviceBindingGateway _bindingGateway;
  final PushConversationAccessVerifier? _verifyConversationAccess;
  final PushDevFidClipboardWriter? _copyDevFid;
  final DateTime Function() _clock;
  final Duration _bindingTimeout;
  final PushEventDeduplicator _deduplicator = PushEventDeduplicator();

  StreamSubscription<String>? _tapSub;
  StreamSubscription<String>? _regSub;
  StreamSubscription<String>? _unregSub;
  StreamSubscription<RawPushMessage>? _fgSub;
  StreamSubscription<RawPushMessage>? _openSub;

  Future<void> _lifecycleChain = Future<void>.value();
  int _sdkOpEpoch = 0;
  int _lastRegisterEpoch = 0;
  int _lastUnregisterEpoch = 0;
  int _activeRegisterGen = -1;
  final Set<int> _pendingBackendRevocations = {};
  bool _hasUnconfirmedBackendRevocation = false;
  PushBackendBindingStatus _lastBackendBindingStatus;

  PushBackendBindingStatus get _effectiveBindingStatus =>
      _hasUnconfirmedBackendRevocation || _pendingBackendRevocations.isNotEmpty
      ? PushBackendBindingStatus.revocationPending
      : _lastBackendBindingStatus;

  int? _activePermissionRequestGen;
  int _permissionRequestSeq = 0;

  PushSessionContext? _session;
  bool _authResolved = false;
  bool _hasInitializedDeviceStatus = false;
  bool _wasClearedSinceLastSession = false;
  String? _registeredFid;
  PushPayloadEnvelope? _deferredTapEnvelope;
  int _deferredTapGeneration = -1;

  Future<T> _enqueueLifecycleOp<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _lifecycleChain = _lifecycleChain.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  void _invalidateActivePermissionRequests() {
    _activePermissionRequestGen = null;
    _permissionRequestSeq++;
  }

  void _enqueueSdkTeardown({
    required bool revokeBackendBinding,
    Completer<PushBackendRevocationStatus>? onCompleted,
    Duration? timeoutOverride,
  }) {
    _activeRegisterGen = -1;
    _registeredFid = null;
    final operation = _lastUnregisterEpoch = ++_sdkOpEpoch;
    _lastBackendBindingStatus = _defaultBindingStatusFor(_bindingGateway);
    final shouldRevokeBackend = revokeBackendBinding && _bindingGateway.isBackendSupported;
    if (shouldRevokeBackend) {
      _pendingBackendRevocations.add(operation);
    }
    final effectiveTimeout = timeoutOverride ?? _bindingTimeout;
    unawaited(
      _enqueueLifecycleOp(() async {
        var status = _bindingGateway.isBackendSupported
            ? PushBackendRevocationStatus.confirmed
            : PushBackendRevocationStatus.unavailable;
        if (shouldRevokeBackend && _pendingBackendRevocations.contains(operation)) {
          status = PushBackendRevocationStatus.pending;
          try {
            status = await _bindingGateway.revokeCurrentDevice().timeout(effectiveTimeout);
          } on Object catch (e) {
            RedactedLogger.log('Push device binding revoke unconfirmed: ${e.runtimeType}', name: 'push');
          }
          if (!isClosed) add(_PushBackendRevocationCompleted(operation: operation, status: status));
        }
        try {
          await _messaging.unregisterInstallation().timeout(effectiveTimeout);
        } on Object catch (e) {
          RedactedLogger.log('Push SDK unregister unconfirmed: ${e.runtimeType}', name: 'push');
        }
        if (onCompleted != null && !onCompleted.isCompleted) {
          onCompleted.complete(status);
        }
      }),
    );
  }

  Future<void> _onStarted(PushNotificationStarted event, Emitter<PushNotificationState> emit) async {
    final tapGeneration = _deduplicator.generation;
    final permission = await _service.getPermissionStatus();
    final localInitialRoute = await _service.consumeInitialRoute();
    final configStatus = await _messaging.ensureInitialized();
    RawPushMessage? remoteInitial;
    if (configStatus == PushConfigStatus.devReady || configStatus == PushConfigStatus.productionApproved) {
      remoteInitial = await _messaging.consumeInitialMessage();
    }
    if (emit.isDone) return;
    _hasInitializedDeviceStatus = true;

    String? resolvedRoute;
    var nextRefreshTick = state.badgeRefreshTick;
    if (tapGeneration == _deduplicator.generation) {
      final safeInitialLocal = _sanitizeLocalPushRoute(localInitialRoute);
      if (safeInitialLocal != null) {
        if (!_authResolved) {
          resolvedRoute = safeInitialLocal;
        } else if (_session != null && _session!.isAuthenticated) {
          resolvedRoute = await _authorizeLocalTapRoute(
            rawRoute: safeInitialLocal,
            session: _session!,
            generation: tapGeneration,
            deduplicator: _deduplicator,
            verifyConversationAccess: _verifyConversationAccess,
          );
          if (emit.isDone) return;
        }
      }
      final envelope = _parseUnseenInitialEnvelope(
        raw: remoteInitial,
        deduplicator: _deduplicator,
        generation: tapGeneration,
        now: _clock(),
      );
      if (envelope != null &&
          (!_authResolved || (_session != null && _needsDeferredParentChildScope(envelope, _session!)))) {
        _deferredTapEnvelope = envelope;
        _deferredTapGeneration = tapGeneration;
      } else if (envelope != null && _session != null && _session!.isAuthenticated) {
        resolvedRoute = await _resolveAuthorizedTapPath(envelope, _session!, tapGeneration);
        if (emit.isDone) return;
        if (resolvedRoute != null) nextRefreshTick++;
      }
    }

    final currentGen = _deduplicator.generation;
    final regStatus = await _syncRegistrationIfEligible(
      configStatus: configStatus,
      permission: permission,
      pushEnabled: state.pushEnabled,
      generation: currentGen,
    );
    if (emit.isDone) return;

    RedactedLogger.log(
      'Push initialized: config=${configStatus.name}, permission=${permission.name}, sdk=${regStatus.name}',
      name: 'push',
    );
    emit(
      state.copyWith(
        configStatus: configStatus,
        permission: permission,
        sdkRegistrationStatus: regStatus,
        pendingRoute: resolvedRoute,
        badgeRefreshTick: nextRefreshTick,
      ),
    );
  }

  Future<void> _onStatusRefreshed(PushNotificationStatusRefreshed event, Emitter<PushNotificationState> emit) async {
    final generation = _deduplicator.generation;
    final permission = await _service.getPermissionStatus();
    final configStatus = await _messaging.ensureInitialized();
    if (emit.isDone || generation != _deduplicator.generation) return;

    final lostPermission =
        !permission.isGranted &&
        (state.hasActiveRegistration ||
            _registeredFid != null ||
            state.sdkRegistrationStatus == PushSdkRegistrationStatus.registering ||
            state.sdkRegistrationStatus == PushSdkRegistrationStatus.registered);
    if (lostPermission) {
      _enqueueSdkTeardown(revokeBackendBinding: true);
      emit(
        state.copyWith(
          configStatus: configStatus,
          permission: permission,
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _effectiveBindingStatus,
        ),
      );
      return;
    }

    final regStatus = await _syncRegistrationIfEligible(
      configStatus: configStatus,
      permission: permission,
      pushEnabled: state.pushEnabled,
      generation: generation,
    );
    if (emit.isDone || generation != _deduplicator.generation) return;

    emit(
      state.copyWith(
        configStatus: configStatus,
        permission: permission,
        sdkRegistrationStatus: regStatus,
        hasActiveRegistration: _registeredFid != null,
        clearMaskedRegistrationTail: _registeredFid == null,
      ),
    );
  }

  Future<void> _onPermissionRequested(
    PushNotificationPermissionRequested event,
    Emitter<PushNotificationState> emit,
  ) async {
    final generation = _deduplicator.generation;
    if (_activePermissionRequestGen == generation) return;
    final requestSeq = ++_permissionRequestSeq;
    _activePermissionRequestGen = generation;
    emit(state.copyWith(requesting: true));

    SystemNotificationPermission permission;
    try {
      permission = await _service.requestPermission();
    } on Object catch (e, st) {
      RedactedLogger.log('Notification permission request failed', name: 'push', error: e, stackTrace: st);
      if (_permissionRequestSeq == requestSeq) {
        _activePermissionRequestGen = null;
        if (!emit.isDone && generation == _deduplicator.generation) {
          emit(state.copyWith(requesting: false));
        }
      }
      return;
    }

    if (_permissionRequestSeq != requestSeq) return;
    _activePermissionRequestGen = null;
    if (emit.isDone || generation != _deduplicator.generation) return;

    if (permission.isGranted) {
      await _persistPushPref(() => _prefs.setPushNotificationsEnabled(true), 'pushEnabled');
      await _persistPushPref(() => _prefs.setPushPromptDismissed(true), 'pushPromptDismissed');
      if (emit.isDone || generation != _deduplicator.generation || _permissionRequestSeq != requestSeq) return;
      final regStatus = await _syncRegistrationIfEligible(
        configStatus: state.configStatus,
        permission: permission,
        pushEnabled: true,
        generation: generation,
      );
      if (emit.isDone || generation != _deduplicator.generation) return;
      emit(
        state.copyWith(
          permission: permission,
          sdkRegistrationStatus: regStatus,
          requesting: false,
          pushEnabled: true,
          promptDismissed: true,
          grantedTick: state.grantedTick + 1,
        ),
      );
      return;
    }
    emit(state.copyWith(permission: permission, requesting: false));
  }

  Future<void> _onPromptDismissed(PushNotificationPromptDismissed event, Emitter<PushNotificationState> emit) async {
    emit(state.copyWith(promptDismissed: true));
    await _persistPushPref(() => _prefs.setPushPromptDismissed(true), 'pushPromptDismissed');
  }

  Future<void> _onMasterToggled(PushNotificationMasterToggled event, Emitter<PushNotificationState> emit) async {
    if (!event.enabled) {
      _invalidateActivePermissionRequests();
      _enqueueSdkTeardown(revokeBackendBinding: true);
      emit(
        state.copyWith(
          pushEnabled: false,
          requesting: false,
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _effectiveBindingStatus,
        ),
      );
      await _persistPushPref(() => _prefs.setPushNotificationsEnabled(false), 'pushEnabled');
      await _service.cancelAll();
      return;
    }
    if (state.permission.canRequestDialog) {
      await _onPermissionRequested(const PushNotificationPermissionRequested(), emit);
      return;
    }
    if (state.permission.needsSystemSettings) {
      await _service.openNotificationSettings();
      return;
    }
    final generation = _deduplicator.generation;
    await _persistPushPref(() => _prefs.setPushNotificationsEnabled(true), 'pushEnabled');
    final regStatus = await _syncRegistrationIfEligible(
      configStatus: state.configStatus,
      permission: state.permission,
      pushEnabled: true,
      generation: generation,
    );
    if (emit.isDone || generation != _deduplicator.generation) return;
    emit(state.copyWith(pushEnabled: true, sdkRegistrationStatus: regStatus));
  }

  Future<void> _onChannelToggled(PushNotificationChannelToggled event, Emitter<PushNotificationState> emit) async {
    final nextChat = event.chatEnabled ?? state.chatPushEnabled;
    final nextSchool = event.schoolEnabled ?? state.schoolPushEnabled;
    emit(state.copyWith(chatPushEnabled: nextChat, schoolPushEnabled: nextSchool));
    if (event.chatEnabled != null) {
      await _persistPushPref(() => _prefs.setChatPushEnabled(nextChat), 'chatPushEnabled');
    }
    if (event.schoolEnabled != null) {
      await _persistPushPref(() => _prefs.setSchoolPushEnabled(nextSchool), 'schoolPushEnabled');
    }
  }

  Future<void> _onSessionUpdated(PushNotificationSessionUpdated event, Emitter<PushNotificationState> emit) async {
    final prev = _session;
    final next = event.session;
    _authResolved = true;

    if (next == null || !next.isAuthenticated) {
      final nextGen = prev != null ? _deduplicator.advanceGeneration() : state.sessionGeneration;
      _wasClearedSinceLastSession = true;
      _session = null;
      _deferredTapEnvelope = null;
      _deferredTapGeneration = -1;
      _invalidateActivePermissionRequests();
      _service.activeConversationId = null;
      final hadSdkActivity =
          _registeredFid != null ||
          _activeRegisterGen >= 0 ||
          state.hasActiveRegistration ||
          state.sdkRegistrationStatus != PushSdkRegistrationStatus.idle;
      if (hadSdkActivity) {
        _enqueueSdkTeardown(revokeBackendBinding: true);
      }
      await _service.cancelAll();
      if (emit.isDone) return;
      if (prev != null || state.pendingRoute != null || state.requesting || hadSdkActivity) {
        emit(
          state.copyWith(
            sessionGeneration: nextGen,
            sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
            hasActiveRegistration: false,
            clearMaskedRegistrationTail: true,
            backendBindingStatus: _effectiveBindingStatus,
            requesting: false,
            clearPendingRoute: true,
          ),
        );
      }
      return;
    }

    final switchedActiveAccount =
        prev != null &&
        (prev.tenantId != next.tenantId ||
            prev.userId != next.userId ||
            prev.role != next.role ||
            prev.position != next.position);
    final reloginAfterClear = prev == null && _wasClearedSinceLastSession;
    _wasClearedSinceLastSession = false;

    final childAuthorizationChanged = didVerifiedParentChildScopeChange(prev, next);
    var generation = _deduplicator.generation;
    var clearPending = childAuthorizationChanged;
    if (switchedActiveAccount || reloginAfterClear || childAuthorizationChanged) {
      generation = _deduplicator.advanceGeneration();
      _deferredTapEnvelope = null;
      _deferredTapGeneration = -1;
      _invalidateActivePermissionRequests();
      if (childAuthorizationChanged && !switchedActiveAccount && _registeredFid != null) {
        _activeRegisterGen = generation;
      }
      if (switchedActiveAccount) {
        clearPending = true;
        _enqueueSdkTeardown(revokeBackendBinding: true);
        await _service.cancelAll();
      }
    }

    _session = next;
    final chatEnabled = next.role.canUseChat && next.isModuleEnabled(TenantModules.chat);
    final notifEnabled = next.isModuleEnabled(TenantModules.notifications);
    if (!chatEnabled && (state.pendingRoute?.contains('/messages') ?? false)) {
      clearPending = true;
    }
    if (!notifEnabled && (state.pendingRoute?.endsWith('/notifications') ?? false)) {
      clearPending = true;
    }

    // Bảo toàn _deferredTapEnvelope qua bước đồng bộ đầu tiên nếu Phụ huynh vẫn đang tải danh sách con.
    PushPayloadEnvelope? deferredToResolve;
    if (!switchedActiveAccount &&
        !reloginAfterClear &&
        _deferredTapEnvelope != null &&
        _deferredTapGeneration == generation) {
      if (!_isEnvelopeStillUnexpired(_deferredTapEnvelope!, _clock)) {
        _deferredTapEnvelope = null;
        _deferredTapGeneration = -1;
      } else if (!_needsDeferredParentChildScope(_deferredTapEnvelope!, next)) {
        deferredToResolve = _deferredTapEnvelope;
        _deferredTapEnvelope = null;
        _deferredTapGeneration = -1;
      }
    } else if (_deferredTapGeneration != generation) {
      _deferredTapEnvelope = null;
      _deferredTapGeneration = -1;
    }

    String? deferredRoute;
    var nextRefreshTick = state.badgeRefreshTick;
    if (!switchedActiveAccount && !reloginAfterClear && !clearPending && state.pendingRoute != null) {
      final authorizedPending = await _authorizeLocalTapRoute(
        rawRoute: state.pendingRoute!,
        session: next,
        generation: generation,
        deduplicator: _deduplicator,
        verifyConversationAccess: _verifyConversationAccess,
      );
      if (emit.isDone || generation != _deduplicator.generation) return;
      if (authorizedPending == null) {
        clearPending = true;
      } else if (authorizedPending != state.pendingRoute) {
        deferredRoute = authorizedPending;
      }
    }
    if (deferredToResolve != null) {
      deferredRoute = await _resolveAuthorizedTapPath(deferredToResolve, next, generation);
      if (emit.isDone || generation != _deduplicator.generation) return;
      if (deferredRoute != null) nextRefreshTick++;
    }

    if (!chatEnabled && !notifEnabled) {
      _enqueueSdkTeardown(revokeBackendBinding: true);
      emit(
        state.copyWith(
          sessionGeneration: generation,
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _effectiveBindingStatus,
          requesting: switchedActiveAccount || reloginAfterClear || childAuthorizationChanged
              ? false
              : state.requesting,
          pendingRoute: deferredRoute,
          clearPendingRoute: clearPending && deferredRoute == null,
          badgeRefreshTick: nextRefreshTick,
        ),
      );
      return;
    }

    // Nếu `_onStarted` vẫn đang đọc quyền OS/cấu hình lần đầu, để `_onStarted` hoàn tất đăng ký ngay khi xong.
    final regStatus = _hasInitializedDeviceStatus
        ? await _syncRegistrationIfEligible(
            configStatus: state.configStatus,
            permission: state.permission,
            pushEnabled: state.pushEnabled,
            generation: generation,
          )
        : state.sdkRegistrationStatus;
    if (emit.isDone || generation != _deduplicator.generation) return;

    emit(
      state.copyWith(
        sessionGeneration: generation,
        sdkRegistrationStatus: regStatus,
        hasActiveRegistration: _registeredFid != null,
        clearMaskedRegistrationTail: _registeredFid == null,
        requesting: switchedActiveAccount || reloginAfterClear || childAuthorizationChanged ? false : state.requesting,
        pendingRoute: deferredRoute,
        clearPendingRoute: clearPending && deferredRoute == null,
        badgeRefreshTick: nextRefreshTick,
      ),
    );
  }

  Future<void> _onSessionCleared(PushNotificationSessionCleared event, Emitter<PushNotificationState> emit) async {
    final alreadyClearedIdle =
        _wasClearedSinceLastSession &&
        _session == null &&
        _registeredFid == null &&
        _activeRegisterGen < 0 &&
        !state.hasActiveRegistration &&
        state.sdkRegistrationStatus == PushSdkRegistrationStatus.idle &&
        _pendingBackendRevocations.isEmpty;
    if (alreadyClearedIdle) {
      final done = event.onTeardownCompleted;
      if (done != null && !done.isCompleted) {
        final resolved = _hasUnconfirmedBackendRevocation
            ? PushBackendRevocationStatus.pending
            : (_bindingGateway.isBackendSupported
                  ? PushBackendRevocationStatus.confirmed
                  : PushBackendRevocationStatus.unavailable);
        done.complete(resolved);
      }
      return;
    }

    final nextGen = _deduplicator.advanceGeneration();
    _session = null;
    _authResolved = true;
    _wasClearedSinceLastSession = true;
    _deferredTapEnvelope = null;
    _deferredTapGeneration = -1;
    _invalidateActivePermissionRequests();
    _service.activeConversationId = null;
    _enqueueSdkTeardown(
      revokeBackendBinding: true,
      onCompleted: event.onTeardownCompleted,
      timeoutOverride: event.teardownTimeout,
    );
    await _service.cancelAll();
    if (emit.isDone) return;
    emit(
      state.copyWith(
        sessionGeneration: nextGen,
        requesting: false,
        sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
        hasActiveRegistration: false,
        clearMaskedRegistrationTail: true,
        backendBindingStatus: _effectiveBindingStatus,
        clearPendingRoute: true,
        clearLastInvalidatedConversationId: true,
      ),
    );
  }

  Future<void> _onTransportEvent(PushTransportEvent event, Emitter<PushNotificationState> emit) async {
    switch (event) {
      case _PushBackendRevocationCompleted(:final operation, :final status):
        _pendingBackendRevocations.remove(operation);
        if (status == PushBackendRevocationStatus.pending) _hasUnconfirmedBackendRevocation = true;
        emit(state.copyWith(backendBindingStatus: _effectiveBindingStatus));
      case PushRegistrationChanged(:final fid, :final observedGeneration, :final observedSdkEpoch):
        await _handleRegistrationChanged(
          fid: fid,
          observedGeneration: observedGeneration,
          observedSdkEpoch: observedSdkEpoch,
          emit: emit,
        );
      case PushForegroundMessageReceived(:final message):
        _handleForegroundMessage(message, emit);
      case PushRemoteTapReceived(:final message):
        await _handleRemoteTap(message, emit);
      case PushLocalRouteTapReceived(:final route):
        final safe = _sanitizeLocalPushRoute(route);
        if (safe == null) return;
        final generation = _deduplicator.generation;
        if (!_authResolved) {
          emit(state.copyWith(pendingRoute: safe));
          return;
        }
        final session = _session;
        if (session == null || !session.isAuthenticated) return;
        final authorized = await _authorizeLocalTapRoute(
          rawRoute: safe,
          session: session,
          generation: generation,
          deduplicator: _deduplicator,
          verifyConversationAccess: _verifyConversationAccess,
        );
        if (emit.isDone || generation != _deduplicator.generation || authorized == null) return;
        emit(state.copyWith(pendingRoute: authorized));
      case PushDevFidCopyRequested():
        final fid = _registeredFid;
        final writer = _copyDevFid;
        if (fid != null && fid.isNotEmpty && writer != null) {
          await writer(fid);
          if (!emit.isDone) emit(state.copyWith(devFidCopiedTick: state.devFidCopiedTick + 1));
        }
    }
  }

  Future<void> _handleRegistrationChanged({
    required String? fid,
    required int observedGeneration,
    required int? observedSdkEpoch,
    required Emitter<PushNotificationState> emit,
  }) async {
    if (observedGeneration != _deduplicator.generation) return;
    final cleanFid = fid?.trim() ?? '';
    if (cleanFid.isEmpty) {
      // Nếu đã có lệnh registerInstallation() mới hơn chạy sau lần unregister cũ -> bỏ qua callback trễ.
      if (observedSdkEpoch != null && observedSdkEpoch < _lastRegisterEpoch) return;
      _registeredFid = null;
      _lastBackendBindingStatus = _defaultBindingStatusFor(_bindingGateway);
      emit(
        state.copyWith(
          sdkRegistrationStatus: PushSdkRegistrationStatus.idle,
          hasActiveRegistration: false,
          clearMaskedRegistrationTail: true,
          backendBindingStatus: _effectiveBindingStatus,
        ),
      );
      return;
    }
    if (observedSdkEpoch != null && observedSdkEpoch < _lastUnregisterEpoch) return;
    if (!_isPushSessionEligibleForSdk(
      configStatus: state.configStatus,
      permission: state.permission,
      pushEnabled: state.pushEnabled,
      session: _session,
    )) {
      return;
    }
    _registeredFid = cleanFid;
    final maskedTail = _maskFidTail(cleanFid);
    var bindingStatus = _defaultBindingStatusFor(_bindingGateway);
    if (_bindingGateway.isBackendSupported) {
      emit(
        state.copyWith(
          sdkRegistrationStatus: PushSdkRegistrationStatus.registered,
          hasActiveRegistration: true,
          maskedRegistrationTail: maskedTail,
          backendBindingStatus: _effectiveBindingStatus == PushBackendBindingStatus.revocationPending
              ? PushBackendBindingStatus.revocationPending
              : PushBackendBindingStatus.linking,
        ),
      );
      bindingStatus = await _enqueueLifecycleOp(() async {
        if (isClosed ||
            observedGeneration != _deduplicator.generation ||
            !_isPushSessionEligibleForSdk(
              configStatus: state.configStatus,
              permission: state.permission,
              pushEnabled: state.pushEnabled,
              session: _session,
            )) {
          return _defaultBindingStatusFor(_bindingGateway);
        }
        try {
          return await _bindingGateway
              .upsertCurrentDevice(
                registrationId: cleanFid,
                localeCode: AppLocale.languageCode,
                notificationsAuthorized: state.permission.isGranted,
              )
              .timeout(_bindingTimeout);
        } on Object catch (e) {
          RedactedLogger.log('Push device binding upsert failed: ${e.runtimeType}', name: 'push');
          return PushBackendBindingStatus.failure;
        }
      });
      if (emit.isDone || observedGeneration != _deduplicator.generation) return;
    }
    _lastBackendBindingStatus = bindingStatus;
    RedactedLogger.log('Push installation active: tail=$maskedTail, backend=${bindingStatus.name}', name: 'push');
    emit(
      state.copyWith(
        sdkRegistrationStatus: PushSdkRegistrationStatus.registered,
        hasActiveRegistration: true,
        maskedRegistrationTail: maskedTail,
        backendBindingStatus: _effectiveBindingStatus,
      ),
    );
  }

  void _handleForegroundMessage(RawPushMessage message, Emitter<PushNotificationState> emit) {
    final session = _session;
    if (session == null || !session.isAuthenticated) return;
    final parsed = PushPayloadParser.parse(message.data, now: _clock());
    final envelope = parsed.envelope;
    if (!parsed.isValid || envelope == null) return;
    if (!isPushEnvelopeAllowedInSession(envelope, session)) return;

    if (envelope.isChatEvent) {
      if (!session.role.canUseChat || !session.isModuleEnabled(TenantModules.chat)) return;
    } else if (!session.isModuleEnabled(TenantModules.notifications)) {
      return;
    }

    final generation = _deduplicator.generation;
    if (!_deduplicator.tryMarkSeen(generation, 'recv:${envelope.eventId}')) return;

    if (envelope.isChatEvent) {
      emit(
        state.copyWith(
          badgeRefreshTick: state.badgeRefreshTick + 1,
          chatInvalidationTick: state.chatInvalidationTick + 1,
          lastInvalidatedConversationId: envelope.conversationId,
          clearLastInvalidatedConversationId: envelope.conversationId == null,
        ),
      );
      return;
    }
    emit(state.copyWith(badgeRefreshTick: state.badgeRefreshTick + 1));
  }

  Future<void> _handleRemoteTap(RawPushMessage message, Emitter<PushNotificationState> emit) async {
    final generation = _deduplicator.generation;
    final parsed = PushPayloadParser.parse(message.data, now: _clock());
    final envelope = parsed.envelope;
    if (!parsed.isValid || envelope == null) return;
    if (!_deduplicator.tryMarkSeen(generation, 'tap:${envelope.eventId}')) return;

    if (!_authResolved) {
      _deferredTapEnvelope = envelope;
      _deferredTapGeneration = generation;
      return;
    }
    final session = _session;
    if (session == null || !session.isAuthenticated) return;

    if (_needsDeferredParentChildScope(envelope, session)) {
      _deferredTapEnvelope = envelope;
      _deferredTapGeneration = generation;
      return;
    }

    final path = await _resolveAuthorizedTapPath(envelope, session, generation);
    if (emit.isDone || generation != _deduplicator.generation || path == null) return;
    emit(state.copyWith(pendingRoute: path, badgeRefreshTick: state.badgeRefreshTick + 1));
  }

  Future<String?> _resolveAuthorizedTapPath(
    PushPayloadEnvelope envelope,
    PushSessionContext session,
    int generation,
  ) async {
    if (!_isEnvelopeStillUnexpired(envelope, _clock)) return null;
    final target = resolvePushTarget(envelope, session);
    if (target == null) return null;

    final convId = envelope.conversationId;
    final verify = _verifyConversationAccess;
    if (envelope.isChatEvent && convId != null && target.path.endsWith('/$convId') && verify != null) {
      final access = await verify(convId);
      if (generation != _deduplicator.generation) return null;
      return switch (access) {
        PushTargetAccessResult.allowed => target.path,
        PushTargetAccessResult.sessionInvalidated => null,
        PushTargetAccessResult.forbiddenOrMissing => _chatListOrInboxFallbackPath(session),
      };
    }
    return target.path;
  }

  Future<PushSdkRegistrationStatus> _syncRegistrationIfEligible({
    required PushConfigStatus configStatus,
    required SystemNotificationPermission permission,
    required bool pushEnabled,
    required int generation,
  }) async {
    if (!_isPushSessionEligibleForSdk(
      configStatus: configStatus,
      permission: permission,
      pushEnabled: pushEnabled,
      session: _session,
    )) {
      return _registeredFid != null ? PushSdkRegistrationStatus.registered : PushSdkRegistrationStatus.idle;
    }
    if (_registeredFid != null && state.sdkRegistrationStatus == PushSdkRegistrationStatus.registered) {
      return PushSdkRegistrationStatus.registered;
    }
    return _enqueueLifecycleOp(() async {
      if (isClosed ||
          generation != _deduplicator.generation ||
          !_isPushSessionEligibleForSdk(
            configStatus: configStatus,
            permission: permission,
            pushEnabled: pushEnabled,
            session: _session,
          )) {
        return PushSdkRegistrationStatus.idle;
      }
      if (_registeredFid != null && _activeRegisterGen == generation) {
        return PushSdkRegistrationStatus.registered;
      }
      _activeRegisterGen = generation;
      _lastRegisterEpoch = ++_sdkOpEpoch;
      final next = await _messaging.registerInstallation();
      if (isClosed ||
          generation != _deduplicator.generation ||
          !_isPushSessionEligibleForSdk(
            configStatus: configStatus,
            permission: permission,
            pushEnabled: pushEnabled,
            session: _session,
          )) {
        if (_activeRegisterGen == generation) {
          _activeRegisterGen = -1;
          _registeredFid = null;
          _lastUnregisterEpoch = ++_sdkOpEpoch;
          await _messaging.unregisterInstallation();
        }
        return PushSdkRegistrationStatus.idle;
      }
      if (_registeredFid != null) return PushSdkRegistrationStatus.registered;
      return next;
    });
  }

  @override
  Future<void> close() async {
    _invalidateActivePermissionRequests();
    await _tapSub?.cancel();
    await _regSub?.cancel();
    await _unregSub?.cancel();
    await _fgSub?.cancel();
    await _openSub?.cancel();
    return super.close();
  }
}

bool _isPushSessionEligibleForSdk({
  required PushConfigStatus configStatus,
  required SystemNotificationPermission permission,
  required bool pushEnabled,
  required PushSessionContext? session,
}) {
  final fcmReady = configStatus == PushConfigStatus.devReady || configStatus == PushConfigStatus.productionApproved;
  if (!fcmReady || session == null || !session.isAuthenticated || !permission.isGranted || !pushEnabled) {
    return false;
  }
  return session.isModuleEnabled(TenantModules.notifications) ||
      (session.role.canUseChat && session.isModuleEnabled(TenantModules.chat));
}

bool _needsDeferredParentChildScope(PushPayloadEnvelope envelope, PushSessionContext session) =>
    requiresVerifiedParentChildScope(envelope, session) && !session.isChildScopeVerified;

PushPayloadEnvelope? _parseUnseenInitialEnvelope({
  required RawPushMessage? raw,
  required PushEventDeduplicator deduplicator,
  required int generation,
  required DateTime now,
}) {
  if (raw == null) return null;
  final parsed = PushPayloadParser.parse(raw.data, now: now);
  final envelope = parsed.envelope;
  if (!parsed.isValid || envelope == null) return null;
  if (!deduplicator.tryMarkSeen(generation, 'tap:${envelope.eventId}')) return null;
  return envelope;
}

bool _isEnvelopeStillUnexpired(PushPayloadEnvelope envelope, DateTime Function() clock) {
  final exp = envelope.expiresAt;
  if (exp == null) return true;
  return exp.isAfter(clock().toUtc());
}

PushBackendBindingStatus _defaultBindingStatusFor(PushDeviceBindingGateway gateway) =>
    gateway.isBackendSupported ? PushBackendBindingStatus.unlinked : PushBackendBindingStatus.unavailable;

String _maskFidTail(String fid) => fid.length >= 8 ? '••••${fid.substring(fid.length - 4)}' : '••••';

String? _sanitizeLocalPushRoute(String? raw) {
  final cleaned = raw?.trim() ?? '';
  if (cleaned.isEmpty || !cleaned.startsWith('/') || PushNotificationBloc._unsafeLocalRoutePattern.hasMatch(cleaned)) {
    return null;
  }
  return cleaned;
}

Future<String?> _authorizeLocalTapRoute({
  required String rawRoute,
  required PushSessionContext session,
  required int generation,
  required PushEventDeduplicator deduplicator,
  required PushConversationAccessVerifier? verifyConversationAccess,
}) async {
  final safe = _sanitizeLocalPushRoute(rawRoute);
  if (safe == null) return null;
  if (safe.contains('/messages')) {
    if (!session.role.canUseChat || !session.isModuleEnabled(TenantModules.chat)) return null;
    final match = PushNotificationBloc._localChatThreadRoutePattern.firstMatch(safe);
    final convId = match?.group(1);
    if (convId != null && convId.isNotEmpty && verifyConversationAccess != null) {
      final access = await verifyConversationAccess(convId);
      if (generation != deduplicator.generation) return null;
      return switch (access) {
        PushTargetAccessResult.allowed => safe,
        PushTargetAccessResult.sessionInvalidated => null,
        PushTargetAccessResult.forbiddenOrMissing => _chatListOrInboxFallbackPath(session),
      };
    }
    return safe;
  }
  if (safe.endsWith('/notifications') && !session.isModuleEnabled(TenantModules.notifications)) {
    return null;
  }
  return safe;
}

String? _chatListOrInboxFallbackPath(PushSessionContext session) {
  if (session.role.canUseChat && session.isModuleEnabled(TenantModules.chat)) {
    return session.role.name == 'teacher' ? '/teacher/messages' : '/parent/messages';
  }
  return resolvePushTarget(
    const PushPayloadEnvelope(version: '1', type: 'notification.refresh', eventId: 'fallback_evt'),
    session,
  )?.path;
}

Future<void> _persistPushPref(Future<void> Function() write, String key) async {
  try {
    await write();
  } on Object catch (e, st) {
    RedactedLogger.log('Failed to persist push preference: $key', name: 'push', error: e, stackTrace: st);
  }
}
