# Module 3 — Cộng đồng, Bình luận & Kiểm duyệt (`TV3`)

## 1. Tài liệu tham chiếu gốc
- Use cases: `docs/01-srs/use-cases/community-events.md`
- OpenAPI spec: `docs/04-api/openapi/community-events.yaml` (phần Community)

## 2. Màn hình Web cần test (`http://localhost:3000`)
- `/community` (Bảng tin, bài đăng, ảnh, bình luận, trả lời, cảm xúc, thông báo ghim)
- `/kiem-duyet` & `/admin/kiem-duyet` (Báo cáo vi phạm & duyệt xử lý)

## 3. Endpoints Backend API (`/api/v1`)
- Posts & Media: `POST/GET /posts`, `GET/PATCH/DELETE /posts/{id}`, `GET/POST /posts/{id}/media`, `POST /media`, `GET /media/{id}/content`, `DELETE /media/{id}`
- Comments & Reactions: `GET/POST /posts/{id}/comments`, `PATCH/DELETE /comments/{id}`, `POST/DELETE /posts/{id}/reactions`
- Announcements & Notifications: `POST/GET /announcements`, `GET/PATCH/DELETE /announcements/{id}`, `GET /notifications`, `PATCH /notifications/{id}`
- Moderation: `POST/GET /content-reports`, `PATCH /content-reports/{id}`, `GET /admin/content-reports`, `PATCH /admin/content-reports/{id}`

## 4. Trọng tâm thiết kế Test Case (20–25 cases)
- [ ] **Phạm vi hiển thị bài đăng (Visibility — cực hay để bắt bug!):** Đăng bài chọn *"Chi của tôi"* hoặc *"Con cháu của tôi"* → đăng nhập bằng thành viên Chi khác kiểm tra xem có bị lộ bài qua UI hoặc qua `GET /api/v1/posts/{id}` không.
- [ ] **Upload ảnh (`/media`):** Ảnh đúng định dạng (JPG/PNG), sai định dạng (`.exe`, `.txt`), file rỗng hoặc dung lượng quá lớn.
- [ ] **CRUD & Quyền sở hữu:** Thành viên A có sửa/xóa được bài viết hoặc bình luận của thành viên B qua API `PATCH/DELETE` không (phải trả `403`).
- [ ] **Thông báo ghim & Kiểm duyệt:** Tạo báo cáo vi phạm → Admin xử lý ẩn/xóa bài → kiểm tra bài có biến mất với `MEMBER` không.
- [ ] **XSS cơ bản:** Thử nhập `<script>alert(1)</script>` vào nội dung bài đăng/bình luận xem FE có escape an toàn không.

> Copy `../TEMPLATE_test-cases.csv` thành `M3_community_test-cases.csv` trong thư mục này để viết bài.
