# 14_CONTINUATION_STATE.md — Hồ Sơ Trạng Thái Bàn Giao & Hướng Dẫn Duy Trì Chuẩn Chất Lượng

- **Trạng thái chương trình `/goat — MASTER MOBILE UI/UX ENGINEERING & DESIGN RESEARCH`:** **`HOÀN TẤT TRỌN VẸN TRONG PHẠM VI MOBILE FLUTTER`** (`14/14` tài liệu bàn giao + nâng cấp trực tiếp 16 tệp mã nguồn sản phẩm + bộ kiểm định tự động `goat_master_ui_ux_verification_test.dart` + vượt qua 100% cổng `run_quality_gates.sh --full`).
- **Nhánh Git hiện tại:** `fix/parent-teacher-quality-2026-12-20` (toàn bộ thay đổi nằm sạch trên working tree để chủ dự án rà soát trước khi quyết định commit/push).

---

## 1. Danh Mục Tệp Mã Nguồn & Kiểm Thử Đã Nâng Cấp Trong Đợt `/goat`

### 1.1. Thành phần Design System & Shared Widgets (`lib/core/widgets/`)
1. `lib/core/widgets/hn_management_layout.dart`: Bổ sung `Semantics(header: true)` cho tiêu đề thanh đỉnh `HnManagementTopBar` trên toàn bộ 7 vai trò.
2. `lib/core/widgets/lucian_slide_confirm.dart`: Đưa `ExcludeSemantics` bọc ra ngoài `GestureDetector` gợi ý phụ trợ, xóa node chạm ẩn `358×36dp` không nhãn và đạt chuẩn `androidTapTargetGuideline` (`>= 48dp`) + WCAG 2.2 `2.5.7`.
3. `lib/core/widgets/lucian_live_capsule.dart`: Bổ sung nhánh `if (reducedMotion)` tránh lỗi `RenderAnimatedSize` khi bật Reduce Motion, thêm `Semantics(button: canExpand, expanded: ...)` cho cả 2 chế độ bố cục, và bọc `RepaintBoundary` quanh `_LiveRingPainter`.
4. `lib/core/widgets/lucian_toast_card.dart`: Bổ sung `Semantics(liveRegion: !isBack)` cho thông báo phía trước theo chuẩn WCAG 2.2 `4.1.3`.
5. `lib/core/widgets/lucian_sliding_pill_shelf.dart`: Gắn `Semantics(header: true)` cho tiêu đề kệ mẫu câu nhanh, khóa cứng vùng chạm `48×48dp` và fallback `closeButtonTooltip` cho nút đóng.
6. `lib/core/widgets/lucian_notched_nav_bar.dart`: Cô lập `RepaintBoundary` quanh canvas giọt nước `_WaterDropNotchedBarPainter`.
7. `lib/core/widgets/lucian_send_button.dart`: Cô lập `RepaintBoundary` quanh hoạt cảnh máy bay gửi tin nhắn.
8. `lib/core/widgets/lucian_checklist_card.dart`: Bổ sung `Semantics(header: true)` cho tiêu đề thẻ và `RepaintBoundary` quanh vòng tiến độ.
9. `lib/core/widgets/lucian_morph_bar_chart.dart`: Bổ sung `Semantics(header: true)` cho nhãn tiêu đề và `RepaintBoundary` quanh đường trung bình nét đứt.

### 1.2. Màn Hình Nghiệp Vụ & Biểu Mẫu (`lib/features/`)
10. `lib/features/auth/presentation/pages/login_page.dart`: Khắc phục lỗi `AnimatedSize` với `Duration.zero` khi bật Reduce Motion trên biểu ngữ thông báo phiên đăng nhập.
11. `lib/features/personal_profile/presentation/pages/personal_profile_edit_page.dart`: Bọc `AutofillGroup`, khai báo đầy đủ `AutofillHints` (`name`, `telephoneNumber`, `email`, `fullStreetAddress`, `addressCityAndState`), `keyboardType`, chuỗi `TextInputAction.next/done` và `Semantics(button: !locked)` cho mục Ngày sinh.
12. `lib/features/pickups/presentation/widgets/quick_add_authorized_picker_sheet.dart`: Gắn `Semantics(header: true)`, `AutofillHints.name`, `AutofillHints.telephoneNumber`, và chuỗi `TextInputAction.next/done` (`onSubmitted`).
13. `lib/features/chat/presentation/widgets/chat_composer.dart`: Bổ sung `Semantics(label: l10n.chatInputHint)` và `TextInputType.multiline`.
14. `lib/features/chat/presentation/widgets/chat_message_actions.dart`: Bổ sung `TextInputType.multiline`, `TextInputAction.newline` và `TextCapitalization.sentences` cho hộp thoại sửa tin nhắn.
15. `lib/features/daily_care/presentation/widgets/teacher_care_fields_section.dart`: Gắn `Semantics(header: true)` cho mục chung và `TextInputType.multiline` + `TextInputAction.newline` cho `CareFieldComposerCard`.
16. `lib/features/feedback/presentation/pages/feedback_form_page.dart`: Bổ sung `TextInputType.multiline` + `TextInputAction.newline` cho ô nội dung góp ý.
17. `lib/features/health/presentation/widgets/growth_chart_card.dart`: Cô lập `RepaintBoundary` quanh `GrowthChartPainter` và gắn `Semantics(header: true)` cho tiêu đề bảng dữ liệu tăng trưởng.

### 1.3. Bộ Kiểm Thử Kiểm Định Mới (`test/qa/`)
18. `test/qa/goat_master_ui_ux_verification_test.dart`: `12` bài kiểm thử tự động kiểm tra 4 `meetsGuideline` của Flutter (Light & Dark), `liveRegion`, `isExpanded`, WCAG `2.5.7` chạm đúp, ma trận 7 độ rộng `320..840dp` × `100%`/`200%` chữ × `vi`/`en`, bàn phím mở `320dp`, `AutofillHints` và `TextInputType.multiline`.

---

## 2. Lệnh Kiểm Chứng Chuẩn Cho Các Phiên Phát Triển Kế Tiếp

```bash
cd /Users/MAC/Developer/school-management-mobile/mobile

# 1. Chạy nhanh bộ kiểm định GOAT UI/UX, Accessibility & 7-Width Responsive
flutter test test/qa/goat_master_ui_ux_verification_test.dart test/app/*golden*_test.dart -r compact

# 2. Chạy trọn bộ cổng chất lượng toàn dự án trước khi commit / mở PR
FLUTTER_TEST_CONCURRENCY=6 TZ=UTC bash tools/run_quality_gates.sh --full
```

Mọi tính năng mới trong tương lai cần giữ vững 5 bất biến: **Clean Architecture + Full `Bloc<Event, State>` (`0` `Cubit`)**, **`0` `TextOverflow.ellipsis` trên dữ liệu nghiệp vụ**, **vùng chạm `>= 48×48dp`**, **nhánh `if (reducedMotion)` trước `AnimatedSize`**, và **vượt qua 4 `meetsGuideline` của `flutter_test` ở cả Light & Dark Mode**.
