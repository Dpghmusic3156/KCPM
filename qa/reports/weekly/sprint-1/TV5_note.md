# Weekly Member Note — Sprint 1 (`TV5 — Ngo Xuan Thang`)

- **Sprint:** Sprint 1 (Tuần 1: `21/12/2026` – `28/12/2026`)
- **Thành viên:** `TV5` — Ngo Xuan Thang
- **Module phụ trách:** Di sản, Danh bạ, Dashboard & Performance
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-26`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `1/1` thẻ (**100%**) | Story Points: `3/3`
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-13`](https://giahuy552345.atlassian.net/browse/TEST-13) | Dựng Docker local, seed demo, phân tích SRS/OpenAPI và lập checklist phạm vi test Module 5 | `Done` | [PR #4](https://github.com/Dpghmusic3156/KCPM/pull/4) (merged `6893d46`) | `qa/test-cases/M5_heritage-dashboard/scope-analysis.md` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows, Docker `29.10.2`, Web `http://localhost:3000`, Swagger `http://localhost:8080/swagger-ui.html`
- **Các bước đã thực hiện:**
  1. Tạo `.env` local (không commit), chạy `docker compose --env-file .env up -d --build`.
  2. Chạy `docker\seed-demo.ps1` nạp dữ liệu demo.
  3. Đăng nhập `phuc@demo.familyconnect.vn` (`BRANCH_ADMIN`), mở `/heritage`, `/directory`, `/dashboard`, `/reports`; mở Swagger UI; chụp ảnh đính lên `TEST-13`.
- **Kết quả thực tế:**
  - `db` và `backend` Healthy, `frontend` Started; các trang trên mở được.
  - Lần khởi động đầu container `db` kẹt ở `Starting`, chạy lại sau đó thì lên bình thường.
  - Đây là kiểm tra môi trường, chưa thực thi test case nên không ghi Pass/Fail. Chưa gọi API, chưa thử chặn `MEMBER`.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log)
- **Công cụ / Model AI đã dùng:** Cursor (Grok 4.7), Claude
- **Đã nhờ AI làm gì:**
  - Phân tích phạm vi kiểm thử `TEST-13` cho Module 5.
  - Hướng dẫn chạy Docker, seed dữ liệu, commit, tạo PR và cập nhật Jira.
- **AI đã trả lời / đề xuất thế nào:**
  - Lập file `scope-analysis.md`: màn hình, 23 API (11 path), phân quyền, export CSV/PDF và các case lỗi.
  - Claude hướng dẫn xử lý lỗi PowerShell không nhận lệnh `docker` (thêm thư mục Docker vào `PATH`) và file `.env` bị trống.
  - Claude lưu ý ngưỡng hiệu năng trong `TV5.md` (< 1s) có vẻ không khớp NFR-12 trong SRS, cần chốt trước `TEST-35`.
- **Tự kiểm chứng & chỉnh sửa lại:**
  - Tự chạy Docker và seed trên máy, mở các trang để đối chiếu.
  - Sửa mục 8 của `scope-analysis.md` từ `Not Run` sang kết quả đã thấy; mục chưa thử vẫn giữ `Not Run`.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi
- **Hạng mục tiêu biểu:** Môi trường chạy được và `BRANCH_ADMIN` mở được `/dashboard`.
- **Mở nhanh ở đâu:**
  - File: `qa/test-cases/M5_heritage-dashboard/scope-analysis.md`, mục 8
  - Bằng chứng: thẻ [`TEST-13`](https://giahuy552345.atlassian.net/browse/TEST-13), ảnh đính kèm
  - Demo live: `docker compose start` → đăng nhập `phuc@demo.familyconnect.vn` → mở `localhost:3000/dashboard`
- **Trả lời 2 dòng:**
  - Mong đợi: `BRANCH_ADMIN` vào được dashboard. Thực tế: trang mở được.
  - Phần chặn `MEMBER` và test case chi tiết sẽ làm ở Sprint 2.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 2: `29/12 – 04/01`)
- **Mã Jira tuần tới:** `TEST-22` (5 pts), `TEST-23` (3 pts)
- **Kế hoạch cụ thể:**
  - `TEST-22`: thiết kế 20–25 test case black-box (tài liệu PDF/câu chuyện/ảnh/người tiêu biểu, tìm kiếm không dấu, dashboard, xuất CSV/PDF).
  - `TEST-23`: chạy manual test trên Web, mở kiểm tra file CSV/PDF xuất ra, thử chặn `MEMBER`, log Bug lên Jira nếu có.
