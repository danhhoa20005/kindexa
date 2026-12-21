import Flutter
import UIKit
import UserNotifications
#if canImport(WidgetKit)
import WidgetKit
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = NativeSystemNotificationManager.shared
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()
    NativePrivacyShieldManager.shared.register(messenger: messenger)
    NativeSystemNotificationManager.shared.register(messenger: messenger)
    NativeExternalLinkManager.shared.register(messenger: messenger)
    NativeHomeWidgetManager.shared.register(messenger: messenger)
  }
}

/// Quản lý đồng bộ dữ liệu đã làm sạch xuống tiện ích màn hình chính iOS (`WidgetKit`)
/// và xóa sạch ngay lập tức khi người dùng đăng xuất hoặc đổi phiên.
final class NativeHomeWidgetManager: NSObject {
  static let shared = NativeHomeWidgetManager()
  private static let appGroupId = "group.vn.kindexa.app"
  private static let fileName = "kindexa_home_widget.json"
  private static let defaultsKey = "kindexa_home_widget_payload"

  func register(messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "vn.kindexa.app/home_widgets",
      binaryMessenger: messenger
    )
    methodChannel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "updateHomeWidgets":
        let args = call.arguments as? [String: Any] ?? [:]
        self?.saveSnapshot(args: args)
        result(nil)
      case "clearHomeWidgets":
        self?.clearSnapshot()
        result(nil)
      case "isPinWidgetSupported":
        result(false)
      case "requestPinWidget":
        result(false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func sanitizeRoute(_ raw: String?, fallback: String = "/login") -> String {
    let trimmed = (raw ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.hasPrefix("/"),
          !trimmed.hasPrefix("//"),
          !trimmed.contains("://"),
          !trimmed.contains(".."),
          !trimmed.lowercased().contains("%2e"),
          !trimmed.lowercased().contains("%2f"),
          !trimmed.lowercased().hasPrefix("/admin"),
          !trimmed.lowercased().hasPrefix("/superadmin") else {
      return fallback
    }
    return trimmed
  }

  private func saveSnapshot(args: [String: Any]) {
    let roleKind = (args["roleKind"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    guard !roleKind.isEmpty, roleKind != "unauthenticated" else {
      clearSnapshot()
      return
    }
    let a1Label = (args["action1Label"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    let a1RouteRaw = (args["action1Route"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    let a1Route = (a1Label?.isEmpty == false && a1RouteRaw?.isEmpty == false)
      ? sanitizeRoute(a1RouteRaw, fallback: "")
      : ""

    let a2Label = (args["action2Label"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    let a2RouteRaw = (args["action2Route"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines)
    let a2Route = (a2Label?.isEmpty == false && a2RouteRaw?.isEmpty == false)
      ? sanitizeRoute(a2RouteRaw, fallback: "")
      : ""

    let payload: [String: Any?] = [
      "hasSession": true,
      "roleKind": roleKind,
      "title": (args["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Kindexa",
      "subtitle": (args["subtitle"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "badgeLabel": (args["badgeLabel"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "tone": (args["tone"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "neutral",
      "metricText": (args["metricText"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "primaryLine": (args["primaryLine"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "secondaryLine": (args["secondaryLine"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "updatedLabel": (args["updatedLabel"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "",
      "cardRoute": sanitizeRoute(args["cardRoute"] as? String),
      "action1Label": a1Route.isEmpty ? nil : a1Label,
      "action1Route": a1Route.isEmpty ? nil : a1Route,
      "action2Label": a2Route.isEmpty ? nil : a2Label,
      "action2Route": a2Route.isEmpty ? nil : a2Route,
    ]
    let compact = payload.compactMapValues { $0 }
    guard let jsonData = try? JSONSerialization.data(withJSONObject: compact, options: []) else {
      return
    }
    if let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupId) {
      let fileUrl = container.appendingPathComponent(Self.fileName)
      try? jsonData.write(to: fileUrl, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
    // PT-P0-03: Không nhân bản snapshot sang UserDefaults không mã hóa; dọn khóa cũ nếu còn tồn tại.
    UserDefaults(suiteName: Self.appGroupId)?.removeObject(forKey: Self.defaultsKey)
    reloadTimelines()
  }

  private func clearSnapshot() {
    if let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: Self.appGroupId) {
      let fileUrl = container.appendingPathComponent(Self.fileName)
      try? FileManager.default.removeItem(at: fileUrl)
    }
    UserDefaults(suiteName: Self.appGroupId)?.removeObject(forKey: Self.defaultsKey)
    reloadTimelines()
  }

  private func reloadTimelines() {
    #if canImport(WidgetKit)
    if #available(iOS 14.0, *) {
      WidgetCenter.shared.reloadAllTimelines()
    }
    #endif
  }
}

/// Kênh mở liên kết HTTPS công khai ra trình duyệt Safari ngoài ứng dụng (`HN9-014`).
final class NativeExternalLinkManager: NSObject {
  static let shared = NativeExternalLinkManager()
  private var channel: FlutterMethodChannel?

  func register(messenger: FlutterBinaryMessenger) {
    let methodChannel = FlutterMethodChannel(
      name: "vn.kindexa.app/external_links",
      binaryMessenger: messenger
    )
    channel = methodChannel
    methodChannel.setMethodCallHandler { call, result in
      guard call.method == "openExternalUrl" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let args = call.arguments as? [String: Any] ?? [:]
      let rawUrl = (args["url"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      guard let url = URL(string: rawUrl),
            url.scheme?.lowercased() == "https",
            let host = url.host,
            !host.isEmpty else {
        result(false)
        return
      }
      DispatchQueue.main.async {
        UIApplication.shared.open(url, options: [:]) { success in
          result(success)
        }
      }
    }
  }
}

/// Quản lý quyền và thông báo đẩy hệ thống trên iOS (`UNUserNotificationCenter`).
final class NativeSystemNotificationManager: NSObject, UNUserNotificationCenterDelegate {
  static let shared = NativeSystemNotificationManager()
  private static let privateCategoryId = "KINDEXA_PRIVATE"
  private var channel: FlutterMethodChannel?
  private var pendingInitialRoute: String?
  private var dartListenerReady = false

  func register(messenger: FlutterBinaryMessenger) {
    dartListenerReady = false
    let privateCategory = UNNotificationCategory(
      identifier: Self.privateCategoryId,
      actions: [],
      intentIdentifiers: [],
      options: [.hiddenPreviewsShowTitle]
    )
    UNUserNotificationCenter.current().setNotificationCategories([privateCategory])
    let methodChannel = FlutterMethodChannel(
      name: "vn.kindexa.app/system_notifications",
      binaryMessenger: messenger
    )
    channel = methodChannel
    methodChannel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call: call, result: result)
    }
  }

  private func handle(call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPermissionStatus":
      resolvePermissionStatus { status in
        DispatchQueue.main.async { result(status) }
      }
    case "requestPermission":
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) {
        [weak self] _, _ in
        self?.resolvePermissionStatus { status in
          DispatchQueue.main.async { result(status) }
        }
      }
    case "openNotificationSettings":
      DispatchQueue.main.async {
        let targetString: String
        if #available(iOS 16.0, *) {
          targetString = UIApplication.openNotificationSettingsURLString
        } else {
          targetString = UIApplication.openSettingsURLString
        }
        if let url = URL(string: targetString) {
          UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        result(nil)
      }
    case "showNotification":
      let args = call.arguments as? [String: Any] ?? [:]
      showNotification(args: args) {
        DispatchQueue.main.async { result(nil) }
      }
    case "cancelByTag":
      let args = call.arguments as? [String: Any] ?? [:]
      let tag = (args["tag"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let id = (args["id"] as? NSNumber)?.intValue ?? 0
      let identifier = tag.isEmpty ? "hn-\(id)" : tag
      let center = UNUserNotificationCenter.current()
      center.removeDeliveredNotifications(withIdentifiers: [identifier])
      center.removePendingNotificationRequests(withIdentifiers: [identifier])
      result(nil)
    case "cancelAll":
      let center = UNUserNotificationCenter.current()
      center.removeAllDeliveredNotifications()
      center.removeAllPendingNotificationRequests()
      DispatchQueue.main.async {
        if #available(iOS 16.0, *) {
          center.setBadgeCount(0) { _ in }
        } else {
          UIApplication.shared.applicationIconBadgeNumber = 0
        }
        result(nil)
      }
    case "consumeInitialRoute":
      dartListenerReady = true
      let route = pendingInitialRoute
      pendingInitialRoute = nil
      result(route)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func resolvePermissionStatus(completion: @escaping (String) -> Void) {
    UNUserNotificationCenter.current().getNotificationSettings { settings in
      switch settings.authorizationStatus {
      case .notDetermined:
        completion("notDetermined")
      case .authorized, .provisional, .ephemeral:
        completion("granted")
      case .denied:
        completion("permanentlyDenied")
      @unknown default:
        completion("denied")
      }
    }
  }

  private func showNotification(args: [String: Any], completion: @escaping () -> Void) {
    resolvePermissionStatus { status in
      guard status == "granted" else {
        completion()
        return
      }
      let title = (args["title"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let body = (args["body"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      guard !title.isEmpty || !body.isEmpty else {
        completion()
        return
      }
      let tag = (args["tag"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
      let id = (args["id"] as? NSNumber)?.intValue ?? title.hashValue
      let identifier = tag.isEmpty ? "hn-\(id)" : tag
      let route = (args["route"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

      let content = UNMutableNotificationContent()
      content.title = title
      content.body = body
      content.sound = .default
      content.categoryIdentifier = Self.privateCategoryId
      if !tag.isEmpty {
        content.threadIdentifier = tag
      }
      if !route.isEmpty {
        content.userInfo = ["route": route]
      }
      let request = UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
      UNUserNotificationCenter.current().add(request) { _ in
        completion()
      }
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let userInfo = notification.request.content.userInfo
    if userInfo["gcm.message_id"] != nil {
      // MF-14 / MF-19: Thông báo FCM từ xa đã được FLTFirebaseMessagingPlugin chuyển cho Dart `onMessage`.
      // Không tự bật thêm banner OS ở đây để tránh hiện trùng banner khi đang mở cuộc trò chuyện.
      completionHandler([])
      return
    }
    if #available(iOS 14.0, *) {
      completionHandler([.banner, .list, .sound])
    } else {
      completionHandler([.alert, .sound])
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let userInfo = response.notification.request.content.userInfo
    if let route = (userInfo["route"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
       !route.isEmpty {
      dispatchValidatedRoute(route)
    }
    completionHandler()
  }

  /// Chuyển đường dẫn nội bộ từ WidgetKit (`kindexa://widget?route=...`) hoặc thông báo hệ thống lên Dart router.
  /// Chỉ đẩy ngay qua MethodChannel khi Dart đã gọi `consumeInitialRoute` (chứng tỏ handler phía Dart đã sẵn sàng),
  /// tránh mất route mở app lúc cold-start.
  func dispatchValidatedRoute(_ rawRoute: String, dispatchImmediately: Bool = true) {
    let trimmed = rawRoute.trimmingCharacters(in: .whitespacesAndNewlines)
    guard trimmed.hasPrefix("/"),
          !trimmed.hasPrefix("//"),
          !trimmed.contains("://"),
          !trimmed.contains(".."),
          !trimmed.lowercased().contains("%2e"),
          !trimmed.lowercased().contains("%2f"),
          !trimmed.lowercased().hasPrefix("/admin"),
          !trimmed.lowercased().hasPrefix("/superadmin") else {
      return
    }
    if dispatchImmediately, dartListenerReady, let methodChannel = channel {
      DispatchQueue.main.async {
        methodChannel.invokeMethod("onNotificationTap", arguments: ["route": trimmed])
      }
    } else {
      pendingInitialRoute = trimmed
    }
  }
}
