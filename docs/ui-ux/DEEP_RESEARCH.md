# DEEP_RESEARCH.md — Kindexa Mobile Commercial UI/UX, Design System & Motion Research

- **Dự án:** Kindexa Mobile (`school_mobile` `0.3.4+12`)
- **Nhánh:** `developer`
- **Toolchain chuẩn:** Flutter `3.47.9` / Dart `3.13.7` · Android `minSdk 24 / targetSdk 36` · iOS `IPHONEOS_DEPLOYMENT_TARGET=15.0`
- **Phạm vi:** Ứng dụng di động Flutter Android & iOS (kết nối trực tiếp API sản xuất `/api/v1`, bảo toàn 100% hợp đồng backend hiện hành).

---

## 1. Phương Pháp Nghiên Cứu & Tiêu Chí Tuyển Chọn

Quá trình nghiên cứu chuyên sâu được thực hiện dựa trên 4 tiêu chí bắt buộc trước khi chuyển thể bất kỳ kỹ thuật nào vào codebase Kindexa:

1. **Ngữ cảnh thực địa mầm non (Preschool Field Ergonomics):** Giáo viên mầm non một tay bế hoặc dắt trẻ, tay còn lại thao tác điểm danh, bàn giao đón trả và ghi sổ chăm sóc trong `3–8 giây` dưới ánh nắng sân trường; phụ huynh kiểm tra trạng thái con vào lớp, thực đơn, sổ chăm sóc và học phí khi đang di chuyển.
2. **Tương thích Impeller 60Hz/120Hz:** Mọi chuyển động phải chạy mượt trên engine Impeller (macOS/iOS Metal & Android Vulkan/OpenGL ES) mà không sinh `saveLayer`, `BackdropFilter` trong danh sách cuộn, hay shader compilation jank.
3. **Kỷ luật chuỗi cung ứng & bản quyền (`SC-005`):** CI dự án khóa chặt `flutter pub get --enforce-lockfile`. Các kỹ thuật chuyển động được ưu tiên triển khai trực tiếp trên `flutter/physics.dart` (`SpringDescription`, `SpringSimulation`) và widget hạt nhân nội bộ (`lib/core/theme/app_motion_tokens.dart`, `lib/core/widgets/lucian_*.dart`), không kéo thêm dependency bên thứ ba gây phình APK/IPA hoặc rủi ro license.
4. **Trợ năng WCAG 2.2 AA/AAA & Reduced Motion:** Vùng chạm tối thiểu `>= 48×48dp`, hỗ trợ phóng chữ `320dp @ 200%` không cắt chữ/tràn khung, và tự động tắt toàn bộ hiệu ứng đàn hồi khi hệ điều hành bật `disableAnimations` / `accessibleNavigation`.

---

## 2. Tổng Hợp Nghiên Cứu Theo Nhóm Nguồn Bắt Buộc

### 2.1. UI/UX Inspiration & Preschool Domain Benchmarks
*(Nguồn đối chiếu: Mobbin, Refero.design, Pageflows, Dribbble, Behance, Awwwards, Godly.website, Figma Community, SaaSFrame, DesignSystemsRepo — tập trung các sản phẩm EdTech/Preschool hàng đầu như Brightwheel, Famly, HiMama/Lillio, ClassDojo và Duolingo)*

| Sản phẩm / Nguồn | Mẫu UX cốt lõi rút ra | Ứng dụng thực tế vào Kindexa Mobile |
|---|---|---|
| **Brightwheel & Lillio (Mobbin / Pageflows)** | Thao tác điểm danh & đón trả ưu tiên danh sách phẳng phân loại theo trạng thái hành động (chưa đến ở trên, đã đến ở dưới), loại bỏ hoàn toàn bước mở modal phụ cho thao tác 1 chạm. | Giữ vững luồng điểm danh màu ngữ nghĩa (Đỏ = Chưa đến/Vắng ở trên, Xanh lá = Đã đến ở dưới) và bàn giao đón trả xác thực người đón trực tiếp tại `TeacherAttendancePage` & `TeacherPickupPage`. |
| **Famly & ClassDojo (Refero / SaaSFrame)** | Bảng tin phụ huynh theo cấu trúc *Status-First Bento*: thẻ trạng thái con hôm nay ở ngay tầm mắt đầu tiên, tiếp theo là thực đơn/chăm sóc và lối tắt xin nghỉ — không chào hỏi rườm rà. | Chuẩn hóa nhịp dọc `ParentHomePage` & `TeacherHomePage` với chuỗi `HnStaggerReveal` tuần tự (`index: 0..4`), không dùng lời chào buổi sáng/chiều thừa, giữ mật độ thông tin thoáng. |
| **Duolingo Mobile (Mobbin / DesignSystemsRepo)** | *Selective Tactile 3D*: chỉ dùng thẻ nổi 3D có gờ đáy (`lip 3dp`) cho điểm nhấn hành động chính (CTA, thẻ Hero tổng hợp), trong khi thẻ danh sách dữ liệu dùng mặt phẳng 2D viền mảnh `1.5dp` để mắt không bị mỏi. | Chuẩn hóa quy tắc `AppCard(elevated3d: true)` cho thẻ Hero/Offline/KPI trọng tâm (`PrincipalHomeHeroCard`, `SplashPage` offline recovery) và `elevated3d: false` (2D phẳng sắc nét) cho danh sách dài. |
| **Awwwards / Godly / Dribbble / Behance** | Hiệu ứng giọt nước (Water-Drop Notch) trên thanh điều hướng dưới cùng kết hợp lò xo vật lý thay vì tuyến tính cứng nhắc. | Bảo toàn và đồng bộ `LucianNotchedNavBar` với đường cong Bezier mượt và phản hồi lò xo `AppSprings.spatialExpressive`. |

### 2.2. Hệ Thống Thiết Kế Chuẩn Quốc Tế (Design Systems)
*(Nguồn đối chiếu: Material Design 3 Expressive, Apple Human Interface Guidelines, Microsoft Fluent 2, shadcn/ui, Ant Design)*

1. **Material Design 3 Expressive (2025–2026) — Tách bạch `Spatial` vs `Effects`:**
   - **Phát hiện quan trọng:** M3 Expressive chia toàn bộ hệ chuyển động thành 2 họ độc lập:
     - **Spatial (`position`, `scale`, `size`, `shape`):** Cho phép lò xo thiếu tắt dần nhẹ (*underdamped*, $\zeta \approx 0.62 - 0.78$) tạo độ nảy vật lý tự nhiên.
     - **Effects (`opacity`, `color`, `border`):** Bắt buộc đơn điệu trong đoạn $[0.0, 1.0]$ hoặc tắt dần tới hạn (*critically damped*, $\zeta \ge 1.0$), tuyệt đối không overshoot $> 1.0$ vì sẽ gây chớp sáng (alpha clipping) hoặc sai lệch màu.
   - **Triển khai trong Kindexa:** Định nghĩa `AppCurves` (`spatialFast`, `spatialStandard`, `spatialPush` tách biệt hoàn toàn khỏi `effectsStandard`, `effectsExit`) và `AppSprings` (`spatialSnappy`, `spatialExpressive`, `spatialGentle`, `effectsCriticallyDamped`) tại `lib/core/theme/app_motion_tokens.dart`.
2. **Apple Human Interface Guidelines (iOS/iPadOS) — Readable Content Width & Interruptible Gestures:**
   - Trên màn hình rộng (iPad / Tablet / điện thoại xoay ngang `>= 600dp`), danh sách thẻ hoặc biểu mẫu kéo tràn `100%` chiều ngang làm giảm tốc độ quét mắt hơn `35%`.
   - **Triển khai trong Kindexa:** Xây dựng `AppResponsiveFrame` (`maxWidth: 640dp`) cho toàn bộ trang danh sách/vận hành và `AppResponsiveFrame.form` (`maxWidth: 560dp`) cho toàn bộ trang biểu mẫu nhập liệu, kết hợp `NavigationRail` tự động ở `>= 840dp`.
3. **shadcn/ui & Fluent 2 — Surface Hierarchy & Low-Noise Borders:**
   - Thay thế bóng đổ mờ (`BoxShadow` blur lớn tốn GPU và làm đục nền pastel/dark) bằng phân tầng bề mặt rõ ràng (`background` → `surface` → `surfaceSubtle`) kèm viền sắc nét `1.5dp` (`outlineSubtle`).
   - **Triển khai trong Kindexa:** Bổ sung `surfaceHierarchy` vào `design-system/tokens.json`, đồng bộ `FacebookMenuTopBar` với `theme.colorScheme.surface` và thay nút nổi `_JumpToLatestButton` (dùng `Material(elevation: 3)`) trong `ChatThreadPage` bằng bề mặt `TactileTheme` + `HnSpringScale`.
4. **Ant Design Mobile — Progressive Skeleton & Feedback Discipline:**
   - Hạn chế tối đa vòng xoay `CircularProgressIndicator` trơ trọi giữa màn hình hoặc dưới chân danh sách phân trang vì gây cảm giác giật cục bố cục (*layout shift*).
   - **Triển khai trong Kindexa:** Thay toàn bộ `23` điểm dùng `Center(child: CircularProgressIndicator())` ở các bảng/sheet/footer bằng `AppSkeleton` và `AppLoadMoreFooter` đồng bộ nhịp quét.

### 2.3. Flutter UI, Animation Libraries & Web-to-Flutter Motion Translation
*(Nguồn đối chiếu: `flutter/samples`, `Best-Flutter-UI-Templates`, `flutter_ui_challenges`, `bizz84/flutter_animations_gallery`, `flutter_animate`, `rive-flutter`, `lottie-flutter`, ReactBits, Magic UI, Aceternity UI, Motion.dev, GSAP, Animate-UI, Lucide/Phosphor/Storyset)*

| Công nghệ / Nguồn tham khảo | License & Đánh giá kỹ thuật | Quyết định kiến trúc cho Kindexa |
|---|---|---|
| **Flutter Native `SpringSimulation` (`flutter/physics.dart`)** | BSD-3-Clause (Flutter SDK sẵn có, `0 KB` overhead). Hỗ trợ *velocity retargeting* khi người dùng nhấn-nhả liên tiếp giữa chừng. | **CHỌN LÀM HẠT NHÂN (`HnSpringScale`):** Chạy 120fps trên Impeller, tự dừng ticker ngay khi đạt cân bằng, không vi phạm `--enforce-lockfile`. |
| **`flutter_animate` / `lottie-flutter` / `rive-flutter`** | MIT (`flutter_animate`, `lottie`, `rive`). Rất mạnh nhưng yêu cầu thêm package vào `pubspec.lock` và tệp `.riv`/`.json` ngoài ngân sách `assets/ <= 6.5 MB`. | **KHÔNG THÊM DEPENDENCY NGOÀI:** Chuyển thể trực tiếp chuỗi *Staggered Reveal* của `flutter_animate` thành `HnStaggerReveal` và chuyển thể minh họa trạng thái thành bộ PNG/SVG chuẩn hóa trong `HoaNangKitAssets` (`4.54 MiB / 6.50 MiB`). |
| **Motion.dev / ReactBits / Magic UI / Aceternity UI / Animate-UI** | Các mẫu * rolling number counter*, *smooth height drawer*, *tab indicator pill*, *spring press micro-interaction*. | **CHUYỂN THỂ CÓ CHỌN LỌC SANG MOBILE:** Chuyển thể thành `LucianRollingMetric` (số liệu KPI nhảy mượt), `AppExpandableBar` (thanh tìm kiếm mở/đóng mượt + tự unmount cây con khi đóng để bảo vệ focus bàn phím & TalkBack/VoiceOver), `LucianSectionSwitcher` (chuyển tab không nhảy vị trí cuộn). Loại bỏ hoàn toàn các hiệu ứng hover chuột, spotlight con trỏ hay hạt nền 3D (Spline) gây nóng máy di động. |

---

## 3. Nguyên Tắc Thiết Kế & Chuyển Động Áp Dụng Toàn Dự Án

1. **Không đánh đổi tốc độ lấy trang trí:** Mọi chuyển động tương tác vi mô nằm trong khoảng `80ms–260ms`; không có màn hình nào chặn thao tác chạm trong lúc đang chạy hiệu ứng vào trang.
2. **Bảo toàn 100% chữ ký nhận diện Kindexa ("Green & Sunshine"):** Giữ sắc xanh mầm cây (`#13744F` / `#52C78B`), vàng nắng ấm (`#FFBF42`), phông chữ tròn trịa dễ đọc tiếng Việt `Nunito`, thanh điều hướng giọt nước `LucianNotchedNavBar` và 2 tiện ích màn hình chính native Android/iOS (`KindexaHomeWidgets` / `KindexaWidget`).
3. **Đồng nhất trên cả 7 vai trò:** Không chỉ làm đẹp cho Phụ huynh & Giáo viên mà nâng cấp đồng bộ toàn bộ 5 không gian vận hành (`Hiệu trưởng`, `Bếp trưởng`, `Kế toán`, `Nhân sự HR`, `Bảo vệ / Hỗ trợ`) với cùng hệ `HnRoleAccountButton`, `LucianSectionSwitcher`, `AppResponsiveFrame` và `AppSkeleton`.
