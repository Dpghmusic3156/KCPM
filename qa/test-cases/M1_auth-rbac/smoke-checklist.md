# Smoke Test Report — Module 1: Auth, RBAC & Admin (TEST-9)

- **Ticket Jira:** [TEST-9](https://giahuy552345.atlassian.net/browse/TEST-9)
- **Người thực hiện:** TV1 — Gia Huy 1
- **Thời gian chạy:** 2026-12-23 18:15:53 +07:00
- **Môi trường:** Web `http://localhost:3000` | API `http://localhost:8080/api/v1`
- **Tổng kết:** **15/15 PASS** (0 FAIL)

## Kết quả chi tiết

| ID | Hạng mục kiểm tra | Kết quả mong đợi | Kết quả thực tế | Trạng thái |
| :--- | :--- | :--- | :--- | :---: |
| SMK-01 | Backend Actuator Health (/actuator/health) | HTTP 200 & status=UP | HTTP 200, status=UP | **PASS** |
| SMK-02 | Swagger UI (/swagger-ui/index.html) | HTTP 200 | HTTP 200 | **PASS** |
| SMK-03 | Web Frontend trang /login | HTTP 200 | HTTP 200 | **PASS** |
| SMK-04 | Login Trưởng họ (BRANCH_ADMIN) (phuc@demo.familyconnect.vn) | HTTP 200, membership=APPROVED/BRANCH_ADMIN | HTTP 200, membership=APPROVED/BRANCH_ADMIN, roles=[MEMBER] | **PASS** |
| SMK-05 | Login Trưởng chi 3 (BRANCH_ADMIN) (hung@demo.familyconnect.vn) | HTTP 200, membership=APPROVED/BRANCH_ADMIN | HTTP 200, membership=APPROVED/BRANCH_ADMIN, roles=[MEMBER] | **PASS** |
| SMK-06 | Login Thành viên đã xác minh (MEMBER) (ha@demo.familyconnect.vn) | HTTP 200, membership=APPROVED/MEMBER | HTTP 200, membership=APPROVED/MEMBER, roles=[MEMBER] | **PASS** |
| SMK-07 | Login Thành viên chờ duyệt (PENDING) (tu@demo.familyconnect.vn) | HTTP 200, membership=PENDING/MEMBER | HTTP 200, membership=PENDING/MEMBER, roles=[MEMBER] | **PASS** |
| SMK-08 | Login Quản trị hệ thống (SYSTEM_ADMIN) (admin@demo.familyconnect.vn) | HTTP 200, roles contains SYSTEM_ADMIN | HTTP 200, roles=[MEMBER,SYSTEM_ADMIN] | **PASS** |
| SMK-09 | Đăng nhập sai mật khẩu (Negative) | HTTP 401 & code=AUTH_001 | HTTP 401, code=AUTH_001 | **PASS** |
| SMK-10 | Gọi GET /users/me không kèm token | HTTP 401 | HTTP 401, code= | **PASS** |
| SMK-11 | RBAC: SYSTEM_ADMIN gọi GET /admin/users | HTTP 200 & success=true | HTTP 200, success=True | **PASS** |
| SMK-12 | RBAC: MEMBER (ha) gọi GET /admin/users | HTTP 403 & code=PERM_001 | HTTP 403, code=PERM_001 | **PASS** |
| SMK-13 | RBAC: BRANCH_ADMIN (phuc) gọi GET /admin/users | HTTP 403 & code=PERM_001 | HTTP 403, code=PERM_001 | **PASS** |
| SMK-14 | RBAC: Pending user (tu) gọi GET /posts | HTTP 403 & code=PERM_002 | HTTP 403, code=PERM_002 | **PASS** |
| SMK-15 | RBAC: Pending user (tu) gọi GET /families (không lộ dữ liệu) | HTTP 200 & data=[] (0 families) | HTTP 200, data.Count=0 | **PASS** |
