import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/localization/app_locale.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/platform/system_notification_service.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/widgets/lucian_popup_toast.dart';
import 'package:school_mobile/core/widgets/lucian_send_button.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:school_mobile/features/chat/presentation/widgets/chat_safety_dialog.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/widgets/push_permission_banner.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/widgets/account_preferences_card.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockSystemNotificationService extends Mock implements SystemNotificationService {}

class _MockChatRepository extends Mock implements ChatRepository, ChatUnreadDetailsRepository {}

class _MockNotificationsRepository extends Mock implements NotificationsRepository {}

class _MockPushBloc extends MockBloc<PushNotificationEvent, PushNotificationState> implements PushNotificationBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

class _FakePushMessagingAdapter implements PushMessagingAdapter {
  _FakePushMessagingAdapter({this.registerResult = PushSdkRegistrationStatus.registering, this.initialMessage});

  @override
  final PushConfigStatus initialConfigStatus = PushConfigStatus.devReady;
  PushConfigStatus initResult = PushConfigStatus.devReady;
  PushSdkRegistrationStatus registerResult;
  RawPushMessage? initialMessage;
  Completer<PushSdkRegistrationStatus>? pendingRegisterCompleter;

  int ensureInitCalls = 0;
  int consumeInitialCalls = 0;
  int registerCalls = 0;
  int unregisterCalls = 0;

  final StreamController<String> registeredCtrl = StreamController<String>.broadcast();
  final StreamController<String> unregisteredCtrl = StreamController<String>.broadcast();
  final StreamController<RawPushMessage> foregroundCtrl = StreamController<RawPushMessage>.broadcast();
  final StreamController<RawPushMessage> openedCtrl = StreamController<RawPushMessage>.broadcast();

  @override
  Stream<String> get onRegisteredFid => registeredCtrl.stream;

  @override
  Stream<String> get onUnregisteredFid => unregisteredCtrl.stream;

  @override
  Stream<RawPushMessage> get onForegroundMessage => foregroundCtrl.stream;

  @override
  Stream<RawPushMessage> get onMessageOpenedApp => openedCtrl.stream;

  @override
  Future<PushConfigStatus> ensureInitialized() async {
    ensureInitCalls++;
    return initResult;
  }

  @override
  Future<RawPushMessage?> consumeInitialMessage() async {
    consumeInitialCalls++;
    final msg = initialMessage;
    initialMessage = null;
    return msg;
  }

  @override
  Future<PushSdkRegistrationStatus> registerInstallation() async {
    registerCalls++;
    if (pendingRegisterCompleter != null) {
      return pendingRegisterCompleter!.future;
    }
    return registerResult;
  }

  @override
  Future<void> unregisterInstallation() async {
    unregisterCalls++;
  }

  @override
  Future<void> dispose() async {
    await registeredCtrl.close();
    await unregisteredCtrl.close();
    await foregroundCtrl.close();
    await openedCtrl.close();
  }
}

class _SpyUnavailableBindingGateway extends UnavailablePushDeviceBindingGateway {
  _SpyUnavailableBindingGateway();

  int upsertCalls = 0;
  int revokeCalls = 0;

  @override
  Future<PushBackendBindingStatus> upsertCurrentDevice({
    required String registrationId,
    required String localeCode,
    required bool notificationsAuthorized,
  }) async {
    upsertCalls++;
    return super.upsertCurrentDevice(
      registrationId: registrationId,
      localeCode: localeCode,
      notificationsAuthorized: notificationsAuthorized,
    );
  }

  @override
  Future<PushBackendRevocationStatus> revokeCurrentDevice() async {
    revokeCalls++;
    return PushBackendRevocationStatus.unavailable;
  }
}

const String _validConvId = '65f000000000000000000042';
const String _otherConvId = '65f000000000000000000099';

PushSessionContext _parentSession({
  String tenantId = 'tenant-a',
  String userId = 'parent-1',
  Set<String> enabledModules = const {
    TenantModules.notifications,
    TenantModules.chat,
    TenantModules.attendance,
    TenantModules.dailyCare,
    TenantModules.pickups,
    TenantModules.finance,
  },
  bool moduleGateConfigured = true,
  Set<String>? allowedStudentIds = const {'stu-1'},
}) => PushSessionContext(
  tenantId: tenantId,
  userId: userId,
  role: UserRole.parent,
  enabledModules: enabledModules,
  moduleGateConfigured: moduleGateConfigured,
  allowedStudentIds: allowedStudentIds,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(SystemNotificationChannel.chat);
  });

  group('MTEST-01..27 — Mobile-First Chat & FCM Acceptance Suite', () {
    late _MockSystemNotificationService notifService;
    late SharedPreferences rawPrefs;
    late SharedPreferencesStorage prefs;
    late StreamController<String> localTapCtrl;
    String? activeConvId;
    SystemNotificationPermission currentOsPermission = SystemNotificationPermission.granted;

    setUp(() async {
      AppLocale.setLanguageCode('vi');
      SharedPreferences.setMockInitialValues({});
      rawPrefs = await SharedPreferences.getInstance();
      prefs = SharedPreferencesStorage(rawPrefs);
      notifService = _MockSystemNotificationService();
      localTapCtrl = StreamController<String>.broadcast();
      activeConvId = null;
      currentOsPermission = SystemNotificationPermission.granted;

      when(() => notifService.onNotificationTapRoute).thenAnswer((_) => localTapCtrl.stream);
      when(() => notifService.getPermissionStatus()).thenAnswer((_) async => currentOsPermission);
      when(() => notifService.requestPermission()).thenAnswer((_) async => currentOsPermission);
      when(() => notifService.consumeInitialRoute()).thenAnswer((_) async => null);
      when(() => notifService.openNotificationSettings()).thenAnswer((_) async {});
      when(() => notifService.cancelAll()).thenAnswer((_) async {});
      when(() => notifService.cancelByTag(any(), id: any(named: 'id'))).thenAnswer((_) async {});
      when(() => notifService.activeConversationId).thenAnswer((_) => activeConvId);
      when(() => notifService.activeConversationId = any()).thenAnswer((inv) {
        activeConvId = inv.positionalArguments.first as String?;
        return null;
      });
      when(
        () => notifService.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      RedactedLogger.debugSink = null;
      await localTapCtrl.close();
    });

    test('MTEST-01: Build thiếu Firebase config, cờ FCM_ENABLED=false mặc định và khóa cứng ở production', () async {
      final devDefault = AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:5000');
      expect(devDefault.fcmEnabled, isFalse);

      final prodUnapproved = AppConfig.parse(
        env: 'prod',
        baseUrl: 'https://api.hoanang.vn',
        isReleaseMode: true,
        fcmEnabled: 'true',
      );
      expect(prodUnapproved.fcmEnabled, isFalse);
      expect(prodUnapproved.fcmProdApproved, isFalse);

      final prodApproved = AppConfig.parse(
        env: 'prod',
        baseUrl: 'https://api.hoanang.vn',
        isReleaseMode: true,
        fcmEnabled: 'true',
        fcmProdApproved: 'true',
      );
      expect(prodApproved.fcmEnabled, isTrue);
      expect(prodApproved.fcmProdApproved, isTrue);

      final bloc = PushNotificationBloc(notificationService: notifService, preferences: prefs);
      addTearDown(bloc.close);
      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.configStatus, PushConfigStatus.disabled);
      expect(bloc.state.sdkRegistrationStatus, PushSdkRegistrationStatus.idle);
      expect(bloc.state.hasActiveRegistration, isFalse);
    });

    test('MTEST-02: Firebase init lỗi hoặc thiếu Google Play Services không crash hay treo startup', () async {
      final realUnconfiguredAdapter = FcmPushMessagingAdapter(fcmEnabled: true);
      addTearDown(realUnconfiguredAdapter.dispose);

      final status = await realUnconfiguredAdapter.ensureInitialized();
      expect(status, PushConfigStatus.unavailable);
      expect(await realUnconfiguredAdapter.registerInstallation(), PushSdkRegistrationStatus.unavailable);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: realUnconfiguredAdapter,
      );
      addTearDown(bloc.close);
      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.configStatus, PushConfigStatus.unavailable);
      expect(bloc.state.sdkRegistrationStatus, PushSdkRegistrationStatus.idle);
    });

    test('MTEST-03: Permission deny hoặc chưa đăng nhập không spam quyền và không đăng ký FID', () async {
      currentOsPermission = SystemNotificationPermission.denied;
      final adapter = _FakePushMessagingAdapter();
      final gateway = _SpyUnavailableBindingGateway();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        bindingGateway: gateway,
      );
      addTearDown(bloc.close);

      // Chưa đăng nhập + permission denied.
      bloc
        ..add(const PushNotificationStarted())
        ..add(const PushNotificationSessionUpdated(null));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(adapter.registerCalls, 0);

      // Đã đăng nhập nhưng permission vẫn denied -> không tự hỏi hộp thoại OS và không gọi register().
      bloc.add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(() => notifService.requestPermission());
      expect(adapter.registerCalls, 0);
      expect(gateway.upsertCalls, 0);
    });

    test('MTEST-04: Permission đổi trong Cài đặt máy đồng bộ đúng trạng thái khi app resume', () async {
      currentOsPermission = SystemNotificationPermission.permanentlyDenied;
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.permission, SystemNotificationPermission.permanentlyDenied);
      expect(adapter.registerCalls, 0);

      // Người dùng bật quyền trong OS Settings rồi quay lại app.
      currentOsPermission = SystemNotificationPermission.granted;
      bloc.add(const PushNotificationStatusRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      adapter.registeredCtrl.add('fid_resumed_1234');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.permission, SystemNotificationPermission.granted);
      expect(bloc.state.hasActiveRegistration, isTrue);

      // Người dùng tắt quyền trong OS Settings -> tự hủy đăng ký FID.
      currentOsPermission = SystemNotificationPermission.permanentlyDenied;
      bloc.add(const PushNotificationStatusRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.permission, SystemNotificationPermission.permanentlyDenied);
      expect(bloc.state.hasActiveRegistration, isFalse);
      expect(adapter.unregisterCalls, 1);
    });

    test('MTEST-05: Đăng ký khi APNs chưa sẵn sàng hoặc SDK chưa hỗ trợ trả unavailable, không giả ID', () async {
      final adapter = _FakePushMessagingAdapter(registerResult: PushSdkRegistrationStatus.unavailable);
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.sdkRegistrationStatus, PushSdkRegistrationStatus.unavailable);
      expect(bloc.state.hasActiveRegistration, isFalse);
    });

    test('MTEST-06 & MTEST-07: FID callback nhiều lần / rotation không gọi API giả và không báo linked', () async {
      final adapter = _FakePushMessagingAdapter();
      final gateway = _SpyUnavailableBindingGateway();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        bindingGateway: gateway,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      adapter.registeredCtrl
        ..add('fid_alpha_0001')
        ..add('fid_alpha_0001')
        ..add('fid_rotated_0002');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(adapter.registerCalls, 1);
      expect(bloc.state.sdkRegistrationStatus, PushSdkRegistrationStatus.registered);
      expect(bloc.state.hasActiveRegistration, isTrue);
      expect(bloc.state.backendBindingStatus, PushBackendBindingStatus.unavailable);
      expect(bloc.state.isServerPushConnected, isFalse);
      expect(gateway.upsertCalls, 0);

      final endpointsSource = File('lib/core/network/api_endpoints.dart').readAsStringSync();
      expect(endpointsSource.contains('/push/devices/current'), isTrue);
      // Backend route/authorization behavior is verified by the separate pinned
      // backend acceptance job, never by optional source-token checks here.
    });

    test('MTEST-08: Foreground push generic chỉ phát tín hiệu refresh REST, không tự cộng badge +1', () async {
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      adapter.foregroundCtrl.add(
        const RawPushMessage(data: {'v': '1', 'type': 'notification.refresh', 'eventId': 'evt_fg_generic_01'}),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.badgeRefreshTick, 1);
      verifyNever(
        () => notifService.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      );
    });

    test('MTEST-09: Push khi đang mở đúng thread tương ứng không bắn banner trùng và refresh qua REST', () async {
      activeConvId = _validConvId;
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final chatRepo = _MockChatRepository();
      final notifRepo = _MockNotificationsRepository();
      when(
        () => notifRepo.getNotifications(
          page: any(named: 'page'),
          limit: any(named: 'limit'),
          unreadOnly: any(named: 'unreadOnly'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(NotificationPage(items: [], unreadCount: 0, page: 1, hasMore: false)),
      );
      when(() => chatRepo.getUnreadSnapshot(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => Result.success(
          UnreadChatSnapshot(
            total: 1,
            conversations: [
              UnreadConversationSummary(
                conversationId: _validConvId,
                count: 1,
                latestAt: DateTime.utc(2026, 12, 7, 5),
                senderName: 'Cô Lan',
                studentName: 'Minh Anh',
              ),
            ],
          ),
        ),
      );

      final unreadBloc = UnreadBadgesBloc(
        notificationsRepository: notifRepo,
        chatRepository: chatRepo,
        notificationService: notifService,
        preferences: prefs,
      );
      addTearDown(unreadBloc.close);

      // Baseline lần 1.
      unreadBloc
        ..add(const UnreadSessionContextUpdated(role: UserRole.parent, allowedStudentIds: {'stu-1'}))
        ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final pushBloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(pushBloc.close);

      pushBloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      adapter.foregroundCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_active_thread_01',
            'conversationId': _validConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(pushBloc.state.chatInvalidationTick, 1);
      expect(pushBloc.state.lastInvalidatedConversationId, _validConvId);

      // Đồng bộ lại UnreadBadgesBloc khi đang mở đúng thread -> tuyệt đối không gọi service.show().
      unreadBloc.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verifyNever(
        () => notifService.show(
          id: any(named: 'id'),
          channel: any(named: 'channel'),
          title: any(named: 'title'),
          body: any(named: 'body'),
          route: any(named: 'route'),
          tag: any(named: 'tag'),
        ),
      );
    });

    test('MTEST-10: Background handler nhận payload malformed/lỗi không crash, không lưu đĩa hay log PII', () async {
      final logs = <String>[];
      RedactedLogger.debugSink = ({required message, required name, error, stackTrace}) {
        logs.add('$name:$message:${error ?? ''}');
      };

      final malformedOk = await handleBackgroundPushData(
        data: {'v': '999', 'secretBody': 'Bé Minh Anh OTP 482910'},
        initializeFirebase: () async {},
      );
      expect(malformedOk, isFalse);

      final initThrowsOk = await handleBackgroundPushData(
        data: {'v': '1', 'eventId': 'evt_bg_01'},
        initializeFirebase: () async => throw StateError('Firebase missing'),
      );
      expect(initThrowsOk, isFalse);

      final validOk = await handleBackgroundPushData(
        data: {'v': '1', 'eventId': 'evt_bg_02'},
        initializeFirebase: () async {},
      );
      expect(validOk, isTrue);
      expect(rawPrefs.getKeys(), isEmpty);
      expect(logs.join('\n').contains('482910'), isFalse);
      expect(logs.join('\n').contains('Minh Anh'), isFalse);
    });

    test('MTEST-11: Cold start tap trước auth/router ready đợi xác thực, không tự login hay đổi tenant', () async {
      final adapterAuthed = _FakePushMessagingAdapter(
        initialMessage: const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_cold_01',
            'conversationId': _validConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      addTearDown(adapterAuthed.dispose);

      final blocAuthed = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapterAuthed,
        verifyConversationAccess: (_) async => PushTargetAccessResult.allowed,
      );
      addTearDown(blocAuthed.close);

      // Lúc Splash đang kiểm tra token: chưa có session -> chưa phát pendingRoute.
      blocAuthed.add(const PushNotificationStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(blocAuthed.state.pendingRoute, isNull);

      // Sau khi AuthBloc xác thực xong đúng tenant-a -> mới phát pendingRoute an toàn.
      blocAuthed.add(PushNotificationSessionUpdated(_parentSession(tenantId: 'tenant-a')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(blocAuthed.state.pendingRoute, '/parent/messages/$_validConvId');

      // Trường hợp cold start nhưng người dùng CHƯA đăng nhập -> hủy đích chờ, ở lại Login.
      final adapterLoggedOut = _FakePushMessagingAdapter(
        initialMessage: const RawPushMessage(
          data: {'v': '1', 'type': 'pickup.updated', 'eventId': 'evt_cold_logged_out', 'tenantId': 'tenant-a'},
        ),
      );
      addTearDown(adapterLoggedOut.dispose);
      final blocLoggedOut = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapterLoggedOut,
      );
      addTearDown(blocLoggedOut.close);

      blocLoggedOut
        ..add(const PushNotificationStarted())
        ..add(const PushNotificationSessionUpdated(null));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(blocLoggedOut.state.pendingRoute, isNull);
    });

    test('MTEST-12: getInitialMessage và onMessageOpenedApp đến cùng eventId chỉ điều hướng đúng 1 lần', () async {
      const sameMsg = RawPushMessage(
        data: {'v': '1', 'type': 'pickup.updated', 'eventId': 'evt_dup_tap_01', 'tenantId': 'tenant-a'},
      );
      final adapter = _FakePushMessagingAdapter(initialMessage: sameMsg);
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(PushNotificationSessionUpdated(_parentSession()))
        ..add(const PushNotificationStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.pendingRoute, '/parent/pickup');
      expect(bloc.state.badgeRefreshTick, 1);

      bloc.add(const PushNotificationPendingRouteConsumed());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.pendingRoute, isNull);

      // Cùng eventId bắn lặp qua onMessageOpenedApp -> bị chặn bởi deduplicator.
      adapter.openedCtrl.add(sameMsg);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.pendingRoute, isNull);
      expect(bloc.state.badgeRefreshTick, 1);
    });

    test('MTEST-13: Unknown type, version lạ, hết hạn expiresAt, URL ngoài và traversal đều bị từ chối', () async {
      final now = DateTime.utc(2026, 12, 7, 10);
      expect(
        PushPayloadParser.parse({'v': '2', 'type': 'pickup.updated', 'eventId': 'evt_bad_v'}, now: now).status,
        PushPayloadParseStatus.unsupportedVersion,
      );
      expect(
        PushPayloadParser.parse({'v': '1', 'type': 'shell.exec', 'eventId': 'evt_bad_t'}, now: now).status,
        PushPayloadParseStatus.unknownType,
      );
      expect(
        PushPayloadParser.parse({
          'v': '1',
          'type': 'pickup.updated',
          'eventId': 'evt_expired',
          'expiresAt': '2026-12-07T09:55:00Z',
        }, now: now).status,
        PushPayloadParseStatus.expired,
      );
      expect(
        PushPayloadParser.parse({
          'v': '1',
          'type': 'pickup.updated',
          'eventId': 'evt_ext_url',
          'url': 'https://evil.example/steal',
        }, now: now).status,
        PushPayloadParseStatus.unsafeTarget,
      );
      expect(
        PushPayloadParser.parse({
          'v': '1',
          'type': 'chat.message.created',
          'eventId': 'evt_bad_conv',
          'conversationId': '../../admin/secrets',
        }, now: now).status,
        PushPayloadParseStatus.unsafeTarget,
      );
    });

    test('MTEST-14: Event của tenant A hoặc học sinh lạ khi đang ở tenant B bị chặn hoàn toàn', () async {
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(
          PushNotificationSessionUpdated(_parentSession(tenantId: 'tenant-b', allowedStudentIds: const {'stu-b1'})),
        );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      adapter.foregroundCtrl.add(
        const RawPushMessage(
          data: {'v': '1', 'type': 'attendance.updated', 'eventId': 'evt_cross_tenant', 'tenantId': 'tenant-a'},
        ),
      );
      adapter.openedCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'care.updated',
            'eventId': 'evt_cross_student',
            'tenantId': 'tenant-b',
            'studentId': 'stu-other-family',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.badgeRefreshTick, 0);
      expect(bloc.state.pendingRoute, isNull);
    });

    test('MTEST-15: Logout trong khi callback FID hoặc kiểm tra quyền thread đang chờ sẽ bỏ kết quả cũ', () async {
      final verifyCompleter = Completer<PushTargetAccessResult>();
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        verifyConversationAccess: (_) => verifyCompleter.future,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final oldGen = bloc.state.sessionGeneration;

      // Người dùng chạm push -> đang chờ API getConversation xác minh quyền.
      adapter.openedCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_inflight_logout',
            'conversationId': _validConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Đăng xuất trước khi request hoàn tất.
      bloc.add(const PushNotificationSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Request cũ và FID callback cũ hoàn tất trễ -> phải bị bỏ qua hoàn toàn.
      verifyCompleter.complete(PushTargetAccessResult.allowed);
      bloc.add(PushRegistrationChanged(fid: 'fid_stale_after_logout', observedGeneration: oldGen));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.pendingRoute, isNull);
      expect(bloc.state.hasActiveRegistration, isFalse);
      expect(adapter.unregisterCalls, 1);
    });

    test('MTEST-16: Login lại cùng user hoặc đổi vai trò làm tăng generation, không dùng lại callback cũ', () async {
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession(userId: 'user-same')));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final genFirstLogin = bloc.state.sessionGeneration;

      bloc.add(const PushNotificationSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      final genAfterLogout = bloc.state.sessionGeneration;
      expect(genAfterLogout, greaterThan(genFirstLogin));

      // Đăng nhập lại chính user-same -> generation tiếp tục tăng mới.
      bloc.add(PushNotificationSessionUpdated(_parentSession(userId: 'user-same')));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      final genSecondLogin = bloc.state.sessionGeneration;
      expect(genSecondLogin, greaterThan(genAfterLogout));

      // Callback FID từ generation đầu bị từ chối.
      bloc.add(PushRegistrationChanged(fid: 'fid_from_gen1', observedGeneration: genFirstLogin));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.hasActiveRegistration, isFalse);
    });

    test('MTEST-17: Module chat hoặc notifications tắt giữa phiên chặn route và dừng listener/registration', () async {
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      adapter.registeredCtrl.add('fid_active_modules');
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.hasActiveRegistration, isTrue);

      // Tắt cả chat và notifications giữa phiên -> hủy đăng ký FID và từ chối push chat.
      bloc.add(PushNotificationSessionUpdated(_parentSession(enabledModules: const {TenantModules.attendance})));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.hasActiveRegistration, isFalse);
      expect(adapter.unregisterCalls, 1);

      adapter.foregroundCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_chat_off',
            'conversationId': _validConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.chatInvalidationTick, 0);

      // Kiểm chứng RouteGuard chuyển `/parent/messages/:id` sang `/module-unavailable` khi chat bị tắt.
      const authChatOff = AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'p1', username: 'ph1', fullName: 'PH 1', role: UserRole.parent, rawRole: 'parent'),
          tenant: Tenant(
            id: 'tenant-a',
            code: 'HN',
            name: 'Kindexa',
            status: 'active',
            enabledModules: [TenantModules.attendance],
            moduleGateConfigured: true,
          ),
        ),
      );
      expect(resolveRedirect(authChatOff, '/parent/messages/$_validConvId'), AppPaths.moduleUnavailable);
    });

    test('MTEST-18: API kiểm tra hội thoại trả 403/404 hoặc 401 không lộ dữ liệu và fallback an toàn', () async {
      var nextAccess = PushTargetAccessResult.forbiddenOrMissing;
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        verifyConversationAccess: (_) async => nextAccess,
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // 403/404 -> không mở thread trái quyền, lùi an toàn về danh sách tin nhắn `/parent/messages`.
      adapter.openedCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_403_thread',
            'conversationId': _otherConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.pendingRoute, '/parent/messages');
      bloc.add(const PushNotificationPendingRouteConsumed());

      // 401 sessionInvalidated -> bỏ hoàn toàn đích điều hướng.
      nextAccess = PushTargetAccessResult.sessionInvalidated;
      adapter.openedCtrl.add(
        const RawPushMessage(
          data: {
            'v': '1',
            'type': 'chat.message.created',
            'eventId': 'evt_401_thread',
            'conversationId': _validConvId,
            'tenantId': 'tenant-a',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.pendingRoute, isNull);
    });

    test(
      'MTEST-19, MTEST-20 & MTEST-21: Timeout unknown-write, poll+push đồng thời không trùng tin và dừng poll khi ẩn',
      () async {
        final chatRepo = _MockChatRepository();
        final t0 = DateTime.now().toUtc().subtract(const Duration(seconds: 30));
        final m1 = ChatMessage(id: 'm1', senderId: 'gv1', body: 'Chào phụ huynh', createdAt: t0);
        final m2Saved = ChatMessage(
          id: 'm2_srv',
          senderId: 'p1',
          body: 'Bé hôm nay ngoan không cô?',
          createdAt: t0.add(const Duration(seconds: 20)),
        );
        final m3Reply = ChatMessage(
          id: 'm3_srv',
          senderId: 'gv1',
          body: 'Bé ăn hết suất chiều ạ',
          createdAt: t0.add(const Duration(seconds: 30)),
        );

        when(() => chatRepo.getConversation('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            Conversation(
              id: 'c1',
              otherUserId: 'gv1',
              otherName: 'Cô Lan',
              studentId: 'stu-1',
              studentName: 'Minh Anh',
            ),
          ),
        );
        var fetchStep = 0;
        when(() => chatRepo.getMessages('c1', before: null, limit: 30, cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async {
              fetchStep++;
              if (fetchStep == 1) return Result.success(MessageBatch(items: [m1], hasMore: false));
              if (fetchStep <= 3) {
                // Cố tình trả thứ tự lộn xộn và lặp ID để kiểm chứng khử trùng + sắp xếp thời gian (MTEST-20).
                return Result.success(MessageBatch(items: [m3Reply, m1, m2Saved, m3Reply], hasMore: false));
              }
              return const Result.failure(NetworkFailure());
            });
        when(() => chatRepo.markRead('c1', upTo: any(named: 'upTo'))).thenAnswer((_) async => const Result.success(1));
        when(() => chatRepo.sendMessage('c1', m2Saved.body))
            .thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));

        final threadBloc = ChatThreadBloc(
          getConversation: GetConversation(chatRepo),
          getMessages: GetMessages(chatRepo),
          sendMessage: SendMessage(chatRepo),
          editMessage: EditMessage(chatRepo),
          deleteMessage: DeleteMessage(chatRepo),
          markRead: MarkConversationRead(chatRepo),
          chatRepository: chatRepo,
          pollInterval: const Duration(seconds: 30),
        );
        addTearDown(threadBloc.close);

        threadBloc.add(const ChatThreadStarted(conversationId: 'c1', myUserId: 'p1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(threadBloc.isPollingActive, isTrue);

        // MTEST-19: Gửi tin bị timeout -> chuyển sang DeliveryState.unknown, KHÔNG tự retry POST.
        threadBloc.add(ChatMessageSubmitted(m2Saved.body));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verify(() => chatRepo.sendMessage('c1', m2Saved.body)).called(1);
        expect(threadBloc.state.items.last.delivery, DeliveryState.unknown);

        // MTEST-20: Poll và tín hiệu push ChatThreadExternalInvalidated kích hoạt đồng thời ->
        // khử trùng ID, sắp xếp đúng m1 -> m2_srv -> m3_srv, tự gỡ bản unknown trùng và không gán readAt giả.
        threadBloc
          ..add(const ChatPollTicked())
          ..add(const ChatThreadExternalInvalidated(conversationId: 'c1'));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(threadBloc.state.items.map((i) => i.message.id).toList(), ['m1', 'm2_srv', 'm3_srv']);
        expect(threadBloc.state.items.every((i) => !i.isLocal), isTrue);
        expect(threadBloc.state.items[1].message.readAt, isNull);

        // MTEST-21: Đưa màn hình xuống nền -> timer polling dừng ngay lập tức, không rò rỉ.
        threadBloc.add(const ChatThreadVisibilityChanged(visible: false));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(threadBloc.isPollingActive, isFalse);
      },
    );

    testWidgets('MTEST-22, MTEST-23 & MTEST-25: 320dp @ 200%, VI/EN, Light/Dark, Semantics >=48dp và UI trung thực', (
      tester,
    ) async {
      final pushBloc = _MockPushBloc();
      final pushStream = StreamController<PushNotificationState>.broadcast();
      addTearDown(pushStream.close);
      const initialPushState = PushNotificationState(permission: SystemNotificationPermission.notDetermined);
      whenListen(pushBloc, pushStream.stream, initialState: initialPushState);
      when(() => pushBloc.state).thenReturn(initialPushState);

      final settingsBloc = _MockSettingsBloc();
      when(() => settingsBloc.state).thenReturn(const SettingsState());

      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        clearLucianPopupToasts();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final semanticsHandle = tester.ensureSemantics();
      try {
        for (final locale in const [Locale('vi'), Locale('en')]) {
          for (final brightness in const [Brightness.light, Brightness.dark]) {
            await tester.pumpWidget(
              MultiBlocProvider(
                providers: [
                  BlocProvider<PushNotificationBloc>.value(value: pushBloc),
                  BlocProvider<SettingsBloc>.value(value: settingsBloc),
                ],
                child: MaterialApp(
                  locale: locale,
                  theme: AppTheme.build(RoleTheme.parent, brightness),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates: AppLocalizations.localizationsDelegates,
                  builder: (ctx, child) => MediaQuery(
                    data: MediaQuery.of(ctx).copyWith(
                      textScaler: const TextScaler.linear(2.0),
                      viewInsets: const EdgeInsets.only(bottom: 180),
                    ),
                    child: child!,
                  ),
                  home: Scaffold(
                    body: SingleChildScrollView(
                      child: Column(
                        children: [
                          const PushPermissionBanner(),
                          const AccountPreferencesCard(settings: SettingsState()),
                          ChatComposer(
                            conversationId: 'conv-a11y',
                            sending: false,
                            onCancelEdit: () {},
                            onSubmitEdit: (_, _) {},
                            onSubmit: (_) {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        }

        // MTEST-23: Kiểm tra nút gửi LucianSendButton trong ChatComposer đạt vùng chạm >= 48dp và có nhãn Semantics.
        final sendBtnFinder = find.byType(LucianSendButton);
        expect(sendBtnFinder, findsOneWidget);
        final sendButtonBox = tester.getSize(sendBtnFinder);
        expect(sendButtonBox.width, greaterThanOrEqualTo(48));
        expect(sendButtonBox.height, greaterThanOrEqualTo(48));
        expect(tester.getSemantics(sendBtnFinder).label.trim(), isNotEmpty);

        // Cấp quyền -> Settings phải ghi rõ thông báo đẩy từ xa đang chờ máy chủ trường (MTEST-07 / MTEST-25),
        // tuyệt đối không hiện "Connected to school server push notifications" giả.
        const grantedPushState = PushNotificationState(
          configStatus: PushConfigStatus.devReady,
          sdkRegistrationStatus: PushSdkRegistrationStatus.registered,
          hasActiveRegistration: true,
          maskedRegistrationTail: '••••7wZ0',
          permission: SystemNotificationPermission.granted,
          promptDismissed: true,
          grantedTick: 1,
        );
        when(() => pushBloc.state).thenReturn(grantedPushState);
        pushStream.add(grantedPushState);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        clearLucianPopupToasts();
        await tester.pumpAndSettle();

        expect(find.textContaining('Remote background alerts'), findsOneWidget);
        expect(find.text('Connected to school notifications'), findsNothing);
        // Tuyệt đối không lộ từ ngữ kiểm thử / dev / FCM / FID trên giao diện người dùng.
        for (final forbiddenUiWord in ['FCM', 'FID', 'Dev', 'kiểm thử', 'thử nghiệm']) {
          expect(find.textContaining(forbiddenUiWord), findsNothing, reason: 'UI leaked $forbiddenUiWord');
        }

        // MTEST-25: Hộp thoại an toàn Chat chỉ hướng dẫn kênh nhà trường & lưu trữ, không có nút Report/Block giả.
        final navContext = tester.element(find.byType(AccountPreferencesCard));
        unawaited(showChatSafetyDialog(navContext));
        await tester.pumpAndSettle();
        expect(find.text('Block user'), findsNothing);
        expect(find.text('Report message'), findsNothing);
        Navigator.of(navContext).pop();
        await tester.pumpAndSettle();
      } finally {
        semanticsHandle.dispose();
      }
    });

    test('MTEST-24 & MTEST-27: Kiểm tra tĩnh bảo mật SDK, manifest, plist, signing fail-closed và che log FID', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec.contains('firebase_core:'), isTrue);
      expect(pubspec.contains('firebase_messaging:'), isTrue);
      for (final forbiddenSdk in [
        'firebase_analytics',
        'firebase_crashlytics',
        'cloud_firestore',
        'firebase_auth',
        'firebase_database',
        'firebase_storage',
        'cloud_functions',
      ]) {
        expect(pubspec.contains('$forbiddenSdk:'), isFalse, reason: 'Forbidden SDK $forbiddenSdk');
      }

      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest.contains('firebase_messaging_auto_init_enabled'), isTrue);
      expect(manifest.contains('firebase_analytics_collection_enabled'), isTrue);
      expect(manifest.contains('firebase_messaging_installation_id_enabled'), isTrue);
      expect(manifest.contains('hn_general_v1'), isTrue);
      expect(manifest.contains('@drawable/ic_stat_kindexa'), isTrue);

      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle.contains('applicationId = "vn.kindexa.app"'), isTrue);
      expect(gradle.contains('useLegacyPackaging = false'), isTrue);
      expect(gradle.contains('SECURITY (HN-005)'), isTrue);

      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(infoPlist.contains('<key>FirebaseMessagingAutoInitEnabled</key>'), isTrue);
      expect(infoPlist.contains('<key>FirebaseMessagingInstallationIdEnabled</key>'), isTrue);
      expect(infoPlist.contains('<key>NSAllowsArbitraryLoads</key>'), isTrue);

      final privacyManifest = File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
      expect(privacyManifest.contains('NSPrivacyCollectedDataTypeDeviceID'), isTrue);

      final appDelegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(appDelegate.contains('FlutterImplicitEngineDelegate'), isTrue);
      expect(appDelegate.contains('NativePrivacyShieldManager'), isTrue);
      expect(appDelegate.contains('gcm.message_id'), isTrue);

      // Cấm nhúng FCM HTTP v1 sender hoặc private key trong lib/.
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        final src = file.readAsStringSync();
        expect(src.contains('fcm.googleapis.com'), isFalse, reason: file.path);
        expect(src.contains('BEGIN PRIVATE KEY'), isFalse, reason: file.path);
      }

      final redacted = RedactedLogger.redact(
        'fid=fcm_install_secret_999 registrationId="reg_abc" fcmToken: tok_xyz Mã OTP đón bé: 654321',
      );
      expect(redacted.contains('fcm_install_secret_999'), isFalse);
      expect(redacted.contains('reg_abc'), isFalse);
      expect(redacted.contains('tok_xyz'), isFalse);
      expect(redacted.contains('654321'), isFalse);
    });

    test('MTEST-26: Hồi quy định tuyến push qua allowlist cho các vai trò và chức danh phụ (VP / Support)', () {
      const pickupEvt = PushPayloadEnvelope(
        version: '1',
        type: 'pickup.updated',
        eventId: 'evt_role_pickup',
        tenantId: 't1',
      );
      const leaveEvt = PushPayloadEnvelope(
        version: '1',
        type: 'leave.requested',
        eventId: 'evt_role_leave',
        tenantId: 't1',
      );
      const financeEvt = PushPayloadEnvelope(
        version: '1',
        type: 'tuition.updated',
        eventId: 'evt_role_fin',
        tenantId: 't1',
      );

      // Bảo vệ trực cổng -> /guard/gate; nhân sự y tế/hỗ trợ không trực cổng -> /guard/home.
      final guardGate = resolvePushTarget(
        pickupEvt,
        const PushSessionContext(tenantId: 't1', userId: 'g1', role: UserRole.guard),
      );
      expect(guardGate?.path, '/guard/gate');

      final nurseSupport = resolvePushTarget(
        pickupEvt,
        const PushSessionContext(tenantId: 't1', userId: 'g2', role: UserRole.guard, position: 'nurse'),
      );
      expect(nurseSupport?.path, '/guard/home');

      // Hiệu phó (vice_principal) nhận leave.requested -> /principal/approvals; Hiệu trưởng -> /principal/operations.
      final vpLeave = resolvePushTarget(
        leaveEvt,
        const PushSessionContext(tenantId: 't1', userId: 'pr2', role: UserRole.principal, position: 'vice_principal'),
      );
      expect(vpLeave?.path, '/principal/approvals');

      // Giáo viên nhận tuition.updated (ngoài quyền vai trò) -> lùi về hộp thư thông báo `/teacher/notifications`.
      final teacherFinanceFallback = resolvePushTarget(
        financeEvt,
        const PushSessionContext(tenantId: 't1', userId: 'gv1', role: UserRole.teacher),
      );
      expect(teacherFinanceFallback?.path, '/teacher/notifications');
    });

    test('M2-READY: FCM_DEV_TEST fail-closed, sao chép FID đã che an toàn và xóa sạch khi đăng xuất', () async {
      // 1. Cờ FCM_DEV_TEST bị khóa cứng ở staging, production, release hoặc khi FCM_ENABLED=false.
      expect(AppConfig.parse(env: 'dev', baseUrl: 'http://127.0.0.1:4000', fcmDevTest: 'true').fcmDevTest, isFalse);
      expect(
        AppConfig.parse(
          env: 'staging',
          baseUrl: 'https://staging.hoanang.vn',
          fcmEnabled: 'true',
          fcmDevTest: 'true',
        ).fcmDevTest,
        isFalse,
      );
      expect(
        AppConfig.parse(
          env: 'prod',
          baseUrl: 'https://api.hoanang.vn',
          fcmEnabled: 'true',
          fcmProdApproved: 'true',
          fcmDevTest: 'true',
        ).fcmDevTest,
        isFalse,
      );
      expect(
        AppConfig.parse(
          env: 'dev',
          baseUrl: 'https://api.hoanang.vn',
          isReleaseMode: true,
          fcmEnabled: 'true',
          fcmProdApproved: 'true',
          fcmDevTest: 'true',
        ).fcmDevTest,
        isFalse,
      );
      expect(
        AppConfig.parse(
          env: 'dev',
          baseUrl: 'http://127.0.0.1:4000',
          fcmEnabled: 'true',
          fcmDevTest: 'true',
        ).fcmDevTest,
        isTrue,
      );

      // 2. Gradle plugin com.google.gms.google-services áp dụng có điều kiện khi có google-services.json.
      final settingsGradle = File('android/settings.gradle.kts').readAsStringSync();
      final appGradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(settingsGradle.contains('id("com.google.gms.google-services")'), isTrue);
      expect(appGradle.contains('if (file("google-services.json").exists())'), isTrue);

      // 3. Ghi chẩn đoán vào RedactedLogger (chỉ hiện đuôi 4 ký tự đã che trong log, không lộ FID thô).
      final logs = <String>[];
      RedactedLogger.debugSink = ({required message, required name, error, stackTrace}) {
        logs.add('$name:$message');
      };
      final copiedFids = <String>[];
      final adapter = _FakePushMessagingAdapter();
      addTearDown(adapter.dispose);

      final bloc = PushNotificationBloc(
        notificationService: notifService,
        preferences: prefs,
        messagingAdapter: adapter,
        copyDevFidToClipboard: (fid) async => copiedFids.add(fid),
      );
      addTearDown(bloc.close);

      bloc
        ..add(const PushNotificationStarted())
        ..add(PushNotificationSessionUpdated(_parentSession()));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      const rawSecretFid = 'f3k9mP2xQ8vL1nR4tY7wZ0';
      adapter.registeredCtrl.add(rawSecretFid);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.hasActiveRegistration, isTrue);
      expect(bloc.state.maskedRegistrationTail, '••••7wZ0');
      expect(bloc.state.toString().contains(rawSecretFid), isFalse);
      expect(logs.join('\n').contains('tail=••••7wZ0'), isTrue);
      expect(logs.join('\n').contains(rawSecretFid), isFalse);

      bloc.add(const PushDevFidCopyRequested());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(copiedFids, [rawSecretFid]);
      expect(bloc.state.devFidCopiedTick, 1);

      // Đăng xuất -> xóa sạch FID trong RAM và maskedRegistrationTail, không cho sao chép lại.
      bloc.add(const PushNotificationSessionCleared());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.hasActiveRegistration, isFalse);
      expect(bloc.state.maskedRegistrationTail, isNull);

      bloc.add(const PushDevFidCopyRequested());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(copiedFids.length, 1);
    });
  });
}
