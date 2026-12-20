# AGENTS.md — Kindexa Mobile (Flutter `3.47.9` / Dart `3.13.7`)

Quy tắc vận hành gọn nhẹ cho `mobile/`, kế thừa [AGENTS.md](../AGENTS.md) và tuân thủ [constitution.md](.specify/memory/constitution.md) (`v2.0.0`, Spec Kit `v1.4.8`). Chỉ mở thêm tài liệu trong `docs/` hoặc `.agents/skills/` khi thực sự cần.

## 1. Clean Architecture & Full BLoC (`0` Cubit)
- Cấu trúc `lib/features/<feature>/{domain,data,presentation}`:
  - `domain/`: Dart thuần (`Result<T>`, `Cancellation`, `Failure`), cấm import Flutter/Dio/BLoC/`data`/`presentation`.
  - `presentation/`: Chỉ dùng `Bloc<Event, State>` (`0` `Cubit`), lấy qua `sl<T>()`, cấm gọi trực tiếp `data/` hay `ApiClient`, cấm giữ `BuildContext`/`TextEditingController` trong BLoC.
  - `core/`: Cấm import ngược lên `app/` hoặc `features/`.
- Concurrency: `restartable()` cho tải/đổi scope, `droppable()` cho ghi/thanh toán/bàn giao, hủy `Cancellation` khi đổi scope hoặc `close()`.

## 2. An toàn Nghiệp vụ, Mạng & Dữ liệu Trẻ em
- Không retry tự động `POST`/`PUT`/`PATCH`/`DELETE`. Lỗi timeout/mạng khi ghi phải khóa an toàn qua `AppUnknownWriteState` để tải lại đối soát; không optimistic update cho điểm danh, đón trả, suất ăn, tài chính.
- Không ghi dữ liệu trẻ/sức khỏe/tài chính/lương xuống đĩa; token chỉ lưu trong `FlutterSecureStorage`; che PII mặc định bằng `PrivacyMask`. Cấm `print`/`debugPrint`, cấm `// ignore:` hoặc `skip` test để che lỗi.
- Giữ nguyên 7 vai trò mobile (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard`); phụ huynh không có luồng thanh toán trên app; giáo viên không duyệt đơn nghỉ học sinh.

## 3. UI/UX, L10n & Tổ chức Mã nguồn
- Dùng token tại `lib/core/theme/` và component tại `lib/core/widgets/`; chuỗi giao diện đặt tại `lib/l10n/arb/fragments/<feature>_{vi,en}.arb` → `dart run tools/merge_arb.dart && flutter gen-l10n`.
- Đảm bảo đủ `loading`/`empty`/`error`/`success`, vùng chạm `>= 48dp`, `Semantics`, không tràn ở `320dp @ 200%` phóng chữ.
- Code đọc tuyến tính từ trên xuống; cổng cấu trúc kiểm soát độ lồng logic `<= 4`, tham số vị trí `<= 3`, `0` Cubit, `0` chu trình import.

## 4. Cổng chất lượng tự động
- Kiểm tra nhanh: `bash tools/run_quality_gates.sh --fast`
- Kiểm định đầy đủ trước bàn giao: `TZ=UTC bash tools/run_quality_gates.sh --full`
