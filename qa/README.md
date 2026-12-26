# Hướng dẫn Kiểm thử Phần mềm — FamilyConnect (`KCPM`)

Thư mục `qa/` chứa toàn bộ tài liệu, kế hoạch, test case, Postman collection, script automation và báo cáo của **nhóm 5 thành viên** trong môn Kiểm thử phần mềm (5 tuần, áp dụng Scrum trên Jira).

> **Lưu ý:** Toàn bộ mã nguồn và tài liệu gốc của project nằm ở các thư mục ngoài (`backend/`, `frontend/`, `docs/`). Nhóm **không sửa/nộp lại** các file trong `docs/06-test/` của dự án cũ mà tự xây dựng và lưu toàn bộ sản phẩm kiểm thử mới trong `qa/`.

---

## 1. Liên kết làm việc của nhóm
- **GitHub Repository:** https://github.com/Dpghmusic3156/KCPM
- **Jira Scrum Board:** https://giahuy552345.atlassian.net/jira/software/projects/TEST
- **Phạm vi kiểm thử (In-Scope):** Web Frontend (`frontend/`, Next.js 15) + Backend REST API (`backend/`, Spring Boot 3.3, `/api/v1`)
- **Ngoài phạm vi (Out-of-Scope):** Ứng dụng Mobile (`mobile/`) và tính năng chat/tóm tắt Gemini AI (chỉ kiểm tra xử lý fallback khi không cấu hình `GEMINI_API_KEY`)

---

## 2. Phân công 5 thành viên theo Module

| Mã | Thành viên (Jira) | Vai trò | Module phụ trách | Web Routes chính | OpenAPI Spec |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **TV1** | **Gia Huy 1** | QA Lead / Scrum Master | Auth, Phân quyền (RBAC 4 vai trò) & Admin | `/login`, `/register`, `/forgot-password`, `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`, `/profile`, `/admin/*` | `docs/04-api/openapi/auth.yaml` |
| **TV2** | **Nguyễn Minh Trí** | QA Engineer | Gia phả, Cây gia phả & Tra cứu xưng hô | `/families`, `/members`, `/persons`, `/tree`, `/relationship` | `docs/04-api/openapi/genealogy.yaml` |
| **TV3** | **Hiệp Nguyễn** | QA Engineer | Cộng đồng, Bình luận & Kiểm duyệt nội dung | `/community`, `/kiem-duyet`, `/admin/kiem-duyet` | `docs/04-api/openapi/community-events.yaml` (Community) |
| **TV4** | **Hoàng Nguyễn Vũ** | QA Engineer | Sự kiện giỗ chạp, RSVP & Điểm danh | `/events` | `docs/04-api/openapi/community-events.yaml` (Events) |
| **TV5** | **Ngo Xuan Thang** | QA Engineer | Di sản, Danh bạ, Thống kê & Báo cáo | `/heritage/*`, `/directory`, `/search`, `/dashboard`, `/reports` | `docs/04-api/openapi/heritage-directory-dashboard.yaml` |

---

## 3. Cách tự dựng hệ thống chạy Local (chỉ cần Docker Desktop)

Cài **Docker Desktop** (Windows/macOS), mở PowerShell tại thư mục gốc repo `KCPM` và chạy:

```powershell
# 1) Tạo file .env từ mẫu
Copy-Item .env.example .env

# Sinh chuỗi JWT_SECRET ngẫu nhiên (copy dán vào biến JWT_SECRET trong .env)
[Convert]::ToBase64String((1..48 | ForEach-Object { Get-Random -Maximum 256 }))
# Lưu ý: mở file .env điền thêm POSTGRES_PASSWORD (VD: familyconnect123)
# Có thể để trống GEMINI_API_KEY

# 2) Build và khởi chạy db + backend + frontend (chờ 1-2 phút cho healthy)
docker compose --env-file .env up -d --build
docker compose ps

# 3) Nạp dữ liệu demo (dòng họ giả 53 người, 5 đời)
powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1
```

### Địa chỉ truy cập & Tài khoản demo
- **Web App:** http://localhost:3000
- **Backend API:** http://localhost:8080/api/v1
- **Swagger UI:** http://localhost:8080/swagger-ui.html
- **Mật khẩu chung tài khoản demo:** `Demo@2026`

| Vai trò | Email | Dùng để test |
| :--- | :--- | :--- |
| Trưởng họ (`BRANCH_ADMIN`) | `phuc@demo.familyconnect.vn` | Quản lý cả dòng họ, duyệt thành viên |
| Trưởng chi (`BRANCH_ADMIN`) | `hung@demo.familyconnect.vn` | Quản lý riêng Chi 3 (test phân quyền theo chi) |
| Thành viên (`MEMBER`) | `ha@demo.familyconnect.vn` | Thành viên đã xác minh (không được vào trang Admin) |
| Chờ duyệt (`GUEST`/Pending) | `tu@demo.familyconnect.vn` | Test luồng xin vào gia đình & chặn truy cập dữ liệu |
| Quản trị hệ thống (`SYSTEM_ADMIN`) | Theo `BOOTSTRAP_ADMIN_EMAIL` trong `.env` | Test toàn bộ `/admin/*` |

---

## 4. Quy ước Git & Liên kết Jira (BẮT BUỘC để ăn điểm quá trình)

1. **Tên nhánh (Branch):** gắn mã ticket Jira `TEST-<số>` ngay đầu tên nhánh:
   ```bash
   git checkout -b qa/TEST-12-auth-test-cases
   ```
2. **Nội dung Commit:** luôn bắt đầu bằng mã ticket Jira để Jira tự liên kết commit:
   ```bash
   git commit -m "TEST-12: Add black-box and RBAC test cases for Auth module"
   ```
3. **Pull Request:** tạo PR vào `main`, đặt tiêu đề có mã `TEST-<số>`, nhờ 1 thành viên khác review rồi merge.
4. **Cập nhật Jira đều trong tuần:**
   - **Thứ 2:** Họp Sprint Planning (15–30 phút), kéo task vào Sprint, bấm **Start Sprint**.
   - **Thứ 3–6:** Kéo thẻ từ `To Do` → `In Progress`, comment tiến độ + đính kèm ảnh chụp màn hình / kết quả test / tạo Bug thật khi thấy lỗi.
   - **Chủ nhật:** Kéo thẻ xong sang `Done`, họp Review/Retrospective (15 phút), bấm **Complete Sprint**.

---

## 5. Cấu trúc thư mục `qa/`

> 🤖 **Dùng AI Agent để làm nhanh theo từng tuần?** Xem ngay [qa/agent-guides/README.md](agent-guides/README.md) và file mission brief riêng cho từng người (`TV1.md` – `TV5.md`). File `AGENTS.md` (và `CLAUDE.md`) ở thư mục gốc repo sẽ tự động được nạp bởi Cursor, Antigravity, Claude Code, Codex, Copilot...

```text
qa/
├── README.md                              # Tài liệu này
├── agent-guides/
│   ├── README.md                          # Bộ Prompt mẫu copy-paste theo 5 tuần cho mọi AI Agent
│   └── TV1.md .. TV5.md                   # Hồ sơ nhiệm vụ + mã Jira TEST-xx riêng từng thành viên
├── jira/
│   ├── README.md                          # Hướng dẫn import Backlog CSV & nối GitHub vào Jira
│   ├── backlog-5-weeks.csv                # 6 Epics + 35 Tasks chia sẵn cho 5 tuần × 5 thành viên
│   ├── bug-report-template.md             # Mẫu mô tả Bug chuẩn cho Jira
│   └── weekly-scrum-checklist.md          # Checklist họp Scrum hàng tuần
├── test-plan/
│   └── test-plan.md                       # Kế hoạch kiểm thử tổng (IEEE 829)
├── test-cases/
│   ├── TEMPLATE_test-cases.csv            # Mẫu file Test Case (mở bằng Excel / Google Sheets)
│   ├── M1_auth-rbac/README.md             # Hướng dẫn & danh sách API/Route cho TV1
│   ├── M2_genealogy/README.md             # Hướng dẫn & danh sách API/Route cho TV2
│   ├── M3_community/README.md             # Hướng dẫn & danh sách API/Route cho TV3
│   ├── M4_events/README.md                # Hướng dẫn & danh sách API/Route cho TV4
│   └── M5_heritage-dashboard/README.md    # Hướng dẫn & danh sách API/Route cho TV5
├── postman/
│   └── README.md                          # Hướng dẫn API Testing (Postman + Newman)
├── e2e/
│   └── README.md                          # Hướng dẫn Automation E2E Web (Playwright)
├── performance/
│   └── README.md                          # Hướng dẫn Performance Test (k6 / JMeter)
└── reports/
    ├── TEMPLATE_test-summary-report.md    # Mẫu báo cáo tổng kết cuối môn (Tuần 5)
    └── weekly/
        ├── MEMBER_NOTE_TEMPLATE.md        # Mẫu note hàng tuần + Nhật ký AI + Quick Demo cho từng thành viên
        └── sprint-1/
            ├── TV1_note.md .. TV5_note.md # Note từng thành viên cuối mỗi Sprint
            └── WEEKLY_REPORT_SPRINT_1_v1.0.md # Báo cáo tổng hợp tuần có phân biệt Version (v1.0, v1.1...)
```
