import SwiftUI
import WidgetKit

private let kWidgetAppGroupId = "group.vn.kindexa.app"
private let kWidgetFileName = "kindexa_home_widget.json"
private let kWidgetDefaultsKey = "kindexa_home_widget_payload"

struct KindexaWidgetPayload: Codable {
  let hasSession: Bool
  let roleKind: String
  let title: String
  let subtitle: String
  let badgeLabel: String
  let tone: String
  let metricText: String
  let primaryLine: String
  let secondaryLine: String
  let updatedLabel: String
  let cardRoute: String
  let action1Label: String?
  let action1Route: String?
  let action2Label: String?
  let action2Route: String?

  static func unauthenticatedDefault() -> KindexaWidgetPayload {
    let isEnglish = Locale.preferredLanguages.first?.lowercased().hasPrefix("en") == true
    if isEnglish {
      return KindexaWidgetPayload(
        hasSession: false,
        roleKind: "unauthenticated",
        title: "Kindexa",
        subtitle: "Preschool · Parents & Teachers",
        badgeLabel: "Signed out",
        tone: "neutral",
        metricText: "Signed out",
        primaryLine: "Tap to open Kindexa and sign in",
        secondaryLine: "Live attendance, pickup & class roster updates",
        updatedLabel: "",
        cardRoute: "/login",
        action1Label: "Open Kindexa",
        action1Route: "/login",
        action2Label: nil,
        action2Route: nil
      )
    }
    return KindexaWidgetPayload(
      hasSession: false,
      roleKind: "unauthenticated",
      title: "Kindexa",
      subtitle: "Mầm non · Phụ huynh & Giáo viên",
      badgeLabel: "Chưa đăng nhập",
      tone: "neutral",
      metricText: "Chưa đăng nhập",
      primaryLine: "Chạm để mở Kindexa và đăng nhập",
      secondaryLine: "Tự cập nhật điểm danh, lịch đón & sĩ số lớp",
      updatedLabel: "",
      cardRoute: "/login",
      action1Label: "Mở Kindexa",
      action1Route: "/login",
      action2Label: nil,
      action2Route: nil
    )
  }

  static func loadCurrent() -> KindexaWidgetPayload {
    let fm = FileManager.default
    if let container = fm.containerURL(forSecurityApplicationGroupIdentifier: kWidgetAppGroupId) {
      let fileUrl = container.appendingPathComponent(kWidgetFileName)
      if let data = try? Data(contentsOf: fileUrl),
         let decoded = try? JSONDecoder().decode(KindexaWidgetPayload.self, from: data),
         decoded.hasSession {
        return decoded
      }
    }
    if let defaults = UserDefaults(suiteName: kWidgetAppGroupId),
       let data = defaults.data(forKey: kWidgetDefaultsKey),
       let decoded = try? JSONDecoder().decode(KindexaWidgetPayload.self, from: data),
       decoded.hasSession {
      return decoded
    }
    return unauthenticatedDefault()
  }
}

struct KindexaWidgetEntry: TimelineEntry {
  let date: Date
  let payload: KindexaWidgetPayload
}

struct KindexaWidgetProvider: TimelineProvider {
  func placeholder(in context: Context) -> KindexaWidgetEntry {
    KindexaWidgetEntry(date: Date(), payload: KindexaWidgetPayload.loadCurrent())
  }

  func getSnapshot(in context: Context, completion: @escaping (KindexaWidgetEntry) -> Void) {
    completion(KindexaWidgetEntry(date: Date(), payload: KindexaWidgetPayload.loadCurrent()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<KindexaWidgetEntry>) -> Void) {
    let now = Date()
    let entry = KindexaWidgetEntry(date: now, payload: KindexaWidgetPayload.loadCurrent())
    let refreshDate = Calendar.current.date(byAdding: .minute, value: 30, to: now) ?? now.addingTimeInterval(1800)
    completion(Timeline(entries: [entry], policy: .after(refreshDate)))
  }
}

private enum KindexaWidgetTheme {
  static let cardBg = Color(red: 0.965, green: 0.984, blue: 0.973)
  static let cardBorder = Color(red: 0.773, green: 0.890, blue: 0.835)
  static let emerald = Color(red: 0.098, green: 0.529, blue: 0.329)
  static let emeraldDark = Color(red: 0.055, green: 0.420, blue: 0.278)
  static let mintTonal = Color(red: 0.875, green: 0.953, blue: 0.910)
  static let textPrimary = Color(red: 0.075, green: 0.153, blue: 0.188)
  static let textSecondary = Color(red: 0.322, green: 0.412, blue: 0.459)

  static func badgeColors(for tone: String) -> (bg: Color, fg: Color) {
    switch tone {
    case "positive":
      return (Color(red: 0.863, green: 0.961, blue: 0.910), emeraldDark)
    case "warning":
      return (Color(red: 1.000, green: 0.953, blue: 0.839), Color(red: 0.541, green: 0.325, blue: 0.000))
    case "danger":
      return (Color(red: 1.000, green: 0.894, blue: 0.902), Color(red: 0.706, green: 0.137, blue: 0.094))
    default:
      return (Color(red: 0.918, green: 0.949, blue: 0.933), Color(red: 0.200, green: 0.306, blue: 0.361))
    }
  }

  static func widgetDeepLink(route: String) -> URL {
    var comps = URLComponents()
    comps.scheme = "kindexa"
    comps.host = "widget"
    comps.queryItems = [URLQueryItem(name: "route", value: route)]
    return comps.url ?? URL(string: "kindexa://widget?route=%2Flogin")!
  }
}

private extension View {
  @ViewBuilder
  func kindexaWidgetBackground() -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      self.containerBackground(for: .widget) {
        KindexaWidgetTheme.cardBg
      }
    } else {
      self
        .padding(12)
        .background(KindexaWidgetTheme.cardBg)
    }
  }
}

struct KindexaTodayWidgetView: View {
  let entry: KindexaWidgetEntry

  var body: some View {
    let p = entry.payload
    let badge = KindexaWidgetTheme.badgeColors(for: p.tone)

    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .center, spacing: 8) {
        ZStack {
          Circle()
            .fill(KindexaWidgetTheme.emerald)
            .frame(width: 26, height: 26)
          Image(systemName: "leaf.fill")
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(.white)
        }
        VStack(alignment: .leading, spacing: 1) {
          Text(p.title)
            .font(.system(size: 14, weight: .bold, design: .rounded))
            .foregroundColor(KindexaWidgetTheme.textPrimary)
            .lineLimit(1)
          if !p.subtitle.isEmpty {
            Text(p.subtitle)
              .font(.system(size: 11, weight: .medium, design: .rounded))
              .foregroundColor(KindexaWidgetTheme.textSecondary)
              .lineLimit(1)
          }
        }
        Spacer(minLength: 4)
        Text(p.badgeLabel)
          .font(.system(size: 11, weight: .bold, design: .rounded))
          .foregroundColor(badge.fg)
          .padding(.horizontal, 9)
          .padding(.vertical, 3)
          .background(Capsule().fill(badge.bg))
          .lineLimit(1)
      }

      Spacer(minLength: 0)

      VStack(alignment: .leading, spacing: 2) {
        Text(p.primaryLine)
          .font(.system(size: 13, weight: .bold, design: .rounded))
          .foregroundColor(KindexaWidgetTheme.textPrimary)
          .lineLimit(1)
        if !p.secondaryLine.isEmpty {
          Text(p.secondaryLine)
            .font(.system(size: 11, weight: .medium, design: .rounded))
            .foregroundColor(KindexaWidgetTheme.textSecondary)
            .lineLimit(1)
        }
      }

      Spacer(minLength: 0)

      HStack(spacing: 8) {
        if let a1 = p.action1Label, let r1 = p.action1Route, !a1.isEmpty, !r1.isEmpty {
          Link(destination: KindexaWidgetTheme.widgetDeepLink(route: r1)) {
            Text(a1)
              .font(.system(size: 11, weight: .bold, design: .rounded))
              .foregroundColor(.white)
              .padding(.horizontal, 12)
              .padding(.vertical, 6)
              .background(Capsule().fill(KindexaWidgetTheme.emerald))
              .lineLimit(1)
          }
        }
        if let a2 = p.action2Label, let r2 = p.action2Route, !a2.isEmpty, !r2.isEmpty {
          Link(destination: KindexaWidgetTheme.widgetDeepLink(route: r2)) {
            Text(a2)
              .font(.system(size: 11, weight: .bold, design: .rounded))
              .foregroundColor(KindexaWidgetTheme.emeraldDark)
              .padding(.horizontal, 12)
              .padding(.vertical, 6)
              .background(Capsule().fill(KindexaWidgetTheme.mintTonal))
              .lineLimit(1)
          }
        }
        Spacer(minLength: 2)
        if !p.updatedLabel.isEmpty {
          Text(p.updatedLabel)
            .font(.system(size: 10, weight: .semibold, design: .rounded))
            .foregroundColor(KindexaWidgetTheme.textSecondary)
            .lineLimit(1)
        }
      }
    }
    .widgetURL(KindexaWidgetTheme.widgetDeepLink(route: p.cardRoute))
    .kindexaWidgetBackground()
  }
}

struct KindexaCompactWidgetView: View {
  let entry: KindexaWidgetEntry

  var body: some View {
    let p = entry.payload
    let badge = KindexaWidgetTheme.badgeColors(for: p.tone)

    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 6) {
        ZStack {
          Circle()
            .fill(KindexaWidgetTheme.emerald)
            .frame(width: 22, height: 22)
          Image(systemName: "leaf.fill")
            .font(.system(size: 10, weight: .bold))
            .foregroundColor(.white)
        }
        Text(p.title)
          .font(.system(size: 13, weight: .bold, design: .rounded))
          .foregroundColor(KindexaWidgetTheme.textPrimary)
          .lineLimit(1)
      }

      Spacer(minLength: 0)

      Text(p.metricText.isEmpty ? p.badgeLabel : p.metricText)
        .font(.system(size: 13, weight: .bold, design: .rounded))
        .foregroundColor(badge.fg)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(badge.bg))
        .lineLimit(1)

      Text(p.primaryLine)
        .font(.system(size: 11, weight: .medium, design: .rounded))
        .foregroundColor(KindexaWidgetTheme.textSecondary)
        .lineLimit(2)

      Spacer(minLength: 0)

      Text(p.updatedLabel.isEmpty ? p.subtitle : p.updatedLabel)
        .font(.system(size: 10, weight: .bold, design: .rounded))
        .foregroundColor(KindexaWidgetTheme.emerald)
        .lineLimit(1)
    }
    .widgetURL(KindexaWidgetTheme.widgetDeepLink(route: p.cardRoute))
    .kindexaWidgetBackground()
  }
}

struct KindexaTodayWidget: Widget {
  let kind: String = "KindexaTodayWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: KindexaWidgetProvider()) { entry in
      KindexaTodayWidgetView(entry: entry)
    }
    .configurationDisplayName("Kindexa · Hôm nay")
    .description("Xem nhanh điểm danh, lịch đón hoặc sĩ số lớp kèm nút mở nhanh.")
    .supportedFamilies([.systemMedium])
  }
}

struct KindexaCompactWidget: Widget {
  let kind: String = "KindexaCompactWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: KindexaWidgetProvider()) { entry in
      KindexaCompactWidgetView(entry: entry)
    }
    .configurationDisplayName("Kindexa · Gọn nhẹ")
    .description("Ô vuông gọn hiển thị trạng thái của bé hoặc sĩ số lớp hiện tại.")
    .supportedFamilies([.systemSmall])
  }
}

@main
struct KindexaWidgetBundle: WidgetBundle {
  var body: some Widget {
    KindexaTodayWidget()
    KindexaCompactWidget()
  }
}
