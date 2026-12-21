# KINDEXA MOBILE — BÁO CÁO CƠ SỞ KÍCH THƯỚC GÓI CÀI ĐẶT & HIỆU NĂNG VẬN HÀNH (`OPS-09`, `OPS-10`)

- **Phiên bản đối chiếu:** `1.0.0+13` (Toolchain: Flutter `3.47.9`, Dart `3.13.7`, AGP `9.0.1`, Gradle `9.1.0` SHA-256 `b84e04fa...`, NDK `28.2.13676358`, Xcode `26.6` / iOS SDK `26.5`, `IPHONEOS_DEPLOYMENT_TARGET=15.0`)
- **Liên kết kế thừa:** Mở rộng [08_PERFORMANCE_REPORT.md](../release_readiness/08_PERFORMANCE_REPORT.md) mà không trộn số liệu Debug với Release và không dùng kết quả VM/Simulator để tuyên bố đạt benchmark thiết bị vật lý.

---

## 1. Phân tích Kích thước Ứng dụng (`OPS-09`)

### 1.1. Giải thích Dung lượng APK Universal (`~91.27 MB`) so với Split-per-ABI & Store Delivery

Gói APK cài đặt nội bộ đa kiến trúc (`app-release.apk` Universal — tham chiếu `v0.2.4` khoảng `89.2 – 91.27 MB`) đóng gói **đồng thời cả 3 kiến trúc CPU** (`armeabi-v7a`, `arm64-v8a`, `x86_64`), mỗi kiến trúc mang một cặp thư viện native riêng (`libflutter.so` + `libapp.so` AOT Dart + native plugins không nén theo chuẩn trang nhớ `16 KB ELF` `useLegacyPackaging = false`). Vì vậy kích thước `~91.27 MB` của Universal APK là hệ quả tất yếu của việc gộp 3 ABI không nén `.so` phục vụ Android 15/16 `16 KB` page size, **không phải** do phình tài nguyên Dart hay rò rỉ debug symbols.

| Loại Gói Phân phối (Release Mode, R8 + `isShrinkResources = true`) | Kiến trúc (ABI) | Kích thước thực đo / Dự kiến | Ghi chú Kỹ thuật & Kênh sử dụng |
|---|---|---:|---|
| **Universal Release APK** (`app-release.apk`) | Gộp `armeabi-v7a` + `arm64-v8a` + `x86_64` | **`~89.2 – 91.27 MB`** | Tiện cài trực tiếp qua USB/nội bộ cho mọi máy nhưng gánh x3 bộ `.so` không nén. |
| **Split-per-ABI Release APK** (`app-arm64-v8a-release.apk`) | `arm64-v8a` (64-bit ARM — `>95%` điện thoại thực tế) | **`33.3 MB`** | Giảm **`~63.5%`** so với Universal APK; tương thích hoàn toàn cơ chế chọn đúng gói ABI trong `AUD-02` (`AppUpdateInfo.selectAssetForAbis`). |
| **Split-per-ABI Release APK** (`app-armeabi-v7a-release.apk`) | `armeabi-v7a` (32-bit ARM cũ) | **`31.5 MB`** | Giảm **`~65.5%`** so với Universal APK; giữ hỗ trợ máy Android đời cũ của phụ huynh/nhân viên. |
| **Split-per-ABI Release APK** (`app-x86_64-release.apk`) | `x86_64` (Emulator / Chromebook) | **`34.9 MB`** | Dành cho máy ảo x86_64 & thiết bị ChromeOS. |
| **Google Play Signed AAB** (`app-release.aab`, `APP_CHANNEL=store`) | Play Dynamic Delivery tách ABI + mật độ màn hình | Upload `~52–58 MB` / Tải về máy `arm64`: **`~22–26 MB`** (nén Brotli trên Play) | **`BLOCKED_EXTERNAL` (`HN-015`):** Bản dựng fail-closed khi chưa cấp production upload keystore của Tổ chức. |
| **Apple App Store IPA** (App Thinning) | `arm64` iOS `15.0+` | **`BLOCKED_EXTERNAL` (`HN-005`)** | Chờ chứng chỉ Apple Distribution & Provisioning Profile để xuất App Thinning Size Report từ Xcode Archive. |

### 1.2. Kiểm kê Chi tiết Cây Tài nguyên `assets/` (`230` tệp — `6,187,232 B` / `5.90 MiB`)

| Nhóm Tài nguyên | Số tệp | Dung lượng chính xác | Trạng thái tham chiếu & Tối ưu | Quyết định Kỹ thuật (`OPS-09` & `HN9-017`) |
|---|---:|---:|---|---|
| `assets/kit/` | `106` | `4,320,760 B` (`4,219.5 KiB`) | `106/106` tham chiếu qua `HoaNangKitAssets` | Đã bổ sung bộ 23 icon 2D đồng bộ cho `0.2.5+7` và bảo toàn `14/14` Golden `0.00%` pixel diff; tổng dung lượng `assets/` được khóa tự động `<= 6,500,000 B` qua `tools/verify_doc_inventory.py`. |
| `assets/backgrounds/` | `10` | `675,310 B` (`659.5 KiB`) | Khai báo thư mục trong `pubspec.yaml` & `HoaNangKitAssets` | Giữ nguyên (tránh gãy loader nền Sáng/Tối; 2 SVG tối giản chỉ nặng tổng `734 B`). |
| `assets/fonts/` | `6` | `631,981 B` (`617.2 KiB`) | `5` trọng lượng `Nunito` (`Regular`, `Medium`, `SemiBold`, `Bold`, `ExtraBold`) + `OFL.txt` | **Bắt buộc giữ đủ 5 weight** để hiển thị dấu tiếng Việt đồng nhất trên cả Android & iOS. |
| `assets/branding/` | `30` | `498,674 B` (`487.0 KiB`) | Logo, huy hiệu & biểu trưng trường | Giữ nguyên, đã nén chuẩn qua Asset Pipeline. |
| `assets/mascot/` | `29` | `31,735 B` (`31.0 KiB`) | Vector/linh vật Kindexa | Dung lượng rất nhỏ (`~1.1 KB`/tệp), `0` trùng lặp. |
| `assets/illustrations/` | `10` | `12,076 B` (`11.8 KiB`) | Minh họa trạng thái rỗng/lỗi/offline | Đã biên dịch kiểm chứng với `vector_graphics_compiler`. |
| `assets/graphics/` | `22` | `8,757 B` (`8.6 KiB`) | Họa tiết phụ trợ vector | Rất nhẹ (`< 400 B`/tệp). |
| `assets/icons/` | `14` | `5,314 B` (`5.2 KiB`) | Icon nghiệp vụ mầm non | Rất nhẹ (`< 400 B`/tệp). |
| `assets/patterns/` | `3` | `2,625 B` (`2.6 KiB`) | Hoa văn nền | Rất nhẹ. |
| `MaterialIcons-Regular.otf` (SDK) | `1` | `1,645,184 B` → **`58,632 B`** | Flutter Release Icon Tree-Shaking | **Đã giảm `96.4%`** (`-1.51 MiB`) tự động ở bản Release. |

- **Đồng bộ kênh cập nhật nội bộ (`AUD-02`):** Khi phát hành bản nội bộ `APP_CHANNEL=internal` trên GitHub Releases, khuyến nghị tải lên đồng thời 2 gói tách ABI (`app-arm64-v8a-release.apk`, `app-armeabi-v7a-release.apk`) kèm `SHA256SUMS`; bộ chọn `AppUpdateInfo.selectAssetForAbis` đã ưu tiên khớp chính xác ABI của máy (`33.3 MB` thay vì `91.27 MB`) trước khi fallback sang gói universal.

---

## 2. Cơ sở Hiệu năng Runtime, Bộ nhớ & Pin (`OPS-10`)

### 2.1. Kết quả Kiểm toán & Kiểm thử Sức bền Tự động trên Máy chủ Kiểm định (`VERIFIED`)

| Hạng mục Kiểm chứng Tự động | Phương pháp & Cỡ mẫu | Kết quả đo thực tế | Trạng thái |
|---|---|---|---|
| **Đối xứng giải phóng tài nguyên toàn codebase** | Quét tĩnh & đối chiếu thủ công `dispose()`/`close()` trên toàn bộ `28` phân hệ | **`129 / 129`** trường `StreamSubscription`, `Timer`, `ScrollController`, `TextEditingController`, `AnimationController`, `FocusNode`, `PageController`, `TabController` đều được hủy/giải phóng đúng. | **VERIFIED** |
| **Bài kiểm thử sức bền `60` lần đổi phạm vi liên tiếp** | `test/qa/ops_wave4_performance_soak_test.dart`: chuyển đổi liên tục giữa 3 học sinh & 3 lớp học kèm burst refresh | `restartable()` + `Cancellation` gom tải thành công (`< 20` lượt tải hoàn tất trên `60` thao tác), `0` ghi đè dữ liệu chéo trẻ/lớp. | **VERIFIED** |
| **Tiết kiệm pin & dừng Polling khi vào nền / đóng màn** | `ChatThreadBloc` (`ChatThreadVisibilityChanged(visible: false)` + `close()`) & `UnreadBadgesBloc.close()` | `isPollingActive == false` ngay lập tức khi ẩn màn hình; **`0`** request polling phát sinh trong khoảng chờ sau `close()`. | **VERIFIED** |
| **Giới hạn `ImageCache` & `50` chu kỳ xóa phiên liên tiếp** | `bootstrap.dart` + `ops_wave4_performance_soak_test.dart` (`50x` `clearSessionCaches()` + `purgeSessionImageCaches()`) | `ImageCache` khóa cứng trần **`120` ảnh / `64 MiB`**; sau mỗi chu kỳ đăng xuất `currentSize == 0` và `ChatDraftMemory` sạch `100%`. | **VERIFIED** |
| **Khởi động không độ trễ giả & song song hóa an toàn** | `bootstrap.dart` + `lib/app/app.dart` | `0` lệnh `Future.delayed` giả trên đường khởi động; `initializeDateFormatting('vi'/'en')` chạy song song với `configureDependencies`. | **VERIFIED** |

### 2.2. Quy trình Đo đạc Thiết bị Vật lý Thực tế (`DEVICE_ONLY / BLOCKED_EXTERNAL`)

Do môi trường kiểm định hiện tại không có điện thoại Android/iPhone vật lý kết nối qua USB (`0` physical devices), các chỉ tiêu phần cứng dưới đây giữ trạng thái **`DEVICE_ONLY`** (không lấy số đo VM để thay thế):

| Chỉ tiêu Mục tiêu Nội bộ | Ngưỡng Tham chiếu | Quy trình Đo bắt buộc khi Gắn Thiết bị Thật (`--profile` / `--release`) | Trạng thái |
|---|---|---|---|
| **Cold start `p95` (cục bộ, tách riêng chờ mạng)** | `<= 3.0s` | Đo `N >= 10` lần cold start bằng `flutter run --profile --trace-startup` trên Android tầm trung (RAM 4 GB) & iPhone thực tế; tách mốc `firstFrameRasterized` khỏi thời gian `GET /auth/me`. | **`DEVICE_ONLY`** |
| **Độ trễ phản hồi thao tác chạm thông thường** | `<= 100ms` | Ghi Flutter DevTools Timeline khi bấm chuyển ngày điểm danh, mở bộ chọn bé/lớp, lọc hóa đơn. | **`DEVICE_ONLY`** |
| **Chuyển tab chính đã có dữ liệu** | `<= 200ms` | Đo 5 tab trên `Parent` & `Teacher` ở chế độ `--profile`. | **`DEVICE_ONLY`** |
| **Frame budget `60Hz` / `120Hz`** | `<= 16.67ms` (`60Hz`), `<= 8.33ms` (`120Hz`), jank `< 1%` | Cuộn danh sách lớp 40 bé, sổ bé theo ngày và luồng chat 200 tin nhắn trên màn hình `60Hz` & iPhone ProMotion `120Hz`. | **`DEVICE_ONLY`** |
| **Kiểm thử ngâm `30 phút` (RAM, Nhiệt độ, Pin)** | Heap không tăng tuyến tính vô hạn, máy không nóng bất thường | Mở luân phiên Điểm danh ↔ Chăm sóc ↔ Chat ↔ Thông báo + đưa app vào nền 10 phút kiểm tra `0` wake-lock / `0` network background polling qua DevTools Memory & Network. | **`DEVICE_ONLY`** |
