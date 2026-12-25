# Scope Analysis — Module 4: Sự kiện giỗ chạp, RSVP & Điểm danh (TV4)

- **Ticket:** `TEST-12` | **Sprint:** 1 | **Phụ trách:** TV4 — Hoàng Nguyễn Vũ
- **Tài liệu đối chiếu:** `docs/01-srs/use-cases/community-events.md` (UC-EVT-01 → 05, BR-EVT-01 → 06), `docs/04-api/openapi/community-events.yaml` (phần Events)

---

## 1. Màn hình Web phụ trách (`http://localhost:3000`)

`/events` gồm các phần:
- Form tạo, sửa sự kiện và nút hủy sự kiện
- Danh sách (tab Sắp tới / Đã qua) và Lịch tháng
- Nút RSVP: Tham dự / Không tham dự / Có thể, kèm số đếm
- Danh sách người tham dự: lọc, thêm, gỡ, điểm danh
- Ảnh sự kiện

---

## 2. Danh sách 12 API Endpoints (prefix `/api/v1`)

| Nhóm | Method & Endpoint | Use Case | Ai được gọi | Mã lỗi trong spec |
| :--- | :--- | :--- | :--- | :--- |
| **Sự kiện** | `POST /events` | UC-EVT-01 | Thành viên đã xác minh trở lên | 400, 401, 403, 404 |
| **Sự kiện** | `GET /events` | UC-EVT-01 | Thành viên đã xác minh trở lên | 400, 401, 403, 404 |
| **Sự kiện** | `GET /events/{id}` | UC-EVT-01 | Người có quyền xem sự kiện | 400, 401, 403, 404 |
| **Sự kiện** | `PATCH /events/{id}` | UC-EVT-01 | Người tạo, `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN` | 400, 401, 403, 404 |
| **Sự kiện** | `DELETE /events/{id}` | UC-EVT-01 | Người tạo, `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN` | 400, 401, 403, 404 |
| **RSVP** | `PUT /events/{id}/rsvp` | UC-EVT-02 | Người có quyền xem sự kiện | 400, 401, 403, 404, 409 |
| **Người tham dự** | `GET /events/{id}/participants` | UC-EVT-03 | Người có quyền xem sự kiện | 400, 401, 403, 404 |
| **Người tham dự** | `POST /events/{id}/participants` | UC-EVT-03 | Người tạo, `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN` | 400, 401, 403, 404, 409 |
| **Người tham dự** | `DELETE /participants/{id}` | UC-EVT-03 | Người tạo, `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN` | 400, 401, 403, 404 |
| **Điểm danh** | `PUT /events/{id}/participants/{participantId}/attendance` | UC-EVT-03 | `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN` | 400, 401, 403, 404 |
| **Ảnh** | `GET /events/{id}/media` | UC-EVT-04 | Người có quyền xem sự kiện | 400, 401, 403, 404 |
| **Ảnh** | `POST /events/{id}/media` | UC-EVT-04 | Người có quyền xem sự kiện | 400, 401, 403, 404, 413, 415 |

---

## 3. Quy tắc nghiệp vụ trọng tâm

1. **Dữ liệu sự kiện (BR-COM-06):** tên 1–255 ký tự, địa điểm tối đa 255, mô tả tối đa 5000. Vượt giới hạn trả `400 VALID_001`. Thời gian kết thúc không bắt buộc; nếu có thì phải sau thời gian bắt đầu (điều kiện này lấy từ mã nguồn, SRS chưa ghi rõ).
2. **Quyền sửa/hủy (BR-EVT-01):** người tạo, `BRANCH_ADMIN` trong phạm vi, `SYSTEM_ADMIN`. Người khác nhận `403 PERM_001`.
3. **Phạm vi xem (BR-COM-02, BR-COM-03):** sự kiện toàn họ thì cả họ thấy; sự kiện của một chi thì chi đó và các chi con thấy. Không được xem dữ liệu của gia đình khác.
4. **RSVP (BR-EVT-02):** chỉ nhận `GOING`, `NOT_GOING`, `MAYBE`; mỗi người một RSVP cho một sự kiện. Sự kiện đã bắt đầu trả `409 EVT_001`; đã xóa hoặc không tồn tại trả `404 NOT_FOUND_001`.
5. **Người tham dự (BR-EVT-03):** thêm trùng trả `409 CONFLICT_001`; người khác gia đình trả `404 NOT_FOUND_001`; người được thêm mặc định là "Có thể".
6. **Điểm danh (BR-EVT-03):** chỉ `BRANCH_ADMIN` trong phạm vi và `SYSTEM_ADMIN`; `MEMBER` nhận `403 PERM_001`. Điểm danh được cho cả người không chọn "Tham dự".
7. **Ảnh (BR-EVT-04, BR-COM-08):** chỉ `jpg`, `png`, `webp`, tối đa 5 MB. Sai định dạng trả `415 FILE_002`, quá dung lượng trả `413 FILE_001`.
8. **Nhắc lịch (BR-EVT-05):** gửi thông báo trong ứng dụng trước 24 giờ và 1 giờ, chỉ cho người chọn "Tham dự" hoặc "Có thể", mỗi mốc một lần.

---

## 4. Phạm vi kiểm thử

### 4.1. Sẽ test (In-Scope)

| # | Chức năng | Nội dung kiểm tra | Kỹ thuật |
| :---: | :--- | :--- | :--- |
| 1 | Tạo/sửa sự kiện | Tên rỗng, 1, 255, 256 ký tự; mô tả 5000, 5001 ký tự | BVA |
| 2 | Tạo/sửa sự kiện | Kết thúc trước, bằng, sau thời gian bắt đầu; bỏ trống thời gian kết thúc | BVA |
| 3 | Tạo sự kiện | Thời gian bắt đầu trong quá khứ | Error Guessing |
| 4 | Sửa/hủy sự kiện | Người tạo, trưởng họ, trưởng chi, thành viên khác | Decision Table |
| 5 | Hủy sự kiện | Sự kiện đã có RSVP và ảnh; mở lại phải trả 404 | Error Guessing |
| 6 | Xem sự kiện | Sự kiện toàn họ, của chi mình, của chi khác, của gia đình khác | EP |
| 7 | RSVP | Đổi qua lại 3 lựa chọn nhiều lần, số đếm không cộng dồn hoặc âm | EP |
| 8 | RSVP | Sự kiện đã bắt đầu: web khóa nút, API trả 409 | EP |
| 9 | Người tham dự | Thêm, thêm trùng, gỡ, lọc theo trạng thái | EP |
| 10 | Điểm danh | Trưởng họ, trưởng chi trong/ngoài phạm vi, thành viên thường (403) | Decision Table |
| 11 | Ảnh sự kiện | Đúng định dạng, sai định dạng, 5 MB và lớn hơn 5 MB | EP, BVA |
| 12 | Nhắc lịch | Người chọn "Tham dự"/"Có thể" nhận được, "Không tham dự" thì không | EP |
| 13 | Xác thực | Không có token (401); tài khoản chờ duyệt `tu@demo` (403 `PERM_002`) | EP |

### 4.2. Không test (Out-of-Scope)

- Ứng dụng mobile và push notification
- Chất lượng câu trả lời AI. BR-EVT-06 (cập nhật dữ liệu AI) chỉ kiểm tra rằng tạo, sửa, hủy sự kiện vẫn chạy khi không có `GEMINI_API_KEY`
- Bài đăng, bình luận, kiểm duyệt (TV3); báo cáo thống kê sự kiện trên Dashboard (TV5)

---

## 5. Môi trường & kết quả dùng thử (25/12/2026)

- Docker local: `db`, `backend`, `frontend` đều `healthy`; đã nạp dữ liệu demo.
- Tài khoản đã dùng: `phuc@demo.familyconnect.vn` (Trưởng họ), `ha@demo.familyconnect.vn` (Thành viên, Chi 3).
- Tài khoản cần thêm cho Sprint 2: `hung@demo` (Trưởng chi 3), `quy@demo` (họ Trần, để thử truy cập chéo gia đình), `tu@demo` (chờ duyệt), và `SYSTEM_ADMIN` (phải điền `BOOTSTRAP_ADMIN_EMAIL`, `BOOTSTRAP_ADMIN_PASSWORD` trong `.env`).
- Đây là lần dùng thử để hiểu chức năng, **chưa phải kết quả test chính thức** (sẽ làm ở `TEST-21`).

| Đã thử | Quan sát được |
| :--- | :--- |
| Phúc tạo sự kiện toàn họ | Hiện ở `/events` và trang Tổng quan của Hà |
| Phúc chọn "Có thể", sau đó Hà chọn "Tham dự" | Số đếm là Tham dự 1, Không 0, Có thể 1; khớp danh sách |
| Phúc điểm danh | Hiện "Đã điểm danh" |
| Hà mở sự kiện của Phúc | Không thấy nút Sửa, Hủy, Thêm, Gỡ và ô điểm danh |

---

## 6. Câu hỏi cần làm rõ

| # | Vấn đề | Tài liệu | Thực tế | Đề xuất |
| :---: | :--- | :--- | :--- | :--- |
| 1 | Thành viên có được xem thông tin điểm danh không? | BR-EVT-03 và OpenAPI: danh sách gồm họ tên, RSVP và thời điểm điểm danh | Hà không thấy thông tin điểm danh; backend cũng trả giá trị rỗng cho `MEMBER` | Hỏi TV1: log Bug hay cập nhật tài liệu |
| 2 | Có được điểm danh trước khi sự kiện diễn ra không? | Không quy định | Ngày 25/12 điểm danh được cho sự kiện ngày 27/12 | Hỏi nhóm, chưa coi là lỗi |
| 3 | Có được tạo sự kiện trong quá khứ không? | Không quy định | Mã nguồn không chặn, chưa chạy thử | Kiểm tra ở Sprint 2 |

**Ghi chú về OpenAPI:** README và brief của TV4 nêu `/participants/{id}` viết hoa `Post:`. Đã kiểm tra: đường dẫn này chỉ có `delete:`; chữ `Post:` nằm trong `components/schemas`, là tên kiểu dữ liệu bài đăng nên hợp lệ. Không log bug.
