# 08 — BÀN GIAO KỸ THUẬT CHO ĐỘI BACKEND (BACKEND HANDOFF — KHÔNG SỬA SERVER)

Tuân thủ nghiêm ngặt phạm vi triển khai (**không chỉnh sửa mã nguồn Backend, cơ sở dữ liệu hay hợp đồng API phía server**), tài liệu này tổng hợp các điểm lệch hoặc nhu cầu nâng cấp phía Backend phát hiện trong quá trình kiểm toán đối chiếu Mobile ↔ Backend, kèm cách Mobile đã chủ động phòng vệ an toàn (fail-closed / client-side mitigation).

---

## 1. Các Phát Hiện Mới Từ Kiểm Toán Mã Nguồn Đối Chiếu (`v1.0.0`)

### BH-01 — Lệch Quyền RBAC giữa Route Middleware và Controller trên API Giải Trừ Khẩn Cấp Bảo Vệ
- **Endpoint:** `PATCH /api/v1/guard/emergency-mode/:id/resolve`
- **Bằng chứng đối chiếu:**
  - Route middleware `backend/src/saas/routes/schoolGuardRoutes.js:58` khai báo `roleCheck(['guard', 'admin', 'principal'])`.
  - Nhưng hàm xử lý `backend/src/controllers/guardController.js:979` kiểm tra cứng `if (!['admin', 'principal'].includes(req.user.role))` và trả về `HTTP 403 Forbidden`.
- **Ảnh hưởng trên Mobile & Cách Mobile đã xử lý (`REM-11`):**
  - Trước đây Mobile hiển thị nút kết thúc chế độ khẩn cấp cho Bảo vệ dựa theo khai báo route, dẫn tới lỗi `403` khi bấm.
  - Mobile đã gỡ nút `onResolve` trên màn hình Bảo vệ (`GuardIncidentsHandoverPage`) để khớp chính xác với quy tắc an toàn của `guardController.js:979` (chỉ Ban Giám hiệu mới có quyền giải trừ lệnh phong tỏa/khẩn cấp).
- **Khuyến nghị cho Đội Backend:** Đồng bộ lại `schoolGuardRoutes.js:58` thành `roleCheck(['admin', 'principal'])` (hoặc cập nhật tài liệu OpenAPI) để thống nhất giữa tầng route và tầng controller.

### BH-02 — Thiếu Hỗ Trợ Deduplication `Idempotency-Key` trên 3 Endpoint Tạo Mới Văn Bản Nghiệp Vụ
- **Endpoints liên quan:**
  - `POST /api/v1/attendance/leave-requests` (Phụ huynh gửi đơn xin nghỉ)
  - `POST /api/v1/class-communication/announcements` (Giáo viên đăng thông báo lớp)
  - `POST /api/v1/feedback` (Phụ huynh gửi góp ý)
- **Hiện trạng & Ảnh hưởng:**
  - Khi kết nối di động bị đứt hoặc `Timeout` ngay sau khi server đã ghi DB nhưng trước khi client nhận được HTTP `201`, server chưa hỗ trợ đối chiếu header `Idempotency-Key` để trả lại bản ghi vừa tạo khi client gửi lại.
- **Cách Mobile đã phòng vệ an toàn (`REM-09`):**
  - Mobile khóa nút gửi bằng `AppUnknownWriteState` khi gặp `TimeoutFailure` / `NetworkFailure` và thực hiện **đối soát đọc (`GET`) không phá hủy nháp**: nếu danh sách trên server đã có bản ghi khớp nội dung vừa gửi thì tự động hoàn tất (`SubmitStatus.success`) mà không `POST` lần hai; nếu server chưa có bản ghi thì mở khóa lại biểu mẫu và giữ nguyên 100% nội dung người dùng đã nhập.
- **Khuyến nghị cho Đội Backend:** Bổ sung cơ chế lưu cache `Idempotency-Key` (TTL 24h theo `(tenantId, userId, endpoint)`) tương tự các endpoint thu/chi tài chính (`HN-012`).

### BH-03 — Cơ Chế Ghi Đè Nguyên Mảng `authorizedPickers` trong Yêu Cầu Đổi Hồ Sơ Học Sinh
- **Endpoint:** `POST /api/v1/student-profile-change-requests` (và luồng phê duyệt áp dụng vào hồ sơ học sinh)
- **Hiện trạng & Ảnh hưởng:**
  - Khi phê duyệt trường `changes.authorizedPickers`, backend ghi đè mảng `authorizedPickers` của học sinh bằng mảng gửi lên trong yêu cầu. Nếu client chỉ gửi danh sách người đón đang hoạt động (`isActive: true`), các bản ghi người đón lịch sử đã thu hồi quyền (`isActive: false`) sẽ bị mất khỏi mảng lưu trữ.
- **Cách Mobile đã phòng vệ an toàn (`REM-16b`):**
  - Hàm `buildProfileChangesDiff` trên Mobile đã tự động hợp nhất và bảo toàn nguyên vẹn toàn bộ các bản ghi người đón có `isActive == false` từ hồ sơ gốc `StudentDetail` vào mảng gửi lên server.
- **Khuyến nghị cho Đội Backend:** Khi áp dụng bản duyệt `authorizedPickers`, backend nên bảo toàn hoặc lưu lịch sử riêng cho các bản ghi `isActive: false` phía server để không phụ thuộc vào client.

---

## 2. Các Phụ Thuộc Hạ Tầng & Backend Phục Vụ Duyệt Store (`11_EXTERNAL_BLOCKERS.md`)

Các hạng mục dưới đây thuộc lộ trình phát hành Store và giữ nguyên trạng thái bàn giao cho Đội Backend/Infra:

1. **`HN-013` (Public Reviewer Demo Tenant):** Cung cấp tenant kiểm thử HTTPS công khai với 100% dữ liệu giả cho đủ 7 vai trò để phục vụ Apple App Review & Google Play Review mà không chạm dữ liệu trường thật.
2. **`HN-012` (Xác nhận Idempotency tài chính trên Staging):** Xác minh thực nghiệm deduplication `Idempotency-Key` trên `POST /finance/payment` và `POST /finance/refund-requests/:id/pay` (Mobile đã ghim cứng `Idempotency-Key` xuyên đóng sheet và xuyên process-death cho cả thu tiền lẫn hoàn tiền — `REM-06`).
3. **`HN-009` & `HN-028` (UGC Moderation cho Chat 1:1 & API liên kết thiết bị FCM M3):** Bàn giao API báo cáo/chặn người dùng trong Chat 1:1 (hoặc chốt tắt module `chat` bằng cờ tenant ở đợt submit đầu) cùng cặp API `PUT /api/v1/push/devices/current` & `DELETE /api/v1/push/devices/:bindingId` theo hợp đồng `docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`.
