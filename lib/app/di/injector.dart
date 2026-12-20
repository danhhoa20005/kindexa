import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/errors/failure.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/network_info.dart';
import '../../core/network/redacted_log_interceptor.dart';
import '../../core/network/retry_policy.dart';
import '../../core/platform/home_screen_widget_service.dart';
import '../../core/platform/system_notification_service.dart';
import '../../core/session/session_events.dart';
import '../../core/storage/pending_write_marker_storage.dart';
import '../../core/storage/preferences_storage.dart';
import '../../core/storage/token_storage.dart';
import '../../features/attendance/domain/entities/attendance_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/leave_requests/domain/repositories/leave_request_repository.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/bloc/push_notification_bloc.dart';
import '../config/app_config.dart';
import '../shell/unread_badges_bloc.dart';
import 'feature_modules.dart';

/// Composition root: nơi DUY NHẤT nối các lớp triển khai với interface.
///
/// NOTE: Domain/presentation không truy cập GetIt trực tiếp ngoài lớp
/// `*_module.dart` và các widget cung cấp BLoC (BlocProvider create).
final GetIt sl = GetIt.instance;

Future<void>? _configureInFlight;

/// Dọn dẹp toàn bộ đăng ký DI (bao gồm đóng `Dio`, `SessionEvents`, v.v.) trước khi thử lại khởi tạo (`OPS-02`).
Future<void> resetDependencies() async {
  final pending = _configureInFlight;
  if (pending != null) {
    try {
      await pending;
    } on Object catch (_) {
      // Lỗi của lượt khởi tạo trước đã được chuyển tới caller gốc; tiếp tục reset sạch.
    }
  }
  await sl.reset();
}

/// Đăng ký DI theo cơ chế single-flight, tự dọn dẹp trạng thái dở dang khi retry (`OPS-02` / `OPS-NEW-003`).
Future<void> configureDependencies(
  AppConfig config, {
  TokenStorage? tokenStorage,
  PendingWriteMarkerStorage? pendingWriteMarkerStorage,
  NetworkInfo? networkInfo,
  Future<SharedPreferences> Function()? preferencesLoader,
}) {
  final existing = _configureInFlight;
  if (existing != null) return existing;
  final future = _configureDependenciesInternal(
    config,
    tokenStorage: tokenStorage,
    pendingWriteMarkerStorage: pendingWriteMarkerStorage,
    networkInfo: networkInfo,
    preferencesLoader: preferencesLoader,
  );
  _configureInFlight = future;
  return future.whenComplete(() {
    if (identical(_configureInFlight, future)) {
      _configureInFlight = null;
    }
  });
}

Future<void> _configureDependenciesInternal(
  AppConfig config, {
  TokenStorage? tokenStorage,
  PendingWriteMarkerStorage? pendingWriteMarkerStorage,
  NetworkInfo? networkInfo,
  Future<SharedPreferences> Function()? preferencesLoader,
}) async {
  await sl.reset();
  try {
    final prefs = await (preferencesLoader ?? SharedPreferences.getInstance)();
    final preferencesStorage = await SharedPreferencesStorage.open(prefs);
    sl
      ..registerSingleton<AppConfig>(config)
      ..registerSingleton<PreferencesStorage>(preferencesStorage)
      ..registerSingleton<TokenStorage>(tokenStorage ?? SecureTokenStorage())
      ..registerSingleton<PendingWriteMarkerStorage>(pendingWriteMarkerStorage ?? SecurePendingWriteMarkerStorage())
      ..registerLazySingleton<ScopedPendingWriteTracker>(
        () => ScopedPendingWriteTracker(
          storage: sl<PendingWriteMarkerStorage>(),
          accountResolver: () {
            if (!sl.isRegistered<AuthBloc>()) return null;
            final session = sl<AuthBloc>().state.session;
            if (session == null) return null;
            return (tenantId: session.tenant.id, userId: session.user.id);
          },
        ),
      )
      ..registerSingleton<SessionEvents>(SessionEvents(), dispose: (e) => e.dispose())
      ..registerSingleton<NetworkInfo>(networkInfo ?? ConnectivityNetworkInfo())
      ..registerLazySingleton<HomeScreenWidgetService>(MethodChannelHomeScreenWidgetService.new);

    final dio = Dio(
      BaseOptions(
        baseUrl: config.apiBaseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        // SECURITY: không theo redirect tự động để token không đi tới host khác.
        followRedirects: false,
      ),
    );
    dio.interceptors.addAll([
      AuthInterceptor(tokenStorage: sl<TokenStorage>(), apiUri: config.apiUri),
      RetryPolicyInterceptor(dio: dio),
      // SECURITY: tắt hoàn toàn HTTP logger trong release build và production.
      if (!kReleaseMode && !config.isProduction) RedactedLogInterceptor(),
    ]);
    final sessionEvents = sl<SessionEvents>();
    final client = ApiClient(dio)
      ..onUnauthorized = sessionEvents.notifyExpired
      ..onModuleGateDesync = sessionEvents.notifyModuleGateDesync
      ..onMaintenance = sessionEvents.notifyMaintenance;
    sl
      ..registerSingleton<Dio>(dio, dispose: (d) => d.close(force: true))
      ..registerSingleton<ApiClient>(client, dispose: (c) => c.cancelAll());

    registerFeatureModules(sl);

    if (sl.isRegistered<AttendanceLeaveLookup>()) {
      sl.unregister<AttendanceLeaveLookup>();
    }
    sl.registerLazySingleton<AttendanceLeaveLookup>(() {
      return ({required classroomId, required dateKey, cancellation}) async {
        if (!sl.isRegistered<LeaveRequestRepository>()) return const {};
        final repo = sl<LeaveRequestRepository>();
        final (approvedRes, pendingRes) = await (
          repo.getLeaveRequests(status: 'approved', cancellation: cancellation),
          repo.getLeaveRequests(status: 'pending', cancellation: cancellation),
        ).wait;
        final combined = [...?approvedRes.valueOrNull, ...?pendingRes.valueOrNull];
        if (combined.isEmpty) return const {};
        final map = <String, AttendanceLeaveNotice>{};
        for (final item in combined) {
          if (item.studentId.isEmpty || !item.coversDateKey(dateKey)) continue;
          if (item.status != 'approved' && item.status != 'pending') continue;
          final existing = map[item.studentId];
          if (existing != null && existing.isApproved) continue;
          map[item.studentId] = AttendanceLeaveNotice(
            studentId: item.studentId,
            status: item.status,
            reason: item.reason.trim(),
          );
        }
        return map;
      };
    });

    // MF-21 / MTEST-18: Xác minh quyền đọc cuộc trò chuyện qua REST API thật trước khi mở màn hội thoại từ push.
    if (sl.isRegistered<PushConversationAccessVerifier>()) {
      sl.unregister<PushConversationAccessVerifier>();
    }
    sl.registerLazySingleton<PushConversationAccessVerifier>(() {
      return (conversationId) async {
        final result = await sl<ChatRepository>().getConversation(conversationId);
        final failure = result.failureOrNull;
        if (failure == null) return PushTargetAccessResult.allowed;
        if (failure.isSessionInvalidated) return PushTargetAccessResult.sessionInvalidated;
        if (failure is ForbiddenFailure || failure is NotFoundFailure) {
          return PushTargetAccessResult.forbiddenOrMissing;
        }
        return PushTargetAccessResult.allowed;
      };
    });

    // HN-021: BLoC đếm chưa đọc cấp phiên (thông báo + tin nhắn) + thông báo đẩy ngoài màn hình.
    if (sl.isRegistered<UnreadBadgesBloc>()) sl.unregister<UnreadBadgesBloc>();
    sl.registerFactory<UnreadBadgesBloc>(
      () => UnreadBadgesBloc(
        notificationsRepository: sl<NotificationsRepository>(),
        chatRepository: sl<ChatRepository>(),
        notificationService: sl.isRegistered<SystemNotificationService>() ? sl<SystemNotificationService>() : null,
        preferences: sl<PreferencesStorage>(),
        pollInterval: const Duration(seconds: 25),
      ),
    );
  } on Object {
    await sl.reset();
    rethrow;
  }
}
