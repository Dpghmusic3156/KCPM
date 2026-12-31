# Weekly Member Note — Sprint 1 (`TV3 — Hiệp Nguyễn`)

- **Sprint:** Sprint 1 (Tuần 1: `21/12/2026` – `28/12/2026`)
- **Thành viên:** `TV3` — Hiệp Nguyễn
- **Module phụ trách:** Cộng đồng, Bình luận & Kiểm duyệt
- **Phiên bản note:** `v1.1` | **Ngày cập nhật:** `2026-12-31`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `1/1` thẻ (**100%**) | Story Points: `3/3` (**100%**)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) | Dựng Docker local + seed demo, phân tích SRS/OpenAPI Community và lập checklist phạm vi test | `Done` | Commit `8878ca4` (trên `main`), PR #8 (báo cáo tuần) | `qa/test-cases/M3_community/scope-analysis.md` |

> *Ghi chú quy trình:* PR #9 đã được đóng (không revert) để giữ nguyên file `qa/test-cases/M3_community/scope-analysis.md` trên `main`. Từ Sprint 2 trở đi tuân thủ quy trình tạo nhánh riêng, mở PR và kéo thẻ sang `In Review` chờ duyệt trước khi chuyển `Done`.

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows / Docker local, Web `http://localhost:3000` và Backend `http://localhost:8080`.
- **Các bước đã thực hiện:**
  1. Đọc `AGENTS.md`, mission brief `qa/agent-guides/TV3.md`, template weekly note và các tài liệu SRS/OpenAPI liên quan đến Module 3 (`M3_community`).
  2. Dựng môi trường bằng Docker Compose (`docker compose --env-file .env up -d --build`) và chạy script nạp dữ liệu mẫu (`docker\seed-demo.ps1`).
  3. Kiểm tra truy cập `/community` và endpoint `/actuator/health` hoạt động ổn định.
  4. Hoàn thiện tài liệu phân tích phạm vi kiểm thử tại `qa/test-cases/M3_community/scope-analysis.md` (commit `8878ca4` trên nhánh `main`).
  5. Đính kèm 2 ảnh minh chứng lên thẻ Jira [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) và cập nhật trạng thái thẻ sang `Done`.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** GitHub Copilot SDK trong VS Code và Gemini.
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Đọc quy định repo, template weekly note và tóm tắt yêu cầu của `TEST-11`.
  - Hỗ trợ rà soát phạm vi kiểm thử Module 3 (`M3_community`) và chuẩn hóa nội dung báo cáo tuần `TV3_note.md`.
- **AI đã trả lời / đề xuất thế nào (AI Response):**
  - Phiên AI đầu tiên tạo bản nháp báo cáo nhưng chưa nhận diện kịp file `scope-analysis.md` đã đẩy lên `main` và 2 ảnh đính kèm trên Jira.
  - Phiên AI sau hỗ trợ viết lại nội dung báo cáo khớp với thực tế dự án và rà soát lại checklist theo góp ý của reviewer.
- **Chỉnh sửa & kiểm chứng thực tế (Human Verification):**
  - Đã kiểm tra trực tiếp file `qa/test-cases/M3_community/scope-analysis.md` (commit `8878ca4`) trên `main`.
  - Đã xác nhận 2 ảnh minh chứng trên thẻ Jira `TEST-11`.
  - Đã xóa các ghi chú/cảnh báo nội bộ lệch thực tế trong bản nháp cũ trước khi cập nhật lại PR #8.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
- **1 test / hạng mục tiêu biểu để show:** Kiểm tra phân quyền phạm vi người xem bài đăng (**Chi 1** vs **Chi 2**) trên route `/community`.
- **Kịch bản demo ngắn:**
  1. `User A` (thuộc Chi 1) đăng bài viết và chọn phạm vi hiển thị **"Chỉ trong Chi 1"**.
  2. Đăng nhập `User B` (thuộc Chi 2) và truy cập `/community` (kèm mở trực tiếp URL bài viết).
  3. **Kết quả mong đợi:** `User B` không nhìn thấy bài đăng của `User A` trên bảng tin và bị chặn quyền truy cập khi mở trực tiếp bằng URL.
- **Mở nhanh ở đâu:**
  - File phân tích: `qa/test-cases/M3_community/scope-analysis.md`
  - Bằng chứng trên Jira: thẻ [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) (đã đính kèm 2 ảnh)
  - Cách chạy lại môi trường:
    ```powershell
    docker compose --env-file .env up -d --build
    powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1
    Start-Process "http://localhost:3000/community"
    ```
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "đạt/không đạt"):**
  - **Đạt (1/1 thẻ — 100%):** Đã dựng môi trường Docker local, nạp seed demo, nộp `scope-analysis.md` (commit `8878ca4`) và đính kèm 2 ảnh minh chứng trên Jira `TEST-11`.
  - Sẵn sàng demo route `/community` cùng kịch bản phân quyền phạm vi bài đăng giữa các chi.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 2)
- **Mã Jira tuần tới:** `TEST-18`, `TEST-19`
- **Kế hoạch cụ thể:**
  - `TEST-18`: Thiết kế bộ 25 Test Case Black-box cho bài đăng, đính kèm ảnh, bình luận/reply, reaction, phạm vi người xem (dòng họ/chi/con cháu), thông báo ghim, báo cáo và kiểm duyệt tại `qa/test-cases/M3_community/M3_community_test_cases.md` (mở PR riêng để review).
  - `TEST-19`: Thực thi Manual Test trên `/community`, `/kiem-duyet`, `/admin/kiem-duyet` với nhiều vai trò khác nhau và log Bug lên Jira nếu phát hiện lỗi.
