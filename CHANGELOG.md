# CHANGELOG — Kindexa Mobile (`vn.kindexa.app`)

Tất cả các mốc phát hành chính thức của ứng dụng di động **Kindexa** tuân thủ chuẩn [Semantic Versioning 2.0.0](https://semver.org/) và đơn điệu số bản dựng (`versionCode` / `CFBundleVersion`).

---

## [1.0.0] — `1.0.0+13` (`2026-12-21`) — Bản Phát Hành Chính Thức Đầu Tiên (First Production Release)

Bản phát hành thương mại chính thức đầu tiên (**v1.0.0**) của **Kindexa Mobile** cho hệ sinh thái quản lý trường mầm non đa cơ sở (`multi-tenant`), hoàn thiện trọn vẹn **28 phân hệ**, **69 màn hình** trên **7 vai trò nghiệp vụ** (`Phụ huynh`, `Giáo viên`, `Hiệu trưởng`, `Bếp trưởng`, `Kế toán`, `Nhân sự`, `Bảo vệ`).

### Điểm nhấn Sản phẩm & Nghiệp vụ
- **Không gian Phụ huynh tối giản 1 tay (`parent`):** Đưa thẻ Điểm danh & Lịch đón hôm nay lên đầu trang chủ; Sổ chăm sóc theo ngày lọc nhanh 4 mục (`LucianJellyTabs`) và tự động nổi bật hộp cảnh báo khi có ghi chú mức độ Nghiêm trọng; đăng ký nhanh người đón ủy quyền chuẩn quan hệ Ông/Bà có hỗ trợ tự điền (`AutofillHints`); theo dõi thực đơn Kcal & cảnh báo dị ứng cá nhân hóa, biểu đồ tăng trưởng kèm bảng số liệu co giãn chữ, đơn xin nghỉ phép có đối soát trước khi gửi và minh bạch hóa đơn học phí.
- **Không gian Giáo viên tốc độ tức thời (`teacher`):** Bố cục trực chiến không linh vật gây nhiễu; hộp cảnh báo đỏ **Dị ứng nghiêm trọng** đặt ngay trên thẻ sĩ số; điểm danh lớp xếp bé **Chưa đến (Đỏ) ở trên / Đã đến (Xanh lá) ở dưới** kèm viên nang báo suất ăn trực tiếp (`LucianLiveCapsule`); sổ chăm sóc cả lớp & từng bé tích hợp mẫu câu gợi ý nhanh (`LucianSlidingFramePicker`) và đồng bộ 2 chiều mức độ ghi chú với Web Portal; kiểm tra tiền điều kiện chặn người đón đã thu hồi hoặc sai phạm vi học sinh trước khi mở xác nhận bàn giao.
- **Năm không gian Quản trị & Vận hành chuyên biệt (`principal`, `chef`, `accountant`, `hr`, `guard`):** Phê duyệt tập trung & biểu đồ điều hành Hiệu trưởng (`LucianMorphBarChart`); quản lý suất ăn dị ứng, kho FEFO & lưu mẫu 24h chuẩn QĐ 1246/BYT cho Bếp trưởng; thu học phí, chi lương & khóa kỳ sổ quỹ an toàn có thanh trượt xác nhận kép (`LucianSlideConfirm`) và chống ghi trùng khi rớt mạng (`AppUnknownWriteState`) cho Kế toán; bảo mật che mặc định CCCD/STK/tiền lương cho Nhân sự; đối soát cổng OTP, khách ra vào & trực khẩn cấp cho Bảo vệ.
- **Tiện ích Màn hình chính (Home Screen Widgets — Android & iOS WidgetKit):** Cung cấp 2 kích thước (`4×2` Trung tâm hôm nay & `2×2` Trạng thái nhanh) kèm cơ chế ẩn PII trẻ em/người đón trên bộ nhớ chia sẻ màn hình khóa và định tuyến deep-link an toàn cả khi mở mới ứng dụng (`cold-start`).

### Hệ Thiết Kế, Trợ Năng & Hiệu Năng (Green & Sunshine v4.0)
- **Hệ thiết kế 3 tầng Token & Tương tác 1 tay ưu tiên cuộn dọc (0 ép vuốt ngang):** Font `Nunito` 5 độ đậm Việt hóa trọn dấu (`4,898` khóa song ngữ `vi`/`en`, `0` `TextOverflow.ellipsis` trên dữ liệu nghiệp vụ), toàn bộ 38 thanh lọc/chọn thứ ngày/kỳ tháng/dải tab chuyển sang bố cục `Wrap` hiển thị trực quan ngay trên màn hình mà không phải vuốt ngang tìm nút ẩn, thanh điều hướng đáy giọt nước nổi (`LucianNotchedNavBar`) tự động chuyển sang `NavigationRail` trên máy tính bảng (`>= 600dp`) và lưới `Wrap` ở `320dp @ 200%` cỡ chữ.
- **Accessibility chuẩn WCAG 2.2 AA, Apple HIG & Android TalkBack/VoiceOver:** Đạt 100% cả 4 guideline tự động của Flutter (`48×48dp` Android, `44×44pt` iOS, nhãn ngữ nghĩa đầy đủ, tương phản văn bản Light/Dark), hỗ trợ Heading Rotor (`Semantics(header: true)`), tự công bố thông báo `liveRegion`, thao tác chạm đúp thay kéo trượt (`WCAG 2.5.7`) và an toàn tuyệt đối khi bật **Reduce Motion**.
- **Bảo mật, Chuỗi cung ứng & Chuẩn Store 2026:** Android `compileSdk 36 / targetSdk 36 / minSdk 24` đạt căn chỉnh trang nhớ **16 KB ELF + `FULL_RELRO`** cho Android 15/16; tách bạch tuyệt đối kênh `store` (`0` quyền `REQUEST_INSTALL_PACKAGES`) và kênh `internal` (tự cập nhật GitHub kiểm chứng SHA-256 streaming); iOS `15.0+` kèm `PrivacyInfo.xcprivacy` và lá chắn che màn hình đa nhiệm (`FLAG_SECURE` / iOS blur shield).

### Bằng Chứng Kiểm Định Phát Hành (`v1.0.0+13`)
- Toolchain: Flutter `3.47.9` · Dart `3.13.7` (đã vá `GHSA-frr6-h895-5pxp`).
- Kiểm thử tự động: **`1,906 / 1,906`** Unit/Widget/A11y/Responsive tests `PASS`, **`14 / 14`** Golden tests `PASS`, **`10 / 10`** Multi-timezone tests `PASS`, E2E 7 vai trò trên `iPhone 17e` Simulator (iOS 26.5) `PASS`.
- Độ phủ LCOV: **`80.41%` tổng** · **`85.52%` mã viết tay** · **`88.52%` domain/data/bloc** · **`90.49%` luồng trọng yếu** (`28/28` phân hệ vượt ngưỡng sàn).

---

### English Release Summary (`v1.0.0+13`)
- **First commercial production release of Kindexa Mobile (`vn.kindexa.app`)** delivering 28 Clean Architecture + Full `Bloc<Event, State>` features (`83 BLoCs / 0 Cubits`) and 69 adaptive screens across all 7 preschool roles (`parent`, `teacher`, `principal`, `chef`, `accountant`, `hr`, `guard`).
- Includes PII-redacted Android & iOS WidgetKit Home Screen Widgets, bilingual `vi`/`en` localization (`4,898` synchronized keys), WCAG 2.2 AA accessibility compliance (`48dp` touch targets, Heading Rotor, `liveRegion`, Reduce Motion safety), Android 15/16 16 KB ELF page alignment with `FULL_RELRO`, and isolated Store vs Internal self-update distribution channels.
