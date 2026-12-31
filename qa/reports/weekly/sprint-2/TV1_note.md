# Weekly Member Note — Sprint 2 (`TV1 — Gia Huy 1`)

- **Sprint:** Sprint 2 (Tuần 2: `28/12/2026` – `04/01/2027`)
- **Thành viên:** `TV1` — Gia Huy 1 (QA Lead / Scrum Master)
- **Module phụ trách:** Auth, RBAC & Admin (`M1_auth-rbac`) + Review PR & Điều phối Sprint 2
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-31`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `2/2` thẻ (**100%**) | Story Points: `8/8` (**100%**)
- **Bug thật phát hiện & log mới:** `2` Bug (`TEST-45` Major/Medium, `TEST-46` Minor/Low — cả hai giữ ở `To Do` chờ dev sửa)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-14`](https://giahuy552345.atlassian.net/browse/TEST-14) | Thiết kế 30 Test Case Black-box (`EP`/`BVA`/`Decision Table`) & Ma trận RBAC Module 1 | `Done` | [PR #10](https://github.com/Dpghmusic3156/KCPM/pull/10) (merged `f532405`) | `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv`, `qa/test-cases/M1_auth-rbac/rbac-matrix.md` |
| [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15) | Thực thi Manual/API Test 30 Test Case Module 1, kiểm tra 14 Web routes & Log Bug | `Done` | [PR #15](https://github.com/Dpghmusic3156/KCPM/pull/15) (`7eea3a8`, merged `ba8e649`) | `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv`, `qa/test-cases/M1_auth-rbac/test-execution-sprint2.md` |
| [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45) | *[Bug — Major]* `POST /auth/password-resets` từ chối email có khoảng trắng đầu/cuối (`400 VALID_001`), vi phạm `BR-AUTH-01` | `To Do` | Gắn kèm `TC-AUTH-014` trong PR #15 | Ảnh `test15_bug_repro.png` (`10058`), `test15_bug_repro.txt` (`10059`) |
| [`TEST-46`](https://giahuy552345.atlassian.net/browse/TEST-46) | *[Bug — Minor]* Trưởng họ cấp mã đặt lại mật khẩu cho `SYSTEM_ADMIN` trả `404 NOT_FOUND_001` thay vì `403 PERM_001` (`UC-AUTH-15 1a`) | `To Do` | Gắn kèm `TC-AUTH-014` trong PR #15 | Ảnh `test15_bug_repro.png` (`10060`), `test15_bug_repro.txt` (`10061`) |

*(Ngoài 2 thẻ cá nhân, TV1 còn review & merge xong PR Sprint 2 của TV3: PR #11 `TEST-18`, PR #13 `TEST-19`, PR #14 `TV3_note.md`, và tổng hợp tiến độ nhắc nhóm trên Jira.)*

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows 11 (WSL2 `3.0.5.0`) + Docker Desktop (`29.10.2`), chạy `docker compose --env-file .env up -d --wait` lên đủ 3 container `healthy` (`familyconnect-db` pgvector:pg16, `familyconnect-backend` tại `http://localhost:8080/api/v1`, `familyconnect-frontend` tại `http://localhost:3000`); dữ liệu demo 53 người từ `docker/seed-demo.ps1` + tài khoản `SYSTEM_ADMIN` từ `.env` local (gitignore).
- **Các bước đã thực hiện & kiểm thử:**
  1. **Thiết kế bộ Test Case (`TEST-14`):** Đọc đối chiếu `docs/01-srs/use-cases/auth.md` (15 Use Case, 26 Business Rules `BR-AUTH-01..26`), `docs/04-api/openapi/auth.yaml` và `docs/01-srs/privacy.md` → lập 30 Test Case chuẩn 14 cột (`TC-AUTH-001` → `TC-AUTH-030`) kèm bảng Ma trận phân quyền RBAC 5 vai trò và bảng EP/BVA trong `rbac-matrix.md`.
  2. **Thực thi trực tiếp 30/30 Test Case (`TEST-15`):**
     - Đăng ký & BVA (`TC-AUTH-001..005`): kiểm thử cắt khoảng trắng/chữ thường email, mật khẩu `7`/`8`/`72`/`73` ký tự, biên tuổi `15 tuổi 364 ngày` (`2011-01-01`) vs đủ `16 tuổi` (`2010-12-31`), trùng email khác hoa thường (`409 AUTH_004`).
     - Đăng nhập, Rate Limit, Lock & Token (`TC-AUTH-006..013`): kiểm thử trạng thái membership `APPROVED`/`PENDING`/`NONE`, chống lộ email khi sai mật khẩu (`401 AUTH_001` thông báo giống hệt), Rate Limit 5 lần/phút (lần 6 → `429 RATE_001`, `Retry-After=59s`), khóa tài khoản (`403 AUTH_003` khi đúng mật khẩu), xoay vòng Refresh Token 1 lần, đăng xuất & đổi mật khẩu thu hồi toàn bộ refresh token cũ.
     - Quên mật khẩu mã 1 lần (`TC-AUTH-014..015`): kiểm thử phân quyền cấp mã (`hung` Trưởng chi, tự cấp, cấp cho `SYSTEM_ADMIN`, `phuc` Trưởng họ), thử gửi email có khoảng trắng đầu/cuối vào `POST /auth/password-resets` theo `BR-AUTH-01`, dùng lại mã (`400 VALID_001`), và nhập sai 5 lần rồi chờ hết cửa sổ rate-limit `61s` xác nhận mã thật bị hủy mềm (`400 VALID_001` field `code`).
     - Hồ sơ, Xin tham gia & Duyệt theo chi (`TC-AUTH-016..021`): sửa hồ sơ khi `PENDING` (`tu@demo`), chặn `< 16` tuổi, UUID giả (`404`), gửi trùng (`409 AUTH_005`), IDOR hủy yêu cầu người khác (`403 PERM_001`), từ chối kèm lý do & gửi lại, duyệt bởi `hung` có hiệu lực ngay trên access token cũ (`403 PERM_002` → `200`), phạm vi Chi 3 vs Chi 1.
     - Ma trận RBAC, IDOR chéo gia đình & Admin (`TC-AUTH-022..030`): `/families/{id}/accounts` không lộ email/SĐT & chống tự thu quyền Trưởng họ (`409 ADM_001`), 5 vai trò × 4 API `/admin/*`, `ha` (Họ Nguyễn) gọi Họ Trần (`403 PERM_001`), tìm không dấu, khóa bắt buộc lý do & chặn ngay `/users/me` (`403 AUTH_003`), chống tự khóa admin (`409 ADM_001`), Audit Log không lộ mật khẩu/mã reset & `size=101` (`400`), Backup/Restore (`RESTORE` sai chữ thường → `400`, ID sai định dạng → `400`, ID đúng định dạng không tồn tại → `404`), biên `auth.access_token_minutes` (`4`/`5`/`60`/`61`), chế độ `membership.approval_mode = AUTO` → khôi phục `MANUAL`.
  3. **Kiểm tra Web UI & chụp bằng chứng:** Quét đủ **14/14** route Web Module 1 tại `http://localhost:3000` (tất cả `HTTP 200`), chụp ảnh giao diện `/register`, `/forgot-password`, log kết quả 30 case và bằng chứng tái hiện bug rồi upload lên Jira `TEST-15` (5 tệp: `10062`–`10066`), `TEST-45` (`10058`–`10059`), `TEST-46` (`10060`–`10061`).
  4. **Dọn dẹp sau test:** Khôi phục `auth.access_token_minutes=15`, `membership.approval_mode=MANUAL`, mật khẩu `ha@demo` (`Demo@2026`), hồ sơ gốc `tu@demo` và mở khóa tài khoản test.
- **Kết quả thực tế / Lỗi phát hiện:**
  - **Tổng kết CSV (`M1_auth-rbac_test-cases.csv`):** **29 Pass / 1 Fail / 0 Blocked** (`96.7%` Pass; `TC-AUTH-014` Fail).
  - **Bug 1 (`TEST-45` — Major):** `POST /api/v1/auth/password-resets` gửi `" ha@demo.familyconnect.vn "` trả `400 VALID_001` (`field=email`), trong khi `POST /auth/login` trim đúng trả `200`. Nguyên nhân gốc: `AuthRequests.java:71-85` thiếu compact constructor `email = trim(email)` như `Register` (L43–46) và `Login` (L58–61).
  - **Bug 2 (`TEST-46` — Minor):** Trưởng họ `phuc` gọi `POST /api/v1/users/{adminId}/password-reset-codes` trả `404 NOT_FOUND_001` thay vì `403 PERM_001` theo `UC-AUTH-15 1a` vì `PasswordResetService.java:78` kiểm tra `!target.verified()` trước khi kiểm tra `SYSTEM_ADMIN`.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** Antigravity (kết nối `twg` CLI tới Jira Cloud `TEST` và `gh` CLI tới GitHub `Dpghmusic3156/KCPM`).
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Thiết kế 30 Test Case Black-box + ma trận RBAC cho `TEST-14` theo chuẩn CSV 14 cột.
  - Chạy thực thi thật toàn bộ 30 Test Case + 14 route Web cho `TEST-15`, điều tra nguyên nhân khi có case Fail, mở Bug Jira nếu là lỗi thật, upload bằng chứng, đóng `TEST-15` và viết note Sprint 2 (`TV1_note.md`).
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - AI đọc trực tiếp `docs/01-srs/use-cases/auth.md`, `docs/04-api/openapi/auth.yaml`, `AuthRequests.java`, `PasswordResetService.java`, `SecurityErrorHandlers.java`, `BackupService.java` và `frontend/src/app/forgot-password/page.tsx` để thiết kế 30 case phủ đủ biên tuổi 16, mật khẩu 7/8/72/73, rate limit 5/phút, IDOR chéo gia đình và ma trận 5 vai trò.
  - Ở lần chạy live đầu tiên (`22 Pass / 8 Fail`), AI không sửa kết quả bừa mà đọc mã nguồn và trace từng lỗi:
    1. Phát hiện `Invoke-WebRequest` của PowerShell 5.1 làm mất body JSON lỗi trên phản hồi `401`/`403` từ `SecurityErrorHandlers` → chuyển sang `System.Net.Http.HttpClient` đọc đủ `AUTH_002`, `AUTH_003`, `PERM_001`.
    2. Phát hiện `TC-AUTH-013`/`014`/`015` dùng chung email nên đụng cửa sổ `LoginRateLimiter` (5 lần/phút) khiến `TC-AUTH-015` bị `429` từ lần thử thứ 3 và làm `ha@demo` bị `429` ở bước khôi phục mật khẩu → tách tài khoản test riêng cho `TC-AUTH-014` và `TC-AUTH-015`, khôi phục `ha@demo` về `Demo@2026`.
    3. Phát hiện `BackupService.java:39` kiểm tra regex `familyconnect-\d{8}-\d{6}` (trả `400` cho `not-exist.tar.gz`) trước khi kiểm tra tồn tại file (`404 NOT_FOUND_001`) → bổ sung kiểm thử cả hai case trong `TC-AUTH-028`.
    4. Xác nhận **2 lỗi thật 100% ở backend** tại `TC-AUTH-014` (`AuthRequests.java:71-85` → **`TEST-45`** và `PasswordResetService.java:77-83` → **`TEST-46`**).
  - Sau khi chạy lại sạch bằng tài khoản độc lập + chờ đủ `61s` cooldown cho `TC-AUTH-015`, kết quả ổn định ở **29 Pass / 1 Fail (`TC-AUTH-014`)**.
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - Khắc phục lỗi Windows job-object tự tắt Docker Desktop khi lệnh tách phiên bằng cách gộp khởi động Docker, `docker compose --wait`, chạy 30 case và chụp ảnh Edge headless trong cùng một phiên thực thi.
  - Mở xem trực tiếp toàn bộ 4 ảnh PNG bằng chứng trước khi đóng thẻ: phát hiện lỗi PowerShell 5.1 in trống số `1` trước `FAIL` (`29 PASS /  FAIL`) do scalar `.Count` và phát hiện đoạn đầu `accessToken` chưa được che trong ảnh `test15_bug_repro.png` → sửa lại `29 PASS / 1 FAIL / 30 TOTAL` và che token thành `"<redacted>"` trước khi upload lên Jira.
  - Kiểm tra lại CSV bằng `Import-Csv` (đủ 30 dòng, 14 cột, `29 Pass / 1 Fail / 0 Not Run`, gắn `TEST-45, TEST-46` ở `TC-AUTH-014`) và xác minh `PR #10`, `PR #15`, trạng thái `Done` của `TEST-14`/`TEST-15` và 2 Bug `TEST-45`/`TEST-46` trên Jira.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
> Chuẩn bị sẵn để thầy gọi tên là mở ra trình bày & trả lời ngay, không loay hoay tìm file.

- **1 test / hạng mục tiêu biểu để show:** **`TC-AUTH-014` & Bug [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45)** — `POST /api/v1/auth/password-resets` không cắt khoảng trắng đầu/cuối ở `email` (`400 VALID_001`), vi phạm `BR-AUTH-01` (so sánh đối chứng trực tiếp với `POST /api/v1/auth/login` trong cùng file `AuthRequests.java`).
- **Mở nhanh ở đâu:**
  - File/Code lỗi: `backend/src/main/java/com/familyconnect/modules/auth/dto/AuthRequests.java` (dòng `43–46` `Register`, dòng `58–61` `Login` có `email = trim(email);` vs dòng `71–85` `PasswordReset` **bị thiếu**)
  - Kết quả CSV & báo cáo: `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv` (`TC-AUTH-014`) và `qa/test-cases/M1_auth-rbac/test-execution-sprint2.md` (mục 3)
  - Bằng chứng trên Jira: [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45) (ảnh `test15_bug_repro.png` ID `10058`) và [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15) (ảnh `test15_all30_results.png` ID `10062`)
  - Cách chạy lại live trước thầy (5 giây):
    ```powershell
    # Đối chứng Login (cắt khoảng trắng -> HTTP 200)
    curl.exe -s -i -X POST http://localhost:8080/api/v1/auth/login -H "Content-Type: application/json" -d "{\"email\":\" ha@demo.familyconnect.vn \",\"password\":\"Demo@2026\"}"
    # Tái hiện Bug TEST-45 (không cắt khoảng trắng -> HTTP 400 VALID_001 field=email)
    curl.exe -s -i -X POST http://localhost:8080/api/v1/auth/password-resets -H "Content-Type: application/json" -d "{\"email\":\" ha@demo.familyconnect.vn \",\"code\":\"ABCDEFGH\",\"newPassword\":\"NewPass@2026\"}"
    ```
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "tại sao Fail?"):**
  - Theo `BR-AUTH-01` (`auth.md`), email phải được cắt khoảng trắng và chuyển chữ thường trước khi kiểm tra/so sánh; thực tế `Register` và `Login` đều đã làm, riêng `PasswordReset` DTO (`AuthRequests.java:71-85`) bỏ sót compact constructor `email = trim(email)` nên `@Email` chặn `400 VALID_001` trước khi vào service.
  - Ngoài ra ở cùng `TC-AUTH-014`, Trưởng họ cấp mã cho `SYSTEM_ADMIN` trả `404 NOT_FOUND_001` thay vì `403 PERM_001` theo `UC-AUTH-15 1a` (`PasswordResetService.java:77-83`), nên ghi `Fail` và log 2 Bug thật **`TEST-45`** (Major) & **`TEST-46`** (Minor) để dev khắc phục.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 3: `05/01 – 11/01`)
- **Mã Jira tuần tới:** [`TEST-24`](https://giahuy552345.atlassian.net/browse/TEST-24) (`[TV1] Xây dựng Postman Environment & API Test Collection cho auth.yaml`) và [`TEST-29`](https://giahuy552345.atlassian.net/browse/TEST-29) (`[TV1] Chạy tổng hợp 5 Postman Collection bằng Newman & xuất Report HTML`)
- **Kế hoạch cụ thể:**
  - Khởi tạo sớm `qa/postman/local.postman_environment.json` (chứa `baseUrl`, biến token cho 5 vai trò & các UUID demo) để TV2–TV5 dùng chung từ đầu Sprint 3, tránh xung đột tên biến.
  - Xây dựng `qa/postman/M1_auth-rbac.postman_collection.json` phủ toàn bộ endpoint `auth.yaml` (kèm script assertion kiểm tra HTTP status, JSON schema `{success, data, error}`, RBAC 5 vai trò, và test hồi quy cho 2 Bug `TEST-45`, `TEST-46`).
  - Cuối Sprint 3 gộp chạy tự động cả 5 Postman Collection (M1–M5) bằng **Newman CLI** (`newman-reporter-htmlextra`), xuất báo cáo HTML lưu vào `qa/reports/api-newman-report/` và đóng bộ Weekly Report Sprint 2 & 3 đúng hạn trước buổi học thứ 7.
