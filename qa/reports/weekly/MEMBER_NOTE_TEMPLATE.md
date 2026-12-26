# Weekly Member Note — Sprint <N> (`TV<x> — <Họ tên>`)

- **Sprint:** Sprint `<N>` (Tuần `<N>`: `<dd/MM>` – `<dd/MM>`)
- **Thành viên:** `TV<x>` — `<Họ tên>`
- **Module phụ trách:** `<Tên module>`
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `<YYYY-MM-DD>`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `<số thẻ Done>/<tổng số thẻ>` (`<%>`) | Story Points: `<done>/<total>`
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| `TEST-xx` | `<Mô tả ngắn>` | `Done` / `In Review` / `In Progress` | `<Link PR>` | `<Đường dẫn file>` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** `<Docker local / Codespaces, OS, URL>`
- **Các bước đã thực hiện & kiểm thử:**
  1. `<Bước 1...>`
  2. `<Bước 2...>`
- **Kết quả thực tế / Lỗi hoặc điểm lệch phát hiện:**
  - `<Số Test Case Pass/Fail hoặc số API/luồng đã thử, mã lỗi HTTP thực tế, Bug ID nếu có>`

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** `<VD: Antigravity / Cursor / Claude / ChatGPT / Copilot>`
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - `<Tóm tắt yêu cầu đã giao cho AI>`
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - `<AI đã phân tích ra các nhóm API/case nào, sinh ra script/file gì, đề xuất hướng test hay gợi ý lỗi nào>`
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - `<Mình đã tự chạy lại lệnh nào, kiểm tra đối chiếu với SRS/code/UI ra sao, sửa điểm sai/nhầm nào của AI nếu có>`

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
> Chuẩn bị sẵn để thầy gọi tên là mở ra trình bày & trả lời ngay, không loay hoay tìm file.

- **1 test / hạng mục tiêu biểu để show:** `<VD: SMK-14 kiểm tra RBAC tài khoản PENDING gọi GET /posts>`
- **Mở nhanh ở đâu:**
  - File/Code: `<đường dẫn file + dòng>`
  - Bằng chứng trên Jira: `<Link thẻ TEST-xx + tên ảnh đính kèm>`
  - Cách chạy lại trực tiếp (nếu thầy yêu cầu demo live): `<1 lệnh hoặc 3 bước click trên localhost:3000 / Swagger>`
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "tại sao Pass/Fail?"):**
  - `<Mong đợi theo SRS/OpenAPI là gì → thực tế chạy ra HTTP/UI thế nào → kết luận>`

---

## 5. Dự định Sprint tuần tiếp theo (Sprint `<N+1>`)
- **Mã Jira tuần tới:** `TEST-xx`, `TEST-yy`
- **Kế hoạch cụ thể:**
  - `<Đầu việc 1 + mục tiêu số lượng Test Case / API / E2E>`
  - `<Đầu việc 2 + lưu ý/rủi ro cần xử lý>`
