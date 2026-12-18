import 'dart:async';

import 'package:flutter/services.dart';

/// Trạng thái cấp quyền thông báo hệ thống ngoài màn hình của thiết bị.
enum SystemNotificationPermission {
  /// Người dùng chưa từng được hỏi quyền (`POST_NOTIFICATIONS` / `UNUserNotificationCenter`).
  notDetermined,

  /// Đã cấp quyền hiển thị thông báo ngoài màn hình.
  granted,

  /// Đã cấp quyền tạm thời không làm phiền trên iOS (`UNAuthorizationStatus.provisional`).
  provisional,

  /// Đã từ chối lần đầu nhưng hệ điều hành vẫn cho phép hỏi lại hộp thoại chuẩn.
  denied,

  /// Đã khóa quyền ở cấp hệ điều hành — cần mở Cài đặt thông báo của máy để bật lại.
  permanentlyDenied,

  /// Môi trường không hỗ trợ kênh thông báo hệ thống (ví dụ chạy trong widget test).
  unsupported;

  bool get isGranted =>
      this == SystemNotificationPermission.granted || this == SystemNotificationPermission.provisional;
  bool get canRequestDialog =>
      this == SystemNotificationPermission.notDetermined || this == SystemNotificationPermission.denied;
  bool get needsSystemSettings => this == SystemNotificationPermission.permanentlyDenied;

  static SystemNotificationPermission fromCode(String? raw) {
    return switch (raw) {
      'granted' => SystemNotificationPermission.granted,
      'provisional' => SystemNotificationPermission.provisional,
      'notDetermined' => SystemNotificationPermission.notDetermined,
      'denied' => SystemNotificationPermission.denied,
      'permanentlyDenied' => SystemNotificationPermission.permanentlyDenied,
      _ => SystemNotificationPermission.unsupported,
    };
  }
}

/// Phân loại kênh thông báo hệ thống để áp dụng mức ưu tiên phù hợp trên Android/iOS.
enum SystemNotificationChannel {
  /// Kênh tin nhắn trực tiếp giữa Phụ huynh và Giáo viên chủ nhiệm (`hn_chat_v1`).
  chat('chat'),

  /// Kênh thông báo vận hành lớp học, đón trả trẻ và thông tin từ nhà trường (`hn_general_v1`).
  school('school');

  const SystemNotificationChannel(this.code);
  final String code;
}

/// Hợp đồng cầu nối thông báo đẩy cấp hệ điều hành (thanh trạng thái, màn hình khóa & nhấn mở route).
abstract interface class SystemNotificationService {
  /// ID cuộc trò chuyện đang hiển thị trực tiếp trên màn hình (để không bắn đè banner lên bàn phím).
  String? get activeConversationId;
  set activeConversationId(String? value);

  /// Luồng phát đường dẫn điều hướng mỗi khi người dùng chạm vào thông báo ngoài màn hình.
  Stream<String> get onNotificationTapRoute;

  Future<SystemNotificationPermission> getPermissionStatus();

  Future<SystemNotificationPermission> requestPermission();

  Future<void> openNotificationSettings();

  Future<void> show({
    required int id,
    required SystemNotificationChannel channel,
    required String title,
    required String body,
    String? route,
    String? tag,
  });

  Future<void> cancelByTag(String tag, {int? id});

  Future<void> cancelAll();

  Future<String?> consumeInitialRoute();

  void dispose();
}

/// Triển khai [SystemNotificationService] qua `MethodChannel` native Kotlin/Swift.
///
/// SECURITY:
/// - Không bao giờ lưu nội dung thông báo xuống đĩa.
/// - Mọi cuộc gọi đều bắt riêng [MissingPluginException] / [PlatformException] để an toàn tuyệt đối
///   trong môi trường kiểm thử tự động hoặc nền tảng không hỗ trợ.
class MethodChannelSystemNotificationService implements SystemNotificationService {
  MethodChannelSystemNotificationService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName) {
    _attachNativeCallbackIfReady();
  }

  static const String channelName = 'vn.kindexa.app/system_notifications';

  final MethodChannel _channel;
  final StreamController<String> _tapController = StreamController<String>.broadcast();
  bool _handlerAttached = false;

  void _attachNativeCallbackIfReady() {
    if (_handlerAttached) return;
    try {
      _channel.setMethodCallHandler(_handleNativeCallback);
      _handlerAttached = true;
    } on Object {
      // Môi trường Dart thuần chưa khởi tạo ServicesBinding.
    }
  }

  @override
  String? activeConversationId;

  @override
  Stream<String> get onNotificationTapRoute => _tapController.stream;

  Future<Object?> _handleNativeCallback(MethodCall call) async {
    if (call.method == 'onNotificationTap') {
      final rawArgs = call.arguments;
      if (rawArgs is Map<Object?, Object?>) {
        final route = rawArgs['route'];
        if (route is String && route.trim().isNotEmpty && !_tapController.isClosed) {
          _tapController.add(route.trim());
        }
      }
    }
    return null;
  }

  @override
  Future<SystemNotificationPermission> getPermissionStatus() async {
    try {
      final raw = await _channel.invokeMethod<String>('getPermissionStatus');
      return SystemNotificationPermission.fromCode(raw);
    } on MissingPluginException {
      // Môi trường widget test hoặc nền tảng chưa gắn native channel.
      return SystemNotificationPermission.unsupported;
    } on PlatformException {
      return SystemNotificationPermission.denied;
    }
  }

  @override
  Future<SystemNotificationPermission> requestPermission() async {
    try {
      final raw = await _channel.invokeMethod<String>('requestPermission');
      return SystemNotificationPermission.fromCode(raw);
    } on MissingPluginException {
      return SystemNotificationPermission.unsupported;
    } on PlatformException {
      return SystemNotificationPermission.denied;
    }
  }

  @override
  Future<void> openNotificationSettings() async {
    try {
      await _channel.invokeMethod<void>('openNotificationSettings');
    } on MissingPluginException {
      // Bỏ qua an toàn khi chạy trong môi trường test.
    } on PlatformException {
      // Không làm văng lỗi giao diện nếu ROM tùy biến chặn intent cài đặt.
    }
  }

  @override
  Future<void> show({
    required int id,
    required SystemNotificationChannel channel,
    required String title,
    required String body,
    String? route,
    String? tag,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty && trimmedBody.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('showNotification', <String, Object?>{
        'id': id & 0x7fffffff,
        'channel': channel.code,
        'title': trimmedTitle,
        'body': trimmedBody,
        if (route != null && route.trim().isNotEmpty) 'route': route.trim(),
        if (tag != null && tag.trim().isNotEmpty) 'tag': tag.trim(),
      });
    } on MissingPluginException {
      // Bỏ qua an toàn trong môi trường test.
    } on PlatformException {
      // Bỏ qua nếu hệ điều hành thu hồi quyền giữa chừng.
    }
  }

  @override
  Future<void> cancelByTag(String tag, {int? id}) async {
    final trimmed = tag.trim();
    if (trimmed.isEmpty) return;
    try {
      await _channel.invokeMethod<void>('cancelByTag', <String, Object?>{
        'tag': trimmed,
        'id': (id ?? trimmed.hashCode) & 0x7fffffff,
      });
    } on MissingPluginException {
      // Bỏ qua an toàn trong môi trường test.
    } on PlatformException {
      // Không làm gián đoạn luồng đọc tin nhắn khi hủy thông báo lỗi.
    }
  }

  @override
  Future<void> cancelAll() async {
    try {
      await _channel.invokeMethod<void>('cancelAll');
    } on MissingPluginException {
      // Bỏ qua an toàn trong môi trường test.
    } on PlatformException {
      // Không chặn luồng đăng xuất khi hệ điều hành báo lỗi hủy thông báo.
    }
  }

  @override
  Future<String?> consumeInitialRoute() async {
    try {
      final raw = await _channel.invokeMethod<String>('consumeInitialRoute');
      final trimmed = raw?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  void dispose() {
    if (_handlerAttached) {
      try {
        _channel.setMethodCallHandler(null);
      } on Object {
        // Bỏ qua nếu binding đã đóng khi kết thúc test.
      }
    }
    unawaited(_tapController.close());
  }
}
