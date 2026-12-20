import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/platform/fcm_push_messaging_adapter.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/notifications/notifications_module.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/push_notification_bloc.dart';

class _Api extends Mock implements ApiClient {}

class _Prefs extends Mock implements PreferencesStorage {}

class _Gateway extends Mock implements PushDeviceBindingGateway {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GetIt scope;
  late SessionEvents sessions;
  setUp(() {
    sessions = SessionEvents();
    scope = GetIt.asNewInstance()
      ..registerSingleton<SessionEvents>(sessions)
      ..registerSingleton<ApiClient>(_Api())
      ..registerSingleton<PreferencesStorage>(_Prefs());
  });
  tearDown(() async {
    await scope.reset();
    await sessions.dispose();
  });

  test('Đổi vai trò dùng hộp thư độc lập và không kích hoạt FCM khi chưa cấu hình', () async {
    registerNotificationsModule(scope);
    final teacher = scope<NotificationsBloc>();
    final parent = scope<NotificationsBloc>();
    addTearDown(teacher.close);
    addTearDown(parent.close);
    expect(parent, isNot(same(teacher)));
    expect(scope<PushMessagingAdapter>(), isA<NoopPushMessagingAdapter>());
    expect(scope<PushDeviceBindingGateway>().isBackendSupported, isFalse);
    final push = scope<PushNotificationBloc>();
    final generation = push.state.sessionGeneration;
    final changed = push.stream.firstWhere((s) => s.sessionGeneration > generation);
    await sessions.runPreLogoutTeardowns(timeout: const Duration(seconds: 2));
    await changed.timeout(const Duration(seconds: 2));
    expect(push.state.sessionGeneration, greaterThan(generation));
    final cleared = push.state.sessionGeneration;
    await sessions.runPreLogoutTeardowns(timeout: const Duration(seconds: 2));
    expect(push.state.sessionGeneration, cleared);
    expect(push.state.pendingRoute, isNull);
    expect(push.state.hasActiveRegistration, isFalse);
  });

  test('Đăng xuất trước khi mở hộp thư vẫn thu hồi liên kết thiết bị', () async {
    final gateway = _Gateway();
    when(() => gateway.isBackendSupported).thenReturn(true);
    when(gateway.revokeCurrentDevice).thenAnswer((_) async => PushBackendRevocationStatus.confirmed);
    scope.registerSingleton<PushDeviceBindingGateway>(gateway);
    registerNotificationsModule(scope);
    await sessions.runPreLogoutTeardowns(timeout: const Duration(seconds: 2));
    verify(gateway.revokeCurrentDevice).called(1);
  });
}
