# Module 4 — Sự kiện giỗ chạp, RSVP & Điểm danh (`TV4`)

## 1. Tài liệu tham chiếu gốc
- Use cases: `docs/01-srs/use-cases/community-events.md`
- OpenAPI spec: `docs/04-api/openapi/community-events.yaml` (phần Events)

## 2. Màn hình Web cần test (`http://localhost:3000`)
- `/events` (Danh sách sự kiện, tạo/sửa sự kiện, RSVP, danh sách người tham dự, điểm danh, thư viện ảnh sự kiện)

## 3. Endpoints Backend API (`/api/v1`)
- Events: `POST/GET /events`, `GET/PATCH/DELETE /events/{id}`
- RSVP & Attendance: `PUT /events/{id}/rsvp`, `GET/POST /events/{id}/participants`, `PUT /events/{id}/participants/{participantId}/attendance`, `DELETE /participants/{id}`
- Event Media: `GET/POST /events/{id}/media`

> 💡 **Gợi ý phát hiện lỗi thật từ OpenAPI:** Trong `docs/04-api/openapi/community-events.yaml` tại đường dẫn `/participants/{id}` đang có từ khóa viết hoa `Post:` thay vì `post:` — hãy kiểm tra xem khi import vào Postman/Swagger validator có báo lỗi schema không để ghi nhận làm một điểm tìm thấy thật!

## 4. Trọng tâm thiết kế Test Case (20–25 cases)
- [ ] **Tạo & Sửa sự kiện (BVA/EP):** Tiêu đề rỗng/quá dài, thời gian kết thúc < thời gian bắt đầu, ngày sự kiện trong quá khứ, chuyển đổi lịch dương/âm (nếu có).
- [ ] **Luồng RSVP:** Thành viên chọn *Tham gia / Có thể / Không tham gia* → đổi lại trạng thái nhiều lần → kiểm tra số đếm người tham dự có bị cộng dồn sai không.
- [ ] **Điểm danh & Phân quyền:** `BRANCH_ADMIN` điểm danh được, `MEMBER` thường gọi `PUT /events/{id}/participants/{participantId}/attendance` có bị chặn (`403`) không?
- [ ] **Xóa sự kiện:** Xóa sự kiện đã có người RSVP và ảnh đính kèm → kiểm tra truy cập lại `/events/{id}` trả `404` và UI cập nhật đúng.
- [ ] **Thư viện ảnh sự kiện:** Upload ảnh hợp lệ & định dạng không hợp lệ.

> Copy `../TEMPLATE_test-cases.csv` thành `M4_events_test-cases.csv` trong thư mục này để viết bài.
