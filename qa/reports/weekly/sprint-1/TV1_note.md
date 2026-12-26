# Weekly Member Note — Sprint 1 (`TV1 — Gia Huy 1`)

- **Sprint:** Sprint 1 (Tuần 1: `21/12/2026` – `28/12/2026`)
- **Thành viên:** `TV1` — Gia Huy 1 (QA Lead / Scrum Master)
- **Module phụ trách:** Setup Jira/GitHub, Master Test Plan & Module 1 (Auth, RBAC & Admin)
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2026-12-26`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `3/3` thẻ (**100%**) | Story Points: `7/7` (**100%**)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-7`](https://giahuy552345.atlassian.net/browse/TEST-7) | Setup Jira Scrum Board (5 Sprint, 42 thẻ), mời 5 TV, nối GitHub for Jira & viết AI agent guides | `Done` | Commits `d6aa7f4`, `08e9439`, `dfaf95f` | `AGENTS.md`, `CLAUDE.md`, `qa/README.md`, `qa/agent-guides/TV1..TV5.md` |
| [`TEST-8`](https://giahuy552345.atlassian.net/browse/TEST-8) | Hoàn thiện Master Test Plan chuẩn IEEE 829 (`v1.1`) | `Done` | [PR #3](https://github.com/Dpghmusic3156/KCPM/pull/3) (merged `a68f878`) | `qa/test-plan/test-plan.md` |
| [`TEST-9`](https://giahuy552345.atlassian.net/browse/TEST-9) | Dựng Docker local, seed 53 người & Smoke Test Module Auth/RBAC/Admin | `Done` | [PR #2](https://github.com/Dpghmusic3156/KCPM/pull/2) (merged `5eb1413`) | `qa/test-cases/M1_auth-rbac/scope-analysis.md`, `run-smoke-test.ps1`, `smoke-checklist.md` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows 11 (WSL2 `3.0.5.0`) + Docker Desktop `4.103.0`, chạy `docker compose --env-file .env up -d --build --wait` lên đủ 3 container `healthy` (`familyconnect-db` pgvector:pg16, `familyconnect-backend` `:8080`, `familyconnect-frontend` `:3000`).
- **Các bước đã thực hiện & kiểm thử:**
  1. Tạo `.env` local (gitignore) với `JWT_SECRET` 64 ký tự và tài khoản `SYSTEM_ADMIN` (`admin@demo.familyconnect.vn`).
  2. Chạy `powershell -ExecutionPolicy Bypass -File docker\seed-demo.ps1` nạp thành công 8/8 bước (53 thành viên, 5 thế hệ, 4 chi họ, bài đăng, sự kiện, di sản).
  3. Viết và chạy script `qa/test-cases/M1_auth-rbac/run-smoke-test.ps1` kiểm thử tự động **15 hạng mục (`SMK-01` → `SMK-15`)**: sức khỏe backend, Swagger UI, trang Web `/login`, đăng nhập 4 tài khoản demo (`phuc`, `hung`, `ha`, `tu`) + `SYSTEM_ADMIN`, kiểm tra sai mật khẩu (`401 AUTH_001`), thiếu token (`401`), phân quyền RBAC trên `/admin/users` (`200` với `SYSTEM_ADMIN`, `403 PERM_001` với `MEMBER`/`BRANCH_ADMIN`) và cách ly dữ liệu tài khoản chờ duyệt `tu` (`GET /posts` trả `403 PERM_002`, `GET /families` trả `200 data: []`).
  4. Chụp 3 ảnh bằng chứng thật (Docker + kết quả 15/15 PASS, Swagger UI, Web Login) upload lên Jira `TEST-9`.
- **Kết quả thực tế:** **15/15 PASS (`100%`)**, chưa phát sinh lỗi Blocker cản trở môi trường.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log)
- **Công cụ AI đã dùng:** Antigravity (kết nối `twg` CLI với Jira Cloud `TEST` và `gh` CLI với GitHub `KCPM`).
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Thiết lập khung repo kiểm thử `qa/`, chia backlog 5 tuần cho 5 thành viên lên Jira `TEST`, viết tài liệu hướng dẫn AI cho cả nhóm (`AGENTS.md`, `TV1..TV5.md`).
  - Hỗ trợ xử lý lỗi cài đặt Docker Desktop / WSL2 trên Windows (`ExecError`), viết script Smoke Test tự động cho `TEST-9`, hoàn thiện Test Plan chuẩn IEEE 829 cho `TEST-8`, và hỗ trợ review các PR (`PR #1`, `PR #4`, `PR #5`) của thành viên.
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - AI kiểm tra repo gốc phát hiện lịch sử git cũ bị GitHub Push Protection chặn do từng lộ GCP API key ở commit `799ab811` → đề xuất tạo snapshot sạch không mang lịch sử lộ secret.
  - AI chẩn đoán lỗi `wsl.exe --version` báo `The file cannot be accessed by the system` do thiếu gói MSI WSL2 và cài đặt bản Microsoft WSL `3.0.5.0` MSI thành công.
  - Khi chạy Smoke Test lần 1 (`13/14 PASS`), AI phát hiện `SMK-14` (`tu` gọi `GET /families`) trả HTTP `200` thay vì `403 PERM_002` như giả định ban đầu. AI gọi kiểm chứng trực tiếp response thực tế trên `/families`, `/posts`, `/persons`, `/tree` và xác nhận: `/families` trả `200` với mảng rỗng `[]` (không lộ dữ liệu), còn `/posts`, `/persons`, `/tree` đều chặn đúng `403 PERM_002`.
  - AI giúp rà soát diff từng PR của TV2, TV4, TV5 và chỉ ra điểm thiếu (VD: PR #1 ban đầu mới 16 dòng thiếu endpoints/ảnh; PR #4 lệch 1 dấu `|` bảng Markdown và trống mô tả PR; phân tích hướng xử lý 2 câu hỏi nghiệp vụ `BR-EVT-03` của TV4).
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - Kiểm tra lại file `smoke-checklist.md` sau lần chạy đầu và sửa lỗi nội suy biến PowerShell (`$a.ExpectStatus` hiển thị sai thành `System.Collections.Hashtable.ExpectStatus`), sau đó chạy lại ra báo cáo sạch 15/15 PASS.
  - Điều chỉnh văn phong comment review trên Jira `TEST-10` cho ngắn gọn, đi thẳng vào vấn đề đúng phong cách nhóm; tự kiểm tra trực tiếp 3 ảnh chụp màn hình (Swagger UI, Web `/login`, terminal Docker) trước khi đính kèm lên Jira và trực tiếp bấm duyệt/merge PR trên GitHub.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
- **1 test tiêu biểu để show:** **`SMK-11` → `SMK-15` (Kiểm thử phân quyền RBAC 4 vai trò trên Module Auth/Admin)**
- **Mở nhanh ở đâu:**
  - File báo cáo & script: `qa/test-cases/M1_auth-rbac/smoke-checklist.md` (dòng 23–27) và `qa/test-cases/M1_auth-rbac/run-smoke-test.ps1` (dòng 116–155)
  - Bằng chứng trên Jira: [`TEST-9`](https://giahuy552345.atlassian.net/browse/TEST-9) — 3 ảnh đính kèm (`TEST-9_docker-and-smoke.png`, `TEST-9_swagger-ui.png`, `TEST-9_web-login.png`)
  - Cách chạy lại live trước thầy (5 giây):
    ```powershell
    powershell -ExecutionPolicy Bypass -File qa\test-cases\M1_auth-rbac\run-smoke-test.ps1
    ```
- **Câu trả lời 2 dòng nếu thầy hỏi "tại sao Pass?":**
  - Theo SRS `auth.md` mục 4.3, `SYSTEM_ADMIN` mới được gọi `/api/v1/admin/users` (`200`), còn `MEMBER` (`ha`) và `BRANCH_ADMIN` (`phuc`) phải bị chặn `403 PERM_001`; tài khoản chưa duyệt (`tu`) gọi dữ liệu gia đình (`/posts`) bị chặn `403 PERM_002` và `GET /families` trả danh sách rỗng `[]` không rò dữ liệu — chạy thật khớp 100% nên PASS.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 2: `29/12 – 04/01`)
- **Mã Jira tuần tới:** [`TEST-14`](https://giahuy552345.atlassian.net/browse/TEST-14) (5 pts) và [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15) (3 pts)
- **Kế hoạch cụ thể:**
  - Thiết kế 25–30 Test Case Black-box (`EP`, `BVA`, `Decision Table` cho 4 role) vào `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv` (tập trung: đăng ký tuổi < 16, rate limit đăng nhập 5 lần/phút `429`, xoay vòng refresh token dùng 1 lần, luồng duyệt `tu@demo`, chống tự khóa `SYSTEM_ADMIN` `409 ADM_001`).
  - Thực thi Manual Test trên Web `http://localhost:3000`, ghi nhận Pass/Fail thật và log Bug lên Jira nếu phát hiện lỗi; đồng thời review PR test case của TV2–TV5.
