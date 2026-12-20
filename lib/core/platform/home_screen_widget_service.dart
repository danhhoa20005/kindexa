import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';

/// Sắc thái ngữ nghĩa cho thẻ tiện ích ngoài màn hình chính.
enum HomeWidgetTone {
  /// Xanh lá: trẻ đã đến lớp, đã bàn giao an toàn hoặc lớp đủ sĩ số.
  positive('positive'),

  /// Vàng hổ phách: còn trẻ chưa điểm danh hoặc đang chờ cập nhật đầu giờ.
  warning('warning'),

  /// Đỏ san hô: trẻ vắng mặt hôm nay.
  danger('danger'),

  /// Trung tính xanh ngọc nhạt: chưa đăng nhập hoặc vai trò hành chính nội bộ.
  neutral('neutral');

  const HomeWidgetTone(this.code);
  final String code;
}

/// Hai mẫu kích thước tiện ích màn hình chính của Kindexa.
enum HomeWidgetKind {
  /// Thẻ Hôm nay chi tiết (`4×2` trên Android / `.systemMedium` trên iOS).
  todayCard('today'),

  /// Ô trạng thái gọn nhẹ (`2×2` trên Android / `.systemSmall` trên iOS).
  compactTile('compact');

  const HomeWidgetKind(this.code);
  final String code;
}

final RegExp _sensitiveDigitsPattern = RegExp(r'\b\d{6,15}\b');
final RegExp _multiWhitespacePattern = RegExp(r'\s+');
final RegExp _unsafeWidgetRoutePattern = RegExp(
  r'(?:://|^//|\.\.|%2e|%2f|^javascript:|^data:|^file:|/admin\b|/superadmin\b)',
  caseSensitive: false,
);

/// Làm sạch văn bản tự do trước khi xuất ra tiện ích ngoài màn hình:
/// - Gộp dòng xuống hàng/khoảng trắng thừa.
/// - Che mọi dãy từ 6 chữ số liên tiếp trở lên (chống lộ mã OTP đón trẻ hoặc số điện thoại).
/// - Cắt gọn an toàn theo [maxLength].
String sanitizeHomeWidgetFreeText(String? raw, {int maxLength = 72}) {
  if (raw == null) return '';
  final collapsed = raw.replaceAll(_multiWhitespacePattern, ' ').replaceAll(_sensitiveDigitsPattern, '•••').trim();
  if (collapsed.length <= maxLength) return collapsed;
  return '${collapsed.substring(0, maxLength - 1).trimRight()}…';
}

/// Chỉ chấp nhận đường dẫn nội bộ tương đối hợp lệ bắt đầu bằng `/`.
String sanitizeHomeWidgetRoute(String? raw, {String fallback = '/login'}) {
  final cleaned = raw?.trim() ?? '';
  if (cleaned.isEmpty || !cleaned.startsWith('/') || _unsafeWidgetRoutePattern.hasMatch(cleaned)) {
    return fallback;
  }
  return cleaned;
}

/// Gói dữ liệu đã làm sạch (không chứa OTP, SĐT hay ghi chú y tế/dị ứng nhạy cảm)
/// để đồng bộ xuống tiện ích màn hình chính Android `AppWidget` và iOS `WidgetKit`.
final class HomeWidgetSnapshot extends Equatable {
  HomeWidgetSnapshot({
    required String roleKind,
    required String title,
    String subtitle = '',
    required String badgeLabel,
    required this.tone,
    required String metricText,
    String primaryLine = '',
    String secondaryLine = '',
    String updatedLabel = '',
    required String cardRoute,
    String? action1Label,
    String? action1Route,
    String? action2Label,
    String? action2Route,
  }) : roleKind = _clampPlain(roleKind, 24),
       title = sanitizeHomeWidgetFreeText(title, maxLength: 44),
       subtitle = sanitizeHomeWidgetFreeText(subtitle, maxLength: 56),
       badgeLabel = sanitizeHomeWidgetFreeText(badgeLabel, maxLength: 28),
       metricText = sanitizeHomeWidgetFreeText(metricText, maxLength: 24),
       primaryLine = sanitizeHomeWidgetFreeText(primaryLine, maxLength: 78),
       secondaryLine = sanitizeHomeWidgetFreeText(secondaryLine, maxLength: 78),
       updatedLabel = _clampPlain(updatedLabel, 32),
       cardRoute = sanitizeHomeWidgetRoute(cardRoute),
       action1Label = _optionalLabel(action1Label),
       action1Route = _optionalRoute(action1Label, action1Route),
       action2Label = _optionalLabel(action2Label),
       action2Route = _optionalRoute(action2Label, action2Route);

  final String roleKind;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final HomeWidgetTone tone;
  final String metricText;
  final String primaryLine;
  final String secondaryLine;
  final String updatedLabel;
  final String cardRoute;
  final String? action1Label;
  final String? action1Route;
  final String? action2Label;
  final String? action2Route;

  static String _clampPlain(String raw, int maxLen) {
    final trimmed = raw.replaceAll(_multiWhitespacePattern, ' ').trim();
    if (trimmed.length <= maxLen) return trimmed;
    return '${trimmed.substring(0, maxLen - 1).trimRight()}…';
  }

  static String? _optionalLabel(String? label) {
    final cleaned = sanitizeHomeWidgetFreeText(label, maxLength: 20);
    return cleaned.isEmpty ? null : cleaned;
  }

  static String? _optionalRoute(String? label, String? route) {
    if (_optionalLabel(label) == null) return null;
    final cleaned = sanitizeHomeWidgetRoute(route, fallback: '');
    return cleaned.isEmpty ? null : cleaned;
  }

  Map<String, Object?> toChannelMap() => <String, Object?>{
    'roleKind': roleKind,
    'title': title,
    'subtitle': subtitle,
    'badgeLabel': badgeLabel,
    'tone': tone.code,
    'metricText': metricText,
    'primaryLine': primaryLine,
    'secondaryLine': secondaryLine,
    'updatedLabel': updatedLabel,
    'cardRoute': cardRoute,
    'action1Label': action1Label,
    'action1Route': action1Route,
    'action2Label': action2Label,
    'action2Route': action2Route,
  };

  @override
  List<Object?> get props => [
    roleKind,
    title,
    subtitle,
    badgeLabel,
    tone,
    metricText,
    primaryLine,
    secondaryLine,
    updatedLabel,
    cardRoute,
    action1Label,
    action1Route,
    action2Label,
    action2Route,
  ];
}

/// Hợp đồng đồng bộ và quản lý tiện ích màn hình chính cấp hệ điều hành.
abstract interface class HomeScreenWidgetService {
  /// Đẩy gói dữ liệu mới xuống tiện ích Android/iOS (tự bỏ qua nếu không đổi so với lần gần nhất).
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot);

  /// Xóa sạch ngay lập tức mọi dữ liệu học sinh/lớp học ngoài màn hình khi đăng xuất hoặc hết phiên.
  Future<void> clear();

  /// Kiểm tra launcher hiện tại có hỗ trợ hộp thoại ghim nhanh tiện ích từ trong ứng dụng không.
  Future<bool> isPinSupported();

  /// Yêu cầu hệ điều hành mở hộp thoại ghim tiện ích [kind] ra màn hình chính.
  Future<bool> requestPinWidget(HomeWidgetKind kind);
}

/// Triển khai [HomeScreenWidgetService] qua `MethodChannel` native Kotlin/Swift.
class MethodChannelHomeScreenWidgetService implements HomeScreenWidgetService {
  MethodChannelHomeScreenWidgetService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'vn.kindexa.app/home_widgets';

  final MethodChannel _channel;
  HomeWidgetSnapshot? _lastSynced;

  @override
  Future<void> updateSnapshot(HomeWidgetSnapshot snapshot) async {
    if (_lastSynced == snapshot) return;
    _lastSynced = snapshot;
    try {
      await _channel.invokeMethod<void>('updateHomeWidgets', snapshot.toChannelMap());
    } on MissingPluginException {
      // Môi trường kiểm thử tự động chưa gắn native channel.
    } on PlatformException {
      // Không làm gián đoạn giao diện chính nếu launcher từ chối cập nhật.
    }
  }

  @override
  Future<void> clear() async {
    _lastSynced = null;
    try {
      await _channel.invokeMethod<void>('clearHomeWidgets');
    } on MissingPluginException {
      // Bỏ qua an toàn trong môi trường widget test.
    } on PlatformException {
      // Không chặn luồng đăng xuất khi hệ điều hành báo lỗi xóa widget.
    }
  }

  @override
  Future<bool> isPinSupported() async {
    try {
      final supported = await _channel.invokeMethod<bool>('isPinWidgetSupported');
      return supported ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestPinWidget(HomeWidgetKind kind) async {
    try {
      final ok = await _channel.invokeMethod<bool>('requestPinWidget', <String, Object?>{'kind': kind.code});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
