# DESIGN_SYSTEM.md — Hệ Thống Thiết Kế Kindexa "Green & Sunshine" v7.1

- **Nguồn sự thật (Single Source of Truth):**
  - Token JSON đa nền tảng: `mobile/design-system/tokens.json` (`version: "7.1.0"`)
  - Bảng màu & ThemeExtensions: `mobile/lib/core/theme/app_colors.dart`, `tactile_theme.dart`, `activity_colors.dart`
  - Kích thước, Khoảng cách, Bo góc & Thời lượng: `mobile/lib/core/theme/app_tokens.dart`
  - Đường cong & Vật lý Lò xo: `mobile/lib/core/theme/app_motion_tokens.dart`
  - Kiểu chữ: `mobile/lib/app/theme/app_typography.dart` (`Nunito`)
  - Cấu hình Material 3 Theme: `mobile/lib/app/theme/app_theme.dart`

---

## 1. Hệ Màu Ngữ Nghĩa & Chế Độ Sáng / Tối (Semantic Color System & Light/Dark)

Kindexa sử dụng triết lý **Pastel Surface + Deep Ink** ở chế độ Sáng và **Deep Slate + Luminous Mint** ở chế độ Tối, đảm bảo độ tương phản văn bản và nhãn trạng thái luôn đạt chuẩn **WCAG 2.2 AA/AAA (`>= 4.5:1` đến `>= 7.0:1`)**. Mọi trạng thái không bao giờ chỉ dựa vào màu sắc mà luôn đi kèm biểu tượng và nhãn chữ (`AppStatusChip`).

### 1.1. Màu Thương Hiệu & Phân Tầng Bề Mặt (`Surface Hierarchy`)

| Vai trò Token | Light Mode | Dark Mode | Mục đích sử dụng |
|---|---|---|---|
| `background` | `#F6FAF7` | `#131F24` | Nền trang tổng thể dịu mắt, giảm chói dưới ánh sáng mạnh. |
| `surface` | `#FFFFFF` | `#1B2B32` | Mặt thẻ `AppCard`, `AppBar`, `FacebookMenuTopBar`, `BottomSheet`. |
| `surfaceSubtle` | `#EEF5F0` | `#20333B` | Ô nhập liệu, nút tròn `HnTopBarIconButton`, nền phân đoạn `HnSegmentedTabs`. |
| `brandPrimary` | `#13744F` | `#75DDAA` | Hành động chính (CTA), nhãn đang chọn, tiêu điểm thương hiệu. |
| `sproutVivid` | `#52C78B` | `#52C78B` | Thanh tiến độ, điểm nhấn giọt nước và huy hiệu tích cực. |
| `sunAccent` | `#FFBF42` | `#FFD94A` | Điểm nhấn nắng ấm, thông báo cần chú ý thân thiện. |
| `outlineSubtle` | `#DBE6E7` | `#37464F` | Viền thẻ `1.5dp` sắc nét thay thế bóng đổ mờ gây nhiễu. |

### 1.2. Màu Trạng Thái Ngữ Nghĩa (`SemanticColors`) & Hoạt Động Mầm Non (`ActivityColors`)

| Nhóm | Token | Light (`Foreground / Container`) | Dark (`Foreground / Container`) | Ngữ cảnh nghiệp vụ |
|---|---|---|---|---|
| **Semantic** | `success` | `#10543F` / `#D5F7E5` | `#96E7B9` / `#163C34` | Học sinh đã đến lớp, đã đón hợp lệ, đã tất toán học phí. |
| **Semantic** | `warning` | `#754C0D` / `#FFF1C5` | `#FFD94A` / `#3B2D0E` | Chờ duyệt, đóng một phần, lô kho cận hạn, ghi chú riêng. |
| **Semantic** | `danger` | `#9D233A` / `#FFE4E7` | `#FFA3A6` / `#42191D` | Học sinh chưa đến/vắng, cảnh báo dị ứng, khẩn cấp cổng, quá hạn. |
| **Semantic** | `info` | `#204F80` / `#DEEFFF` | `#7CE0FF` / `#122F42` | Dạy thay, thông báo nội bộ, đối soát đang xử lý. |
| **Activity** | `meal / sleep / learning / care / attendance / emotion` | 6 cặp màu pastel chuyên biệt (`ActivityColors.light`) | 6 cặp màu dịu mắt (`ActivityColors.dark`) | Phân loại nhanh 6 mục trong Sổ chăm sóc hàng ngày & Pháp lý. |

---

## 2. Hệ Thống Chữ (`AppTypography` — Phông chữ `Nunito`)

Phông chữ `Nunito` hỗ trợ trọn vẹn dấu tiếng Việt (kể cả dấu kép `ấ, ệ, ử, ẵ`) với đầu nét bo tròn thân thiện mầm non nhưng giữ trục chữ đứng rõ ràng cho bảng số liệu kế toán/nhân sự:

- **Quy tắc cỡ chữ chuẩn:** Sử dụng cỡ chữ tiêu chuẩn thương mại (`bodyMedium: 14sp`, `bodyLarge: 16sp`, `titleSmall: 15sp`, `titleMedium: 17sp`, `titleLarge: 20sp`, `headlineSmall: 24sp`) — không phóng đại thô ở `1.0x`, đồng thời hỗ trợ co giãn mượt tới **`200%` (`TextScaler.linear(2.0)`)** nhờ `AppReadableText` và bố cục tự xuống dòng (`Wrap` / `LayoutBuilder`).
- **Số liệu tài chính & thời gian:** Định dạng nhất quán qua `Formatters` (`dd/MM/yyyy`, tiền tệ Việt Nam `đ`, múi giờ trường `Asia/Ho_Chi_Minh`).

---

## 3. Hệ Thống Khoảng Cách, Lưới Bố Cục & Responsive (`AppSpacing` & `AppSizes`)

### 3.1. Thang Khoảng Cách Hệ 4dp (`AppSpacing`)
- `xxs: 4dp` · `xs: 8dp` · `sm: 12dp` · `md: 16dp` · `lg: 20dp` · `xl: 24dp` · `xxl: 32dp` · `xxxl: 40dp`.
- **Lề trang thích ứng (`AppSpacing.screenGutter(width)`):**
  - Màn hình nhỏ `< 360dp` (iPhone SE / máy 320dp): `12dp` để tối đa hóa diện tích đọc chữ ở `200%`.
  - Điện thoại tiêu chuẩn `360dp – 599dp`: `16dp`.
  - Máy tính bảng `>= 600dp`: `24dp` kết hợp khung căn giữa.

### 3.2. Điểm Gãy Thích Ứng Đa Thiết Bị (Adaptive Breakpoints)

| Khung nhìn (`Viewport Width`) | Chế độ Bố cục | Cơ chế Điều hướng & Khung Nội dung |
|---|---|---|
| **`320dp – 359dp` (Compact)** | Điện thoại nhỏ / Phóng chữ lớn | Lề `12dp`, `FAB` tự thu gọn về dạng icon, thanh lọc chuyển sang cuộn ngang hoặc `Wrap`, `LucianNotchedNavBar` dưới đáy. |
| **`360dp – 599dp` (Medium Phone)** | Điện thoại tiêu chuẩn | Lề `16dp`, thao tác 1 tay tối ưu ở nửa dưới màn hình, `LucianNotchedNavBar` hiệu ứng giọt nước. |
| **`600dp – 839dp` (Large Phone / Small Tablet)** | Khung đọc căn giữa | Lề `24dp`, nội dung tự căn giữa trong `AppResponsiveFrame` (`maxWidth: 640dp`) và biểu mẫu trong `AppResponsiveFrame.form` (`maxWidth: 560dp`). |
| **`>= 840dp` (Tablet / Desktop Window)** | Bàn làm việc 2 cột | Tự động chuyển thanh điều hướng dưới đáy sang `NavigationRail` bên trái + khung nội dung căn giữa `640dp`/`560dp`. |

---

## 4. Phân Cấp Độ Nổi 2D / 3D Có Chọn Lọc (`Selective Tactile Elevation`)

Để giao diện vừa có bản sắc thân thiện vừa không bị rối mắt hay lòe loẹt:

1. **Thẻ Hero & Nút CTA Chính (`elevated3d: true` / `AppButtonVariant.primary`):** Có viền `1.5dp` và gờ đáy rắn `3dp` (`brandDepth` / `cardShadow`, `blurRadius: 0`) tạo cảm giác nút bấm vật lý chắc chắn mà không tốn chi phí render bóng mờ GPU.
2. **Thẻ Danh Sách & Biểu Mẫu Hàng Ngày (`elevated3d: false` — mặc định của `AppCard`):** Mặt phẳng 2D sạch sẽ, bo góc `AppRadius.card` (`16dp`), viền `1.5dp` `outlineSubtle` (hoặc viền màu ngữ nghĩa Đỏ/Xanh lá cho thẻ điểm danh & bàn giao trẻ).
3. **Lớp Phủ & Bottom Sheet (`showAppBottomSheet`):** Bo góc đỉnh `24dp`, thanh kéo chỉ thị rõ ràng, khóa cuộn nền bên dưới an toàn.

---

## 5. Motion Design Tokens (`AppDurations`, `AppCurves`, `AppSprings`)

Được đồng bộ chặt chẽ giữa `design-system/tokens.json` (`motion` & `motionPhysics`) và `lib/core/theme/app_motion_tokens.dart`:

- **Thời lượng (`AppDurations`):** `press: 80ms`, `release: 120ms`, `fast/selection: 150ms`, `micro: 180ms`, `standard: 200ms`, `settled: 220ms`, `medium: 240ms`, `navigation/page: 260ms`, `sheet: 280ms`, `reducedMotion: 0ms`.
- **Đường cong (`AppCurves`):**
  - `spatialFast`: `Cubic(0.22, 1.16, 0.36, 1.0)` (có độ nảy nhẹ cho vi tương tác vị trí/tỷ lệ).
  - `spatialStandard`: `Cubic(0.20, 0.90, 0.25, 1.0)` (mở thanh tìm kiếm, chuyển khung).
  - `effectsStandard`: `Cubic(0.20, 0.80, 0.20, 1.0)` (độ mờ và màu sắc đơn điệu `[0..1]`).
- **Lò xo vật lý (`AppSprings`):**
  - `spatialSnappy`: `mass: 1.0, stiffness: 520, damping: 28` ($\zeta \approx 0.61$).
  - `spatialExpressive`: `mass: 1.0, stiffness: 380, damping: 22` ($\zeta \approx 0.56$).
  - `spatialGentle`: `mass: 1.0, stiffness: 280, damping: 26` ($\zeta \approx 0.78$).
  - `effectsCriticallyDamped`: `mass: 1.0, stiffness: 420, damping: 41` ($\zeta \approx 1.00$).
