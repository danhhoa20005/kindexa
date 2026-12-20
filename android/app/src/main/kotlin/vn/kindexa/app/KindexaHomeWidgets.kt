package vn.kindexa.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import io.flutter.plugin.common.MethodCall

internal data class HomeWidgetRecord(
  val hasSession: Boolean,
  val roleKind: String,
  val title: String,
  val subtitle: String,
  val badgeLabel: String,
  val tone: String,
  val metricText: String,
  val primaryLine: String,
  val secondaryLine: String,
  val updatedLabel: String,
  val cardRoute: String,
  val action1Label: String?,
  val action1Route: String?,
  val action2Label: String?,
  val action2Route: String?,
)

/// Kho lưu trữ cục bộ riêng tư (`MODE_PRIVATE`, đã loại khỏi Auto Backup & Cloud Transfer)
/// và trình dựng `RemoteViews` cho 2 tiện ích ngoài màn hình chính của Kindexa.
internal object KindexaHomeWidgetStore {
  private const val PREFS_NAME = "hn_home_screen_widgets"
  private const val KEY_HAS_SESSION = "has_session"
  private const val KEY_ROLE_KIND = "role_kind"
  private const val KEY_TITLE = "title"
  private const val KEY_SUBTITLE = "subtitle"
  private const val KEY_BADGE = "badge_label"
  private const val KEY_TONE = "tone"
  private const val KEY_METRIC = "metric_text"
  private const val KEY_PRIMARY = "primary_line"
  private const val KEY_SECONDARY = "secondary_line"
  private const val KEY_UPDATED = "updated_label"
  private const val KEY_CARD_ROUTE = "card_route"
  private const val KEY_ACTION1_LABEL = "action1_label"
  private const val KEY_ACTION1_ROUTE = "action1_route"
  private const val KEY_ACTION2_LABEL = "action2_label"
  private const val KEY_ACTION2_ROUTE = "action2_route"

  private val UNSAFE_ROUTE_RE =
    Regex("(?i)(?:://|^//|\\.\\.|%2e|%2f|^javascript:|^data:|^file:|/admin\\b|/superadmin\\b)")

  private fun sanitizeRoute(raw: String?, fallback: String = "/login"): String {
    val trimmed = raw?.trim().orEmpty()
    if (trimmed.isEmpty() || !trimmed.startsWith("/") || UNSAFE_ROUTE_RE.containsMatchIn(trimmed)) {
      return fallback
    }
    return trimmed
  }

  fun saveFromCall(context: Context, call: MethodCall) {
    val roleKind = (call.argument<String>("roleKind") ?: "").trim()
    val hasSession = roleKind.isNotEmpty() && roleKind != "unauthenticated"
    val action1Label = call.argument<String>("action1Label")?.trim()?.takeIf { it.isNotEmpty() }
    val action1Route =
      action1Label?.let {
        call.argument<String>("action1Route")?.let { r -> sanitizeRoute(r, "") }?.takeIf { it.isNotEmpty() }
      }
    val action2Label = call.argument<String>("action2Label")?.trim()?.takeIf { it.isNotEmpty() }
    val action2Route =
      action2Label?.let {
        call.argument<String>("action2Route")?.let { r -> sanitizeRoute(r, "") }?.takeIf { it.isNotEmpty() }
      }

    context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      .edit()
      .putBoolean(KEY_HAS_SESSION, hasSession)
      .putString(KEY_ROLE_KIND, roleKind)
      .putString(KEY_TITLE, (call.argument<String>("title") ?: "").trim())
      .putString(KEY_SUBTITLE, (call.argument<String>("subtitle") ?: "").trim())
      .putString(KEY_BADGE, (call.argument<String>("badgeLabel") ?: "").trim())
      .putString(KEY_TONE, (call.argument<String>("tone") ?: "neutral").trim())
      .putString(KEY_METRIC, (call.argument<String>("metricText") ?: "").trim())
      .putString(KEY_PRIMARY, (call.argument<String>("primaryLine") ?: "").trim())
      .putString(KEY_SECONDARY, (call.argument<String>("secondaryLine") ?: "").trim())
      .putString(KEY_UPDATED, (call.argument<String>("updatedLabel") ?: "").trim())
      .putString(KEY_CARD_ROUTE, sanitizeRoute(call.argument<String>("cardRoute")))
      .putString(KEY_ACTION1_LABEL, if (action1Route != null) action1Label else null)
      .putString(KEY_ACTION1_ROUTE, action1Route)
      .putString(KEY_ACTION2_LABEL, if (action2Route != null) action2Label else null)
      .putString(KEY_ACTION2_ROUTE, action2Route)
      .apply()
    refreshAllWidgets(context)
  }

  /// Xóa sạch ngay lập tức toàn bộ dữ liệu trẻ/lớp khỏi bộ nhớ tiện ích khi đăng xuất hoặc đổi phiên.
  fun clear(context: Context) {
    context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      .edit()
      .clear()
      .commit()
    refreshAllWidgets(context)
  }

  fun read(context: Context): HomeWidgetRecord {
    val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    val hasSession = prefs.getBoolean(KEY_HAS_SESSION, false)
    if (!hasSession) {
      return HomeWidgetRecord(
        hasSession = false,
        roleKind = "unauthenticated",
        title = context.getString(R.string.kw_brand_name),
        subtitle = context.getString(R.string.kw_unauthed_subtitle),
        badgeLabel = context.getString(R.string.kw_unauthed_badge),
        tone = "neutral",
        metricText = context.getString(R.string.kw_unauthed_badge),
        primaryLine = context.getString(R.string.kw_unauthed_primary),
        secondaryLine = context.getString(R.string.kw_unauthed_secondary),
        updatedLabel = "",
        cardRoute = "/login",
        action1Label = context.getString(R.string.kw_open_app_action),
        action1Route = "/login",
        action2Label = null,
        action2Route = null,
      )
    }
    return HomeWidgetRecord(
      hasSession = true,
      roleKind = prefs.getString(KEY_ROLE_KIND, "parent") ?: "parent",
      title = prefs.getString(KEY_TITLE, null)?.takeIf { it.isNotEmpty() }
        ?: context.getString(R.string.kw_brand_name),
      subtitle = prefs.getString(KEY_SUBTITLE, "") ?: "",
      badgeLabel = prefs.getString(KEY_BADGE, "") ?: "",
      tone = prefs.getString(KEY_TONE, "neutral") ?: "neutral",
      metricText = prefs.getString(KEY_METRIC, "") ?: "",
      primaryLine = prefs.getString(KEY_PRIMARY, "") ?: "",
      secondaryLine = prefs.getString(KEY_SECONDARY, "") ?: "",
      updatedLabel = prefs.getString(KEY_UPDATED, "") ?: "",
      cardRoute = sanitizeRoute(prefs.getString(KEY_CARD_ROUTE, "/login")),
      action1Label = prefs.getString(KEY_ACTION1_LABEL, null)?.takeIf { it.isNotEmpty() },
      action1Route = prefs.getString(KEY_ACTION1_ROUTE, null)?.let { sanitizeRoute(it, "") }?.takeIf { it.isNotEmpty() },
      action2Label = prefs.getString(KEY_ACTION2_LABEL, null)?.takeIf { it.isNotEmpty() },
      action2Route = prefs.getString(KEY_ACTION2_ROUTE, null)?.let { sanitizeRoute(it, "") }?.takeIf { it.isNotEmpty() },
    )
  }

  fun isPinSupported(context: Context): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
    val manager = AppWidgetManager.getInstance(context) ?: return false
    return runCatching { manager.isRequestPinAppWidgetSupported }.getOrDefault(false)
  }

  fun requestPin(context: Context, kind: String): Boolean {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
    val manager = AppWidgetManager.getInstance(context) ?: return false
    if (!runCatching { manager.isRequestPinAppWidgetSupported }.getOrDefault(false)) return false
    val provider =
      if (kind == "compact") {
        ComponentName(context, KindexaCompactWidgetProvider::class.java)
      } else {
        ComponentName(context, KindexaTodayWidgetProvider::class.java)
      }
    return runCatching { manager.requestPinAppWidget(provider, null, null) }.getOrDefault(false)
  }

  fun refreshAllWidgets(context: Context) {
    val manager = AppWidgetManager.getInstance(context) ?: return
    val record = read(context)

    val todayIds =
      runCatching { manager.getAppWidgetIds(ComponentName(context, KindexaTodayWidgetProvider::class.java)) }
        .getOrDefault(IntArray(0))
    for (id in todayIds) {
      manager.updateAppWidget(id, buildTodayViews(context, id, record))
    }

    val compactIds =
      runCatching { manager.getAppWidgetIds(ComponentName(context, KindexaCompactWidgetProvider::class.java)) }
        .getOrDefault(IntArray(0))
    for (id in compactIds) {
      manager.updateAppWidget(id, buildCompactViews(context, id, record))
    }
  }

  private fun toneStyle(tone: String): Pair<Int, Int> =
    when (tone) {
      "positive" -> R.drawable.kw_badge_positive to Color.parseColor("#0E6B47")
      "warning" -> R.drawable.kw_badge_warning to Color.parseColor("#8A5300")
      "danger" -> R.drawable.kw_badge_danger to Color.parseColor("#B42318")
      else -> R.drawable.kw_badge_neutral to Color.parseColor("#334E5C")
    }

  private fun routePendingIntent(
    context: Context,
    widgetId: Int,
    slotTag: String,
    route: String,
  ): PendingIntent {
    val safeRoute = sanitizeRoute(route)
    val intent =
      Intent(context, MainActivity::class.java).apply {
        action = Intent.ACTION_VIEW
        // Gắn data URI duy nhất để hệ điều hành không gộp chung các nút có route khác nhau.
        data = Uri.parse("kindexa://widget/$widgetId/$slotTag?route=${Uri.encode(safeRoute)}")
        flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        putExtra(MainActivity.EXTRA_ROUTE_KEY, safeRoute)
      }
    val flags =
      PendingIntent.FLAG_UPDATE_CURRENT or
        (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
    val reqCode = (widgetId * 31 + slotTag.hashCode()) and 0x7fffffff
    return PendingIntent.getActivity(context, reqCode, intent, flags)
  }

  fun buildTodayViews(context: Context, widgetId: Int, record: HomeWidgetRecord): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.kindexa_widget_today)
    val (badgeBg, badgeColor) = toneStyle(record.tone)

    views.setTextViewText(R.id.kw_title, record.title)
    if (record.subtitle.isNotEmpty()) {
      views.setTextViewText(R.id.kw_subtitle, record.subtitle)
      views.setViewVisibility(R.id.kw_subtitle, View.VISIBLE)
    } else {
      views.setViewVisibility(R.id.kw_subtitle, View.GONE)
    }

    views.setTextViewText(R.id.kw_badge, record.badgeLabel)
    views.setInt(R.id.kw_badge, "setBackgroundResource", badgeBg)
    views.setTextColor(R.id.kw_badge, badgeColor)

    views.setTextViewText(R.id.kw_primary_line, record.primaryLine)
    if (record.secondaryLine.isNotEmpty()) {
      views.setTextViewText(R.id.kw_secondary_line, record.secondaryLine)
      views.setViewVisibility(R.id.kw_secondary_line, View.VISIBLE)
    } else {
      views.setViewVisibility(R.id.kw_secondary_line, View.GONE)
    }

    views.setTextViewText(R.id.kw_updated, record.updatedLabel)
    views.setOnClickPendingIntent(
      R.id.kw_today_root,
      routePendingIntent(context, widgetId, "card", record.cardRoute),
    )

    val a1Label = record.action1Label
    val a1Route = record.action1Route
    if (!a1Label.isNullOrEmpty() && !a1Route.isNullOrEmpty()) {
      views.setTextViewText(R.id.kw_action1, a1Label)
      views.setViewVisibility(R.id.kw_action1, View.VISIBLE)
      views.setOnClickPendingIntent(
        R.id.kw_action1,
        routePendingIntent(context, widgetId, "a1", a1Route),
      )
    } else {
      views.setTextViewText(R.id.kw_action1, context.getString(R.string.kw_open_app_action))
      views.setViewVisibility(R.id.kw_action1, View.VISIBLE)
      views.setOnClickPendingIntent(
        R.id.kw_action1,
        routePendingIntent(context, widgetId, "a1_default", record.cardRoute),
      )
    }

    val a2Label = record.action2Label
    val a2Route = record.action2Route
    if (!a2Label.isNullOrEmpty() && !a2Route.isNullOrEmpty()) {
      views.setTextViewText(R.id.kw_action2, a2Label)
      views.setViewVisibility(R.id.kw_action2, View.VISIBLE)
      views.setOnClickPendingIntent(
        R.id.kw_action2,
        routePendingIntent(context, widgetId, "a2", a2Route),
      )
    } else {
      views.setViewVisibility(R.id.kw_action2, View.GONE)
    }

    return views
  }

  fun buildCompactViews(context: Context, widgetId: Int, record: HomeWidgetRecord): RemoteViews {
    val views = RemoteViews(context.packageName, R.layout.kindexa_widget_compact)
    val (badgeBg, badgeColor) = toneStyle(record.tone)

    views.setTextViewText(R.id.kw_compact_title, record.title)
    val metric = record.metricText.ifEmpty { record.badgeLabel }
    views.setTextViewText(R.id.kw_compact_metric, metric)
    views.setInt(R.id.kw_compact_metric, "setBackgroundResource", badgeBg)
    views.setTextColor(R.id.kw_compact_metric, badgeColor)
    views.setTextViewText(R.id.kw_compact_primary, record.primaryLine)

    val footer =
      if (record.updatedLabel.isNotEmpty()) {
        record.updatedLabel
      } else {
        record.subtitle.ifEmpty { context.getString(R.string.kw_open_app_action) }
      }
    views.setTextViewText(R.id.kw_compact_footer, footer)
    views.setOnClickPendingIntent(
      R.id.kw_compact_root,
      routePendingIntent(context, widgetId, "compact_card", record.cardRoute),
    )
    return views
  }
}

/// Tiện ích màn hình chính Kindexa dạng Thẻ Hôm nay (`4×2`).
class KindexaTodayWidgetProvider : AppWidgetProvider() {
  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray,
  ) {
    val record = KindexaHomeWidgetStore.read(context)
    for (widgetId in appWidgetIds) {
      appWidgetManager.updateAppWidget(
        widgetId,
        KindexaHomeWidgetStore.buildTodayViews(context, widgetId, record),
      )
    }
  }
}

/// Tiện ích màn hình chính Kindexa dạng Ô Gọn nhẹ (`2×2`).
class KindexaCompactWidgetProvider : AppWidgetProvider() {
  override fun onUpdate(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetIds: IntArray,
  ) {
    val record = KindexaHomeWidgetStore.read(context)
    for (widgetId in appWidgetIds) {
      appWidgetManager.updateAppWidget(
        widgetId,
        KindexaHomeWidgetStore.buildCompactViews(context, widgetId, record),
      )
    }
  }
}
