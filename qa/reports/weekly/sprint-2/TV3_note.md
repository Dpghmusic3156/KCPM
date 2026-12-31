# Weekly Member Note — Sprint 2 (`TV3 — Hiệp Nguyễn`)

- **Sprint:** Sprint 2 (Tuần 2: `28/12/2026` – `04/01/2027`)
- **Thành viên:** `TV3` — Hiệp Nguyễn
- **Module phụ trách:** Cộng đồng, Bình luận & Kiểm duyệt (`M3_community`)
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-31`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `2/2` thẻ (**100%**) | Story Points: `8/8` (**100%**)
- **Bug phát hiện & log mới:** `1` Bug (`TEST-43`, mức `Low` / Minor, đang ở `To Do` chờ dev sửa)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-18`](https://giahuy552345.atlassian.net/browse/TEST-18) | Thiết kế bộ Test Case Black-box Module Cộng đồng & Kiểm duyệt (30 cases chuẩn CSV 14 cột) | `Done` | [PR #11](https://github.com/Dpghmusic3156/KCPM/pull/11) (`55a6edc`, merge `3ea4cd4`) | `qa/test-cases/M3_community/M3_community_test-cases.csv` |
| [`TEST-19`](https://giahuy552345.atlassian.net/browse/TEST-19) | Thực thi Manual Test Web + API Module Cộng đồng, gỡ `Blocked` bằng `SYSTEM_ADMIN` & log Bug | `Done` | [PR #13](https://github.com/Dpghmusic3156/KCPM/pull/13) (`4e3385a`, `7811e51`, merge `c66cc25`) | `qa/test-cases/M3_community/M3_community_test-cases.csv`, `qa/test-cases/M3_community/test-execution-sprint2.md` |
| [`TEST-43`](https://giahuy552345.atlassian.net/browse/TEST-43) | *[Bug — Minor]* Trang `/community` gọi thừa `GET /api/v1/persons/me` (`404`) khi user `PENDING` chưa xác minh | `To Do` | Gắn kèm `TC-COM-009` trong PR #13 | Ảnh bằng chứng `test19_pending_tu_community.png` (ID `10053`) |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows, Docker Compose `kcpm` local (`familyconnect-db`, `familyconnect-backend` tại `http://localhost:8080`, `familyconnect-frontend` tại `http://localhost:3000` đều `healthy`), dữ liệu demo đã nạp đủ 8 tài khoản (`phuc`, `hung`, `minh`, `ha`, `lan`, `khoa`, `tu`, `quy` `@demo.familyconnect.vn`) và khởi tạo thêm tài khoản `SYSTEM_ADMIN` qua `BOOTSTRAP_ADMIN_EMAIL`/`BOOTSTRAP_ADMIN_PASSWORD` trong `.env` local (gitignore, không commit).
- **Các bước đã thực hiện & kiểm thử:**
  1. **Sửa `TEST-18` theo góp ý review trên PR #11:** Xóa bản nháp `M3_community_test_cases.md`, chuyển sang `M3_community_test-cases.csv` đúng 14 cột theo `TEMPLATE_test-cases.csv` (30 test case `TC-COM-001` → `TC-COM-030`, dùng tài khoản demo, giới hạn và mã lỗi thật từ `community-events.md`, `community-events.yaml`, `auth.yaml` và backend). Bổ sung đầy đủ các case trọng tâm (`FAMILY`/`BRANCH`/`DESCENDANTS`, `tu@demo` → `403 PERM_002`, cô lập chéo gia đình, IDOR bài/bình luận/media, XSS cơ bản, Rate Limit 20 báo cáo/giờ, `RESTORE_CONTENT` & `409 ADM_002`). Đổi tiêu đề PR #11 và commit theo tiền tố `TEST-18: ...`.
  2. **Chạy kiểm thử API thật (`http://localhost:8080/api/v1`):** Thực thi đầy đủ kịch bản CRUD bài đăng (rỗng/khoảng trắng, biên `5000`/`5001`, `NEWS` `403 PERM_001`), phân quyền xóa theo chi, Visibility (`FAMILY`/`BRANCH`/`DESCENDANTS`), `PENDING` (`403 PERM_002`), cô lập chéo gia đình (`quy@demo` → `403 PERM_001`), IDOR (`403 PERM_001`), upload ảnh (`jpg`/`png`/`webp`, đúng `5242880` bytes → `201`, `5.5 MB` → `413 FILE_001`, `0 byte` → `400 VALID_001`, `.txt`/`.exe`/`.pdf` → `415 FILE_002`), reply 1 cấp & thông báo (`POST_COMMENTED`, `COMMENT_REPLIED`, không tự nhắc), reaction, `/announcements`, Rate Limit 20 báo cáo/giờ (`20×201`, báo cáo 21 → `429 RATE_001`, `Retry-After=3600`) và kiểm duyệt `/content-reports`.
  3. **Chạy kiểm thử Web UI thật (`http://localhost:3000`):** Kiểm tra bằng `ha@demo` (XSS bài đăng & bình luận, quyền thông báo, chặn `/admin/kiem-duyet`), `minh@demo` (không thấy bài Chi 3 và `DESCENDANTS` của `ha@demo`), `hung@demo` (`/kiem-duyet` lọc đúng báo cáo Chi 3, chặn `/admin/kiem-duyet`), và `tu@demo` (gõ thẳng `/community` khi đang `PENDING`).
  4. **Chạy bù `SYSTEM_ADMIN` & Audit Log (gỡ 3 case `Blocked`):** Bổ sung `BOOTSTRAP_ADMIN_EMAIL`/`BOOTSTRAP_ADMIN_PASSWORD` vào `.env` local, chạy `docker compose --env-file .env up -d --force-recreate backend` (không build lại, không seed lại DB) để `BootstrapAdminInitializer` tạo tài khoản quản trị; xác minh nốt `TC-COM-008`, `TC-COM-026`, `TC-COM-030` và Audit Log `CONTENT_DELETED` (`TC-COM-006`).
  5. **Log Bug, upload bằng chứng & merge:** Tạo bug [`TEST-43`](https://giahuy552345.atlassian.net/browse/TEST-43), upload 4 file bằng chứng lên `TEST-19` (ID `10050`, `10051`, `10052`, `10054`) và 1 ảnh lên `TEST-43` (ID `10053`) bằng `twg jira workitem attachment upload`, dọn mềm bài đăng/thông báo tạm `[QA TEST-19 ...]` và hoàn tất merge theo thứ tự **PR #11 → PR #13**.
- **Kết quả thực tế / Lỗi hoặc điểm lệch phát hiện:**
  - **Tổng kết CSV (`M3_community_test-cases.csv`):** **30 Pass / 0 Blocked / 0 Fail** (`TC-COM-001` → `TC-COM-030`).
  - **XSS (`TC-COM-022`):** Payload `<script>alert('xss')</script> <img src=x onerror=alert('xss')>` và bình luận `<script>alert('xss-cmt')</script>` được escape hiển thị văn bản thuần, không kích hoạt `alert`, `img[onerror] = 0`.
  - **Audit Log (`TC-COM-006`, `TC-COM-030`):** `GET /api/v1/admin/audit-logs?action=CONTENT_DELETED&page=0&size=100` (`total=40`) ghi đủ `POST` (`targetId=aacdb39b-e653-46a9-b43c-9b73f4c62a85`, `actorRole=BRANCH_ADMIN`, `detail.byOwner=false`) và `COMMENT` (`targetId=ecf1c41b-4bf6-44d4-abd3-ea10f0e381ff`, `detail.byOwner=false`); `TC-COM-030` ghi đủ `CONTENT_HIDDEN`, `CONTENT_RESTORED` và chặn `BRANCH_ADMIN` khôi phục bài do `SYSTEM_ADMIN` ẩn với `409 ADM_002`.
  - **Bug phát hiện (`TEST-43` — Minor/Low):** Tại `frontend/src/app/community/page.tsx:213`, `useQuery(['person', 'me'], genealogyApi.myPerson)` thiếu `enabled: ready` nên khi user `PENDING` (`tu@demo`) mở thẳng `/community` vẫn phát sinh request `GET /api/v1/persons/me` → `HTTP 404 NOT_FOUND_001` (không rò rỉ dữ liệu).
  - **Ghi chú phạm vi nhỏ:** `TC-COM-005` chưa bấm thử nút Hủy popup xóa UI và `TC-COM-015` chưa bấm gỡ ảnh preview (`X`) trong hộp thoại đăng bài UI (phần API đều `Pass`); DB local còn lại 1 tài khoản tạm (`tv3.nolink.1798706164@demo.familyconnect.vn`) và các báo cáo test đã `DISMISSED`.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** Antigravity (Gemini 4 Helium), tích hợp `twg` CLI (Jira) và GitHub plugin (`gh`).
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Thiết lập kết nối Atlassian/GitHub, rà soát toàn bộ task và comment review của TV3 trên Jira (`TEST-18`).
  - Sửa PR #11 sang CSV chuẩn 14 cột bám sát SRS/OpenAPI và code backend.
  - Chạy bộ test thật Sprint 2 (`TEST-19`) trên Docker local, chụp bằng chứng Web UI, tạo Bug thật nếu phát hiện lỗi, mở PR #13.
  - Upload bằng chứng lên Jira bằng `twg jira workitem attachment upload`, cấu hình `BOOTSTRAP_ADMIN_*` trong `.env` local để gỡ 3 case `Blocked` (`TC-COM-008`, `TC-COM-026`, `TC-COM-030`) + xác minh Audit Log (`TC-COM-006`), rồi xuất note tuần Sprint 2 (`TV3_note.md`).
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - Đối chiếu trực tiếp `docs/01-srs/use-cases/community-events.md`, `docs/04-api/openapi/community-events.yaml`, `auth.yaml` và các service Java (`CommunityService`, `MediaService`, `ContentReportService`, `AnnouncementService`) để sinh đúng 30 test case CSV (`TC-COM-001` → `TC-COM-030`).
  - Viết và chạy script kiểm thử API thật bằng Python (kể cả tạo ảnh PNG/JPG/WebP đúng biên `5242880` bytes và `5.5 MB`, Rate Limit 20 báo cáo/giờ, kiểm thử `SYSTEM_ADMIN`), đồng thời dùng browser subagent kiểm tra thực tế `/community`, `/kiem-duyet`, `/admin/kiem-duyet`, XSS và `tu@demo`.
  - Đọc mã nguồn `frontend/src/app/community/page.tsx:213` và `frontend/src/components/community/ProtectedPostImages.tsx` để xác minh lỗi thật **`TEST-43`** và loại trừ 2 điểm nghi vấn nhưng thực chất là thiết kế chủ đích (nút `Xóa ảnh` của chính chủ theo `BR-COM-10`; thông báo chặn tại chỗ khi `PENDING` tại `community/page.tsx:324-325`).
  - Ở lần check Audit Log đầu tiên với `size=20`, AI phát hiện thiếu bản ghi `COMMENT` do 35+ bài test xóa sau đẩy bản ghi đó sang trang sau; AI tự kiểm tra lại với `size=100` (`total=40`) và xác nhận đủ cả `POST` lẫn `COMMENT` (`detail.byOwner=false`).
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - Tự bật Docker local `kcpm`, đăng nhập lại plugin GitHub khi phiên OAuth ngắt, và **phát hiện AI báo nhầm `twg` không hỗ trợ upload attachment** (do output `twg help search attachment` bị cắt top 10) → yêu cầu chạy đúng lệnh `twg jira workitem attachment upload` và xác minh lại bằng `attachment query`.
  - Chỉ đạo cách gỡ 3 case `Blocked` bằng `BOOTSTRAP_ADMIN_EMAIL`/`BOOTSTRAP_ADMIN_PASSWORD` trong `.env` local (kiểm tra `.gitignore:15:.env`, `git status` sạch, không lộ bí mật/mật khẩu vào repo hay Jira) và khởi động lại riêng container `backend`.
  - Phối hợp review và xác nhận merge xong cả **PR #11** (`3ea4cd4`) và **PR #13** (`c66cc25`) vào `main`, kiểm tra trạng thái `Done` của `TEST-18` & `TEST-19` cùng 4 file đính kèm trên `TEST-19` và 1 file trên `TEST-43`.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
> Chuẩn bị sẵn để thầy gọi tên là mở ra trình bày & trả lời ngay, không loay hoay tìm file.

- **1 test / hạng mục tiêu biểu để show:** **Bug [`TEST-43`](https://giahuy552345.atlassian.net/browse/TEST-43)** (liên kết `TC-COM-009` — user `PENDING` `tu@demo` mở thẳng `/community` vẫn gọi thừa `GET /api/v1/persons/me` trả `404 NOT_FOUND_001`). *(Nếu thầy muốn xem bảo mật: mở kèm ảnh `test19_xss_escaped.png` trên `TEST-19` chứng minh `TC-COM-022` XSS đã được escape an toàn.)*
- **Mở nhanh ở đâu:**
  - File/Code lỗi: `frontend/src/app/community/page.tsx:213` (`useQuery({ queryKey: ['person', 'me'], queryFn: genealogyApi.myPerson, retry: false })` thiếu `enabled: ready`)
  - Kết quả CSV & báo cáo: `qa/test-cases/M3_community/M3_community_test-cases.csv` (`TC-COM-009`) và `qa/test-cases/M3_community/test-execution-sprint2.md`
  - Bằng chứng trên Jira: [`TEST-43`](https://giahuy552345.atlassian.net/browse/TEST-43) (`test19_pending_tu_community.png`, ID `10053`) và [`TEST-19`](https://giahuy552345.atlassian.net/browse/TEST-19) (4 file ID `10050`, `10051`, `10052`, `10054`)
  - Cách chạy lại trực tiếp (demo live):
    1. Đăng nhập `http://localhost:3000/login` bằng `tu@demo.familyconnect.vn` / `Demo@2026`.
    2. Mở DevTools → tab **Network**, gõ thẳng URL `http://localhost:3000/community`.
    3. Quan sát trang chặn bảng tin bằng dòng `"Bạn cần được xác minh thành viên trước khi xem bảng tin."` nhưng tab Network vẫn ghi nhận `GET /api/v1/persons/me` → `404 NOT_FOUND_001`.
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "tại sao Pass/Fail?"):**
  - Theo `BR-COM-01`, user `PENDING` chưa được phép truy cập API thành viên: thực tế cả 4 API Community (`/posts`, `/comments`, `/content-reports`) đều chặn đúng `403 PERM_002` và UI không lộ dữ liệu, nên `TC-COM-009` đạt **Pass** về bảo mật (`30/30 Pass`).
  - Riêng trang `/community` thiếu `enabled: ready` ở query `['person', 'me']` (`community/page.tsx:213`) nên gọi thừa `GET /api/v1/persons/me` → `404`; đã log riêng Bug Minor **`TEST-43`** kèm ảnh bằng chứng để dev sửa.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 3)
- **Mã Jira tuần tới:** [`TEST-26`](https://giahuy552345.atlassian.net/browse/TEST-26) (5 Story Points, `To Do`)
- **Kế hoạch cụ thể:**
  - Xây dựng **Postman API Test Collection v2.1** cho toàn bộ phần Community trong `docs/04-api/openapi/community-events.yaml` (và `/admin/content-reports` trong `auth.yaml`), lưu tại `qa/postman/M3_community.postman_collection.json`.
  - Dùng chung biến môi trường từ `qa/postman/local.postman_environment.json` (`{{baseUrl}}`, token `SYSTEM_ADMIN`, `BRANCH_ADMIN`, `MEMBER`, `PENDING`), viết đầy đủ `pm.test(...)` kiểm tra HTTP status, envelope `{ success, data, error }`, schema trường dữ liệu, thời gian phản hồi (`< 1000ms`), quyền sở hữu IDOR `403 PERM_001`, Visibility (`FAMILY`/`BRANCH`/`DESCENDANTS`), Upload media (`413 FILE_001`, `415 FILE_002`), Rate Limit `429 RATE_001` và kiểm duyệt `409 ADM_002`.
  - Chạy thử bằng Newman CLI (chuẩn bị tích hợp với `TEST-29` của TV1), đối chiếu và retest **`TEST-43`** nếu đội dev đã sửa trong Sprint 3; giữ đúng quy trình nhánh `qa/TEST-26-...`, commit `TEST-26: ...`, mở PR & chuyển `In Review` kèm bằng chứng trên Jira.
