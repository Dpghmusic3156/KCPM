# Ma trận Phân quyền (RBAC Decision Table) & Thiết kế Black-box — Module 1 (`TEST-14`)

- **Ticket Jira:** [`TEST-14`](https://giahuy552345.atlassian.net/browse/TEST-14) | **Sprint:** 2 | **Phụ trách:** TV1 — Gia Huy 1
- **Bộ Test Case đầy đủ:** [`M1_auth-rbac_test-cases.csv`](M1_auth-rbac_test-cases.csv) (**30 Test Cases**: `TC-AUTH-001` → `TC-AUTH-030`, trạng thái khởi tạo `Not Run` — sẽ thực thi ở [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15))
- **Nguồn đối chiếu:** `docs/01-srs/use-cases/auth.md` (UC-AUTH-01 → 15, BR-AUTH-01 → 26), `docs/04-api/openapi/auth.yaml`, `docs/01-srs/privacy.md`

---

## 1. Ma trận Phân quyền RBAC (Decision Table — Thứ tự kiểm tra Mục 4.3 SRS)

Thứ tự lọc bảo mật của Backend trên mọi API không công khai:
`1. JWT hợp lệ (401 AUTH_002)` → `2. Status ACTIVE (403 AUTH_003)` → `3. Đã xác minh với API dữ liệu gia đình (403 PERM_002)` → `4. Vai trò hiệu lực khớp x-roles (403 PERM_001)` → `5. Đúng phạm vi gia đình / chi / chủ sở hữu (403 PERM_001)`.

| Nhóm API / Màn hình | `GUEST` (Chưa login) | `LOCKED` (Bị khóa) | `MEMBER` (PENDING — `tu`) | `MEMBER` (APPROVED — `ha`) | `BRANCH_ADMIN` (Trưởng chi — `hung`) | `BRANCH_ADMIN` (Trưởng họ — `phuc`) | `SYSTEM_ADMIN` (`admin`) | Test Case phủ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `POST /users`, `POST /auth/login` | `201`/`200` | `403 AUTH_003` *(login)* | `200` | `200` | `200` | `200` | `200` | `TC-AUTH-001..009` |
| `GET/PATCH /users/me`, `PUT /users/me/password`, `DELETE /auth/sessions/current` | `401 AUTH_002` | `403 AUTH_003` | `200` | `200` | `200` | `200` | `200` | `TC-AUTH-011..013, 016, 025` |
| `POST /join-requests` (Xin vào gia đình) | `401 AUTH_002` | `403 AUTH_003` | `409 AUTH_005` *(NONE→`201`)* | `409 AUTH_005` | `409 AUTH_005` | `409 AUTH_005` | `403 PERM_001` | `TC-AUTH-017, 030` |
| `DELETE /join-requests/{id}` (Hủy yêu cầu) | `401 AUTH_002` | `403 AUTH_003` | Chính chủ: `200` / Người khác: `403 PERM_001` | `409 AUTH_006` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` | `TC-AUTH-018` |
| `GET/PATCH /join-requests` (Duyệt thành viên) | `401 AUTH_002` | `403 AUTH_003` | `403 PERM_001` | `403 PERM_001` | Chi mình: `200` / Chi khác: `403 PERM_001` | Cả họ: `200` / Họ khác: `403` | Mọi họ: `200` | `TC-AUTH-019..021` |
| `GET/PUT /families/{id}/accounts` (Bổ nhiệm Trưởng chi) | `401 AUTH_002` | `403 AUTH_003` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` *(có gán chi)* | Cả họ: `200` *(tự thu→`409 ADM_001`)* | `200` | `TC-AUTH-022` |
| `POST /users/{id}/password-reset-codes` (Cấp mã reset) | `401 AUTH_002` | `403 AUTH_003` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` | Cấp cho TV cùng họ: `200` *(trừ mình/admin)* | Mọi TV trừ mình: `200` | `TC-AUTH-014, 015` |
| API dữ liệu gia đình (`/posts`, `/families/{id}/tree`, `/persons`) | `401 AUTH_002` | `403 AUTH_003` | `403 PERM_002` | Đúng họ: `200` / Khác họ: `403 PERM_001` | Đúng họ: `200` / Khác họ: `403 PERM_001` | Đúng họ: `200` / Khác họ: `403 PERM_001` | `200` | `TC-AUTH-019, 024` |
| Quản trị hệ thống (`/admin/users`, `/audit-logs`, `/backups`, `/configs`) | `401 AUTH_002` | `403 AUTH_003` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` | `200` / `201` | `TC-AUTH-023, 025..030` |

---

## 2. Phân tích Giá trị Biên & Phân vùng Tương đương (EP / BVA)

| Trường / Quy tắc | Phân vùng hợp lệ (Valid EP) | Phân vùng không hợp lệ (Invalid EP) | Giá trị biên kiểm thử (BVA) | Test Case |
| :--- | :--- | :--- | :--- | :--- |
| **Độ dài mật khẩu** (`BR-AUTH-02`) | `8 .. 72` ký tự | `< 8` hoặc `> 72` ký tự | `7` (Fail), `8` (Pass), `72` (Pass), `73` (Fail) | `TC-AUTH-001, 002, 003, 012` |
| **Tuổi đăng ký / cập nhật hồ sơ** (`BR-AUTH-03`) | `>= 16` tuổi | `< 16` tuổi | 15 tuổi 362 ngày (Fail), đúng tròn 16 tuổi (Pass) | `TC-AUTH-004, 016` |
| **Login Rate Limit** (`BR-AUTH-04`) | `1 .. 5` lần/phút (IP + email) | `>= 6` lần/phút | Lần 5 (`401 AUTH_001`), Lần 6 (`429 RATE_001`) | `TC-AUTH-008` |
| **Nhập sai mã đặt lại MK** (`BR-AUTH-24`) | `0 .. 4` lần sai (mã còn hạn) | `>= 5` lần sai (mã bị hủy) | Lần sai thứ 5 → lần 6 nhập đúng vẫn `400 VALID_001` | `TC-AUTH-015` |
| **Cấu hình `auth.access_token_minutes`** (`BR-AUTH-18`) | `5 .. 60` phút | `< 5` hoặc `> 60` phút | `4` (Fail), `5` (Pass), `60` (Pass), `61` (Fail) | `TC-AUTH-029` |
| **Phân trang `size`** (`conventions.md`) | `1 .. 100` | `> 100` | `101` (`400 VALID_001`) | `TC-AUTH-027` |

---

## 3. Bảng Truy vết Use Case → Test Case (Traceability Matrix)

| Use Case (`auth.md`) | Số lượng TC | Danh sách Test Case ID |
| :--- | :---: | :--- |
| `UC-AUTH-01` Đăng ký tài khoản | 5 | `TC-AUTH-001`, `002`, `003`, `004`, `005` |
| `UC-AUTH-02` Đăng nhập & Rate Limit | 4 | `TC-AUTH-006`, `007`, `008`, `009` |
| `UC-AUTH-03` Refresh Token xoay vòng & Đăng xuất | 2 | `TC-AUTH-010`, `011` |
| `UC-AUTH-04` Đổi mật khẩu | 2 | `TC-AUTH-012`, `013` |
| `UC-AUTH-15` Đặt lại mật khẩu bằng mã 1 lần | 2 | `TC-AUTH-014`, `015` |
| `UC-AUTH-05` Xem & cập nhật hồ sơ cá nhân | 1 | `TC-AUTH-016` |
| `UC-AUTH-06` Xin tham gia & Hủy yêu cầu | 2 | `TC-AUTH-017`, `018` |
| `UC-AUTH-07` Duyệt / Từ chối yêu cầu tham gia | 3 | `TC-AUTH-019`, `020`, `021` |
| `UC-AUTH-14` Bổ nhiệm / Thu quyền Trưởng chi | 1 | `TC-AUTH-022` |
| `UC-AUTH-13` Ma trận RBAC & Chống IDOR chéo gia đình | 2 | `TC-AUTH-023`, `024` |
| `UC-AUTH-08` Quản lý người dùng (Khóa/Mở/Vai trò) | 2 | `TC-AUTH-025`, `026` |
| `UC-AUTH-10` Nhật ký kiểm toán (Audit Log) | 1 | `TC-AUTH-027` |
| `UC-AUTH-11` Sao lưu & Khôi phục dữ liệu | 1 | `TC-AUTH-028` |
| `UC-AUTH-12` Cấu hình hệ thống (`configs`, `AUTO/MANUAL`) | 2 | `TC-AUTH-029`, `030` |
| **Tổng cộng** | **30** | **`TC-AUTH-001` → `TC-AUTH-030`** *(100% `Not Run`, chờ thực thi ở `TEST-15`)* |
