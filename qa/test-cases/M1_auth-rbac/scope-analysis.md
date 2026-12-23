# Scope Analysis — Module 1: Auth, Phân quyền (RBAC) & Quản trị (TV1)

- **Ticket:** `TEST-9` / `TEST-14` | **Sprint:** 1–2 | **Phụ trách:** TV1 — Gia Huy 1
- **Tài liệu đối chiếu:** `docs/01-srs/use-cases/auth.md`, `docs/01-srs/privacy.md`, `docs/04-api/openapi/auth.yaml`

---

## 1. Màn hình Web phụ trách (`http://localhost:3000`)
- **Tài khoản & Phiên:** `/login`, `/register`, `/forgot-password`, `/profile`
- **Xác minh gia đình & Phân quyền dòng họ:** `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`
- **Quản trị hệ thống (`SYSTEM_ADMIN`):** `/admin/nguoi-dung`, `/admin/kiem-duyet`, `/admin/nhat-ky`, `/admin/sao-luu`, `/admin/cau-hinh`

---

## 2. Danh sách 28 API Endpoints (`docs/04-api/openapi/auth.yaml`, prefix `/api/v1`)

| Nhóm | Method & Endpoint | Use Case | Quyền cho phép (`x-roles`) |
| :--- | :--- | :--- | :--- |
| **Auth** | `POST /users` | UC-AUTH-01 (Đăng ký) | Public (`GUEST`) |
| **Auth** | `POST /auth/login` | UC-AUTH-02 (Đăng nhập) | Public (`GUEST`) |
| **Auth** | `POST /auth/refresh` | UC-AUTH-03 (Xoay vòng Refresh Token) | Public (bằng refreshToken) |
| **Auth** | `DELETE /auth/sessions/current` | UC-AUTH-03 (Đăng xuất) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Auth** | `PUT /users/me/password` | UC-AUTH-04 (Đổi mật khẩu) | Đã đăng nhập |
| **Auth** | `POST /auth/password-resets` | UC-AUTH-15 (Đặt lại MK bằng mã 1 lần) | Public (`GUEST`) |
| **Auth** | `POST /users/{userId}/password-reset-codes` | UC-AUTH-15 (Cấp mã đặt lại MK) | Trưởng họ (`BRANCH_ADMIN`), `SYSTEM_ADMIN` |
| **Profile** | `GET /users/me`, `PATCH /users/me` | UC-AUTH-05 (Xem/sửa hồ sơ) | Đã đăng nhập (kể cả chưa duyệt) |
| **Membership** | `GET /users/me/membership` | UC-AUTH-06 (Trạng thái gia đình) | Đã đăng nhập |
| **Membership** | `POST /join-requests`, `GET /join-requests` | UC-AUTH-06, 07 | Chưa xác minh (`POST`); `BRANCH_ADMIN` / `SYSTEM_ADMIN` (`GET`) |
| **Membership** | `PATCH /join-requests/{id}`, `DELETE /join-requests/{id}` | UC-AUTH-06, 07 | `BRANCH_ADMIN`/`SYSTEM_ADMIN` (`PATCH`); người gửi (`DELETE`) |
| **FamilyRoles** | `GET /families/{familyId}/accounts`, `PUT /families/{familyId}/accounts/{userId}` | UC-AUTH-14 (Bổ nhiệm trưởng chi) | Trưởng họ (không gán chi), `SYSTEM_ADMIN` |
| **Admin Users** | `GET /admin/users`, `GET/PATCH /admin/users/{userId}` | UC-AUTH-08 (Quản lý người dùng) | `SYSTEM_ADMIN` |
| **Admin Roles** | `PUT /admin/users/{userId}/roles`, `PUT /admin/users/{userId}/membership` | UC-AUTH-08 (Đổi role/gán gia đình) | `SYSTEM_ADMIN` |
| **Moderation** | `GET /admin/content-reports`, `PATCH /admin/content-reports/{id}` | UC-AUTH-09 (Kiểm duyệt) | `SYSTEM_ADMIN` |
| **Audit** | `GET /admin/audit-logs` | UC-AUTH-10 (Nhật ký kiểm toán) | `SYSTEM_ADMIN` |
| **Backup** | `POST /admin/backups`, `GET /admin/backups`, `POST /admin/restores` | UC-AUTH-11 (Sao lưu & khôi phục) | `SYSTEM_ADMIN` |
| **Config** | `GET /admin/configs`, `PUT /admin/configs/{key}` | UC-AUTH-12 (Cấu hình hệ thống) | `SYSTEM_ADMIN` |

---

## 3. Quy tắc nghiệp vụ & Ma trận kiểm tra RBAC trọng tâm
1. **Thứ tự kiểm tra bảo mật mọi request:** Token hợp lệ (`401 AUTH_002`) → Tài khoản không bị khóa (`403 AUTH_003`) → Đã xác minh thành viên với API dữ liệu gia đình (`403 PERM_002`) → Đủ vai trò (`403 PERM_001`) → Đúng phạm vi gia đình/chi (`403 PERM_001`).
2. **Đăng ký (`UC-AUTH-01`):** Mật khẩu >= 8 ký tự, đủ 16 tuổi (`BR-AUTH-03`), email không trùng (`409 AUTH_004`).
3. **Đăng nhập (`UC-AUTH-02`):** Sai email hoặc sai mật khẩu trả cùng mã `401 AUTH_001`; vượt 5 lần/phút theo IP & email trả `429 RATE_001`.
4. **Refresh Token xoay vòng 1 lần (`UC-AUTH-03`):** Dùng lại refresh token cũ sau khi đã refresh phải bị từ chối (`401 AUTH_002`).
5. **Chống tự khóa Admin (`UC-AUTH-08`):** Không được tự khóa mình hoặc thu quyền `SYSTEM_ADMIN` cuối cùng (`409 ADM_001`).
6. **Tài khoản demo & `SYSTEM_ADMIN` dùng cho Smoke Test (`TEST-9`):**
   - `phuc@demo.familyconnect.vn` (`BRANCH_ADMIN` — Trưởng họ, pass `Demo@2026`)
   - `hung@demo.familyconnect.vn` (`BRANCH_ADMIN` — Trưởng chi 3, pass `Demo@2026`)
   - `ha@demo.familyconnect.vn` (`MEMBER` đã xác minh, pass `Demo@2026`)
   - `tu@demo.familyconnect.vn` (`MEMBER` trạng thái `PENDING`, pass `Demo@2026`)
   - `admin@demo.familyconnect.vn` (`SYSTEM_ADMIN`, pass theo `BOOTSTRAP_ADMIN_PASSWORD` trong `.env`)
