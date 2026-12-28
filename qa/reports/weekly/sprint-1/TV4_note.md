# Weekly Member Note — Sprint 1 (`TV4 — Hoàng Nguyễn Vũ`)

- **Sprint:** Sprint 1 (Tuần 1: `21/12/2026` – `28/12/2026`)
- **Thành viên:** `TV4` — Hoàng Nguyễn Vũ
- **Module phụ trách:** Module 4 — Sự kiện giỗ chạp, RSVP & Điểm danh
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-27`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `1/1` thẻ (**100%**) | Story Points: `3/3` (**100%**)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-12`](https://giahuy552345.atlassian.net/browse/TEST-12) | Dựng Docker local & phân tích SRS/OpenAPI Module Sự kiện | `Done` | [PR #5](https://github.com/Dpghmusic3156/KCPM/pull/5) (merged `51a80f5`), commit `97ee0d8` | `qa/test-cases/M4_events/scope-analysis.md` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows 11 (WSL2 `3.0.5.0`) + Docker Desktop (Engine `29.10.2`), Web `http://localhost:3000`, Swagger `http://localhost:8080/swagger-ui.html`.
- **Các bước đã thực hiện & kiểm thử:**
  1. Cài WSL2 và Docker Desktop từ đầu, chuyển dữ liệu Docker sang ổ D, chạy `hello-world` để xác nhận Docker hoạt động.
  2. Tạo `.env` (không commit), chạy `docker compose --env-file .env up -d --build`; `docker compose ps` cho thấy đủ 3 container `healthy`.
  3. Chạy `docker\seed-demo.ps1`, nạp đủ 8/8 bước (53 thành viên họ Nguyễn).
  4. Dùng thử `/events` bằng 2 tài khoản: `phuc` (Trưởng họ, `BRANCH_ADMIN`) và `ha` (Thành viên, `MEMBER`): tạo sự kiện, RSVP, xem người tham dự, điểm danh, so sánh quyền.
  5. Đọc SRS và OpenAPI phần Events, viết `scope-analysis.md`: 12 API kèm quyền và mã lỗi, 8 nhóm quy tắc, 13 hạng mục sẽ test.
- **Kết quả thực tế / điểm lệch phát hiện** (dùng thử trên web, chưa phải Test Case chính thức, chưa gọi API trực tiếp):
  - Tạo sự kiện "Giổ Tổ Đường" thành công, hiện ở `/events` và trang Tổng quan.
  - Phúc chọn "Có thể", Hà chọn "Tham dự": số đếm là 1/0/1, khớp danh sách.
  - Hà không thấy nút Sửa, Hủy, Thêm, Gỡ và ô điểm danh ở sự kiện của Phúc.
  - **Điểm lệch 1:** Phúc đã điểm danh cho cả hai người nhưng Hà không thấy thông tin này, trong khi BR-EVT-03 ghi thành viên xem được thời điểm điểm danh.
  - **Điểm cần làm rõ 2:** ngày 25/12 đã điểm danh được cho sự kiện diễn ra ngày 27/12; SRS không quy định.
  - Chưa tạo Bug trên Jira trong Sprint 1; theo Weekly Report v1.0, hai điểm này sẽ log ở Sprint 2.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log)
- **Công cụ / Model AI đã dùng:** Claude Code (Claude Opus) trong ứng dụng Claude desktop.
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Giải thích task `TEST-12` cho người chưa biết Docker, Postman, CI/CD.
  - Hướng dẫn từng bước cài WSL, Docker, tạo `.env`, chạy dự án và nạp dữ liệu demo.
  - Nhận xét các ảnh chụp khi dùng thử `/events`, đối chiếu với SRS.
  - Viết bản nháp `scope-analysis.md`, commit và đẩy nhánh lên GitHub.
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - Khi tải WSL bị ngắt ("connection was reset"), AI đọc ảnh lỗi, xác định do mạng và đề xuất chạy lại hoặc cài qua `winget`.
  - AI đọc mã nguồn và SRS, đặt nghi vấn thành viên thường không xem được điểm danh, rồi đề xuất kịch bản dùng 2 tài khoản để kiểm tra.
  - AI phát hiện gợi ý "lỗi `Post:` viết hoa ở `/participants/{id}`" trong brief là không đúng: đường dẫn đó chỉ có `delete:`, còn `Post:` là tên schema hợp lệ. Vì vậy không log bug này.
  - AI soạn `scope-analysis.md` từ OpenAPI, SRS, mã nguồn và kết quả em đã dùng thử. AI không tự chạy test trên ứng dụng.
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - Tự chạy toàn bộ lệnh cài đặt, Docker và seed trên máy mình; tự chụp ảnh và đính kèm 4 ảnh lên Jira.
  - Hỏi lại AI "đúng không hay hallucination" về việc chuyển dữ liệu Docker. AI đối chiếu tài liệu Docker và thừa nhận có 2 chi tiết chưa xác nhận được; em tự chạy `Get-ChildItem ... -Filter *.vhdx` và xác nhận dữ liệu đã sang ổ D.
  - Tự đăng nhập lần lượt `phuc` và `ha` để kiểm tra nghi vấn điểm danh, có 2 ảnh so sánh.
  - Đọc `community-events.md` và bản nháp `scope-analysis.md` trước khi đồng ý commit.
  - Một ý AI nói chưa chính xác lúc đầu: RSVP vào sự kiện đã qua sẽ thấy lỗi `409`. Sau khi đọc lại mã nguồn, AI đính chính rằng web khóa nút RSVP, còn `409` chỉ kiểm tra được qua API.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
- **1 test tiêu biểu để show:** So sánh thông tin điểm danh giữa Trưởng họ (`phuc`) và Thành viên (`ha`), đối chiếu BR-EVT-03.
- **Mở nhanh ở đâu:**
  - File: `qa/test-cases/M4_events/scope-analysis.md`, mục 6, câu hỏi số 1 (dòng 99)
  - Tài liệu gốc: `docs/01-srs/use-cases/community-events.md`, BR-EVT-03 (dòng 224)
  - Bằng chứng trên Jira: [`TEST-12`](https://giahuy552345.atlassian.net/browse/TEST-12), mục Attachments (ảnh môi trường và trang `/events`)
  - Cách chạy lại trực tiếp (mở Docker Desktop và chạy `docker compose start` trước giờ học):
    1. Đăng nhập `phuc@demo.familyconnect.vn`, vào `/events`, mở danh sách người tham dự của "Giổ Tổ Đường" (sau 15:48 ngày 27/12 nằm ở tab "Đã qua"): thấy "Đã điểm danh".
    2. Mở cửa sổ ẩn danh, đăng nhập `ha@demo.familyconnect.vn`, mở cùng sự kiện: chỉ thấy tên và RSVP.
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "tại sao là điểm lệch?"):**
  - BR-EVT-03 ghi danh sách mà thành viên được xem gồm họ tên, RSVP và thời điểm điểm danh; thực tế Hà không thấy phần điểm danh.
  - Vì vậy tài liệu và ứng dụng không khớp. Có thể ứng dụng sai hoặc tài liệu chưa cập nhật, nên em báo QA Lead trước khi log Bug.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 2: `29/12 – 04/01`)
- **Mã Jira tuần tới:** [`TEST-20`](https://giahuy552345.atlassian.net/browse/TEST-20) (5 pts) và [`TEST-21`](https://giahuy552345.atlassian.net/browse/TEST-21) (3 pts)
- **Kế hoạch cụ thể:**
  - `TEST-20`: viết 20–25 Test Case Black-box (EP, BVA, Decision Table, Error Guessing) vào `qa/test-cases/M4_events/M4_events_test-cases.csv`, dựa trên 13 hạng mục trong `scope-analysis.md`.
  - `TEST-21`: test thủ công trên `/events` với `BRANCH_ADMIN` và `MEMBER`, ghi Pass/Fail thật, log Bug kèm ảnh cho 2 điểm ở mục 2.
  - Lưu ý: các sự kiện hiện có diễn ra ngày 20/12 và 27/12 nên sẽ thành sự kiện đã qua; cần tạo sự kiện mới trong tương lai để test RSVP.
