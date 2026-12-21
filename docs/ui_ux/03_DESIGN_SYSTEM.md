# 03_DESIGN_SYSTEM.md — Hệ Thống Thiết Kế Kindexa Green & Sunshine v4.0

- **Định danh nghệ thuật:** **Kindexa Green & Sunshine v4.0** — ấm áp, tin cậy cho phụ huynh mầm non nhưng sắc gọn, tức thời cho giáo viên và 5 bộ phận vận hành trường học.
- **Kiến trúc Token 3 tầng (chuẩn DTCG):**
  1. **Tầng Primitive (`AppPalette` — `lib/core/theme/app_colors.dart`):** Giá trị màu gốc, thang khoảng cách 4pt, hằng số thời lượng và đường cong vật lý.
  2. **Tầng Semantic (`ColorScheme` + `SemanticColors` + `TactileTheme` + `RoleTheme` — `lib/app/theme/app_theme.dart`):** Ánh xạ ngữ nghĩa theo chế độ Sáng/Tối và không gian vai trò.
  3. **Tầng Component (`lib/core/widgets/app_*.dart` & `lucian_*.dart`):** Chỉ đọc từ tầng Semantic, tuyệt đối không hardcode mã màu thô trên từng màn hình.

---

## 1. Hệ Thống Chữ (`Typography` — `lib/core/theme/app_typography.dart`)

- **Font chữ duy nhất xuyên suốt:** `Nunito` đóng gói nội bộ 5 độ đậm (`Regular 400`, `Medium 500`, `SemiBold 600`, `Bold 700`, `ExtraBold 800`), hiển thị trọn vẹn dấu tiếng Việt kép (`ắ`, `ẫ`, `ệ`, `ử`) không xô lệch dấu ở cả iOS và Android.
- **Chữ số đẳng rộng (`FontFeature.tabularFigures()`):** Áp dụng bắt buộc trên toàn bộ KPI học phí, lương, sĩ số điểm danh (`18/24`), đồng hồ chấm công và bảng tăng trưởng để cột số không nhảy ngang khi giá trị đổi.
- **Quy tắc co giãn chữ (`TextScaler`):** Không bao giờ khóa cứng `TextScaler.noScaling`; hỗ trợ phóng chữ hệ thống tới `200%` (`320dp @ 200%`) kết hợp `AppReadableText` tự xuống dòng trọn chữ (`0` `TextOverflow.ellipsis` trên dữ liệu nghiệp vụ).

| Vai trò chữ | Style Semantic | Cỡ chữ cơ sở (`sp`) | Độ đậm (`FontWeight`) | Line-height (`height`) | Ngữ cảnh sử dụng |
|---|---|---:|---:|---:|---|
| Display / KPI lớn | `displaySmall` / `LucianRollingMetric` | `28–32` | `w800` | `1.15` | Tổng thực thu kế toán, số dư học phí chính |
| Page Title (Top Bar / Heading) | `headlineSmall` / `HnPageHeading` | `19–22` | `w800` | `1.18` | Tiêu đề trang (`Semantics(header: true)`) |
| Section Title | `titleMedium` | `17–18` | `w800` | `1.25` | Tiêu đề nhóm nghiệp vụ (`AppSectionHeader`) |
| Card Title / Sub-header | `titleSmall` | `15–16` | `w700`–`w800` | `1.30` | Tên học sinh, tên đầu việc, mục chăm sóc |
| Body Large | `bodyLarge` | `16` | `w500`–`w600` | `1.45` | Nội dung thông báo trường, tin nhắn hội thoại |
| Body Standard | `bodyMedium` | `14.5–15` | `w500` | `1.42` | Nội dung sổ chăm sóc, mô tả biểu mẫu |
| Secondary Body / Metadata | `bodySmall` | `12.5–13.5` | `w500`–`w600` | `1.32` | Phụ đề, thời gian cập nhật, gợi ý dưới ô nhập |
| Button / Action Label | `labelLarge` | `14.5–15.5` | `w700`–`w800` | `1.20` | Nhãn nút `AppButton`, tab đang chọn |
| Badge / Status Chip / Caption | `labelMedium` / `labelSmall` | `12–13` | `w700`–`w800` | `1.20` | Chip trạng thái, nhãn trục biểu đồ, huy hiệu đếm |

---

## 2. Hệ Thống Khoảng Cách, Lưới Bố Cục & Khung Thích Ứng (`lib/core/theme/app_tokens.dart`)

- **Thang khoảng cách 4pt (`AppSpacing`):**
  `xxs = 4` · `xs = 8` · `sm = 12` · `md = 16` · `lg = 20` · `xl = 24` · `xxl = 32` · `xxxl = 40` (+ `48`).
  Cổng kiểm định tĩnh `check_code_metrics.py` cấm dùng số thô `4/8/12/16/20/24/32/40/48/64` ngoài tệp token.
- **Lề ngang thích ứng (`AppSpacing.screenGutter(width)`):**
  - `< 360dp`: `12dp` (giữ tối đa diện tích đọc trên điện thoại nhỏ `320dp`)
  - `360–599dp`: `16dp` (chuẩn điện thoại phổ thông)
  - `600–839dp`: `24dp` (máy tính bảng dọc / màn gập mở)
  - `>= 840dp`: `32dp` (máy tính bảng ngang / desktop)
- **Giới hạn độ rộng đọc tối ưu (`AppSizes` & `AppResponsiveFrame`):**
  - Nội dung danh sách / chi tiết: `AppSizes.maxContentWidth = 640dp`
  - Biểu mẫu nhập liệu: `AppSizes.maxFormWidth = 560dp`
  - Khung chuyển sang `NavigationRail` bên trái ở độ rộng cửa sổ `>= 600dp` (`RoleShellScaffold`), giữ `LucianNotchedNavBar` gọn ở đáy trên màn `< 600dp`.

---

## 3. Vùng Chạm & Công Thái Học Một Tay (`Touch Targets`)

- **Hằng số chuẩn toàn hệ thống:** `AppSizes.minTouch = 48.0dp` — thỏa đồng thời khuyến nghị **Android (`48×48dp`)** và vượt mức tối thiểu **Apple HIG (`44×44pt`)**.
- **Khoảng tách biệt vùng chạm:** Tối thiểu `AppSpacing.xs (8dp)` (hoặc lề đệm `MaterialTapTargetSize.padded`) giữa các nút hành động cạnh nhau để tránh bấm nhầm khi giáo viên thao tác nhanh một tay.
- **Bảo vệ hành động hệ trọng:** Các thao tác khóa sổ quỹ, chi lương hoặc kích hoạt cảnh báo khẩn cấp dùng `LucianSlideConfirm` (kéo trượt có ngưỡng vận tốc/quãng đường hoặc chạm đúp 2 lần có bộ đếm tự hủy sau `4s`) hoặc `showAppConfirmDialog(destructive: true)`.

---

## 4. Hệ Màu Ngữ Nghĩa Sáng / Tối & Tương Phản WCAG 2.2 AA (`lib/core/theme/app_colors.dart`)

| Vai trò ngữ nghĩa | Light Mode (`Hex`) | Dark Mode (`Hex`) | Tỷ lệ tương phản văn bản / nền đã đo | Ý nghĩa xuyên suốt toàn ứng dụng |
|---|---|---|---|---|
| `primary` / `brandGreen` | `#166E4E` (trên `#FFFDF7`) | `#5EDBA8` (trên `#101A1F`) | Light **`6.14:1`** · Dark **`10.42:1`** (`>= 4.5:1` AA) | Hành động chính, trạng thái chọn, nhận diện Kindexa |
| `scaffoldBackground` | `#FAF4E4` (Kem nắng sớm) | `#101A1F` (Mực đêm dịu mắt) | — | Nền trang tổng thể ấm áp, giảm chói lóa khi nhìn lâu |
| `surface` (Mặt thẻ chính) | `#FFFDF7` (Trắng ngà) | `#17242B` (Đá phiến tối) | Chữ chính `#1B2A32` / `#ECF4F0` đạt **`> 12.5:1`** (AAA) | Bề mặt thẻ `AppCard`, ngăn kéo đáy, hộp thoại |
| `onSurfaceVariant` | `#4A5D68` | `#A7BCC6` | Light **`6.48:1`** · Dark **`7.82:1`** (`>= 4.5:1` AA) | Nhãn phụ, chú thích thời gian, icon chưa chọn |
| `semantic.success` | `#197A4B` / nền `#E2F6EC` | `#63E0A3` / nền `#153628` | **`>= 5.4:1`** (luôn kèm icon tích + chữ) | Học sinh **Đã đến lớp**, đã bàn giao, hóa đơn đã thu |
| `semantic.danger` / `error` | `#B83227` / nền `#FCE8E6` | `#FF8A80` / nền `#3D1A18` | **`>= 5.7:1`** (luôn kèm icon cảnh báo + chữ) | Học sinh **Chưa đến / Vắng**, **Dị ứng nghiêm trọng**, lỗi nhập |
| `semantic.warning` | `#8F5700` / nền `#FFF3D6` | `#FFD166` / nền `#3A2B0F` | **`>= 5.2:1`** | Chờ duyệt, quá giờ chốt suất ăn sáng `08:00`, ngoại tuyến |
| `semantic.info` | `#175CD3` / nền `#E6F0FF` | `#84CAFF` / nền `#142B47` | **`>= 5.6:1`** | Thông báo chung, hướng dẫn đối soát |
| `RoleTheme` (7 vai trò) | Sắc nhấn tinh chỉnh nhẹ theo vai trò (`parent`, `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard`) | Giữ nguyên độ tương phản AA ở Dark Mode | **`>= 4.5:1`** mọi cặp chữ/nền | Giúp nhân sự kiêm nhiệm nhận biết ngay không gian đang mở mà không lòe loẹt |

---

## 5. Hình Khối, Viền & Nhịp Điệu Độ Nổi (`Shape, Border & Tactile Elevation`)

- **Hệ bo góc chuẩn hóa (`AppRadius`):**
  - Thẻ nội dung (`card`): `18dp`
  - Nút bấm & ô nhập (`buttonRadius` / `input`): `14dp`
  - Ngăn kéo đáy (`sheet`): `24dp` (cạnh trên)
  - Chip / Viên nang (`chip`): `999dp` (tròn hai đầu)
- **Quy tắc xen kẽ thẻ phẳng & thẻ 3D (`elevated3d`):**
  - **Mặc định (`elevated3d: false`):** `AppCard` phẳng có viền mảnh `1.2–1.5dp` (`tactile.outlineSubtle`) dùng cho danh sách học sinh, mục nhập sổ chăm sóc, hàng cài đặt để bố cục thoáng và sạch.
  - **Nhấn trọng tâm (`elevated3d: true`):** Gờ đáy xúc giác 3D (`2.5–3dp` `tactile.cardLip`) và nút `AppButton` có độ lún vật lý khi nhấn — **chỉ dùng cho 1–2 thẻ anh hùng / hành động chính mỗi màn hình** (không lồng card 3D bên trong card 3D, không dùng blur/glassmorphism).
