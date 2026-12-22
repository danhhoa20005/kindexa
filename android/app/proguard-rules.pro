# Giữ các lớp reflection của Flutter embedding và flutter_secure_storage / Tink
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class com.google.crypto.tink.** { *; }
# Giữ các BroadcastReceiver AppWidgetProvider & store widget ngoài màn hình khi bật R8 minify
-keep class vn.kindexa.app.Kindexa*WidgetProvider { *; }
-keep class vn.kindexa.app.KindexaHomeWidgetStore { *; }
-dontwarn com.google.crypto.tink.**
-dontwarn javax.annotation.**
# Flutter embedding tham chiếu tùy chọn tới Play Core deferred components (không dùng trong app này).
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
