# Báo cáo thực thi kiểm thử Sprint 2 — Module 3 (Cộng đồng & Kiểm duyệt)

- **Ticket:** `TEST-19` (`[TV3] Thực thi Manual Test Web Module Cộng đồng & Log Bug`)
- **Phụ trách:** TV3 — Hiệp Nguyễn
- **Ngày chạy:** `2026-12-31`
- **Môi trường:** Docker Compose `kcpm` local (`familyconnect-db`, `familyconnect-backend` `:8080`, `familyconnect-frontend` `:3000` đều `healthy`), dữ liệu demo đã nạp (`phuc/hung/minh/ha/lan/khoa/tu/quy@demo.familyconnect.vn`).
- **Lưu ý môi trường:** Biến `BOOTSTRAP_ADMIN_EMAIL` / `BOOTSTRAP_ADMIN_PASSWORD` hiện **để trống** trong container `familyconnect-backend`, nên không có tài khoản `SYSTEM_ADMIN` để chạy các bước cần quyền quản trị hệ thống.

## 1. Tổng hợp kết quả (`M3_community_test-cases.csv`)

| Trạng thái | Số lượng | Chi tiết |
| :--- | :---: | :--- |
| **Pass** | **27** | `TC-COM-001`–`007`, `009`–`025`, `027`–`029` |
| **Blocked** | **3** | `TC-COM-008`, `TC-COM-026`, `TC-COM-030` (bước cần `SYSTEM_ADMIN`) |
| **Fail** | **0** | — |
| **Tổng** | **30** | Đã cập nhật đầy đủ `Actual Result`, `Status`, `Bug ID (Jira)` |

> Ghi chú phạm vi thực thi:
> - `TC-COM-005` chưa bấm thử nút Hủy trên popup xóa UI (đã xác minh API PATCH/DELETE/GET 404).
> - `TC-COM-006` bước 4 kiểm tra Audit Log `CONTENT_DELETED` chưa xác minh do thiếu `SYSTEM_ADMIN`.
> - `TC-COM-015` chưa test thao tác gỡ ảnh xem trước (`X`) trong modal đăng bài UI (đã xác minh IDOR 403 & xóa mềm API 200).
> - Các bài đăng và thông báo tạm `[QA TEST-19 ...]` đã được xóa mềm khỏi DB sau khi chụp bằng chứng. Riêng 1 tài khoản tạm dùng kiểm thử `DESCENDANTS` chưa gắn hồ sơ và Rate Limit 20 báo cáo/giờ (`tv3.nolink.1798706164@demo.familyconnect.vn`) và 2 báo cáo đã `DISMISSED` vẫn còn trong DB local.

## 2. Kết quả kiểm tra Web UI (`http://localhost:3000`)

- **`ha@demo.familyconnect.vn` (`MEMBER`, Chi 3):**
  - Mở `/community` (`HTTP 200`, không lỗi JS/alert).
  - Bài đăng `[QA TEST-19 XSS] <script>alert('xss')</script> <img src=x onerror=alert('xss')>` và bình luận `<script>alert('xss-cmt')</script>` được escape hiển thị nguyên văn, `img[onerror]` = `0`, không bật hộp thoại `alert`.
  - Thấy đủ bài `FAMILY`, `BRANCH` Chi 3 và `DESCENDANTS` của chính mình; không có nút tạo/ghim/sửa/xóa thông báo; truy cập `/admin/kiem-duyet` bị chặn (`"Trang này chỉ dành cho quản trị hệ thống."`).
- **`minh@demo.familyconnect.vn` (`MEMBER`, Chi 1):**
  - Mở `/community`: thấy bài `FAMILY`, **không thấy** bài `BRANCH` Chi 3 của `hung@demo` và **không thấy** bài `DESCENDANTS` của `ha@demo`.
- **`hung@demo.familyconnect.vn` (`BRANCH_ADMIN`, Chi 3):**
  - Menu có mục `Kiểm duyệt` → `/kiem-duyet` tải bình thường (2 dropdown lọc `Trạng thái báo cáo`, `Loại nội dung`, hiển thị đúng 2 báo cáo `Đã bỏ qua` thuộc Chi 3).
  - Truy cập `/admin/kiem-duyet` bị chặn (`"Trang này chỉ dành cho quản trị hệ thống."`).
- **`tu@demo.familyconnect.vn` (`PENDING`):**
  - Sau khi đăng nhập được chuyển hướng tới `/pending-approval`.
  - Khi gõ thẳng `/community`: trang giữ nguyên URL `/community`, hiển thị `"Bạn cần được xác minh thành viên trước khi xem bảng tin."` (không lộ dữ liệu), nhưng vẫn gửi thừa `GET /api/v1/persons/me` trả `HTTP 404` (`NOT_FOUND_001`).

## 3. Bug đã log trên Jira

| Jira Key | Mức độ | Tóm tắt | Test Case |
| :--- | :--- | :--- | :--- |
| **`TEST-43`** | Minor (Low) | `[TV3][M3] Trang /community gọi thừa GET /api/v1/persons/me (404) khi user PENDING chưa xác minh` (`frontend/src/app/community/page.tsx:213` thiếu `enabled: ready`) | `TC-COM-009` |

## 4. Ảnh bằng chứng (cần TV3 đính kèm trực tiếp lên Jira)

- `test19_xss_escaped.png` — `ha@demo` trên `/community` xác minh XSS ở bài đăng & bình luận được escape an toàn.
- `test19_kiem_duyet_hung.png` — `hung@demo` trên `/kiem-duyet`.
- `test19_pending_tu_community.png` — `tu@demo` mở thẳng `/community` (bằng chứng cho `TEST-43`).

## 5. Bước cần hoàn tất để gỡ `Blocked`

- Cấu hình `BOOTSTRAP_ADMIN_EMAIL` và `BOOTSTRAP_ADMIN_PASSWORD` trong `.env` (khởi động lại backend) để chạy bổ sung phần `SYSTEM_ADMIN` của `TC-COM-008`, `TC-COM-026`, `TC-COM-030` và kiểm tra Audit Log của `TC-COM-006`.
