# 13_REMAINING_ISSUES.md — Danh Sách Hạn Chế Ngoại Vi & Hạng Mục Phụ Thuộc Thiết Bị Vật Lý

Theo nguyên tắc nghiệm thu trung thực (`PHẦN XI & XII`), không còn lỗi UI/UX, Accessibility, Responsive, Reduce-Motion hay kiến trúc nào chưa xử lý trong phạm vi mã nguồn Flutter `mobile/`. Các mục dưới đây là **giới hạn môi trường ngoại vi (`EXTERNAL_BLOCKER`)** hoặc **kiểm định phần cứng vật lý thực địa (`DEVICE_ONLY`)** được tách bạch minh bạch:

---

## 1. Hạng Mục Phụ Thuộc Phần Cứng Thiết Bị Vật Lý (`DEVICE_ONLY`)

| Mã mục | Hạng mục | Trạng thái hiện tại | Hướng hoàn tất trước ngày phát hành Store |
|---|---|---|---|
| `DEV-01` | **Đo hiệu năng `--profile` (Frame Raster Time 60/120Hz, RAM RSS & Nhiệt độ) trên máy Android tầm trung vật lý** | `DEVICE_ONLY` (Trong phiên này không ghi đè bản cài hiện có của người dùng trên máy USB `CPH2001` khi chưa được yêu cầu; đã tối ưu tĩnh `RepaintBoundary` và lazy slivers trong code). | Cắm máy Android tầm trung, chạy `flutter run --profile` trong 10 phút thao tác điểm danh / cuộn sổ chăm sóc / chuyển tab giọt nước và xuất timeline DevTools xác nhận `< 16.6ms/frame`. |
| `DEV-02` | **Nghe duyệt thủ công bằng loa thật VoiceOver (iPhone vật lý) & TalkBack (Android vật lý)** | `DEVICE_ONLY` (Cây ngữ nghĩa `SemanticsNode`, `isHeader`, `isLiveRegion`, `isExpanded` và 4 `meetsGuideline` đã đạt `PASS` 100% tự động). | Thực hiện 1 lượt duyệt tai nghe 15 phút trên iPhone thật và Android thật cho 3 luồng P0: Đăng nhập -> Điểm danh lớp -> Xác nhận người đón. |

---

## 2. Hạng Mục Phụ Thuộc Máy Chủ Backend & Hạ Tầng Phát Hành (`EXTERNAL_BLOCKER`)

Các mục này nằm ngoài phạm vi sửa mã nguồn `mobile/` (tuân thủ quy tắc không tự sửa `backend/` hoặc tự sinh khóa ký phát hành giả):

| Mã mục | Hệ thống phụ thuộc | Hiện trạng & Cách ứng xử an toàn đã có trên Mobile | Đầu mối xử lý |
|---|---|---|---|
| `EXT-01` | **Endpoint báo cáo kiểm duyệt tin nhắn `POST /api/v1/chat/reports` trên Staging trả `HTTP 501 Not Implemented`** | Mobile đã xử lý êm ái bằng cơ chế chốt nhớ phiên (`chatReportModerationUnavailable`) kèm thông báo tiếng Việt thân thiện hướng dẫn liên hệ trực tiếp văn phòng nhà trường, không văng lỗi lặp lại. | Đội ngũ Backend kích hoạt module lưu phiếu báo cáo tin nhắn trên môi trường Production. |
| `EXT-02` | **Khóa ký phát hành thật & Cấu hình Push Notification Production (`key.properties`, Apple Distribution Cert, `google-services.json` / `GoogleService-Info.plist`)** | Đã được liệt kê đầy đủ trong `docs/release_readiness/11_EXTERNAL_BLOCKERS.md` và chặn commit nhầm bằng `tools/scan_secrets.py`. | Quản trị viên DevOps nạp qua biến bí mật CI/CD khi đóng gói bản Store chính thức. |
