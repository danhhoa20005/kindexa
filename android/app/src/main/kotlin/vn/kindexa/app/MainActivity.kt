package vn.kindexa.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.content.pm.Signature
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import androidx.core.content.pm.PackageInfoCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.concurrent.Executors

/// MainActivity bật edge-to-edge (HN-004), bật/tắt `FLAG_SECURE` theo trạng thái phiên (HN-R11),
/// hỗ trợ cài đặt gói cập nhật `.apk` nội bộ đã xác thực SHA-256 + chữ ký gói (`AUD-01`, `AUD-02`, `AUD-12`)
/// và quản lý kênh thông báo hệ thống.
class MainActivity : FlutterActivity() {
  private val privacyChannel = "vn.kindexa.app/privacy_shield"
  private val notificationsChannelName = "vn.kindexa.app/system_notifications"
  private val appInstallerChannelName = "vn.kindexa.app/app_installer"
  private val externalLinksChannelName = "vn.kindexa.app/external_links"
  private val homeWidgetsChannelName = "vn.kindexa.app/home_widgets"

  private var notificationsChannel: MethodChannel? = null
  private var appInstallerChannel: MethodChannel? = null
  private var pendingPermissionResult: MethodChannel.Result? = null
  private var pendingInitialRoute: String? = null
  private var dartNotificationListenerReady: Boolean = false
  @Volatile private var isPrivacyProtected: Boolean = false
  private var pendingInstallRequest: PendingInstallRequest? = null
  @Volatile private var installVerificationEpoch: Int = 0
  @Volatile private var apkVerificationInFlight: Boolean = false
  private val apkVerifyExecutor =
    Executors.newSingleThreadExecutor { runnable ->
      Thread(runnable, "kindexa-apk-verify").apply { isDaemon = true }
    }

  private data class PendingInstallRequest(
    val canonicalPath: String,
    val expectedSha256: String,
    val requestedAtElapsedRealtime: Long,
  )

  private class ApkVerificationException(
    val code: String,
    override val message: String,
  ) : Exception(message)

  companion object {
    private const val REQ_POST_NOTIFICATIONS = 90431
    private const val PREFS_NAME = "hn_system_notifications"
    private const val KEY_REQUESTED_ONCE = "requested_post_notifications"
    private const val EXTRA_ROUTE = "extra_hn_notification_route"
    internal const val EXTRA_ROUTE_KEY = EXTRA_ROUTE
    private const val CHANNEL_CHAT = "hn_chat_v1"
    private const val CHANNEL_SCHOOL = "hn_general_v1"
    private const val LEGACY_CHANNEL_CHAT = "hn_chat_messages"
    private const val LEGACY_CHANNEL_SCHOOL = "hn_school_alerts"
    private const val MAX_APK_BYTES = 180L * 1024L * 1024L
    private const val PENDING_INSTALL_TTL_MS = 15L * 60L * 1000L
    private val SHA256_REGEX = Regex("^[0-9a-f]{64}$")
  }

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    WindowCompat.setDecorFitsSystemWindows(window, false)
    ensureNotificationChannels()
    captureRouteFromIntent(intent, dispatchImmediately = false)
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    captureRouteFromIntent(intent, dispatchImmediately = true)
  }

  override fun onPause() {
    applyPrivacyWindowProtection(inBackground = true)
    super.onPause()
  }

  override fun onResume() {
    super.onResume()
    applyPrivacyWindowProtection(inBackground = false)
    if (!BuildConfig.SELF_UPDATE_INSTALLER_ENABLED) {
      pendingInstallRequest = null
      return
    }
    val req = pendingInstallRequest ?: return
    val elapsed = SystemClock.elapsedRealtime() - req.requestedAtElapsedRealtime
    if (elapsed < 0L || elapsed > PENDING_INSTALL_TTL_MS) {
      pendingInstallRequest = null
      return
    }
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()) {
      if (apkVerificationInFlight) return
      pendingInstallRequest = null
      val capturedEpoch = installVerificationEpoch
      apkVerificationInFlight = true
      apkVerifyExecutor.execute {
        var verifiedPath: String? = null
        var errCode: String? = null
        var errMsg: String? = null
        try {
          verifiedPath = verifyApkFileForInstall(File(req.canonicalPath), req.expectedSha256)
        } catch (e: ApkVerificationException) {
          errCode = e.code
          errMsg = e.message
        } catch (t: Throwable) {
          errCode = "APK_VERIFY_FAILED"
          errMsg = t.message ?: "APK verification failed"
        }
        runOnUiThread {
          apkVerificationInFlight = false
          if (capturedEpoch == installVerificationEpoch &&
            !isFinishing &&
            !isDestroyed
          ) {
            if (verifiedPath != null) {
              try {
                launchPackageInstaller(File(verifiedPath))
                appInstallerChannel?.invokeMethod(
                  "onPendingInstallResult",
                  mapOf("status" to "launched"),
                )
              } catch (launchErr: Throwable) {
                appInstallerChannel?.invokeMethod(
                  "onPendingInstallResult",
                  mapOf(
                    "status" to "failed",
                    "code" to "INSTALLER_LAUNCH_FAILED",
                    "message" to (launchErr.message ?: "Could not launch PackageInstaller"),
                  ),
                )
              }
            } else {
              appInstallerChannel?.invokeMethod(
                "onPendingInstallResult",
                mapOf(
                  "status" to "failed",
                  "code" to (errCode ?: "APK_VERIFY_FAILED"),
                  "message" to (errMsg ?: "APK verification failed"),
                ),
              )
            }
          }
        }
      }
    }
  }

  override fun onDestroy() {
    installVerificationEpoch++
    pendingInstallRequest = null
    apkVerificationInFlight = false
    appInstallerChannel = null
    notificationsChannel = null
    dartNotificationListenerReady = false
    apkVerifyExecutor.shutdownNow()
    super.onDestroy()
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, privacyChannel)
      .setMethodCallHandler { call, result ->
        if (call.method == "setProtected") {
          val enabled = call.argument<Boolean>("protected") ?: false
          runOnUiThread {
            isPrivacyProtected = enabled
            applyPrivacyWindowProtection(inBackground = false)
            result.success(null)
          }
        } else {
          result.notImplemented()
        }
      }

    dartNotificationListenerReady = false
    notificationsChannel =
      MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notificationsChannelName).also { ch ->
        ch.setMethodCallHandler { call, result -> handleNotificationCall(call, result) }
      }

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, externalLinksChannelName)
      .setMethodCallHandler { call, result ->
        if (call.method == "openExternalUrl") {
          val rawUrl = call.argument<String>("url")?.trim() ?: ""
          val uri = runCatching { Uri.parse(rawUrl) }.getOrNull()
          if (uri == null || uri.scheme?.lowercase() != "https" || uri.host.isNullOrBlank()) {
            result.success(false)
          } else {
            val opened = runCatching {
              val browserIntent = Intent(Intent.ACTION_VIEW, uri).apply {
                addCategory(Intent.CATEGORY_BROWSABLE)
              }
              startActivity(browserIntent)
              true
            }.getOrDefault(false)
            result.success(opened)
          }
        } else {
          result.notImplemented()
        }
      }

    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, homeWidgetsChannelName)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "updateHomeWidgets" -> {
            KindexaHomeWidgetStore.saveFromCall(applicationContext, call)
            result.success(null)
          }
          "clearHomeWidgets" -> {
            KindexaHomeWidgetStore.clear(applicationContext)
            result.success(null)
          }
          "isPinWidgetSupported" -> {
            result.success(KindexaHomeWidgetStore.isPinSupported(applicationContext))
          }
          "requestPinWidget" -> {
            val kind = (call.argument<String>("kind") ?: "today").trim()
            result.success(KindexaHomeWidgetStore.requestPin(applicationContext, kind))
          }
          else -> result.notImplemented()
        }
      }

    if (BuildConfig.SELF_UPDATE_INSTALLER_ENABLED) {
      appInstallerChannel =
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appInstallerChannelName).also { ch ->
          ch.setMethodCallHandler { call, result -> handleAppInstallerCall(call, result) }
        }
    }
  }

  private fun applyPrivacyWindowProtection(inBackground: Boolean) {
    if (!isPrivacyProtected) {
      window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
        setRecentsScreenshotEnabled(true)
      }
      return
    }
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      setRecentsScreenshotEnabled(false)
    }
    // Kênh Store bật FLAG_SECURE xuyên suốt phiên đăng nhập; kênh internal/dev chỉ bật FLAG_SECURE
    // khi rời foreground (onPause) để vẫn che ảnh chụp Recents trên Android 7-12 mà không chặn scrcpy.
    if (BuildConfig.DISTRIBUTION_CHANNEL == "store" || inBackground) {
      window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    } else {
      window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
  }

  private fun handleAppInstallerCall(call: MethodCall, result: MethodChannel.Result) {
    if (!BuildConfig.SELF_UPDATE_INSTALLER_ENABLED) {
      result.notImplemented()
      return
    }
    when (call.method) {
      "getUpdateCacheDir" -> {
        val dir = File(cacheDir, "app_updates")
        if (!dir.exists() && !dir.mkdirs()) {
          result.error("CACHE_DIR_CREATE_FAILED", "Could not create app_updates cache directory", null)
          return
        }
        result.success(dir.absolutePath)
      }
      "getSupportedAbis" -> {
        result.success(Build.SUPPORTED_ABIS?.toList() ?: emptyList<String>())
      }
      "cancelPendingInstall" -> {
        installVerificationEpoch++
        pendingInstallRequest = null
        apkVerificationInFlight = false
        result.success(null)
      }
      "installApk" -> {
        val rawPath = call.argument<String>("filePath")?.trim()
        val rawSha256 = call.argument<String>("expectedSha256")?.trim()?.lowercase()
        if (rawPath.isNullOrEmpty() || !rawPath.lowercase().endsWith(".apk")) {
          result.error("INVALID_APK_PATH", "Invalid APK file path", null)
          return
        }
        if (apkVerificationInFlight) {
          result.error("INSTALL_VERIFICATION_IN_PROGRESS", "APK verification is already running", null)
          return
        }
        val apkFile = File(rawPath)
        val capturedEpoch = installVerificationEpoch
        apkVerificationInFlight = true
        // KX-19 (AT-52): Đọc file tối đa 180 MiB, tính SHA-256 và kiểm tra chữ ký PackageArchiveInfo
        // trên single-thread background executor có giới hạn, tránh chặn UI thread / ANR trên máy yếu.
        apkVerifyExecutor.execute {
          var verifiedCanonicalPath: String? = null
          var errCode: String? = null
          var errMsg: String? = null
          try {
            verifiedCanonicalPath = verifyApkFileForInstall(apkFile, rawSha256)
          } catch (verErr: ApkVerificationException) {
            errCode = verErr.code
            errMsg = verErr.message
          } catch (err: Exception) {
            errCode = "APK_VERIFICATION_FAILED"
            errMsg = err.message ?: "Failed to verify APK archive"
          }

          runOnUiThread {
            apkVerificationInFlight = false
            if (capturedEpoch != installVerificationEpoch || isFinishing || isDestroyed) {
              pendingInstallRequest = null
              result.error("INSTALL_CANCELLED", "Install session cancelled before completion", null)
              return@runOnUiThread
            }
            if (errCode != null || verifiedCanonicalPath == null) {
              pendingInstallRequest = null
              result.error(errCode ?: "APK_VERIFICATION_FAILED", errMsg ?: "Failed to verify APK archive", null)
              return@runOnUiThread
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
              val settingsIntent =
                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")).apply {
                  addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
              runCatching { startActivity(settingsIntent) }
                .onSuccess {
                  pendingInstallRequest =
                    PendingInstallRequest(
                      canonicalPath = verifiedCanonicalPath,
                      expectedSha256 = rawSha256!!,
                      requestedAtElapsedRealtime = SystemClock.elapsedRealtime(),
                    )
                  result.success("permission_required")
                }
                .onFailure { err ->
                  pendingInstallRequest = null
                  result.error("SETTINGS_LAUNCH_FAILED", err.message ?: "Unable to open Unknown Sources settings", null)
                }
              return@runOnUiThread
            }
            pendingInstallRequest = null
            runCatching { launchPackageInstaller(File(verifiedCanonicalPath)) }
              .onSuccess { result.success("launched") }
              .onFailure { err -> result.error("INSTALL_LAUNCH_FAILED", err.message, null) }
          }
        }
      }
      else -> result.notImplemented()
    }
  }

  private fun verifyApkFileForInstall(apkFile: File, expectedSha256: String?): String {
    if (expectedSha256.isNullOrEmpty() || !SHA256_REGEX.matches(expectedSha256)) {
      throw ApkVerificationException("MISSING_APK_DIGEST", "Valid 64-hex SHA-256 digest is required")
    }
    val updateDir = File(cacheDir, "app_updates").apply { mkdirs() }
    val canonicalDir = runCatching { updateDir.canonicalFile.path }.getOrNull()
    val canonicalApk = runCatching { apkFile.canonicalFile.path }.getOrNull()
    if (canonicalDir == null ||
      canonicalApk == null ||
      !canonicalApk.startsWith("$canonicalDir${File.separator}") ||
      !apkFile.isFile
    ) {
      throw ApkVerificationException("UNTRUSTED_APK_PATH", "APK must reside inside app_updates cache")
    }
    val length = apkFile.length()
    if (length <= 0L || length > MAX_APK_BYTES) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException("APK_SIZE_INVALID", "APK file size is out of bounds")
    }
    val actualSha256 = computeFileSha256Hex(File(canonicalApk))
    if (actualSha256 != expectedSha256) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException("APK_SHA256_MISMATCH", "APK SHA-256 digest mismatch")
    }

    val archiveInfo =
      getArchivePackageInfo(canonicalApk)
        ?: run {
          runCatching { apkFile.delete() }
          throw ApkVerificationException("INVALID_APK_ARCHIVE", "Failed to parse Android package archive")
        }

    if (archiveInfo.packageName != packageName) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException("APK_PACKAGE_MISMATCH", "Archive packageName does not match installed app")
    }

    val installedInfo = getInstalledSelfPackageInfo()
    val installedVersionCode = PackageInfoCompat.getLongVersionCode(installedInfo)
    val candidateVersionCode = PackageInfoCompat.getLongVersionCode(archiveInfo)
    if (candidateVersionCode <= installedVersionCode) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException(
        "APK_VERSION_DOWNGRADE",
        "Candidate versionCode ($candidateVersionCode) must exceed installed versionCode ($installedVersionCode)",
      )
    }

    val candidateMinSdk =
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
        archiveInfo.applicationInfo?.minSdkVersion ?: 1
      } else {
        1
      }
    if (candidateMinSdk > Build.VERSION.SDK_INT) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException(
        "APK_MIN_SDK_INCOMPATIBLE",
        "Candidate minSdkVersion ($candidateMinSdk) exceeds device SDK (${Build.VERSION.SDK_INT})",
      )
    }

    val archiveSigners = extractSignerCertificates(archiveInfo)
    if (archiveSigners.isEmpty()) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException("APK_UNSIGNED_OR_UNREADABLE", "Archive contains no verified signing certificates")
    }
    val installedSignerDigests =
      extractSignerCertificates(installedInfo).map { sha256Hex(it.toByteArray()) }.toSet()
    val matchesInstalledOrLineage =
      archiveSigners.any { sig ->
        val rawCert = sig.toByteArray()
        val certDigest = sha256Hex(rawCert)
        if (installedSignerDigests.contains(certDigest)) {
          true
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
          packageManager.hasSigningCertificate(packageName, rawCert, PackageManager.CERT_INPUT_RAW_X509)
        } else {
          false
        }
      }
    if (!matchesInstalledOrLineage) {
      runCatching { apkFile.delete() }
      throw ApkVerificationException("APK_SIGNATURE_MISMATCH", "Archive signing certificate does not match installed app")
    }
    return canonicalApk
  }

  private fun getArchivePackageInfo(apkPath: String): PackageInfo? {
    return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      packageManager.getPackageArchiveInfo(
        apkPath,
        PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
      )
    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
      @Suppress("DEPRECATION")
      packageManager.getPackageArchiveInfo(apkPath, PackageManager.GET_SIGNING_CERTIFICATES)
    } else {
      @Suppress("DEPRECATION")
      packageManager.getPackageArchiveInfo(apkPath, PackageManager.GET_SIGNATURES)
    }
  }

  private fun getInstalledSelfPackageInfo(): PackageInfo {
    return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
      packageManager.getPackageInfo(
        packageName,
        PackageManager.PackageInfoFlags.of(PackageManager.GET_SIGNING_CERTIFICATES.toLong()),
      )
    } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
      @Suppress("DEPRECATION")
      packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
    } else {
      @Suppress("DEPRECATION")
      packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
    }
  }

  private fun extractSignerCertificates(info: PackageInfo): List<Signature> {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
      val signingInfo = info.signingInfo
      if (signingInfo != null) {
        val certs =
          if (signingInfo.hasMultipleSigners()) {
            signingInfo.apkContentsSigners
          } else {
            signingInfo.signingCertificateHistory
          }
        if (!certs.isNullOrEmpty()) {
          return certs.toList()
        }
      }
    }
    @Suppress("DEPRECATION")
    return info.signatures?.toList() ?: emptyList()
  }

  private fun computeFileSha256Hex(file: File): String {
    val digest = MessageDigest.getInstance("SHA-256")
    val buffer = ByteArray(8192)
    FileInputStream(file).use { input ->
      while (true) {
        val read = input.read(buffer)
        if (read <= 0) break
        digest.update(buffer, 0, read)
      }
    }
    return bytesToLowerHex(digest.digest())
  }

  private fun sha256Hex(bytes: ByteArray): String {
    val digest = MessageDigest.getInstance("SHA-256")
    return bytesToLowerHex(digest.digest(bytes))
  }

  private fun bytesToLowerHex(bytes: ByteArray): String {
    val hexChars = "0123456789abcdef"
    val sb = StringBuilder(bytes.size * 2)
    for (b in bytes) {
      val v = b.toInt() and 0xff
      sb.append(hexChars[v ushr 4])
      sb.append(hexChars[v and 0x0f])
    }
    return sb.toString()
  }

  private fun launchPackageInstaller(apkFile: File) {
    val contentUri = FileProvider.getUriForFile(this, "$packageName.fileprovider", apkFile)
    val installIntent =
      Intent(Intent.ACTION_VIEW).apply {
        setDataAndType(contentUri, "application/vnd.android.package-archive")
        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
      }
    startActivity(installIntent)
  }

  private fun handleNotificationCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "getPermissionStatus" -> result.success(resolvePermissionStatus())
      "requestPermission" -> requestPostNotificationsPermission(result)
      "openNotificationSettings" -> {
        openAppNotificationSettings()
        result.success(null)
      }
      "showNotification" -> {
        showSystemNotification(call)
        result.success(null)
      }
      "cancelByTag" -> {
        val tag = call.argument<String>("tag")
        val id = call.argument<Number>("id")?.toInt() ?: (tag?.hashCode() ?: 0)
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!tag.isNullOrBlank()) {
          manager.cancel(tag, id)
        } else {
          manager.cancel(id)
        }
        result.success(null)
      }
      "cancelAll" -> {
        NotificationManagerCompat.from(this).cancelAll()
        result.success(null)
      }
      "consumeInitialRoute" -> {
        dartNotificationListenerReady = true
        val route = pendingInitialRoute
        pendingInitialRoute = null
        result.success(route)
      }
      else -> result.notImplemented()
    }
  }

  private fun resolvePermissionStatus(): String {
    val notificationsEnabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
      return if (notificationsEnabled) "granted" else "permanentlyDenied"
    }
    val granted =
      ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED
    if (granted) {
      return if (notificationsEnabled) "granted" else "permanentlyDenied"
    }
    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    val requestedBefore = prefs.getBoolean(KEY_REQUESTED_ONCE, false)
    if (!requestedBefore) {
      return "notDetermined"
    }
    val canShowRationale =
      ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.POST_NOTIFICATIONS)
    return if (canShowRationale) "denied" else "permanentlyDenied"
  }

  private fun requestPostNotificationsPermission(result: MethodChannel.Result) {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
      result.success(resolvePermissionStatus())
      return
    }
    val alreadyGranted =
      ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED
    if (alreadyGranted) {
      result.success(resolvePermissionStatus())
      return
    }
    if (pendingPermissionResult != null) {
      result.success(resolvePermissionStatus())
      return
    }
    pendingPermissionResult = result
    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      .edit()
      .putBoolean(KEY_REQUESTED_ONCE, true)
      .apply()
    ActivityCompat.requestPermissions(
      this,
      arrayOf(Manifest.permission.POST_NOTIFICATIONS),
      REQ_POST_NOTIFICATIONS,
    )
  }

  override fun onRequestPermissionsResult(
    requestCode: Int,
    permissions: Array<out String>,
    grantResults: IntArray,
  ) {
    super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    if (requestCode != REQ_POST_NOTIFICATIONS) return
    val callback = pendingPermissionResult ?: return
    pendingPermissionResult = null
    val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
    if (granted && NotificationManagerCompat.from(this).areNotificationsEnabled()) {
      ensureNotificationChannels()
      callback.success("granted")
    } else {
      callback.success(resolvePermissionStatus())
    }
  }

  private fun openAppNotificationSettings() {
    val settingsIntent =
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
          putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
      } else {
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
          data = Uri.fromParts("package", packageName, null)
        }
      }
    settingsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    runCatching { startActivity(settingsIntent) }.onFailure {
      val fallback =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
          data = Uri.fromParts("package", packageName, null)
          addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
      runCatching { startActivity(fallback) }
    }
  }

  private fun ensureNotificationChannels() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    runCatching {
      manager.deleteNotificationChannel(LEGACY_CHANNEL_CHAT)
      manager.deleteNotificationChannel(LEGACY_CHANNEL_SCHOOL)
    }
    val chatChannel =
      NotificationChannel(
        CHANNEL_CHAT,
        getString(R.string.hn_channel_chat_name),
        NotificationManager.IMPORTANCE_HIGH,
      ).apply {
        description = getString(R.string.hn_channel_chat_desc)
        enableVibration(true)
        lockscreenVisibility = Notification.VISIBILITY_PRIVATE
      }
    val schoolChannel =
      NotificationChannel(
        CHANNEL_SCHOOL,
        getString(R.string.hn_channel_general_name),
        NotificationManager.IMPORTANCE_HIGH,
      ).apply {
        description = getString(R.string.hn_channel_general_desc)
        enableVibration(true)
        lockscreenVisibility = Notification.VISIBILITY_PRIVATE
      }
    manager.createNotificationChannel(chatChannel)
    manager.createNotificationChannel(schoolChannel)
  }

  private fun showSystemNotification(call: MethodCall) {
    if (resolvePermissionStatus() != "granted") return
    ensureNotificationChannels()
    val rawChannel = call.argument<String>("channel") ?: "chat"
    val channelId = if (rawChannel == "chat") CHANNEL_CHAT else CHANNEL_SCHOOL
    val title = (call.argument<String>("title") ?: "").trim()
    val body = (call.argument<String>("body") ?: "").trim()
    if (title.isEmpty() && body.isEmpty()) return
    val tag = call.argument<String>("tag")?.takeIf { it.isNotBlank() }
    val id = call.argument<Number>("id")?.toInt() ?: (tag?.hashCode() ?: title.hashCode())
    val route = call.argument<String>("route")?.trim()

    val tapIntent =
      Intent(this, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        if (!route.isNullOrEmpty()) {
          putExtra(EXTRA_ROUTE, route)
        }
      }
    val pendingFlags =
      PendingIntent.FLAG_UPDATE_CURRENT or
        (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
    val contentIntent = PendingIntent.getActivity(this, id, tapIntent, pendingFlags)

    val notification =
      NotificationCompat.Builder(this, channelId)
        .setSmallIcon(R.drawable.ic_stat_kindexa)
        .setContentTitle(title)
        .setContentText(body)
        .setStyle(NotificationCompat.BigTextStyle().bigText(body))
        .setPriority(NotificationCompat.PRIORITY_HIGH)
        .setCategory(
          if (rawChannel == "chat") NotificationCompat.CATEGORY_MESSAGE else NotificationCompat.CATEGORY_STATUS,
        )
        .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
        .setAutoCancel(true)
        .setContentIntent(contentIntent)
        .build()

    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    if (tag != null) {
      manager.notify(tag, id, notification)
    } else {
      manager.notify(id, notification)
    }
  }

  private fun isSafeInternalRoute(route: String): Boolean {
    if (!route.startsWith("/") || route.startsWith("//") || route.contains("://") || route.contains("..")) {
      return false
    }
    val lower = route.lowercase()
    return !lower.contains("%2e") &&
      !lower.contains("%2f") &&
      !lower.startsWith("/admin") &&
      !lower.startsWith("/superadmin")
  }

  private fun captureRouteFromIntent(incoming: Intent?, dispatchImmediately: Boolean) {
    val route = incoming?.getStringExtra(EXTRA_ROUTE)?.trim()
    if (route.isNullOrEmpty()) return
    incoming.removeExtra(EXTRA_ROUTE)
    if (!isSafeInternalRoute(route)) return
    val channel = notificationsChannel
    if (dispatchImmediately && dartNotificationListenerReady && channel != null) {
      runOnUiThread { channel.invokeMethod("onNotificationTap", mapOf("route" to route)) }
    } else {
      pendingInitialRoute = route
    }
  }
}
