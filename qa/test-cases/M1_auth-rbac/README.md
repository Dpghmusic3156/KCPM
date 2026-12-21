# Module 1 — Auth, Phân quyền (RBAC) & Quản trị (`TV1`)

## 1. Tài liệu tham chiếu gốc
- Use cases: `docs/01-srs/use-cases/auth.md`
- Quyền riêng tư: `docs/01-srs/privacy.md`
- OpenAPI spec: `docs/04-api/openapi/auth.yaml`

## 2. Màn hình Web cần test (`http://localhost:3000`)
- `/login`, `/register`, `/forgot-password`, `/profile`
- `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`
- `/admin/nguoi-dung`, `/admin/nhat-ky`, `/admin/sao-luu`, `/admin/cau-hinh`

## 3. Endpoints Backend API (`/api/v1`)
- Auth & Session: `POST /users`, `POST /auth/login`, `POST /auth/refresh`, `DELETE /auth/sessions/current`, `PUT /users/me/password`, `POST /auth/password-resets`, `POST /users/{userId}/password-reset-codes`
- Profile & Join Family: `GET/PATCH /users/me`, `GET /users/me/membership`, `POST/GET /join-requests`, `PATCH/DELETE /join-requests/{id}`, `GET /families/{familyId}/accounts`, `PUT /families/{familyId}/accounts/{userId}`
- System Admin: `GET /admin/users`, `GET/PATCH /admin/users/{userId}`, `PUT /admin/users/{userId}/roles`, `PUT /admin/users/{userId}/membership`, `GET /admin/audit-logs`, `POST/GET /admin/backups`, `POST /admin/restores`, `GET /admin/configs`, `PUT /admin/configs/{key}`

## 4. Trọng tâm thiết kế Test Case (25–30 cases)
- [ ] **Đăng ký & Validation (EP/BVA):** Email trùng, mật khẩu yếu/ngắn, bỏ trống trường bắt buộc.
- [ ] **JWT & Refresh Token dùng 1 lần:** Thử dùng lại refresh token cũ sau khi đã refresh (phải bị từ chối), token hết hạn/giả mạo (401).
- [ ] **Luồng Xin vào gia đình:** Tài khoản `tu@demo.familyconnect.vn` chưa duyệt có xem được cây gia phả/bài đăng không? Trưởng chi duyệt xong có đổi quyền sang `MEMBER` không?
- [ ] **Ma trận RBAC 4 vai trò (`GUEST`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`):** Thử dùng token `MEMBER` và `BRANCH_ADMIN` gọi các API `/admin/*` (bắt buộc trả `403`).

> Copy `../TEMPLATE_test-cases.csv` thành `M1_auth-rbac_test-cases.csv` trong thư mục này để viết bài.
