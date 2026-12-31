# Báo cáo Thực thi Kiểm thử Sprint 2 — Module 1: Auth, RBAC & Admin (`TEST-15`)

- **Ticket Jira:** [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15) (liên kết thiết kế [`TEST-14`](https://giahuy552345.atlassian.net/browse/TEST-14))
- **Sprint:** Sprint 2 (`28/12/2026` – `04/01/2027`) | **Phụ trách:** `TV1` — Gia Huy 1
- **Ngày thực thi:** `2026-12-31` | **Commit nền:** `3638406` (`main`)
- **Bộ Test Case đã cập nhật kết quả thật:** [`M1_auth-rbac_test-cases.csv`](M1_auth-rbac_test-cases.csv)

---

## 1. Môi trường kiểm thử thực tế
- **Hệ thống:** Windows 11 + WSL2 (`3.0.5.0`) + Docker Desktop (`29.10.2`)
- **Docker Compose stack (`kcpm`):** 3/3 container `healthy`
  - `familyconnect-db` (`pgvector/pgvector:pg16`, port `127.0.0.1:5432`)
  - `familyconnect-backend` (Spring Boot 3.3, `http://localhost:8080/api/v1`)
  - `familyconnect-frontend` (Next.js 15, `http://localhost:3000`)
- **Dữ liệu kiểm thử:** Đã nạp dữ liệu demo 53 thành viên / 5 đời từ `docker/seed-demo.ps1` (`phuc`, `hung`, `ha`, `tu`, `quy` `@demo.familyconnect.vn`) và tài khoản `SYSTEM_ADMIN` (`admin@demo.familyconnect.vn`, cấu hình qua `.env` local — gitignored).

---

## 2. Tổng hợp kết quả thực thi (30 Test Cases)

| Chỉ số | Số lượng | Tỷ lệ | Ghi chú |
| :--- | :---: | :---: | :--- |
| **Tổng Test Case thực thi** | **30** | `100%` | `TC-AUTH-001` → `TC-AUTH-030` |
| **Pass** | **29** | `96.7%` | Khớp đầy đủ SRS (`auth.md`) & OpenAPI (`auth.yaml`) |
| **Fail** | **1** | `3.3%` | `TC-AUTH-014` — phát hiện **2 Bug thật** (`TEST-45`, `TEST-46`) |
| **Blocked / Not Run** | **0** | `0%` | Đủ cả 5 ngữ cảnh (`GUEST`, `PENDING`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`) |
| **Web Frontend M1 Routes** | **14 / 14** | `100%` | Toàn bộ 14 route M1 tại `http://localhost:3000` trả `HTTP 200` |

### Kết quả theo nhóm chức năng
- **Đăng ký & Biên dữ liệu (`TC-AUTH-001` → `005`):** **5/5 Pass** — trim & lowercase email (`201`, không lộ `password_hash`), mật khẩu 7 ký tự (`400 VALID_001` field `password`), biên 72/73 ký tự (`201`/`400`), biên tuổi `< 16` (`2011-01-01` → `400`) vs đúng 16 tuổi (`2010-12-31` → `201`), trùng email khác hoa thường (`409 AUTH_004`).
- **Đăng nhập, Rate Limit, Lock & Token (`TC-AUTH-006` → `013`):** **8/8 Pass** — phân nhánh `APPROVED`/`PENDING`/`NONE`, sai mật khẩu & email không tồn tại cùng trả `401 AUTH_001` với chuỗi giống hệt (`'Sai email hoặc mật khẩu'`), Rate Limit 5 lần/phút (lần 6 trả `429 RATE_001` kèm `Retry-After=59s`), tài khoản `LOCKED` đúng mật khẩu trả `403 AUTH_003` (sai mật khẩu vẫn `401 AUTH_001`), xoay vòng refresh token dùng 1 lần (`401 AUTH_002` khi dùng lại), đăng xuất thu hồi refresh token, đổi mật khẩu thu hồi token cũ.
- **Đặt lại mật khẩu bằng mã 1 lần (`TC-AUTH-014` → `015`):** **1/2 Pass, 1 Fail (`TC-AUTH-014`)**
  - `TC-AUTH-015` **Pass**: Nhập sai mã 5 lần (tài khoản sạch tránh đụng cửa sổ rate-limit) trả `400 VALID_001` cả 5 lần; sau khi chờ đủ `61s` hết cửa sổ rate-limit, gửi mã 8 ký tự gốc vẫn bị từ chối `400 VALID_001` (field `code`) xác nhận mã đã bị hủy mềm.
  - `TC-AUTH-014` **Fail**: Trưởng chi `hung` (`403 PERM_001`), tự cấp cho mình (`403 PERM_001`), Trưởng họ `phuc` cấp mã 8 ký tự (`201`), đổi mật khẩu (`200`) và dùng lại mã (`400 VALID_001`) đều hoạt động; **tuy nhiên phát hiện 2 lỗi thật** đã log Jira **`TEST-45`** và **`TEST-46`** (chi tiết mục 3).
- **Hồ sơ cá nhân & Yêu cầu tham gia gia đình (`TC-AUTH-016` → `021`):** **6/6 Pass** — `PENDING` (`tu`) sửa hồ sơ được (`200`) nhưng bị chặn ngày sinh `< 16` (`400`), mã UUID giả (`404 NOT_FOUND_001`), gửi trùng (`409 AUTH_005`), IDOR hủy yêu cầu của người khác (`403 PERM_001`), từ chối kèm lý do & gửi lại (`200` → `201`), duyệt yêu cầu có hiệu lực tức thì trên access token cũ (`403 PERM_002` → `200`), Trưởng chi 3 (`hung`) không thấy và không duyệt được yêu cầu Chi 1 (`403 PERM_001`), Trưởng họ (`phuc`) duyệt được (`200`).
- **Phân quyền RBAC & Chống IDOR chéo gia đình (`TC-AUTH-022` → `024`):** **3/3 Pass** — `/families/{id}/accounts` chặn `hung`/`ha` (`403 PERM_001`), không lộ email/SĐT (`leaksEmail/Phone=False`), tự thu quyền Trưởng họ (`409 ADM_001`), bổ nhiệm/thu quyền Trưởng chi (`200`/`200`); ma trận 5 vai trò × 4 API `/admin/*` khớp `100%` (`GUEST=401 AUTH_002`, `PENDING`/`MEMBER`/`BRANCH_ADMIN=403 PERM_001`, `SYSTEM_ADMIN=200`); cô lập chéo gia đình (`ha` Họ Nguyễn gọi `/families`, `/persons`, `/tree` của Họ Trần đều bị chặn `403 PERM_001`).
- **Quản trị hệ thống Admin (`TC-AUTH-025` → `030`):** **6/6 Pass** — tìm tiếng Việt không dấu (`unaccentedSearch=True`), khóa thiếu lý do (`400 VALID_001`), khóa có lý do chặn ngay `GET /users/me` (`403 AUTH_003`), chống tự khóa & tự thu quyền admin cuối cùng (`409 ADM_001`), cấm gán `SYSTEM_ADMIN` cho thành viên gia đình & ngược lại (`400 VALID_001`), Audit Log không lộ mật khẩu/mã reset & `size=101` trả `400`, Backup (`201`) & xác nhận `RESTORE` (`400` khi nhập `'restore'` hoặc sai định dạng ID, `404 NOT_FOUND_001` với ID đúng định dạng `familyconnect-19990101-000000` không tồn tại), biên cấu hình `auth.access_token_minutes` (`4`/`61` → `400`, `5`/`60` → `200`), và chế độ `membership.approval_mode = AUTO` tự động duyệt `APPROVED`.

---

## 3. Danh sách Bug thật phát hiện & đã log Jira

| Bug ID | Severity / Priority | Test Case | Tóm tắt lỗi | Nguyên nhân gốc (Code) | Trạng thái |
| :--- | :---: | :---: | :--- | :--- | :---: |
| [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45) | **Major** (`Medium`) | `TC-AUTH-014` | `POST /api/v1/auth/password-resets` trả `400 VALID_001` (`field=email`) khi email có khoảng trắng đầu/cuối (`" ha@demo.familyconnect.vn "`), vi phạm `BR-AUTH-01` (trong khi `POST /auth/login` trim đúng và trả `200`). | `backend/src/main/java/com/familyconnect/modules/auth/dto/AuthRequests.java:71-85` — record `PasswordReset` thiếu compact constructor `email = trim(email);` như `Register` (L43–46) và `Login` (L58–61), khiến `@Email` chặn trước khi `PasswordResetService.reset()` kịp chuẩn hóa. | `To Do` |
| [`TEST-46`](https://giahuy552345.atlassian.net/browse/TEST-46) | **Minor** (`Low`) | `TC-AUTH-014` | Trưởng họ (`phuc@demo`) gọi `POST /api/v1/users/{adminId}/password-reset-codes` cho `SYSTEM_ADMIN` nhận `404 NOT_FOUND_001` thay vì `403 PERM_001` như đặc tả `UC-AUTH-15` luồng `1a`. | `backend/src/main/java/com/familyconnect/modules/auth/service/PasswordResetService.java:77-83` — dòng 78 kiểm tra `!target.verified()` ném `NOT_FOUND_001` trước khi kiểm tra `SYSTEM_ADMIN` (mà theo `BR-AUTH-08`, `SYSTEM_ADMIN` không thuộc gia đình nào). | `To Do` |

*(Ghi chú quan sát UI nhỏ: trên `frontend/src/app/forgot-password/page.tsx`, khi nhận `429 RATE_001` có hiển thị Toast kèm số giây chờ qua `applyServerError`, nhưng chưa khóa nút submit theo `waitUntil` như `frontend/src/app/login/page.tsx:55-68` — ghi nhận để đội dev đồng bộ UX.)*

---

## 4. Kiểm tra 14 route giao diện Web Frontend (`http://localhost:3000`)

Tất cả **14/14** route thuộc Module 1 đều phản hồi `HTTP 200` không lỗi SSR/500:
`/login`, `/register`, `/forgot-password`, `/profile`, `/profile/account`, `/profile/password`, `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`, `/admin/nguoi-dung`, `/admin/nhat-ky`, `/admin/sao-luu`, `/admin/cau-hinh`.

---

## 5. Dọn dẹp & khôi phục môi trường sau kiểm thử
- Khôi phục `auth.access_token_minutes` về mặc định `15` và `membership.approval_mode` về `MANUAL`.
- Khôi phục mật khẩu `ha@demo.familyconnect.vn` về `Demo@2026` và hồ sơ `tu@demo.familyconnect.vn` về họ tên/SĐT gốc sau `TC-AUTH-016`.
- Mở khóa tài khoản kiểm thử `qa.m1.*@demo.vn` về `ACTIVE` sau `TC-AUTH-025`.

---

## 6. Bằng chứng đã đính kèm trên Jira
- Trên [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15):
  - `test15_all30_results.png` (ID `10062`) — Tổng hợp log chạy thật 30/30 Test Case (`29 Pass / 1 Fail`) & 14/14 Web route `HTTP 200`
  - `test15_bug_repro.png` (ID `10063`) — Bằng chứng tái hiện trực tiếp 2 Bug `TEST-45` và `TEST-46` (đã che token)
  - `test15_web_register.png` (ID `10064`) — Giao diện Web `/register` (`http://localhost:3000/register`)
  - `test15_web_forgot_password.png` (ID `10065`) — Giao diện Web `/forgot-password` (`http://localhost:3000/forgot-password`)
  - `test15_execution_log.txt` (ID `10066`) — Nhật ký thực thi văn bản đầy đủ
- Trên [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45) (`10058`, `10059`) & [`TEST-46`](https://giahuy552345.atlassian.net/browse/TEST-46) (`10060`, `10061`): `test15_bug_repro.png` và `test15_bug_repro.txt`.
