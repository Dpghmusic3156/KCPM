# Kế hoạch Kiểm thử Tổng thể (Master Test Plan — IEEE 829) — FamilyConnect

- **Mã tài liệu:** `TP-KCPM-FC-001`
- **Phiên bản:** `1.1` (Hoàn thiện Sprint 1 — Ticket [`TEST-8`](https://giahuy552345.atlassian.net/browse/TEST-8))
- **Ngày cập nhật:** `2026-12-23`
- **Hệ thống kiểm thử (SUT):** FamilyConnect — Nền tảng Cộng đồng Gia đình số (`Next.js 15` + `Spring Boot 3.3` + `PostgreSQL 16 pgvector`)
- **Thời gian thực hiện:** 5 tuần (5 Sprint Scrum, mỗi Sprint = 7 ngày, bắt đầu `21/12/2026`)
- **Nhóm thực hiện:**
  - `TV1` — **Gia Huy 1** (QA Lead / Scrum Master, Module 1: Auth, RBAC & Admin)
  - `TV2` — **Nguyễn Minh Trí** (Module 2: Gia phả, Cây gia phả & Tra cứu xưng hô)
  - `TV3` — **Hiệp Nguyễn** (Module 3: Cộng đồng, Bình luận & Kiểm duyệt)
  - `TV4` — **Hoàng Nguyễn Vũ** (Module 4: Sự kiện giỗ chạp, RSVP & Điểm danh)
  - `TV5` — **Ngo Xuan Thang** (Module 5: Di sản, Danh bạ, Dashboard & Performance)
- **Công cụ quản lý:** Jira Cloud (`https://giahuy552345.atlassian.net/jira/software/projects/TEST`) + GitHub (`https://github.com/Dpghmusic3156/KCPM`, đã tích hợp *GitHub for Jira*)

---

## 1. Tài liệu tham chiếu (References)
1. Đặc tả yêu cầu phần mềm: `docs/01-srs/srs.md`, `docs/01-srs/privacy.md`
2. Đặc tả Use Case từng module: `docs/01-srs/use-cases/auth.md`, `genealogy.md`, `community-events.md`, `heritage-directory-dashboard.md`
3. Đặc tả API OpenAPI 3.0.3: `docs/04-api/conventions.md`, `docs/04-api/openapi/{auth,genealogy,community-events,heritage-directory-dashboard}.yaml`
4. Kiến trúc hệ thống & cơ sở dữ liệu: `docs/02-design/architecture.md`, `docs/03-database/`
5. Quy trình làm việc nhóm QA: `AGENTS.md`, `qa/README.md`, `qa/jira/weekly-scrum-checklist.md`

> **Nguyên tắc độc lập kiểm thử:** Toàn bộ sản phẩm kiểm thử mới của nhóm được lưu riêng trong thư mục `qa/`, **không tái sử dụng hay chỉnh sửa** tài liệu kiểm thử cũ trong `docs/06-test/`.

---

## 2. Mục tiêu kiểm thử (Test Objectives)
1. Xác minh các chức năng cốt lõi trên **Web Frontend** (`Next.js 15`, `:3000`) và **Backend REST API** (`Spring Boot 3.3`, `:8080/api/v1`) vận hành đúng đặc tả SRS và OpenAPI (envelope chuẩn `{ success, data, error }`).
2. Kiểm tra chặt chẽ cơ chế **xác thực (JWT + Single-use Refresh Token)** và **phân quyền 4 vai trò (RBAC)**: `GUEST`, `MEMBER` (Chưa duyệt vs Đã duyệt), `BRANCH_ADMIN` (Trưởng chi vs Trưởng họ), `SYSTEM_ADMIN` nhằm ngăn rò rỉ dữ liệu gia đình trái phép (NFR-13).
3. Kiểm chứng các nghiệp vụ phức tạp có rủi ro lỗi cao: tính toàn vẹn đồ thị gia phả (chống vòng lặp, biên ngày tháng), thuật toán tra cứu xưng hô Việt Nam, phạm vi hiển thị bài đăng (Visibility), nhất quán số lượng RSVP, tìm kiếm danh bạ tiếng Việt không dấu và xuất báo cáo CSV/PDF.
4. Phát hiện, báo lỗi đầy đủ bằng chứng (Bug ticket trên Jira kèm bước tái hiện + ảnh/response) và xây dựng bộ kiểm thử tự động (**Postman/Newman API** + **Playwright Web E2E**) phục vụ Regression Testing.

---

## 3. Phạm vi kiểm thử (Test Scope)

### 3.1 Hạng mục Trong phạm vi (Features to be Tested — In-Scope)

| Module | Phụ trách | Epic Jira | Web Routes chính (`:3000`) | OpenAPI Spec (`/api/v1`) | Mục tiêu Test Case (Sprint 2) |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **M1: Auth, RBAC & Admin** | TV1 — Gia Huy 1 | `TEST-2` | `/login`, `/register`, `/forgot-password`, `/profile`, `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`, `/admin/*` | `auth.yaml` (28 endpoints) | 25–30 |
| **M2: Gia phả & Xưng hô** | TV2 — Nguyễn Minh Trí | `TEST-3` | `/families`, `/members`, `/persons`, `/tree`, `/relationship` | `genealogy.yaml` (24 endpoints) | 25–30 |
| **M3: Cộng đồng & Kiểm duyệt** | TV3 — Hiệp Nguyễn | `TEST-4` | `/community`, `/kiem-duyet`, `/admin/kiem-duyet` | `community-events.yaml` (phần Community, 21 endpoints) | 20–25 |
| **M4: Sự kiện & RSVP** | TV4 — Hoàng Nguyễn Vũ | `TEST-5` | `/events` | `community-events.yaml` (phần Events, 11 endpoints) | 20–25 |
| **M5: Di sản, Danh bạ & Dashboard** | TV5 — Ngo Xuan Thang | `TEST-6` | `/heritage/*`, `/directory`, `/search`, `/dashboard`, `/reports` | `heritage-directory-dashboard.yaml` (16 endpoints) | 20–25 |
| **Tổng cộng** | **5 thành viên** | **6 Epics** | **25+ màn hình Web** | **~100 endpoints REST** | **110–135 Test Cases** |

**Kiểm thử phi chức năng trong phạm vi:**
- **Hiệu năng (Performance — `TEST-35`):** Đo tải nhẹ (`10` / `30` / `50` VU) đối chiếu NFR-12 (`GET /families/{id}/tree` p95 < 1.000 ms, `GET /posts`, `GET /directory/members` error rate < 1%).
- **Quyền riêng tư & Bảo mật cơ bản (NFR-13):** Kiểm tra RBAC, IDOR (sửa/xóa tài nguyên người khác), rate limit đăng nhập (`429 RATE_001`), escape XSS cơ bản ở bài đăng/bình luận.

### 3.2 Hạng mục Ngoài phạm vi (Features NOT to be Tested — Out-of-Scope)
- Ứng dụng di động Android/Expo (`mobile/`).
- Đánh giá chất lượng trả lời/RAG của mô hình Gemini AI do phụ thuộc `GEMINI_API_KEY` trả phí bên ngoài *(chỉ kiểm tra 2 test case negative fallback tại `TEST-36` khi `GEMINI_API_KEY` để trống để đảm bảo UI/API không crash 500)*.
- Triển khai High Availability 2 backend sau Nginx (`docker-compose.ha.yml`) và kiểm thử xâm nhập chuyên sâu (Penetration Testing).

---

## 4. Chiến lược, Mức độ & Kỹ thuật kiểm thử (Test Approach)

### 4.1 Các mức độ & loại kiểm thử

| Loại kiểm thử | Mục đích | Kỹ thuật áp dụng | Công cụ | Sprint |
| :--- | :--- | :--- | :--- | :---: |
| **Smoke Testing** | Xác minh hệ thống sống còn sau khi dựng Docker & seed dữ liệu | Happy path + RBAC tối thiểu (`15/15 PASS` tại `TEST-9`) | PowerShell script + Swagger UI + Edge/Chrome | Sprint 1 |
| **Manual Functional (Web)** | Kiểm tra sâu nghiệp vụ UI/UX, form validation, hiển thị & phân quyền | Phân vùng tương đương (**EP**), Giá trị biên (**BVA**), Bảng quyết định (**Decision Table**), Đoán lỗi (**Error Guessing**) | Trình duyệt + DevTools + CSV Test Case (`TEMPLATE_test-cases.csv`) | Sprint 2 |
| **Backend API Testing** | Kiểm chứng trực tiếp contract OpenAPI, mã HTTP (`200/201/400/401/403/404/409/429`), schema `{success, data, error}`, IDOR/RBAC | Boundary/Negative payloads + Automated Assertions (`pm.test`) | Postman v2.1 + Newman (`htmlextra` report) | Sprint 3 |
| **E2E Web Automation** | Tự động hóa tối thiểu 10 luồng người dùng trọng yếu xuyên suốt FE → BE → DB | End-to-End Critical Path | Playwright (TypeScript, Chromium) | Sprint 4 |
| **Performance Testing** | Đánh giá độ trễ p95, throughput & error rate dưới tải đồng thời | Load Testing (ramp-up VU) | k6 hoặc Apache JMeter | Sprint 4 |
| **Retest & Regression** | Xác minh lại lỗi đã xử lý & chạy lại toàn bộ suite tự động trước khi kết môn | Automated Regression (Newman + Playwright) + Manual critical | Postman + Playwright + Jira | Sprint 4–5 |

### 4.2 Ma trận kiểm thử phân quyền trọng tâm (RBAC Test Matrix)

| Nhóm chức năng / API | `GUEST` (Chưa login) | `MEMBER` (Chờ duyệt — `tu`) | `MEMBER` (Đã duyệt — `ha`) | `BRANCH_ADMIN` (Trưởng chi — `hung`) | `BRANCH_ADMIN` (Trưởng họ — `phuc`) | `SYSTEM_ADMIN` (`admin`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Đăng ký / Đăng nhập (`/users`, `/auth/login`) | Cho phép | Cho phép | Cho phép | Cho phép | Cho phép | Cho phép |
| Hồ sơ cá nhân (`/users/me`, `/users/me/membership`) | `401` | Cho phép | Cho phép | Cho phép | Cho phép | Cho phép |
| Xin vào gia đình (`POST /join-requests`) | `401` | Cho phép | `409 AUTH_005` | `409 AUTH_005` | `409 AUTH_005` | `403 PERM_001` |
| Xem dữ liệu gia đình (`/tree`, `/posts`, `/events`, `/directory`) | `401` | `403 PERM_002` | Cho phép (theo phạm vi) | Cho phép (theo phạm vi) | Toàn dòng họ | Cho phép |
| Duyệt yêu cầu tham gia (`PATCH /join-requests/{id}`) | `401` | `403` | `403 PERM_001` | Trong chi quản lý | Toàn dòng họ | Mọi dòng họ |
| Bổ nhiệm Trưởng chi (`PUT /families/{id}/accounts/{uid}`) | `401` | `403` | `403 PERM_001` | `403 PERM_001` | Toàn dòng họ | Cho phép |
| Thống kê & Xuất báo cáo (`/dashboard`, `/reports`) | `401` | `403` | `403 PERM_001` | Trong chi / dòng họ | Toàn dòng họ | Cho phép |
| Quản trị hệ thống (`/admin/users`, `/audit-logs`, `/backups`, `/configs`) | `401` | `403` | `403 PERM_001` | `403 PERM_001` | `403 PERM_001` | Cho phép (`200`) |

---

## 5. Môi trường & Dữ liệu kiểm thử (Test Environment & Test Data)
- **Môi trường chuẩn (Local Docker):** Docker Desktop (WSL2) chạy `docker-compose.yml` gồm 3 container `healthy`:
  - `familyconnect-db`: `pgvector/pgvector:pg16` (`127.0.0.1:5432`)
  - `familyconnect-backend`: Spring Boot 3.3 / Java 17 (`http://localhost:8080`, Swagger `http://localhost:8080/swagger-ui.html`)
  - `familyconnect-frontend`: Next.js 15 / React 19 (`http://localhost:3000`)
- **Môi trường dự phòng (Cloud):** GitHub Codespaces (yêu cầu chuyển port `8080` sang **Public** và cập nhật `CORS_ALLOWED_ORIGINS` khớp URL port `3000`).
- **Dữ liệu kiểm thử chuẩn:** Nạp qua `powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1` (53 thành viên giả, 5 thế hệ, 4 chi, đa dạng quan hệ nội/ngoại/con nuôi/con kế/ly hôn/đã mất, kèm bài đăng, sự kiện và di sản giả).
- **Tài khoản demo (mật khẩu chung `Demo@2026`, đã xác minh sống ở `TEST-9`):**
  - `phuc@demo.familyconnect.vn` (`BRANCH_ADMIN` — Trưởng họ)
  - `hung@demo.familyconnect.vn` (`BRANCH_ADMIN` — Trưởng chi 3)
  - `ha@demo.familyconnect.vn` (`MEMBER` — Đã xác minh)
  - `tu@demo.familyconnect.vn` (`MEMBER` — Chờ duyệt `PENDING`)
  - `admin@demo.familyconnect.vn` (`SYSTEM_ADMIN` — theo `BOOTSTRAP_ADMIN_*` trong `.env`)
- **Trình duyệt & Độ phân giải:** Microsoft Edge & Google Chrome phiên bản mới nhất (`1366×768` / `1440×900` / `1920×1080` + kiểm tra responsive `390×844`).

---

## 6. Lịch trình 5 Sprint & Phân công trên Jira (`TEST`)

| Sprint | Thời gian | Sprint Goal | Mã Ticket Jira | Sản phẩm bàn giao chính |
| :--- | :--- | :--- | :--- | :--- |
| **Sprint 1 (Tuần 1)** | `21/12 – 28/12` | Setup Docker, Jira/GitHub, phân tích SRS/OpenAPI & Test Plan | `TEST-7` → `TEST-13` (7 thẻ) | `test-plan.md`, `scope-analysis.md` (M1–M5), `smoke-checklist.md` (15/15 PASS), ảnh bằng chứng |
| **Sprint 2 (Tuần 2)** | `29/12 – 04/01` | Thiết kế Test Case Black-box/RBAC & Manual Test đợt 1 + log Bug | `TEST-14` → `TEST-23` (10 thẻ) | 5 file `M<x>_*_test-cases.csv` (110–135 cases), danh sách Jira `Bug` có ảnh/steps |
| **Sprint 3 (Tuần 3)** | `05/01 – 11/01` | Backend API Testing (Postman/Newman) cho toàn bộ 5 module | `TEST-24` → `TEST-29` (6 thẻ) | `local.postman_environment.json`, 5 file `.postman_collection.json`, báo cáo Newman HTML |
| **Sprint 4 (Tuần 4)** | `12/01 – 18/01` | Automation E2E Playwright, Performance Test & Retest Bug | `TEST-30` → `TEST-36` (7 thẻ) | Dự án `qa/e2e/` (5 file `.spec.ts`, ≥10 kịch bản), `qa/performance/` report, kết quả Retest |
| **Sprint 5 (Tuần 5)** | `19/01 – 25/01` | Regression cuối, tổng hợp Test Summary Report & bảo vệ môn | `TEST-37` → `TEST-42` (6 thẻ) | `qa/reports/test-summary-report.md`, biểu đồ thống kê, đóng Sprint 5 & Slide demo |

---

## 7. Tiêu chí Vào / Ra & Tạm dừng / Tiếp tục (IEEE 829 Criteria)

### 7.1 Tiêu chí Bắt đầu (Entry Criteria)
- 3 container Docker (`db`, `backend`, `frontend`) đạt trạng thái `healthy`.
- Script `docker/seed-demo.ps1` chạy hoàn tất 8/8 bước và Smoke Test (`TEST-9`) đạt 100% PASS.
- Tài liệu SRS và OpenAPI tương ứng module đã được rà soát (`scope-analysis.md`).

### 7.2 Tiêu chí Kết thúc (Exit Criteria)
- 100% test case mức `Highest` / `High` và ≥ 90% tổng số test case đã được thực thi trên môi trường thật.
- 100% Bug phát hiện đã được ghi nhận trên Jira theo đúng mẫu `qa/jira/bug-report-template.md`, phân loại rõ Severity/Priority và có bằng chứng.
- Không còn lỗi `Highest (Blocker/Critical)` nào chưa được phân tích rủi ro trong `test-summary-report.md`.
- 5 bộ Postman Collection và 5 file Playwright E2E chạy được ổn định, đã merge vào nhánh `main` của repo `KCPM`.

### 7.3 Tiêu chí Tạm dừng & Tiếp tục (Suspension & Resumption Criteria)
- **Tạm dừng (Suspend):** Dừng thực thi test trên module khi xảy ra lỗi chặn đường sống còn (VD: container backend crash liên tục, lỗi 500 trên `POST /auth/login` khiến không thể đăng nhập, hoặc DB seed hỏng dữ liệu).
- **Tiếp tục (Resume):** Chỉ tiếp tục khi môi trường Docker đã được dựng lại sạch (`docker compose down -v` → `up -d` → chạy lại `seed-demo.ps1`) và Smoke Test đạt PASS trở lại.

---

## 8. Quy trình Quản lý Lỗi & Phân loại Severity (Defect Management)

**Vòng đời Bug trên Jira (`TEST`):** `To Do` (New/Open) → `In Progress` (Đang điều tra / Fix nếu nhóm chọn sửa) → `In Review` (Chờ Retest) → `Done` (Verified / Closed — hoặc ghi chú Known Issue nếu không sửa code gốc của môn trước).

| Mức độ (Priority/Severity) | Định nghĩa | Ví dụ cụ thể trên FamilyConnect |
| :--- | :--- | :--- |
| **Highest (Blocker / Critical)** | Crash ứng dụng, HTTP 500 ở luồng lõi, vượt quyền RBAC/rò rỉ dữ liệu gia đình, hỏng dữ liệu | `MEMBER` gọi được `/admin/users`; thành viên `PENDING` xem được cây gia phả; đăng nhập trả 500 |
| **High (Major)** | Chức năng chính sai nghiệp vụ và không có cách lách | Tra cứu xưng hô nội/ngoại sai; duyệt yêu cầu tham gia không đổi trạng thái sang `APPROVED`; xuất PDF lỗi hỏng file |
| **Medium (Moderate)** | Lỗi chức năng phụ, thiếu validation input hoặc lệch đặc tả OpenAPI nhưng không crash | Cho nhập ngày mất trước ngày sinh; từ khóa `Post:` viết hoa sai chuẩn trong `community-events.yaml` |
| **Low (Minor / UI)** | Lỗi chính tả, lệch căn chỉnh giao diện nhỏ, thông báo lỗi chưa rõ ràng | Nút bị tràn lề ở màn 390px, nhãn hiển thị thiếu dấu tiếng Việt |

---

## 9. Đánh giá Rủi ro & Biện pháp Giảm thiểu (Risk Register)

| STT | Rủi ro | Mức ảnh hưởng | Biện pháp giảm thiểu |
| :---: | :--- | :---: | :--- |
| 1 | Thành viên cài Docker Desktop trên Windows gặp lỗi WSL2 (`ExecError`) hoặc cấu hình máy yếu | Cao | Đã xác minh cách fix bằng gói MSI WSL chính thức (`3.0.5+`); phương án dự phòng là chạy **GitHub Codespaces** (nhớ mở port `8080` Public & chỉnh `CORS_ALLOWED_ORIGINS`). |
| 2 | Dự án cũ đã có sẵn `docs/06-test/`, dễ gây hiểu nhầm khi giảng viên chấm công sức nhóm | Cao | Tách biệt hoàn toàn sản phẩm mới trong `qa/`, cấm AI/thành viên copy từ `docs/06-test/` (đã khóa luật trong `AGENTS.md`). |
| 3 | Thành viên dồn việc cuối tuần làm biểu đồ Burndown Chart bị gãy / trống log Jira | Cao | Áp dụng `qa/jira/weekly-scrum-checklist.md` (kéo `In Progress` giữa tuần, comment tiến độ, tích hợp **GitHub for Jira** theo mã `TEST-xx`). |
| 4 | Không có `GEMINI_API_KEY` trả phí để test module AI | Trung bình | Chốt rõ Out-of-Scope trong Test Plan; chỉ test fallback an toàn khi key rỗng (`TEST-36`). |
| 5 | Xung đột Git khi 5 người cùng nộp file test | Thấp | Mỗi thành viên làm trên nhánh riêng `qa/TEST-<số>-...` và chỉ sửa trong đúng thư mục `M<x>_...` của mình. |

---

## 10. Danh mục Sản phẩm Bàn giao (Test Deliverables)
1. **Kế hoạch kiểm thử tổng thể:** `qa/test-plan/test-plan.md` (tài liệu này)
2. **Phân tích phạm vi & Smoke Test:** `qa/test-cases/M1..M5/scope-analysis.md`, `qa/test-cases/M1_auth-rbac/smoke-checklist.md`
3. **Bộ Test Case Manual (5 module):** `qa/test-cases/M1..M5/M<x>_*_test-cases.csv`
4. **Bộ API Testing:** `qa/postman/local.postman_environment.json`, `qa/postman/M1..M5_*.postman_collection.json` & báo cáo Newman HTML
5. **Bộ Automation E2E & Performance:** `qa/e2e/tests/M1..M5_*.spec.ts`, `qa/performance/load-test.*` & `results-report.md`
6. **Hệ thống theo dõi lỗi & Scrum:** Bảng Jira `TEST` (5 Sprint đã đóng sạch, danh sách Bug có bằng chứng, liên kết PR GitHub)
7. **Báo cáo tổng kết cuối môn:** `qa/reports/test-summary-report.md` & Slide bảo vệ
