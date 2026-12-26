# Hướng dẫn dùng AI Agent cho 5 thành viên nhóm `KCPM`

Thư mục này giúp mỗi thành viên chỉ cần **clone repo → mở bằng AI Agent bất kỳ** (Antigravity, Cursor, Claude Code, GitHub Copilot, Codex, Windsurf...) và **dán đúng 1 câu prompt** là AI sẽ tự hiểu toàn bộ dự án, module, mã Jira và đầu ra cần làm.

---

## Bước 0: Chuẩn bị 1 lần duy nhất
1. Clone repo về máy:
   ```powershell
   git clone https://github.com/Dpghmusic3156/KCPM.git
   cd KCPM
   ```
2. Mở thư mục `KCPM` bằng công cụ AI Agent của bạn (nhiều agent sẽ tự đọc file `AGENTS.md` và `CLAUDE.md` ngay khi mở).
3. Xem bạn là thành viên nào trong nhóm:
   - **TV1 — Gia Huy 1 (QA Lead):** `qa/agent-guides/TV1.md` — Auth, Phân quyền (RBAC), Admin & Báo cáo tổng
   - **TV2 — Nguyễn Minh Trí:** `qa/agent-guides/TV2.md` — Gia phả, Cây gia phả & Tra cứu xưng hô
   - **TV3 — Hiệp Nguyễn:** `qa/agent-guides/TV3.md` — Cộng đồng, Bình luận & Kiểm duyệt
   - **TV4 — Hoàng Nguyễn Vũ:** `qa/agent-guides/TV4.md` — Sự kiện giỗ chạp, RSVP & Điểm danh
   - **TV5 — Ngo Xuan Thang:** `qa/agent-guides/TV5.md` — Di sản, Danh bạ, Dashboard & Performance

---

## Bộ Prompt mẫu copy-paste theo từng tuần (Thay `TVx` và `TEST-xx` của bạn)

### Tuần 1 — Sprint 1 (Dựng Docker & Phân tích SRS/OpenAPI)
```text
Đọc AGENTS.md và qa/agent-guides/TVx.md.
Tôi là TVx, đang làm Sprint 1 (ticket TEST-xx).
Hãy kiểm tra môi trường trên máy tôi, hướng dẫn tôi chạy Docker local + seed dữ liệu demo, sau đó đọc đúng file SRS và OpenAPI của module tôi phụ trách để lập bảng phân tích chức năng & checklist kiểm thử vào đúng thư mục qa/test-cases/ của tôi. Cuối cùng tạo nhánh git đúng chuẩn TEST-xx để tôi commit và push.
```

### Tuần 2 — Sprint 2 (Viết Test Case Black-box & Chạy Manual Test)
```text
Đọc AGENTS.md và qa/agent-guides/TVx.md.
Tôi là TVx, đang làm Sprint 2 (tickets TEST-xx và TEST-yy).
1. Đọc kỹ SRS, OpenAPI, code backend controller và frontend route của module tôi phụ trách.
2. Tạo file CSV Test Case theo đúng mẫu qa/test-cases/TEMPLATE_test-cases.csv (đủ số lượng yêu cầu, áp dụng rõ EP, BVA, Decision Table cho 4 vai trò RBAC và Error Guessing).
3. Hướng dẫn tôi chạy Manual Test từng nhóm case trên http://localhost:3000 (hoặc kiểm tra trực tiếp nếu app đang chạy), cập nhật Pass/Fail thật và soạn sẵn Jira Bug Report theo qa/jira/bug-report-template.md cho mọi lỗi phát hiện được.
```

### Tuần 3 — Sprint 3 (Backend API Testing bằng Postman & Newman)
```text
Đọc AGENTS.md và qa/agent-guides/TVx.md.
Tôi là TVx, đang làm Sprint 3 (ticket TEST-xx).
Hãy đọc file OpenAPI và backend controller của module tôi phụ trách, sau đó tạo file Postman Collection v2.1 chuẩn trong qa/postman/ bao gồm đủ happy path (200/201), validation lỗi (400), chưa đăng nhập (401), sai quyền role RBAC (403) và không tìm thấy (404), kèm script pm.test kiểm tra HTTP status, envelope {success, data, error} và response time. Nếu backend đang chạy tại localhost:8080, hãy chạy thử bằng Newman và xuất report HTML.
```

### Tuần 4 — Sprint 4 (Automation E2E Playwright / Performance Test)
```text
Đọc AGENTS.md và qa/agent-guides/TVx.md.
Tôi là TVx, đang làm Sprint 4 (ticket TEST-xx).
Hãy đọc frontend routes/components của module tôi phụ trách và viết script Automation E2E bằng Playwright trong qa/e2e/tests/ đúng theo yêu cầu của ticket TEST-xx. Kiểm tra locator theo đúng code frontend thực tế, chạy thử nếu localhost:3000 đang mở, và hướng dẫn tôi chụp report đính kèm lên Jira.
```

### Tuần 5 — Sprint 5 (Regression cuối & Chốt báo cáo)
```text
Đọc AGENTS.md và qa/agent-guides/TVx.md.
Tôi là TVx, đang làm Sprint 5 (ticket TEST-xx).
Hãy giúp tôi chạy lại bộ Postman + Playwright của module tôi, tổng hợp chính xác số lượng Test Case (Pass/Fail/Not Run) và danh sách Bug của module tôi để gửi cho TV1 ghép vào qa/reports/test-summary-report.md.
```

### Cuối mỗi tuần (Trước Chiều Thứ 7) — Xuất Note Báo Cáo Tuần & Nhật Ký AI (BẮT BUỘC)
> **Mẹo quan trọng:** Hãy dán prompt này vào **ĐÚNG khung chat AI mà bạn vừa dùng để làm bài tuần này** để AI nhớ chính xác nó đã trả lời & hỗ trợ test những gì!

```text
Đọc AGENTS.md và qa/reports/weekly/MEMBER_NOTE_TEMPLATE.md.
Tôi là TVx, vừa làm Sprint [số Sprint, VD: 1] (ticket TEST-xx).
1. Kéo code main mới nhất rồi tạo nhánh qa/TEST-xx-sprint[số]-note.
2. Tổng hợp từ chính cuộc trò chuyện này, git log và các file tôi đã tạo để viết file:
   qa/reports/weekly/sprint-[số Sprint]/TVx_note.md
   đúng đủ 5 mục trong template:
   - Tỷ lệ hoàn thành & link PR/Jira
   - Chi tiết đã làm gì, test như thế nào (kết quả thật)
   - Nhật ký dùng AI: đã hỏi gì, AI response/đề xuất/test ra sao, tôi đã tự kiểm chứng/sửa điểm gì
   - 1 test tiêu biểu show nhanh 30 giây khi thầy gọi (file/dòng/ảnh/lệnh chạy lại & câu trả lời 2 dòng)
   - Kế hoạch dự định cho Sprint tuần sau
3. Commit với message "TEST-xx: Add Sprint [số] weekly note (TVx)", push lên GitHub và mở PR vào main (hoặc báo tôi bấm mở PR).
```

---

## Mẹo dùng với ChatGPT / Claude bản Web (nếu không dùng Agent trên máy)
Nếu bạn dùng ChatGPT hoặc Claude trên trình duyệt (không đọc được file trực tiếp):
1. Tải lên (attach) 3 file: `AGENTS.md`, `qa/agent-guides/TVx.md`, và file `docs/04-api/openapi/<module>.yaml` + `docs/01-srs/use-cases/<module>.md` của bạn.
2. Dán đúng prompt ở trên là xong!

---

## Nhắc nhẹ về Jira (Cực quan trọng để có điểm quá trình)
- AI có thể giúp bạn làm bài nhanh, **nhưng trên Jira bạn PHẢI tự dùng tài khoản của chính mình** để:
  1. Kéo thẻ sang `In Progress` từ giữa tuần (Thứ 3–5).
  2. Comment cập nhật tiến độ + đính kèm ảnh chụp màn hình / kết quả test.
  3. Tạo Bug thật khi phát hiện lỗi.
  4. Kéo thẻ sang `Done` vào cuối tuần sau khi đã merge PR trên GitHub.
