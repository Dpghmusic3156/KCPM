# AGENTS.md — Hướng dẫn cho AI Coding Agent (Dự án Kiểm thử `KCPM`)

Tệp này được đọc tự động bởi các AI coding agent (Antigravity, Cursor, Claude Code, Codex, GitHub Copilot, Windsurf, Gemini CLI...). Khi một thành viên nhóm (`TV1`–`TV5`) giao nhiệm vụ kiểm thử cho bạn, hãy tuân thủ tuyệt đối các quy tắc và cấu trúc bên dưới.

---

## 1. Bối cảnh dự án
- **Hệ thống đang kiểm thử (SUT):** **FamilyConnect** — Nền tảng Cộng đồng Gia đình số (Web Next.js 15 + Backend Spring Boot 3.3 + PostgreSQL 16 `pgvector`).
- **Môn học:** Kiểm thử phần mềm (5 tuần = 5 Sprint Scrum, 5 thành viên `TV1`–`TV5`).
- **GitHub Repository:** `https://github.com/Dpghmusic3156/KCPM`
- **Jira Scrum Project (`TEST`):** `https://giahuy552345.atlassian.net/jira/software/projects/TEST`
- **Phạm vi In-Scope:** Web Frontend (`frontend/`, cổng `3000`) + Backend REST API (`backend/`, cổng `8080`, tiền tố `/api/v1`, envelope `{ success, data, error }`).
- **Phạm vi Out-of-Scope:** Ứng dụng Mobile (`mobile/`) và đánh giá chất lượng AI LLM (`GEMINI_API_KEY` để trống; chỉ kiểm tra fallback không crash ở `TEST-36`).

---

## 2. Quy tắc BẮT BUỘC cho mọi AI Agent (Guardrails)
1. **KHÔNG copy hoặc chỉnh sửa `docs/06-test/`:** Thư mục `docs/06-test/` thuộc dự án cũ. Toàn bộ sản phẩm kiểm thử mới của nhóm BẮT BUỘC nằm trong thư mục `qa/`.
2. **KHÔNG sửa mã nguồn `backend/` hoặc `frontend/`** trừ khi thành viên yêu cầu rõ ràng fix một Bug đã log trên Jira trên nhánh riêng.
3. **KHÔNG bịa kết quả test (`Pass`/`Fail`, HTTP status, response JSON, ảnh chụp):**
   - Nếu app chưa chạy local (`http://localhost:3000` / `http://localhost:8080`), giữ cột `Status` là `Not Run` và hướng dẫn thành viên chạy Docker hoặc chạy lệnh test thật rồi cập nhật lại kết quả thực tế.
   - Khi phát hiện lỗi thật (UI, nghiệp vụ, phân quyền RBAC 403, lỗi 500, lệch OpenAPI spec), xuất ngay **Bug Report** đúng chuẩn trong `qa/jira/bug-report-template.md` để thành viên tạo Bug lên Jira.
4. **KHÔNG commit `.env` hoặc thông tin bí mật** (API key, mật khẩu thật).
5. **Luôn gắn mã Jira (`TEST-<số>`) vào nhánh và commit:**
   - Tên nhánh: `qa/TEST-<số>-<mo-ta-ngan>` (VD: `qa/TEST-16-genealogy-test-cases`)
   - Commit message: `TEST-<số>: <mô tả ngắn gọn>` (VD: `TEST-16: Add black-box test cases for Genealogy module`)
6. **Không sửa phạm vi module của thành viên khác** để tránh xung đột Git (merge conflict). Chỉ làm trong đúng thư mục/file được phân công ở bản mô tả của thành viên đó.

---

## 3. Hồ sơ nhiệm vụ theo từng thành viên (`TV1`–`TV5`)
Khi người dùng cho biết họ là ai (VD: *"Tôi là TV2"* hoặc nêu mã ticket `TEST-16`), **hãy đọc ngay file hướng dẫn riêng của họ trước khi làm**:

| Thành viên | Họ tên (Jira) | Module phụ trách | File Mission Brief |
| :--- | :--- | :--- | :--- |
| **TV1** (QA Lead) | **Gia Huy 1** | Auth, RBAC 4 vai trò, Admin & Báo cáo tổng | `qa/agent-guides/TV1.md` |
| **TV2** | **Nguyễn Minh Trí** | Gia phả, Cây gia phả & Tra cứu xưng hô | `qa/agent-guides/TV2.md` |
| **TV3** | **Hiệp Nguyễn** | Cộng đồng, Bình luận & Kiểm duyệt | `qa/agent-guides/TV3.md` |
| **TV4** | **Hoàng Nguyễn Vũ** | Sự kiện giỗ chạp, RSVP & Điểm danh | `qa/agent-guides/TV4.md` |
| **TV5** | **Ngo Xuan Thang** | Di sản, Danh bạ, Dashboard & Performance | `qa/agent-guides/TV5.md` |

Xem thêm bộ prompt mẫu theo từng tuần tại `qa/agent-guides/README.md`.

---

## 4. Môi trường chạy Local & Tài khoản Demo
- **Khởi chạy toàn bộ hệ thống (Docker Desktop):**
  ```powershell
  Copy-Item .env.example .env
  # Điền POSTGRES_PASSWORD và JWT_SECRET (>=32 ký tự); có thể để trống GEMINI_API_KEY
  docker compose --env-file .env up -d --build
  powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1
  ```
- **URL:** Web `http://localhost:3000` | API `http://localhost:8080/api/v1` | Swagger `http://localhost:8080/swagger-ui.html`
- **Tài khoản demo (Mật khẩu chung `Demo@2026`):**
  - Trưởng họ (`BRANCH_ADMIN`): `phuc@demo.familyconnect.vn`
  - Trưởng chi 3 (`BRANCH_ADMIN`): `hung@demo.familyconnect.vn`
  - Thành viên đã xác minh (`MEMBER`): `ha@demo.familyconnect.vn`
  - Thành viên chờ duyệt (`GUEST`/Pending): `tu@demo.familyconnect.vn`
  - Quản trị hệ thống (`SYSTEM_ADMIN`): theo `BOOTSTRAP_ADMIN_EMAIL` / `BOOTSTRAP_ADMIN_PASSWORD` trong `.env`

---

## 5. Chuẩn đầu ra (Deliverable Formats)
- **Test Case CSV (`qa/test-cases/M<x>_.../M<x>_..._test-cases.csv`):** Dùng đúng 14 cột của `qa/test-cases/TEMPLATE_test-cases.csv` (UTF-8, có kỹ thuật EP/BVA/Decision Table/Error Guessing, ghi rõ Role, Preconditions, Test Steps, Test Data, Expected Result).
- **Postman Collection (`qa/postman/M<x>_....postman_collection.json`):** Định dạng Postman Collection v2.1 chuẩn, dùng biến `{{baseUrl}}` và token theo vai trò từ `qa/postman/local.postman_environment.json`, có `pm.test(...)` kiểm tra HTTP status, envelope `{ success, data, error }`, trường dữ liệu và thời gian phản hồi.
- **Playwright E2E (`qa/e2e/tests/M<x>_....spec.ts`):** TypeScript, dùng `@playwright/test`, trỏ `baseURL` về `http://localhost:3000`, dùng locator bền vững (`getByRole`, `getByLabel`, `getByPlaceholder`, `getByText`).
- **Bằng chứng Jira:** Sau khi hoàn tất mỗi task, luôn nhắc thành viên tự mở thẻ `TEST-<số>` bằng **tài khoản Jira cá nhân**, kéo `In Progress` → `Done`, comment tóm tắt kết quả và đính kèm ảnh chụp màn hình / file report.
- **Weekly Member Note (`qa/reports/weekly/sprint-<N>/TV<x>_note.md`):**
  - Trước buổi học **Chiều Thứ 7 mỗi tuần**, khi thành viên yêu cầu *"xuất note báo cáo tuần / weekly note"*, AI Agent PHẢI tổng hợp dựa trên **chính phiên làm việc này + `git log` + file thật trong `qa/`** và xuất đúng mẫu `qa/reports/weekly/MEMBER_NOTE_TEMPLATE.md`.
  - Bắt buộc ghi rõ: (1) tỷ lệ hoàn thành, (2) đã test thế nào, (3) **Nhật ký sử dụng AI (đã hỏi gì, AI response/test thế nào, thành viên đã tự kiểm chứng/chỉnh sửa gì)**, (4) **1 test tiêu biểu kèm đường dẫn mở nhanh để show ngay khi giảng viên gọi**, (5) kế hoạch Sprint tuần tới.
  - Tuyệt đối không bịa phản hồi AI hay kết quả chạy test chưa từng thực hiện.
  - Mỗi bản tổng hợp tuần (`qa/reports/weekly/sprint-<N>/WEEKLY_REPORT_SPRINT_<N>_v<X.Y>.md`) PHẢI có mã **Version** rõ ràng (`v1.0`, `v1.1`, `v2.0`...) kèm bảng Lịch sử phiên bản.
