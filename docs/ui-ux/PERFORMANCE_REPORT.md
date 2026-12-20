# PERFORMANCE_REPORT.md — Báo Cáo Đo Lường Hiệu Năng, Bộ Nhớ & Ngân Sách Tài Nguyên

- **Dự án:** Kindexa Mobile (`school_mobile` `0.3.4+12`)
- **Toolchain & Đồ họa:** Flutter `3.47.9` / Dart `3.13.7` · Engine Impeller (iOS Metal / Android Vulkan & OpenGL ES) · Android 15/16 `16 KB` Page Alignment.

---

## 1. Đo Lường Thực Tế Bản Build Release & Ngân Sách Tài Nguyên

| Chỉ số hiệu năng & đóng gói | Ngưỡng mục tiêu | Kết quả đo thực tế (`PASS`) | Công cụ / Lệnh kiểm chứng |
|---|---|---|---|
| **Ngân sách cây `assets/`** | `<= 260` tệp & `<= 6,500,000 B` (`6.20 MiB`) | **`230` tệp — `6,187,232 B`** (`95.19%` hạn mức, còn dư `312,768 B`) | `python3 tools/verify_doc_inventory.py` |
| **Tree-shaking Font Icon (`MaterialIcons-Regular.otf`)** | Giảm `>= 90%` dung lượng phông biểu tượng | **`1,645,184 B` → `63,952 B` (giảm `96.1%`)** | `bash tools/build_internal_apk.sh` (`assembleRelease`) |
| **Chuẩn căn biên trang `16 KB` ELF & `FULL_RELRO` (Android 15/16)** | `100%` thư viện native 64-bit (`arm64-v8a`, `x86_64`) đạt `p_align >= 16 KB`, `STORED@16KB` | **`8/8` thư viện 64-bit `PASS` (`0` lỗi)**: `libapp.so` (`64 KB`, `DART_AOT_NO_GOT`), `libflutter.so` (`64 KB`, `FULL_RELRO`), `libdartjni.so` (`16 KB`), `libdatastore_shared_counter.so` (`16 KB`) | `python3 tools/check_16kb_elf.py build/app/outputs/flutter-apk/app-release.apk` |
| **Bản cài Universal Fat APK (`arm64-v8a` + `armeabi-v7a` + `x86_64`)** | Đóng gói đa kiến trúc phục vụ phát hành nội bộ tự cập nhật | **`94.6 MB` (`90 MiB`)** cho 3 ABI gộp chung (tương đương `~29–32 MB` trên mỗi thiết bị `arm64-v8a` khi tách App Bundle `.aab`) | `build/app/outputs/flutter-apk/app-release.apk` |
| **Nợ kỹ thuật cấu trúc (`quality_baseline.json`)** | `0` ngoại lệ độ dài tệp/hàm/tham số vị trí | **`0` mục (`positional-params = 0`)** trên `997` tệp `lib/` | `dart run tools/check_quality_metrics.dart` |

---

## 2. Tối Ưu Hóa Render Khung Hình (60Hz/120Hz Impeller) & Bộ Nhớ RAM

### 2.1. Loại Bỏ Chi Phí Compositor & Bóng Mờ Nặng GPU
1. **Gờ nổi rắn thay cho Gaussian Blur (`0` `BackdropFilter` trong luồng cuộn):**
   - Toàn bộ thẻ `AppCard(elevated3d: true)`, nút `AppButton` và nút nổi `_JumpToLatestButton` trong `ChatThreadPage` sử dụng gờ đáy rắn (`BoxShadow(offset: Offset(0, 2..3), blurRadius: 0)`), không ép Impeller cấp phát offscreen render target hoặc chạy shader làm mờ trên từng khung hình cuộn.
2. **Dọn sạch Compositor Layer ngay khi kết thúc hiệu ứng:**
   - Trong `HnSpringScale` (`lib/core/theme/app_motion_tokens.dart`), khi độ lệch tỷ lệ `|s - 1.0| < 0.0005` và `!_controller.isAnimating`, widget trả thẳng `child!` thay vì giữ nút `Transform.scale` trong cây RenderObject.
   - Trong `AppExpandableBar` (`lib/core/widgets/app_responsive_frame.dart`), khi thanh tìm kiếm đã mở hoàn tất (`_controller.isCompleted`) thì gỡ bỏ `ClipRect` + `FadeTransition`, và khi đã đóng hoàn tất (`_controller.isDismissed`) thì trả về `const SizedBox.shrink()`.

### 2.2. Ảo Hóa Danh Sách Lớn & Cô Lập Rebuild (`BLoC Selector` + `SliverList.builder`)
- **Ảo hóa danh sách lớp đông (`60+` học sinh):** `TeacherAttendanceView` sử dụng `CustomScrollView` + `SliverList.builder` chỉ dựng các thẻ nằm trong khung nhìn, kết hợp cô lập rebuild từng dòng học sinh khi giáo viên chạm điểm danh (kiểm chứng tự động tại `test/core/performance/performance_optimizations_test.dart` và `test/features/attendance/presentation/teacher_attendance_bloc_test.dart`).
- **Thay thế `23` vòng xoay vô hạn bằng Skeleton có kiểm soát:** Xóa bỏ `23` điểm dùng `CircularProgressIndicator` toàn vùng/chân danh sách, thay bằng `AppSkeleton` / `AppLoadMoreFooter` không gây nhảy kích thước khung (*Zero CLS / Layout Shift*).

### 2.3. Quản Lý Bộ Nhớ Đệm Có Giới Hạn & Chống Rò Rỉ Phiên
1. **Cache `ThemeData` tĩnh (`AppTheme._themeCache`):** Tái sử dụng đúng 1 instance `ThemeData` cho mỗi cặp `(RoleTheme, Brightness)`, không cấp phát lại bảng chữ `Nunito` và `ColorScheme` khi điều hướng.
2. **Cache ảnh đại diện `AppAvatar` giới hạn LRU `<= 64` mục:** Tự động giải phóng mục cũ nhất khi vượt `64` ảnh base64 và xóa trắng ngay khi đăng xuất.
3. **Đóng BLoC & Bộ đệm sự cố RAM an toàn khi đổi phiên (`SessionScope`):** Hủy toàn bộ `ChildSelectorBloc`, `ClassSelectorBloc`, `UnreadBadgesBloc` cũ ở `addPostFrameCallback` và xóa sạch `RedactedErrorReporter.instance.clear()` ngay khi đăng xuất hoặc đổi trường, đảm bảo `0` rò rỉ bộ nhớ hay dữ liệu chéo phiên.
