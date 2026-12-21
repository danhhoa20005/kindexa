# 10_FUNCTIONAL_REGRESSION.md — Báo Cáo Bảo Toàn Nghiệp Vụ, RBAC, Đa Trường & Chống Hồi Quy

- **Nguyên tắc số 1 (`PHẦN VIII & IX`):** Toàn bộ nâng cấp UI/UX, Accessibility, Input Intent, Motion và `RepaintBoundary` được thực hiện trên kiến trúc **Clean Architecture + Full `Bloc<Event, State>` (`83 BLoCs / 0 Cubits`)**, giữ nguyên **100% hợp đồng REST API (`/api/v1`)**, quy tắc xác thực dữ liệu, phân quyền RBAC 7 vai trò và ranh giới đa trường (`tenant.id`).

---

## 1. Bảng Kiểm Chứng Bảo Toàn Nghiệp Vụ Cốt Lõi & An Toàn Trẻ Em

| Phân hệ / Luồng nghiệp vụ | Quy tắc an toàn bắt buộc cần bảo toàn | Phương thức kiểm chứng đã thực thi | Trạng thái |
|---|---|---|---|
| **Điểm danh & Sĩ số lớp (`attendance`, `teacher_home`)** | Học sinh **Chưa đến** viền Đỏ xếp trên, **Đã đến** viền Xanh lá xếp dưới; bỏ trạng thái đi muộn rườm rà; đồng bộ sĩ số sang viên nang báo suất ăn `LucianLiveCapsule`; phụ huynh xem lịch sử 30 ngày gần nhất. | Unit/Widget tests + Golden `teacher_home_*` / `parent_home_*` + E2E Simulator `iPhone 17e` | **`PASS`** |
| **Cảnh báo Dị ứng & Y tế học sinh (`teacher_home`, `daily_care`, `nutrition`, `kitchen_ops`)** | Bé có dị ứng mức độ nặng luôn hiển thị hộp cảnh báo Đỏ ngay trên đầu trang Giáo viên và trên thẻ Ăn uống trước khi ghi sổ; `GrowthChartCard` tuyệt đối không tự chẩn đoán y tế. | `MUT-08(allergy-runtime)` bị tiêu diệt trong cổng tự kiểm + Widget tests `daily_care` / `health` | **`PASS`** |
| **Đón trả trẻ & Người đón ủy quyền (`pickups`, `guard_ops`)** | Chuẩn hóa quan hệ Ông/Bà (`grandfather`/`grandmother`); chặn cứng người đón đã bị thu hồi hoặc sai phạm vi học sinh trước khi mở xác nhận bàn giao; bảo vệ trực cổng xác thực OTP. | Bộ test `pickups` + `QuickAddAuthorizedPickerSheet` Input Intent test + E2E Simulator | **`PASS`** |
| **Sổ chăm sóc & Mức độ ghi chú riêng (`daily_care`)** | Bộ phân tích hai chiều tiền tố `[Mức độ: Nhẹ \| Trung bình \| Nghiêm trọng]` tương thích 100% với Web Portal; tự đồng bộ hộp cảnh báo khẩn trên `ParentCareBookPage`. | Unit test `care_note_severity` + `localization_purity_test` (`0` chữ Việt ngoài `lib/l10n/`) | **`PASS`** |
| **Tin nhắn & Kiểm duyệt nội dung (`chat`)** | Bảo toàn bản nháp RAM theo từng cuộc hội thoại; mẫu câu nhanh `LucianSlidingPillShelf`; chốt nhớ trạng thái `HTTP 501` khi máy chủ staging chưa bật `/chat/reports` để không lặp lỗi gây ức chế. | Bộ test `chat` + `goat_master_ui_ux_verification_test` | **`PASS`** |
| **Bảo vệ Dữ liệu Nhạy cảm & PII Trẻ em (`home_widget`, `personal_profile`, `staff_payroll`, `hr_ops`)** | Home Widget trên màn hình khóa iOS/Android chỉ lưu tóm tắt đã ẩn tên thật/trường/người đón; mặc định che CCCD, STK ngân hàng và tiền lương (`***`); `scan_secrets.py` không cho phép rò rỉ token/khóa. | `tools/scan_secrets.py` + `MUT-03(secret-scan)` + Widget tests `personal_profile` / `payroll` | **`PASS`** |
| **Chống Gửi Trùng & Đối Soát Khi Mạng Chập Chờn (`AppUnknownWriteState`)** | Mọi thao tác ghi quan trọng (thu/chi học phí, sửa hồ sơ, gửi đơn nghỉ, góp ý, đổi mật khẩu, chốt bảng công) khi gặp `TimeoutFailure` / `NetworkFailure` đều khóa nút gửi lại và yêu cầu tải đối soát trạng thái thật từ máy chủ. | BLoC & Widget tests trên `accounting_ops`, `personal_profile`, `leave_requests`, `feedback` | **`PASS`** |
| **Ranh giới Đa trường (`Multi-tenant`) & RBAC 7 Vai trò** | Đổi trường / đăng xuất xóa sạch lựa chọn con/lớp và phiên cục bộ; ẩn đúng thao tác theo quyền backend (`guard` không có FAB bổ sung công, `principal` không có FAB tự tạo đơn nghỉ nhân sự); vai trò lạ chuyển về `UnsupportedRolePage`. | `integration_test/app_test.dart` trên `iPhone 17e` Simulator + `MUT-07(architecture)` | **`PASS`** |

---

## 2. Kiểm Chứng Kiến Trúc & Kỷ Luật Chất Lượng Mã Nguồn

- **Clean Architecture & Full BLoC:** `83` lớp `extends Bloc<Event, State>`, **`0` lớp `Cubit`** (kiểm tra tự động qua `verify_doc_inventory.py` và `check_architecture.py`).
- **Không gian lận chất lượng:**
  - `0` `// ignore:` / `// ignore_for_file:` che lỗi phân tích tĩnh.
  - `0` bài test bị `skip`.
  - `0` mục nợ cấu trúc tồn đọng trong `tools/quality_baseline.json` (`entries = 0`, `positional-params = 0`).
  - `0` lệnh `print` / `debugPrint` trong `lib/`.
  - `0` `shrinkWrap: true` và `0` `TextOverflow.ellipsis` trên văn bản nghiệp vụ.
