import Flutter
import UIKit

/// Quản lý lớp phủ quyền riêng tư cấp hệ điều hành (iOS App Switcher — HN-R11).
/// Gắn đồng bộ lên UIWindow trước khi iOS chụp snapshot khi rời trạng thái hoạt động.
@MainActor
final class NativePrivacyShieldManager {
  static let shared = NativePrivacyShieldManager()
  private static let coverTag = 90421

  var isProtected: Bool = false {
    didSet {
      if !isProtected {
        hideCoverOnAllWindows()
      }
    }
  }

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "vn.kindexa.app/privacy_shield",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "setProtected" {
        let args = call.arguments as? [String: Any]
        let enabled = args?["protected"] as? Bool ?? false
        if Thread.isMainThread {
          MainActor.assumeIsolated {
            self?.isProtected = enabled
          }
        } else {
          Task { @MainActor [weak self] in
            self?.isProtected = enabled
          }
        }
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  func showCover(in window: UIWindow?) {
    guard isProtected, let window else { return }
    if window.viewWithTag(Self.coverTag) != nil { return }
    let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    blur.frame = window.bounds
    blur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    blur.tag = Self.coverTag

    let title = UILabel()
    title.text = "Kindexa"
    title.font = UIFont.preferredFont(forTextStyle: .headline)
    title.textColor = .label
    title.translatesAutoresizingMaskIntoConstraints = false
    blur.contentView.addSubview(title)
    NSLayoutConstraint.activate([
      title.centerXAnchor.constraint(equalTo: blur.contentView.centerXAnchor),
      title.centerYAnchor.constraint(equalTo: blur.contentView.centerYAnchor),
    ])

    window.addSubview(blur)
  }

  func hideCover(in window: UIWindow?) {
    window?.viewWithTag(Self.coverTag)?.removeFromSuperview()
  }

  private func hideCoverOnAllWindows() {
    for scene in UIApplication.shared.connectedScenes {
      guard let windowScene = scene as? UIWindowScene else { continue }
      for window in windowScene.windows {
        hideCover(in: window)
      }
    }
  }
}

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    handleWidgetURLContexts(connectionOptions.urlContexts, dispatchImmediately: false)
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    handleWidgetURLContexts(URLContexts, dispatchImmediately: true)
  }

  override func sceneWillResignActive(_ scene: UIScene) {
    super.sceneWillResignActive(scene)
    NativePrivacyShieldManager.shared.showCover(in: window)
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    NativePrivacyShieldManager.shared.hideCover(in: window)
  }

  private func handleWidgetURLContexts(_ contexts: Set<UIOpenURLContext>, dispatchImmediately: Bool) {
    for ctx in contexts {
      let url = ctx.url
      guard url.scheme?.lowercased() == "kindexa",
            url.host?.lowercased() == "widget",
            let comps = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let route = comps.queryItems?.first(where: { $0.name == "route" })?.value else {
        continue
      }
      NativeSystemNotificationManager.shared.dispatchValidatedRoute(
        route,
        dispatchImmediately: dispatchImmediately
      )
    }
  }
}
