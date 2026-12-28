# Scope Analysis — Module 3: Cộng đồng, Bình luận & Kiểm duyệt (TV3)

- **Ticket:** `TEST-11`
- **Sprint:** 1
- **Phụ trách:** TV3 — Hiệp Nguyễn
- **Epic:** `TEST-4` — Module 3: Cộng đồng & Kiểm duyệt
- **Tài liệu đối chiếu:** `docs/01-srs/use-cases/community-events.md`, `docs/04-api/openapi/community-events.yaml`, `docs/04-api/openapi/auth.yaml`, `qa/agent-guides/TV3.md`, `qa/test-cases/M3_community/README.md`
- **Phạm vi file:** checklist phạm vi kiểm thử Sprint 1 cho TEST-11. File ghi trạng thái môi trường đã xác minh; chưa thực thi test case, vì vậy không ghi Pass/Fail cho test case.

## 1. Trạng thái môi trường local

- Docker Compose: database, backend và frontend đang chạy; database/backend/frontend đều báo `healthy/running`.
- Seed demo: script `docker\seed-demo.ps1` đã chạy thành công; script báo dữ liệu demo/hồ sơ/bài đăng tương tác đã có và bỏ qua phần bổ sung đã tồn tại.
- Probe: `http://localhost:3000/community` trả HTTP 200; `http://localhost:8080/actuator/health` trả HTTP 200.
- Chưa thực hiện đăng nhập thủ công hoặc chụp/đính kèm ảnh bằng chứng Jira trong phiên này. Không bịa ảnh hoặc kết quả Jira.

## 2. Màn hình Web trong phạm vi

| Route | Mục đích kiểm thử |
|---|---|
| `/community` | Bảng tin, bài đăng, upload media, bình luận/trả lời, reaction, thông báo |
| `/kiem-duyet` | Phạm vi kiểm duyệt dành cho vai trò có quyền |
| `/admin/kiem-duyet` | Kiểm duyệt báo cáo vi phạm và xử lý theo quyền hệ thống |

Các route tương ứng có file triển khai trong `frontend/src/app/community/page.tsx`, `frontend/src/app/kiem-duyet/page.tsx`, và route động `frontend/src/app/admin/[section]/page.tsx`.

## 3. Community API trong phạm vi

Nguồn chính: `community-events.yaml`; phần báo cáo quản trị hệ thống tham chiếu `auth.yaml`.

| Nhóm | Endpoint | Phương thức |
|---|---|---|
| Posts | `/posts`, `/posts/{id}` | POST, GET, PATCH, DELETE |
| Comments | `/posts/{id}/comments`, `/comments/{id}` | GET, POST, PATCH, DELETE |
| Reactions | `/posts/{id}/reactions` | POST, DELETE |
| Media | `/posts/{id}/media`, `/media`, `/media/{id}/content`, `/media/{id}` | GET, POST, DELETE |
| Announcements | `/announcements`, `/announcements/{id}` | GET, POST, PATCH, DELETE |
| Notifications | `/notifications`, `/notifications/{id}` | GET, PATCH, DELETE |
| Reports | `/content-reports`, `/content-reports/{id}` | GET, POST, PATCH |
| Admin reports | `/admin/content-reports`, `/admin/content-reports/{id}` | GET, PATCH |

Mọi API yêu cầu Bearer JWT theo tài liệu và dùng envelope `{ success, data, error }`. Các API list dùng phân trang `page`, `size`, `sort` theo quy ước.

## 4. Use case Community cần đưa vào checklist

- `UC-COM-01`: tạo, sửa, xóa bài đăng.
- `UC-COM-02`: xem, tạo, sửa, xóa bình luận.
- `UC-COM-03`: tạo/cập nhật/xóa reaction; một reaction đang hoạt động cho mỗi thành viên trên một bài.
- `UC-COM-04`: chia sẻ tin tức gia đình.
- `UC-COM-05`: upload/chia sẻ ảnh.
- `UC-COM-06`: tạo và quản lý thông báo.
- Content report và moderation: gửi báo cáo, xem báo cáo theo phạm vi, xử lý/khôi phục theo quyền.

Events thuộc tài liệu `community-events.yaml` nhưng không thuộc module task TEST-11 của TV3? Brief TEST-11 yêu cầu scope Community; checklist TEST-11 không mở rộng sang thiết kế test case Module 4. Các endpoint Events chỉ ghi nhận là tài liệu đồng file và không đưa vào phạm vi bắt buộc của TEST-11.

## 5. Ma trận RBAC và rủi ro trọng tâm

| Chức năng | Kỳ vọng tài liệu; chưa thực thi |
|---|---|
| Tạo bài thường | MEMBER đã xác minh và các vai trò được phép; MEMBER chưa xác minh thường nhận `403 PERM_002`. |
| Tin tức (`type=NEWS`) | Chỉ `BRANCH_ADMIN` trở lên; MEMBER không được đổi `type` khi PATCH. |
| Sửa bài/bình luận | Chủ sở hữu hoặc vai trò quản lý trong phạm vi được quy định; người không đủ quyền không được sửa. |
| Xem/phản hồi theo scope | Dữ liệu bị giới hạn theo family/branch; thành viên chi khác hoặc family khác không được truy cập. |
| Announcement | Vai trò trưởng chi trở lên theo tài liệu. |
| Kiểm duyệt báo cáo | Trưởng chi xử lý trong phạm vi chi/chi con; SYSTEM_ADMIN dùng `/admin/content-reports`; MEMBER không được gọi admin report API. |
| Không đăng nhập/token sai/hết hạn | Mặc định kiểm tra thứ tự 401/403 theo quy ước chung, không coi là kết quả đã đo. |

`BRANCH_ADMIN` và `SYSTEM_ADMIN` cần đối chiếu lại quy tắc cụ thể trong SRS/OpenAPI vì quyền ở từng use case có thể khác nhau.

## 6. Trọng tâm test scope

- **Visibility:** tạo bài chỉ cho “Chi của tôi” hoặc “Con cháu của tôi”, sau đó dùng tài khoản chi khác kiểm tra UI và `GET /api/v1/posts/{id}` chống rò dữ liệu.
- **Ownership/IDOR:** MEMBER A gọi PATCH/DELETE bài/bình luận của MEMBER B; tài liệu kỳ vọng từ chối `403`.
- **Media:** JPG/PNG hợp lệ; `.txt`, `.exe`, file rỗng hoặc vượt 5 MB; mã lỗi theo tài liệu `FILE_001`/`FILE_002`.
- **XSS:** nhập `<script>alert('xss')</script>` vào bài/bình luận; giao diện không được thực thi script.
- **Moderation:** gửi báo cáo; trưởng chi hoặc hệ thống xử lý ẩn/xóa; kiểm tra nội dung biến mất/khôi phục theo quyết định và quyền.
- **Family/branch scope:** không tin `family_id` do client gửi; không truy cập dữ liệu family/branch ngoài phạm vi.

## 7. Phân loại lỗi/kỳ vọng kiểm tra

- Không đăng nhập/token không hợp lệ: `401 AUTH_002`.
- Chưa xác minh: `403 PERM_002`.
- Sai vai trò/scope: `403 PERM_001`.
- Dữ liệu không hợp lệ: `400 VALID_001`.
- Không tồn tại hoặc ngoài scope: `404 NOT_FOUND_001` theo tài liệu endpoint.
- Conflit xử lý trạng thái báo cáo: kiểm tra mã tương ứng tài liệu (ví dụ `ADM_002` cho một số trạng thái).

Các HTTP status/mã lỗi trên là kỳ vọng tài liệu, chưa phải kết quả kiểm thử thực tế.

## 8. Đầu ra TEST-11 cần hoàn thiện

- [x] Docker local đã dựng và trạng thái container đã xác minh.
- [x] Seed demo đã chạy.
- [x] SRS/OpenAPI Community & Moderation đã phân tích ở mức scope.
- [x] Checklist phạm vi lưu tại `qa/test-cases/M3_community/scope-analysis.md`.
- [ ] Chụp ảnh bằng chứng chạy app và seed; người thực hiện đính kèm lên Jira TEST-11 bằng tài khoản cá nhân.
- [ ] Mở thẻ TEST-11, comment tiến độ/bằng chứng và cập nhật trạng thái theo quy trình Jira.
- [ ] Tạo nhánh `qa/TEST-11-mo-ta-ngan`, commit theo `TEST-11: ...`, PR merge vào `main` theo Definition of Done.

Không có ảnh bằng chứng được tạo hoặc đính kèm trong workspace vì yêu cầu này cần thao tác UI/Jira và xác nhận tài khoản người dùng.
