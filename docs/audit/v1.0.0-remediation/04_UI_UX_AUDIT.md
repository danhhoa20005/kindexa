# 04 — KIỂM TOÁN HỆ THIẾT KẾ, UI/UX, TRỢ NĂNG & ĐA THIẾT BỊ (UI/UX, A11Y & RESPONSIVE AUDIT)

Báo cáo này ghi nhận kết quả đối chiếu và hoàn thiện toàn diện giao diện **Kindexa Mobile `v1.0.0` (`1.0.0+13`)** theo chuẩn **Material Design 3**, **Apple Human Interface Guidelines**, **Android Adaptive UI**, **WCAG 2.2 AA** và hệ thiết kế nội bộ **Green & Sunshine v4.0**.

---

## 1. Hệ Thiết Kế & Design Tokens (`Green & Sunshine v4.0`)

| Thành phần hệ thiết kế | Quy chuẩn đã áp dụng & Kiểm chứng | Tệp mã nguồn chuẩn hóa | Trạng thái |
|---|---|---|---|
| **Typography (`Nunito`)** | Một họ phông chữ chính `Nunito` (5 độ đậm `400/500/600/700/800`, giấy phép SIL OFL), Việt hóa trọn dấu, phân cấp `Display / Headline / Title / Body / Label`, không khóa `TextScaler` của hệ điều hành, `0` `TextOverflow.ellipsis` làm mất thông tin nghiệp vụ. | `lib/app/theme/app_typography.dart`, `assets/fonts/Nunito-*.ttf` | **`PASS`** |
| **Color System & Theme Policy** | Giao diện Sáng cố định ở runtime (`ThemeMode.light`) theo định hướng thương mại v1.0.x (giữ bộ token Dark đầy đủ cho kiểm thử tương thích component & Golden Light/Dark); phân tách rõ vai trò ngữ nghĩa `Primary` (Xanh mầm non), `Secondary/Sunshine`, `Success` (Đã đến/Hoàn tất), `Danger` (Vắng/Dị ứng nghiêm trọng/Sốc phản vệ), `Warning` (Chờ đối soát/Lưu ý), `Info`. | `lib/app/theme/app_colors.dart`, `lib/app/theme/app_theme.dart` | **`PASS`** |
| **Nhịp Spacing 4pt** | Chuẩn hóa hệ `4 / 8 / 12 / 16 / 20 / 24 / 32 / 48` (`AppSpacing`). Đã sửa lỗi lệch nhịp `AppSpacing.xs + 2` (`6px`) thành `AppSpacing.xs` (`4px`) trên `TeacherTodayBentoGrid`. | `lib/app/theme/app_tokens.dart`, `lib/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart` | **`PASS`** |
| **Điều hướng 1 tay & Chống ép cuộn ngang** | Thanh điều hướng đáy nổi hiệu ứng giọt nước (`LucianNotchedNavBar`) chiều cao gọn, tự chuyển sang `NavigationRail` từ `>= 600dp` và lưới `Wrap` khi chữ phóng đại `200%` trên màn `320dp`; toàn bộ bộ lọc trạng thái điểm danh, thứ ngày, kỳ tháng dùng `Wrap` hiển thị trực tiếp, không ép giáo viên/phụ huynh vuốt ngang tìm thao tác ẩn. | `lib/core/widgets/lucian_notched_nav_bar.dart`, `lib/app/shell/*_shell.dart` | **`PASS`** |
| **Hài hòa Bề mặt 2D & Nhấn 3D có chọn lọc** | Chỉ dùng thẻ nhấn nổi cho thẻ trạng thái chính đầu trang (Sĩ số/Điểm danh/Lịch đón hôm nay), kết hợp thẻ phẳng phân tách viền mảnh cho danh sách nghiệp vụ nhằm giữ tốc độ đọc quét nhanh, không lòe loẹt và không dùng linh vật thừa trên không gian Giáo viên. | `lib/core/widgets/app_card.dart`, `lib/features/{parent_home,teacher_home}/**` | **`PASS`** |

---

## 2. Khắc phục Trực quan Golden `teacher_home` (`P0-01`)

- **Hiện trạng trước sửa (`v1.0.0` CI Run `50735102651`):**
  - `teacher_home_light.png` lệch `22.36%` và `teacher_home_dark.png` lệch `22.25%` trên Linux Ubuntu 24.04 do khoảng đệm `AppSpacing.xs + 2` phi chuẩn trong `TeacherTodayBentoGrid` và ảnh chuẩn `test/app/goldens/linux/teacher_home_{light,dark}.png` chưa được cập nhật đồng bộ với bố cục Bento mới.
- **Thay đổi đã triển khai:**
  1. Chuẩn hóa khoảng cách trong [teacher_today_bento_grid.dart](file:///Users/MAC/Developer/school-management-mobile/mobile/lib/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart#L41) về đúng token `AppSpacing.xs` (`4dp`).
  2. Dựng lại đồng bộ cả cặp ảnh chuẩn macOS CoreText (`test/app/goldens/teacher_home_{light,dark}.png`) và Linux FreeType (`test/app/goldens/linux/teacher_home_{light,dark}.png`).
  3. Bổ sung cổng kiểm định tự động [golden_cross_platform_sync_test.dart](file:///Users/MAC/Developer/school-management-mobile/mobile/test/app/golden_cross_platform_sync_test.dart) đối chiếu song ánh từng dải khối giao diện giữa toàn bộ 13 ảnh macOS và 13 ảnh Linux (`0.000000%` sai lệch cấu trúc khung), ngăn tái diễn tình trạng cập nhật thiếu một nền tảng.
- **Kết quả nghiệm thu:** `TZ=UTC flutter test --tags=golden test/app/` đạt **`14 / 14` `PASS`** ở ngưỡng `0.00%` pixel diff.

---

## 3. Kiểm toán Trợ năng (Accessibility — WCAG 2.2 AA, TalkBack & VoiceOver)

| Tiêu chí WCAG 2.2 AA / Nền tảng | Yêu cầu kỹ thuật | Cách thực thi & Bằng chứng kiểm thử | Trạng thái |
|---|---|---|---|
| **Tương phản màu (WCAG 1.4.3 & 1.4.11)** | Văn bản thường `>= 4.5:1`, văn bản lớn & thành phần UI trọng yếu `>= 3:1`. | Kiểm chứng tự động bằng `textContrastGuideline` của Flutter trên cả Light và Dark theme cho các màn vai trò. | **`PASS`** |
| **Kích thước vùng chạm (HIG / Android)** | Tối thiểu `48×48dp` (`AppSizes.minTouch = 48.0`, bao phủ cả chuẩn Android `48dp` và iOS `44pt`). | Kiểm chứng tự động bằng `androidTapTargetGuideline` & `iOSTapTargetGuideline` trong bộ test widget/a11y. | **`PASS`** |
| **Không truyền đạt trạng thái chỉ bằng màu (WCAG 1.4.1)** | Điểm danh (Chưa đến Đỏ / Đã đến Xanh), Dị ứng (`Sốc phản vệ` / `Nghiêm trọng`), Hóa đơn và Trạng thái đón trẻ luôn đi kèm biểu tượng + nhãn chữ rõ nghĩa. | `AppStatusChip`, thẻ điểm danh viền Đỏ/Xanh kèm huy hiệu chữ, chip `Sốc phản vệ` (`StatusTone.danger` + icon cảnh báo). | **`PASS`** |
| **Nhãn ngữ nghĩa & Trình đọc màn hình (WCAG 4.1.2)** | Mọi nút icon, tab điều hướng, thanh tiến độ, biểu đồ và thông báo lỗi có `Semantics` / `tooltip` / `header: true` / `liveRegion: true`. | Kiểm chứng tự động bằng `labeledTapTargetGuideline` + kiểm tra cây ngữ nghĩa trên các màn chính và biểu đồ tăng trưởng/điều hành. | **`PASS`** |
| **Thay thế thao tác kéo phức tạp (WCAG 2.5.7)** | Thanh trượt xác nhận kép (`LucianSlideConfirm`) cho thao tác tài chính nhạy cảm có phương thức kích hoạt truy cập tương đương cho người dùng trình đọc màn hình. | `lib/core/widgets/lucian_slide_confirm.dart` hỗ trợ semantic action & chế độ trợ năng. | **`PASS`** |
| **Giảm chuyển động (Reduce Motion — WCAG 2.3.3)** | Tôn trọng `MediaQuery.disableAnimationsOf(context)` trên mọi chuyển cảnh, shimmer, tab giọt nước và micro-interaction. | Khi `disableAnimations == true`, thời lượng chuyển động rút về tức thời hoặc fade tĩnh không nhấp nháy. | **`PASS`** |

---

## 4. Ma trận Đa kích thước Màn hình & Phóng đại Cỡ chữ (`320dp..840dp` @ `100%` & `200%`)

| Khung độ rộng logic | Tỷ lệ chữ kiểm thử | Bố cục thích ứng (Adaptive Behavior) | Kết quả kiểm thử tự động |
|---|---|---|---|
| **`320dp`** (Màn hình nhỏ hẹp nhất) | `100%` & **`200%`** | Gutter thu gọn an toàn (`AppSpacing.screenGutter`), các hàng tiêu đề + nút phụ tự xếp chồng dọc (`stackHeader`), thanh điều hướng đáy chuyển sang bố cục chống tràn, `0` lỗi `RenderFlex overflowed`, `0` cắt chữ nghiệp vụ. | **`PASS`** |
| **`360dp` / `390dp` / `412dp`** (Điện thoại phổ thông Android & iPhone) | `100%` & `200%` | Tối ưu thao tác ngón cái một tay; danh sách điểm danh xếp Đỏ (chưa đến) lên trên, Xanh (đã đến) xuống dưới; hộp cảnh báo dị ứng nghiêm trọng ghim ngay đầu tầm nhìn. | **`PASS`** |
| **`>= 600dp` & `840dp`** (iPad / Android Tablet) | `100%` & `200%` | Tự động chuyển từ Bottom Navigation sang `NavigationRail`, giới hạn bề rộng biểu mẫu đọc tối ưu (`AppSizes.maxFormWidth`), chia lưới thẻ Bento 2–3 cột cân đối. | **`PASS`** |

---

## 5. Cải thiện Trải nghiệm Biểu mẫu & An toàn Thao tác trong Đợt Khắc phục

1. **Bảo toàn tuyệt đối dữ liệu người dùng vừa gõ khi lỗi API / đứt mạng:**
   - Hộp thoại nhập lý do (`showAppReasonDialog`), sheet báo cắt suất ăn lớp (`ClassMealCancellationSheet`), sheet đăng ký nhanh người đón (`QuickAddAuthorizedPickerSheet`), sheet OTP đón hộ (`TeacherPickupOtpSheet`) và 4 trang biểu mẫu (`LeaveRequestFormPage`, `AnnouncementFormPage`, `FeedbackFormPage`, `PersonalProfileEditPage`) đều giữ nguyên nội dung nháp khi gặp `4xx/5xx` hoặc `TimeoutFailure`.
2. **Hiển thị cảnh báo dị ứng trẻ em chuẩn Việt ngữ & phân cấp nguy cơ sinh mạng:**
   - Toàn bộ mã dị nguyên kỹ thuật (`crustacean`, `peanut`, `shellfish`, `soy`, `wheat`, `milk`, `egg`, `fish`, `sesame`...) được dịch sang tiếng Việt tự nhiên ở chế độ `vi` và tiếng Anh chuẩn ở chế độ `en`, kèm huy hiệu đỏ **`Sốc phản vệ`** tách riêng trên hồ sơ học sinh và sổ chăm sóc hàng ngày.
