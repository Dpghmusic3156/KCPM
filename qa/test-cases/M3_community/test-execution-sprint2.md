# Báo cáo thực thi kiểm thử Sprint 2 — Module 3 (Cộng đồng & Kiểm duyệt)

- **Ticket:** `TEST-19` (`[TV3] Thực thi Manual Test Web Module Cộng đồng & Log Bug`)
- **Phụ trách:** TV3 — Hiệp Nguyễn
- **Ngày chạy:** `2026-12-31`
- **Môi trường:** Docker Compose `kcpm` local (`familyconnect-db`, `familyconnect-backend` `:8080`, `familyconnect-frontend` `:3000` đều `healthy`).
- **Tài khoản kiểm thử:** Đủ 8 tài khoản demo (`phuc`, `hung`, `minh`, `ha`, `lan`, `khoa`, `tu`, `quy` `@demo.familyconnect.vn`) + `SYSTEM_ADMIN` (`BOOTSTRAP_ADMIN_EMAIL` khởi tạo qua `BootstrapAdminInitializer` trong `.env` local — không commit `.env`).

## 1. Tổng hợp kết quả (`M3_community_test-cases.csv`)

| Trạng thái | Số lượng | Chi tiết |
| :--- | :---: | :--- |
| **Pass** | **30** | `TC-COM-001` → `TC-COM-030` |
| **Blocked** | **0** | Đã gỡ toàn bộ 3 case Blocked (`TC-COM-008`, `TC-COM-026`, `TC-COM-030`) và xác minh Audit Log của `TC-COM-006` |
| **Fail** | **0** | — |
| **Tổng** | **30** | Đã cập nhật đầy đủ `Actual Result`, `Status`, `Bug ID (Jira)` |

> Ghi chú phạm vi thực thi:
> - `TC-COM-005` chưa bấm thử nút Hủy trên popup xóa UI (đã xác minh API PATCH/DELETE/GET 404).
> - `TC-COM-015` chưa test thao tác gỡ ảnh xem trước (`X`) trong modal đăng bài UI (đã xác minh IDOR 403 & xóa mềm API 200).
> - Toàn bộ bài đăng và thông báo tạm (`[QA TEST-19 ...]`) đã được xóa mềm sau khi xác minh. Còn lại 1 tài khoản tạm (`tv3.nolink.1798706164@demo.familyconnect.vn`) và các báo cáo test đã ở trạng thái `DISMISSED` trong DB local.

## 2. Kết quả chạy bù `SYSTEM_ADMIN` & Audit Log

- **`TC-COM-006` (Audit Log `CONTENT_DELETED`):** `GET /api/v1/admin/audit-logs?action=CONTENT_DELETED&page=0&size=100` trả `HTTP 200` (`total=40`). Có đủ bản ghi do `hung@demo` (`BRANCH_ADMIN`) xóa bài Chi 3 của `lan@demo` (`POST`, `targetId=aacdb39b-e653-46a9-b43c-9b73f4c62a85`, `detail={"byOwner": false}`) và xóa bình luận của `khoa@demo` (`COMMENT`, `targetId=ecf1c41b-4bf6-44d4-abd3-ea10f0e381ff`, `detail={"byOwner": false}`).
- **`TC-COM-008` (`DESCENDANTS` + `SYSTEM_ADMIN`):** `ha@demo` tạo `201`; `minh@demo` và `hung@demo` bị chặn `403 PERM_001`; `SYSTEM_ADMIN` gọi `GET /posts/{id}` (có và không có `familyId`) đều trả `HTTP 200` (`audience=DESCENDANTS`); tài khoản `APPROVED` chưa gắn hồ sơ bị chặn `400 VALID_001`.
- **`TC-COM-026` (`POST /content-reports`):** `lan@demo` lý do rỗng `400 VALID_001`, hợp lệ `201 PENDING`, trùng `409 CONFLICT_001`; `SYSTEM_ADMIN` gọi `POST /content-reports` bị chặn `403 PERM_001`.
- **`TC-COM-030` (`/admin/content-reports` + `409 ADM_002`):** `ha@demo` & `phuc@demo` gọi `/admin/content-reports` trả `403 PERM_001`; `SYSTEM_ADMIN` gọi `/content-reports` (scoped) trả `403 PERM_001`; `SYSTEM_ADMIN` ẩn bài (`HIDE_CONTENT`) → `200 HIDDEN` (bài biến mất khỏi bảng tin); `phuc@demo` và `hung@demo` thử `RESTORE_CONTENT` đều bị chặn `409 ADM_002` (`"Nội dung do quản trị hệ thống ẩn, chỉ quản trị hệ thống khôi phục được"`); `SYSTEM_ADMIN` khôi phục → `200 DISMISSED` (bài hiện lại). Audit Log ghi đủ `CONTENT_HIDDEN` và `CONTENT_RESTORED`.

## 3. Kết quả kiểm tra Web UI (`http://localhost:3000`)

- **`ha@demo.familyconnect.vn` (`MEMBER`, Chi 3):** Mở `/community` (`HTTP 200`, không lỗi JS/alert). Bài đăng `[QA TEST-19 XSS] <script>alert('xss')</script> <img src=x onerror=alert('xss')>` và bình luận `<script>alert('xss-cmt')</script>` được escape nguyên văn (`img[onerror] = 0`). Không có nút quản lý thông báo; `/admin/kiem-duyet` bị chặn.
- **`minh@demo.familyconnect.vn` (`MEMBER`, Chi 1):** Thấy bài `FAMILY`, **không thấy** bài `BRANCH` Chi 3 và `DESCENDANTS` của `ha@demo`.
- **`hung@demo.familyconnect.vn` (`BRANCH_ADMIN`, Chi 3):** `/kiem-duyet` tải sạch, lọc đúng báo cáo Chi 3; `/admin/kiem-duyet` bị chặn.
- **`tu@demo.familyconnect.vn` (`PENDING`):** Login redirect `/pending-approval`. Gõ thẳng `/community`: giữ URL `/community`, hiện `"Bạn cần được xác minh thành viên trước khi xem bảng tin."` (không lộ dữ liệu) nhưng gọi thừa `GET /api/v1/persons/me` → `404 NOT_FOUND_001` (**Bug `TEST-43`**).

## 4. Bug đã log trên Jira

| Jira Key | Mức độ | Tóm tắt | Test Case |
| :--- | :--- | :--- | :--- |
| **`TEST-43`** | Minor (Low) | `[TV3][M3] Trang /community gọi thừa GET /api/v1/persons/me (404) khi user PENDING chưa xác minh` (`frontend/src/app/community/page.tsx:213` thiếu `enabled: ready`) | `TC-COM-009` |

## 5. Bằng chứng đã đính kèm lên Jira

- **`TEST-19`:**
  - `test19_xss_escaped.png` (ID `10050`)
  - `test19_kiem_duyet_hung.png` (ID `10051`)
  - `test19_pending_tu_community.png` (ID `10052`)
  - `test19_system_admin_evidence.txt` (ID `10054` — log chạy thật `SYSTEM_ADMIN` & Audit Log cho `TC-COM-006`, `008`, `026`, `030`)
- **`TEST-43`:**
  - `test19_pending_tu_community.png` (ID `10053`)
