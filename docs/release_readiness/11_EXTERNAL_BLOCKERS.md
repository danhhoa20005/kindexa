# 11. DANH SÁCH CHẶN NGOÀI & KẾ HOẠCH BÀN GIAO (EXTERNAL BLOCKERS HANDOVER)

**Dự án:** Kindexa — Mobile App (`school_mobile` `0.3.3+11`, `applicationId`/`bundleId` `vn.kindexa.app`, Flutter `3.47.9` / Dart `3.13.7`)  
**Ngày bàn giao cập nhật:** `2026-12-10`  
**Mục tiêu tài liệu:** Phân công rõ từng hạng mục chặn ngoài theo đúng **Owner chịu trách nhiệm** cùng **Tiêu chí thoát (Exit Criteria)** bắt buộc để chuyển quyết định phát hành từ **`NO_GO`** → **`SUBMISSION_READY`**.

---

## 1. Nhóm 1 — Đội Backend Engineering (`B`)

| Issue | Mức | Nội dung cần bàn giao | Tiêu chí thoát (Exit Criteria) |
|---|---|---|---|
| **`HN-013`** | **P0** | Dựng **Public Reviewer Demo Tenant** trên HTTPS công khai (không yêu cầu LAN/VPN/geo-lock/OTP cá nhân) với **100% dữ liệu giả** đủ 7 vai trò (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard`) + ít nhất 1 nhân viên hỗ trợ (`nurse`/subtype) và tác vụ reset dữ liệu giả định kỳ. | Truy cập thành công từ mạng internet công cộng (không VPN); xác minh 0 quyền cross-tenant sang trường thật; nạp được tài khoản vào kênh bảo mật của Apple/Google. |
| **`HN-009`** | **P0** | Xây dựng API UGC cho Chat 1:1: **Báo cáo tin nhắn/người dùng**, **Chặn/Bỏ chặn người dùng** (ngăn gửi/nhận tin nhắn 1:1 thực sự nhưng **không chặn** thông báo an toàn khẩn của nhà trường), và **Hàng đợi kiểm duyệt (Moderation Queue)** có audit trail. *(Hoặc cùng Product/Legal ra quyết định văn bản tắt hẳn module Chat ở bản v1.0).* | Kiểm thử 2 tài khoản thật trên staging: báo cáo xuất hiện ở moderator queue; chặn ngăn trao đổi hai chiều; thông báo khẩn vẫn tới; có SLA xử lý vi phạm. |
| **`HN-010`** | **P0** | Hỗ trợ kiểm thử bảo mật đa tenant (Tenant A ↔ Tenant B) và xác nhận thực thi `403`/`404` phía server khi đổi trái phép `studentId`, `classroomId`, `invoiceId`, `conversationId`, thu hồi phiên, hoặc tắt `enabledModules`. | Báo cáo kiểm thử âm tính BOLA/IDOR trên staging đạt `0` lỗ hổng rò dữ liệu liên tenant / leo thang vai trò. |
| **`HN-012`** | **P0** | Xác nhận phía server xử lý chống trùng (deduplication) header `Idempotency-Key` trên các endpoint ghi tài chính & chuyển lớp (`POST /finance/payment`, `POST /finance/refund-requests/:id/pay`, `POST /finance/operating-expense-requests`, `POST /students/:id/transfer`) và lưu audit trail. | Gửi lặp cùng `Idempotency-Key` sau timeout chỉ ghi nhận duy nhất 1 giao dịch trên DB staging; không phát sinh công nợ/chi trùng. |
| **`HN-027`** *(M4–M6)* | **P1** | Xử lý 3 sai lệch phía backend đã ghi nhận trong `05_API_CONTRACT_MATRIX.md` (`M4`, `M5`, `M6`) và xác nhận tương thích ngược hợp đồng API với bản mobile `0.1.0+1`. | Ma trận API staging 7 vai trò đạt 100% không lỗi schema/status ngoài hợp đồng. |
| **`HN-028`** | **P1** *(Mobile `M1` + `M2-Ready` đã hoàn tất)* | Mobile đã hoàn tất tích hợp có điều kiện `firebase_core 5.2.0` + `firebase_messaging 17.1.0` (chế độ FID), plugin `com.google.gms.google-services 4.4.4` có điều kiện, kênh lấy FID kiểm thử đã che `FCM_DEV_TEST`, lifecycle theo phiên, kiểm định payload `v=1` (`MTEST-01..27` + `M2-READY` PASS) và xuất hợp đồng bàn giao [`docs/handoff/CHAT_PUSH_BACKEND_CONTRACT.md`](../handoff/CHAT_PUSH_BACKEND_CONTRACT.md) (`v1.1`). Backend & Infra cần bàn giao: (1) dự án Firebase Dev/Prod do công ty quản lý + chuyển Xcode khỏi Personal Team `8PH76Z79P7` sang Paid Organization Team có `aps-environment` + APNs `.p8` key để chạy `FTEST-01..12` (`M2`), (2) API `PUT /api/v1/push/devices/current` & `DELETE /api/v1/push/devices/:bindingId` + Transactional Outbox gửi FCM HTTP v1 FID để chạy `BTEST-01..12` (`M3`), và (3) hợp đồng Realtime Ticket / UGC Moderation (`HN-009`). | Đạt đủ 9 hạng mục bàn giao tại `CHAT_PUSH_BACKEND_CONTRACT.md` §8.2, hoàn tất `FTEST-01..12` với thông báo thật trên Android/iPhone vật lý và `BTEST-01..12` trên Staging trước khi bật `FCM_PROD_APPROVED=true`. |

---

## 2. Nhóm 2 — Pháp chế / DPO / Product Owner (`L`)

| Issue | Mức | Nội dung cần bàn giao | Tiêu chí thoát (Exit Criteria) |
|---|---|---|---|
| **`HN-007`** | **P0** | Soạn thảo, phê duyệt bởi pháp nhân và xuất bản công khai qua **HTTPS** (không yêu cầu đăng nhập, không geo-block, không phải file PDF, không cho người dùng sửa) 3 trang web chính thức (`vi` và `en`): **Privacy Policy**, **Terms of Use**, **Support Center**. | Cả 3 URL trả `HTTP 200` từ mạng quốc tế (gồm US cho Apple/Google reviewer); truyền vào bản build qua `--dart-define=PRIVACY_POLICY_URL/TERMS_URL/SUPPORT_URL`. |
| **`HN-008`** | **P0** | Phê duyệt bảng kiểm kê `03_DATA_INVENTORY.md`, ban hành **lịch lưu giữ dữ liệu (Retention Schedule)**, xác nhận bằng văn bản quy trình quyền dữ liệu & **khả năng áp dụng Account Deletion** (phân tách xóa tài khoản người lớn vs hồ sơ trẻ/chứng từ tài chính nhà trường giữ theo luật), xuất bản URL `ACCOUNT_DELETION_URL` công khai (nếu áp dụng) và kiểm thử tiếp nhận yêu cầu thật. | Nội dung nhất quán 100% giữa App (`PrivacyPage`), Website, App Store Connect và Google Play Console; có ticket tiếp nhận & SLA phản hồi đã kiểm thử. |
| **`HN-017`** | **P0** | Hoàn thiện tuân thủ **Luật Bảo vệ dữ liệu cá nhân `91/2025/QH15`** và **Nghị định `356/2025/NĐ-CP`** (hiệu lực `01/01/2026`): xác định Bên kiểm soát (Nhà trường) / Bên xử lý (Kindexa), bổ nhiệm DPO, lập hồ sơ DPIA (và chuyển dữ liệu ra nước ngoài nếu có), DPA với trường học, xác minh quyền sở hữu thương hiệu **"Kindexa"**, và diễn tập quy trình ứng phó sự cố (`Incident Response Drill`). | Có biên bản phê duyệt pháp nhân/DPO và biên bản diễn tập ứng phó sự cố dữ liệu. |
| **`HN-009`** *(Quyết định phạm vi)* | **P0** | Đồng xác nhận phương án phát hành v1.0 cho tính năng Chat: (A) chờ Backend bàn giao đầy đủ report/block/moderation queue và ký SLA xử lý vi phạm, **HOẶC** (B) ra quyết định tắt hoàn toàn module Chat ở bản phát hành Store đầu tiên. | Quyết định bằng văn bản từ Product Owner & Legal khớp với Review Notes. |
| **`HN-014`** | **P0** | Phê duyệt nội dung và đối chiếu trực tiếp toàn bộ bản khai trên Apple App Store Connect & Google Play Console: **App Privacy Details**, **Data Safety**, **Health Apps Declaration (`GPL-06`)**, **Target Audience (`18+`)**, **Age Rating / IARC**, **Ads (`No`)**, **Financial Features / Payments (`3.1.3(e)`)**, và **Export Compliance**. | Lưu ảnh chụp/PDF toàn bộ bản khai đã xác nhận trùng khớp `02_POLICY_MATRIX.md`, `03_DATA_INVENTORY.md` và `PrivacyInfo.xcprivacy`. |
| **`HN-018`** *(Nội dung & Thương hiệu)* | **P0** | Rà soát & chốt mọi trường `[OWNER_CONFIRM]` trong `09_STORE_SUBMISSION_PACK.md` (tên app, bản quyền, mô tả VI/EN, Review Notes, email hỗ trợ, kênh vận hành support). | Không còn bất kỳ thẻ `[OWNER_CONFIRM]` hay `[verify]` nào trong hồ sơ submit. |

---

## 3. Nhóm 3 — DevOps / Release Management (`D`)

| Issue | Mức | Nội dung cần bàn giao | Tiêu chí thoát (Exit Criteria) |
|---|---|---|---|
| **`HN-001`** | **P0** *(IN_PROGRESS)* | Theo dõi 2 workflow `Mobile Engineering Quality Gates` và `Mobile Production Hardening & Asset Pipeline CI` sau khi push `FINAL_COMMIT` lên cả monorepo và standalone `kindexa`; dán `FINAL_COMMIT` và 2 live green `CI_URLS` vào `10_FINAL_SCORECARD.md`. | 100% job xanh trên cùng `FINAL_COMMIT` (gồm `tests-and-coverage`, `golden-tests-macos`, `flutter-svg-compiler-gate`, `android-build-smoke`, `ios-build-smoke`). |
| **`HN-015`** | **P0** | Đăng ký/xác minh tài khoản **Organization** (D-U-N-S, MFA, phân quyền tối thiểu, người dự phòng) trên Apple Developer Program & Google Play Console; bật **Play App Signing**; tạo và lưu bảo mật Android Upload Keystore, Apple Distribution Certificate, Provisioning Profile và ASC API Key vào GitHub Protected Environment `production-mobile-release` (có quy trình sao lưu & xoay vòng khóa). | Build production chạy tự động qua `mobile-release.yml` (và macOS workflow ký IPA) tạo ra signed AAB + signed IPA + `mapping.txt`/`dSYMs` + `SHA-256`; 0 secret trong git/log. |
| **`HN-004`** | **P0** | Chạy `bundletool` xác minh signed production AAB (`targetSdk=36`, `minSdk=24`, ABI, merged manifest chỉ có quyền tối thiểu, `check_16kb_elf.py` PASS 100%), tải lên Play Internal Testing và rà soát **Google Play Pre-launch Report**. | Signed AAB hợp lệ, `0` cảnh báo 16 KB/crash/quyền bất thường trên Play Pre-launch Report. |
| **`HN-005` & `HN-006`** | **P0** | Build signed iOS Archive bằng **Xcode 26+ / iOS SDK 26+**, chạy **Validate App**, xuất và rà soát **Xcode Privacy Report** hợp nhất (gồm toàn bộ SDK Pods), và upload lên **TestFlight**. | Archive validate `0` lỗi privacy/signing/SDK; build TestFlight sẵn sàng cài trên iPhone/iPad thật. |
| **`HN-018`** | **P0** | Thiết lập vòng thử nghiệm **TestFlight Internal/External** & **Google Play Internal/Closed Testing**, điền đầy đủ Release Build Ledger (`09_STORE_SUBMISSION_PACK.md` §6), cấu hình theo dõi Play Android Vitals / Apple Organizer và kế hoạch staged rollout (`5→20→50→100%`) / forward-fix. | Release Manager ký xác nhận hoàn tất 7/7 Hard Gates trước khi bấm Submit Review. |

---

## 4. Nhóm 4 — QA & Phòng Thiết bị Vật lý (`Q`)

| Issue | Mức | Nội dung cần bàn giao | Tiêu chí thoát (Exit Criteria) |
|---|---|---|---|
| **`HN-016`** | **P0** | Thực thi **E2E 7 vai trò + subtype** trên ma trận thiết bị vật lý thật: Android tầm thấp/trung, Android 15/16 (gồm **16 KB page-size** emulator/device), iPhone đời cũ, iPhone/iPad mới; kiểm thử **TalkBack** (Android), **VoiceOver** (iOS), focus bàn phím, chữ `200%`, và độ bền mạng **2G/3G/offline/401/403/429/503/kill & resume**. | `0` lỗi P0/P1 mở; biên bản E2E đính kèm ảnh/video bằng chứng gắn đúng `FINAL_COMMIT` SHA và thiết bị thật. |
| **`HN-011`** *(Xác minh vật lý)* | **P0** *(Theo dõi trong `HN-016`)* | Kiểm thử trực tiếp trên máy thật: Android `FLAG_SECURE` (Recents đen/trống, chặn screenshot), iOS App Switcher blur cover (không lộ dữ liệu trẻ/lương), không nháy lớp che khi dùng Android Autofill, và kiểm tra lock-screen notification preview. | Có ảnh/video bằng chứng Recents/App Switcher trên tối thiểu 1 máy Android thật và 1 máy iPhone thật. |
| **`HN-004`** *(Runtime 16 KB)* | **P0** | Chạy cài đặt & duyệt luồng chính trên Android 15/16 Emulator hoặc thiết bị cấu hình **16 KB page size** để kiểm chứng runtime native libs. | Khởi động và vận hành 0 crash `SIGSEGV`/`dlopen` trên môi trường 16 KB. |
| **`HN-018` & `HN-023`** | **P0 / P1** | Chụp đầy đủ bộ screenshot thật (Light/Dark/Tablet, 7+ màn hình cốt lõi theo `09_STORE_SUBMISSION_PACK.md` §2) từ Release Candidate kết nối **Public Demo Tenant dữ liệu giả** (`HN-013`) và xác minh reviewer login từ mạng bên ngoài. | 100% screenshot không chứa dữ liệu trẻ thật; thử đăng nhập thành công tất cả tài khoản reviewer từ mạng di động 4G/5G ngoài văn phòng. |
| **`HN-033`** | **P2** *(Khuyến nghị trước beta rộng)* | Đo hiệu năng **chế độ `profile`/`release`** trên thiết bị vật lý: cold start p95 (`≤ 3s`), tap (`≤ 100ms`), chuyển tab (`≤ 200ms`), jank 60/120Hz (`< 1%`), 50 lần chuyển tab/scope và **soak test 30 phút** (RAM/CPU/pin). | Điền đầy đủ số liệu đo thật vào bảng §5 của `08_PERFORMANCE_REPORT.md`. |
| **`HN-024` & `HN-025`** | **P1** | Tổ chức kiểm thử khả dụng (Usability Testing) trên bản TestFlight / Play Closed Test với đại diện phụ huynh, giáo viên và 5 nhóm nhân sự nội bộ (dùng dữ liệu giả). | Ghi nhận tỷ lệ hoàn thành tác vụ (mục tiêu nội bộ `≥ 90%`), thời gian tìm trạng thái bé và phản hồi SUS. |

---

## 5. Lộ trình Thứ tự Gỡ chặn Tối ưu (Critical Path: `NO_GO` → `SUBMISSION_READY`)

```mermaid
flowchart LR
  P1["Chặng 1: Push & CI Xanh (HN-001)"] --> P2["Chặng 2: Demo Tenant + Legal URLs + UGC Decision (HN-007, 008, 009, 013, 017)"]
  P2 --> P3["Chặng 3: Org Signing + Signed AAB/IPA + Privacy Report (HN-004, 005, 006, 015)"]
  P3 --> P4["Chặng 4: Physical E2E + Staging BOLA/Idempotency + Perf + Screenshots (HN-010, 012, 016, 033)"]
  P4 --> P5["Chặng 5: Console Declarations + TestFlight/Play Closed + Sign-Off (HN-014, 018 -> SUBMISSION_READY)"]
```

Chỉ sau khi **Chặng 5** khép lại với đầy đủ bằng chứng cho **7/7 Hard Gates**, Release Manager mới cập nhật `10_FINAL_SCORECARD.md` sang `SUBMISSION_READY` và tiến hành gửi xét duyệt lên App Store Connect và Google Play Console.

---

## 6. Bổ sung Đợt Gia cố Vận hành Sản xuất (`OPS-01..OPS-12` — `2026-12-08`)

- **`EXT-OPS-01` (P0 — Xác nhận Thu hồi Tài khoản Kiểm thử & Xử lý Lịch sử Git):** Mobile đã xóa toàn bộ thông tin xác thực kiểm thử văn bản thuần khỏi `docs/handoff/INTERNAL_RELEASE_HANDOFF.md` và kích hoạt bộ quét ẩn danh `tools/scan_secrets.py`. **Owner môi trường `KINDEXA-A` & Quản trị viên Repository** cần: (1) đổi mật khẩu + tăng `authVersion` trên các tài khoản kiểm thử từng lộ trong commit lịch sử `b661a45` / `ec1f37c`; (2) phê duyệt và thực thi phương án `git filter-repo` + bật GitHub Secret Scanning / Push Protection theo sổ tay [MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md](../operations/MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md).
- **Cập nhật Khắc phục Kiểm toán Sâu `KINDEXA_DEEP_AUDIT_2026-12-10` (`0.3.0+8` — `2026-12-10`):** Hệ thống cố định `Flutter 3.47.9 / Dart 3.13.7` (đã vá `GHSA-frr6-h895-5pxp`), giữ định danh dòng sản phẩm mới `vn.kindexa.app` ở phiên bản `0.3.0+8`, hoàn thiện khóa ghi bền vững & khôi phục đối soát không PII (`KX-01..KX-04`), điều phối thu hồi liên kết push bằng JWT hợp lệ trước khi xóa phiên (`KX-05`), chuẩn hóa trung thực số liệu/biểu đồ & trợ năng `320dp`/`200%` (`KX-06..KX-08`), mở rộng `check_16kb_elf.py` kiểm định đồng thời `PT_LOAD 16 KB` + căn chỉnh ZIP `.so` không nén `16 KB` + `PT_GNU_RELRO` (`KX-17`), chuyển xác minh SHA-256 APK sang luồng nền giới hạn (`KX-19`), và tách bạch trung thực trong `.github/workflows/mobile-release.yml` giữa `verify-ios-compile-smoke` (`--no-codesign`) với `build-signed-ios-ipa` (`flutter build ipa --release --export-options-plist=...`, băm gói `.ipa` + `.dSYM.zip` thật và fail-closed khi chưa cấp chứng chỉ Apple Distribution / cấu hình Firebase-APNs `KX-09, KX-10, KX-16`). Sổ theo dõi 12 cổng phát hành `G01–G12` được đồng bộ tại [docs/quality/kindexa-deep-audit-2026-12-10/RELEASE_LEDGER_G01_G12.md](../quality/kindexa-deep-audit-2026-12-10/RELEASE_LEDGER_G01_G12.md) và [docs/quality/hoa-nang-9-10/blockers.md](../quality/hoa-nang-9-10/blockers.md).
- **Hồ sơ Vận hành Liên kết (`docs/operations/`):**
  1. [MOBILE_OPERATIONAL_HARDENING_REPORT.md](../operations/MOBILE_OPERATIONAL_HARDENING_REPORT.md)
  2. [MOBILE_COMPATIBILITY_AND_MIGRATION_MATRIX.md](../operations/MOBILE_COMPATIBILITY_AND_MIGRATION_MATRIX.md)
  3. [MOBILE_PERFORMANCE_BASELINE.md](../operations/MOBILE_PERFORMANCE_BASELINE.md)
  4. [MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md](../operations/MOBILE_SECURITY_INCIDENT_AND_RELEASE_RUNBOOK.md)
  5. [MOBILE_BACKEND_OPERATIONAL_HANDOFF.md](../operations/MOBILE_BACKEND_OPERATIONAL_HANDOFF.md)
