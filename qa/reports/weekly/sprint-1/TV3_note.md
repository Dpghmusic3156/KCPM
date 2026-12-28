# Weekly Member Note — Sprint 1 (`TV3 — Hiệp Nguyễn`)

- **Sprint:** Sprint 1 (Tuần 1: `21/12/2026` – `28/12/2026`)
- **Thành viên:** `TV3` — Hiệp Nguyễn
- **Module phụ trách:** Cộng đồng, Bình luận & Kiểm duyệt
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-28`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `0/1` thẻ (**0%**) | Story Points: `0/3` (**0%**)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) | Dựng Docker local + seed demo, phân tích SRS/OpenAPI Community và lập checklist phạm vi test | `In Progress` | Nhánh `qa/TEST-11-sprint1-note` | `qa/test-cases/M3_community/scope-analysis.md` |

> Repo hiện tại chưa có `qa/test-cases/M3_community/scope-analysis.md`; thư mục chỉ có `README.md`. Vì vậy không ghi `Done` hoặc công bố hoàn thành TEST-11 nếu chưa có file đầu ra thực tế và bằng chứng Jira được xác nhận.

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Chưa xác nhận trực tiếp trong phiên AI hiện tại; tài liệu đính kèm mô tả Windows/Docker local, Web `http://localhost:3000` và backend `http://localhost:8080`. Không ghi Pass/Fail nếu chưa có bằng chứng chạy lại bởi thành viên.
- **Các bước đã thực hiện & kiểm chứng:**
  1. Đọc `AGENTS.md`, mission brief `qa/agent-guides/TV3.md`, template weekly note và các file liên quan Module 3.
  2. Đối chiếu repo: `qa/test-cases/M3_community/` hiện chỉ chứa `README.md`; chưa thấy `scope-analysis.md` của TEST-11.
  3. Đối chiếu `git status`, `git log` và nhánh remote; chưa ghi nhận ảnh bằng chứng/đính kèm Jira trong workspace.
  4. Tài liệu scope đính kèm phiên trước ghi Docker Compose/database/backend/frontend đã chạy, seed đã thực thi và probe `/community`, `/actuator/health` trả 200; nội dung này cần thành viên chạy lại hoặc xác nhận trước khi ghi là kết quả thực tế.
- **Kết quả thực tế / Lỗi hoặc điểm lệch phát hiện:**
  - Chưa thực thi test case: không có Pass/Fail.
  - Chưa xác nhận đăng nhập thủ công hoặc ảnh đính kèm Jira trong workspace.
  - Mức độ đầu ra TEST-11 chưa thể chốt `Done` cho đến khi `scope-analysis.md` tồn tại trong repo và bằng chứng Jira được đính kèm.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** GitHub Copilot SDK trong VS Code.
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Đọc quy định repo và template weekly note.
  - Xác định brief TV3/TEST-11 và tổng hợp trạng thái công việc từ repo, Git và file đính kèm.
  - Tạo nhánh `qa/TEST-11-sprint1-note` và weekly note Sprint 1.
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - AI đối chiếu brief TEST-11, template note, lịch sử Git và thư mục Module 3.
  - AI phát hiện `scope-analysis.md` chưa được lưu trong repo và chưa có bằng chứng ảnh/Jira trong workspace.
  - AI không tự khai Docker/seed/login/test thành công nếu không có kết quả xác minh trực tiếp trong phiên hiện tại.
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - Thành viên cần tự chạy lại Docker/seed trên máy hoặc CI, mở `http://localhost:3000/community` và Swagger, lưu bằng chứng thật.
  - Thành viên cần kiểm tra file `scope-analysis.md`, xác nhận trạng thái Jira TEST-11, đính kèm ảnh và cập nhật trạng thái thẻ nếu đúng quy trình.
  - Thành viên cần đối chiếu note này với kết quả thực tế trước khi đưa thẻ sang `Done`.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
- **1 test / hạng mục tiêu biểu để show:** Phạm vi môi trường và route `/community` của TEST-11; phần này chỉ là smoke environment, chưa phải test case nghiệp vụ.
- **Mở nhanh ở đâu:**
  - File: `qa/test-cases/M3_community/README.md`
  - Scope draft đính kèm: file snapshot `file_scope-analysis.md` trong phiên AI (chưa lưu là file repo)
  - Bằng chứng trên Jira: thẻ [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11); thành viên cần xác nhận ảnh đính kèm thực tế
  - Cách chạy lại trực tiếp:
    ```powershell
    docker compose --env-file .env up -d --build
    powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1
    Start-Process "http://localhost:3000/community"
    ```
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "đạt/không đạt"):**
  - TEST-11 chưa được kết luận `Done` trong note này vì repo thiếu file `scope-analysis.md` và chưa xác minh được ảnh/bằng chứng Jira.
  - Khi file được lưu và môi trường/bằng chứng được xác nhận, có thể demo route `/community` cùng checklist Community/Moderation; chưa ghi Pass/Fail test case.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 2)
- **Mã Jira tuần tới:** `TEST-18`, `TEST-19`
- **Kế hoạch cụ thể:**
  - Hoàn thiện `scope-analysis.md` và bằng chứng TEST-11 theo checklist nếu thẻ chưa được đóng.
  - `TEST-18`: thiết kế 20–25 Test Case Black-box cho bài đăng/upload ảnh/bình luận/reaction/phạm vi xem/thông báo ghim/báo cáo và kiểm duyệt.
  - `TEST-19`: chạy Manual Test trên `/community`, `/kiem-duyet`, `/admin/kiem-duyet` với nhiều vai trò, cập nhật CSV và log Bug Jira nếu phát hiện lỗi thật.
