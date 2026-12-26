# Báo cáo Tiến độ Tuần — Sprint 1 (Weekly Report)

## Thông tin tài liệu & Lịch sử phiên bản (Version Control)

- **Mã tài liệu:** `WR-KCPM-S1`
- **Phiên bản hiện tại:** **`v1.0`** *(Bản tổng hợp Chiều Thứ 7 — Tuần 1)*
- **Sprint báo cáo:** `Sprint 1 (Tuần 1)` (`21/12/2026` – `28/12/2026`)
- **Dự án:** FamilyConnect (`KCPM`) — Phạm vi Web Frontend (`Next.js 15`) + Backend REST API (`Spring Boot 3.3`)
- **Người tổng hợp:** `TV1` — Gia Huy 1 (QA Lead)
- **Jira Board:** https://giahuy552345.atlassian.net/jira/software/projects/TEST/boards/3
- **GitHub Repo:** https://github.com/Dpghmusic3156/KCPM

| Phiên bản | Ngày | Người cập nhật | Nội dung thay đổi |
| :---: | :---: | :--- | :--- |
| **`v1.0`** | `2026-12-26` | TV1 — Gia Huy 1 | Khởi tạo báo cáo Sprint 1 trước buổi học Thứ 7 (`6/7` thẻ Done, đủ chi tiết TV1 + tổng hợp kết quả PR/Jira của TV2, TV4, TV5; chờ bổ sung `TVx_note.md` phần Nhật ký AI từ các thành viên & tiến độ TV3). |

---

## 1. Tỷ lệ hoàn thành Sprint 1 (Completion Rate)

- **Theo số lượng công việc (Work Items):** **`6 / 7` thẻ `Done` (`85.7%`)** — còn `1` thẻ `To Do` (`TEST-11` — TV3).
- **Theo Story Points:** **`16 / 19` điểm (`84.2%`)**.
- **Tổng số Pull Request trên GitHub:** `5` PR (5/5 đã merge: PR #1, #2, #3, #4, #5).

| Mã Jira | Thành viên | Module | Điểm | Trạng thái | Tỷ lệ cá nhân | PR / Bằng chứng |
| :--- | :--- | :--- | :---: | :---: | :---: | :--- |
| [`TEST-7`](https://giahuy552345.atlassian.net/browse/TEST-7) | TV1 — Gia Huy 1 | Setup Jira, GitHub & AI Guides | 2 | **Done** ✅ | **100%** (3/3 thẻ, 7/7 pts) | 3 commits linked Jira |
| [`TEST-8`](https://giahuy552345.atlassian.net/browse/TEST-8) | TV1 — Gia Huy 1 | Master Test Plan (IEEE 829 v1.1) | 3 | **Done** ✅ | *(nt)* | [PR #3](https://github.com/Dpghmusic3156/KCPM/pull/3) (merged) |
| [`TEST-9`](https://giahuy552345.atlassian.net/browse/TEST-9) | TV1 — Gia Huy 1 | Docker local & Smoke Test M1 | 2 | **Done** ✅ | *(nt)* | [PR #2](https://github.com/Dpghmusic3156/KCPM/pull/2) (merged) + 3 ảnh |
| [`TEST-10`](https://giahuy552345.atlassian.net/browse/TEST-10) | TV2 — Nguyễn Minh Trí | Docker local & Scope M2 (Gia phả) | 3 | **Done** ✅ | **100%** (1/1 thẻ, 3/3 pts) | [PR #1](https://github.com/Dpghmusic3156/KCPM/pull/1) (merged) + 2 ảnh |
| [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) | TV3 — Hiệp Nguyễn | Docker local & Scope M3 (Cộng đồng) | 3 | **To Do** ⚠️ | **0%** (0/1 thẻ, 0/3 pts) | Chưa có PR / ảnh *(hạn 28/12)* |
| [`TEST-12`](https://giahuy552345.atlassian.net/browse/TEST-12) | TV4 — Hoàng Nguyễn Vũ | Docker local & Scope M4 (Sự kiện) | 3 | **Done** ✅ | **100%** (1/1 thẻ, 3/3 pts) | [PR #5](https://github.com/Dpghmusic3156/KCPM/pull/5) (merged) + 4 ảnh |
| [`TEST-13`](https://giahuy552345.atlassian.net/browse/TEST-13) | TV5 — Ngo Xuan Thang | Docker local & Scope M5 (Di sản/Dashboard) | 3 | **Done** ✅ | **100%** (1/1 thẻ, 3/3 pts) | [PR #4](https://github.com/Dpghmusic3156/KCPM/pull/4) (merged) + 6 ảnh |

---

## 2. Chi tiết công việc từng thành viên, cách test & Nhật ký AI

### 2.1 TV1 — Gia Huy 1 (QA Lead / Module 1: Auth, RBAC & Admin)
- **Chi tiết đầy đủ:** Xem [TV1_note.md](TV1_note.md).
- **Đã làm & test như nào:**
  - Thiết lập Jira 5 Sprint (42 thẻ), tích hợp **GitHub for Jira**, tạo khung `AGENTS.md` + 5 file hướng dẫn `TV1..TV5.md`.
  - Hoàn thiện Master Test Plan chuẩn IEEE 829 (`qa/test-plan/test-plan.md`, v1.1).
  - Cài Docker Desktop (WSL 3.0.5), dựng 3 container `healthy`, seed 53 thành viên demo và chạy script tự động `run-smoke-test.ps1` đạt **15/15 PASS** (đăng nhập đủ 5 vai trò + kiểm tra RBAC `401`/`403 PERM_001`/`403 PERM_002`), đính kèm 3 ảnh lên `TEST-9`.
- **Nhật ký AI (tóm tắt):** Dùng Antigravity để tạo khung QA, chẩn đoán lỗi WSL2 và viết script Smoke Test. Khi chạy thật lần 1 (`13/14`), AI phát hiện `GET /families` với tài khoản `PENDING` (`tu`) trả `200 data: []` (không lộ dữ liệu) thay vì `403`, còn `GET /posts`/`/tree` trả `403 PERM_002` → thành viên tự kiểm chứng lại response thật, tách thành `SMK-14` & `SMK-15` và sửa lỗi format biến PowerShell trong report trước khi chạy lại ra `15/15 PASS`.

### 2.2 TV2 — Nguyễn Minh Trí (Module 2: Gia phả, Cây gia phả & Xưng hô)
- **Chi tiết đầy đủ:** *Chờ nộp `qa/reports/weekly/sprint-1/TV2_note.md` (sẽ cập nhật lên `v1.1`).*
- **Đã làm & test như nào (tổng hợp từ PR #1 & Jira `TEST-10`):**
  - Ban đầu thử chạy trên GitHub Codespaces nhưng bị cổng `8080` khóa `Private` gây `401` preflight `OPTIONS`; sau khi được review, đã chuyển sang dựng Docker local (`docker-compose.ha.yml`, 5/5 container `healthy`), chạy `seed-demo.ps1` nạp đủ 53 người / 5 đời / 4 chi và kiểm tra cây gia phả trên `localhost:3000`.
  - Viết `qa/test-cases/M2_genealogy/scope-analysis.md` (72 dòng, commit `fb3001e`): đủ 4 nhóm API từ `genealogy.yaml`, quy tắc `BR-GEN-01..30`, RBAC, mã lỗi `GEN_001`–`GEN_014` và phân bổ 28–29 Test Case cho Sprint 2. Đính kèm 2 ảnh lên `TEST-10`.
- **Nhật ký AI:** *[Chờ TV2 bổ sung cụ thể prompt, AI response và phần tự verify trong `TV2_note.md`]*.

### 2.3 TV3 — Hiệp Nguyễn (Module 3: Cộng đồng & Kiểm duyệt)
- **Trạng thái:** ⚠️ **Chưa hoàn thành** (`TEST-11` đang ở `To Do`, chưa có PR/ảnh).
- **Hành động xử lý:** Nhóm trưởng nhắc hoàn tất trước hạn đóng Sprint 1 (`28/12/2026`); nếu chưa kịp sẽ chuyển phần chưa xong sang Sprint 2 theo đúng quy tắc Scrum và ghi nhận vào Retrospective.

### 2.4 TV4 — Hoàng Nguyễn Vũ (Module 4: Sự kiện giỗ chạp, RSVP & Điểm danh)
- **Chi tiết đầy đủ:** *Chờ nộp `qa/reports/weekly/sprint-1/TV4_note.md` (sẽ cập nhật lên `v1.1`).*
- **Đã làm & test như nào (tổng hợp từ PR #5 & Jira `TEST-12`):**
  - Dựng Docker local 3 container `healthy`, seed 53 người, gắn 4 ảnh bằng chứng lên `TEST-12`.
  - Viết `qa/test-cases/M4_events/scope-analysis.md` (103 dòng): đủ 12 API endpoints, 8 quy tắc nghiệp vụ, 13 hạng mục kiểm thử (`EP`, `BVA`, `Decision Table`, `Error Guessing`).
  - Dùng thử thật giữa tài khoản `phuc` (`BRANCH_ADMIN`) và `ha` (`MEMBER`) trên `/events`: phát hiện 2 điểm đáng chú ý đã chốt với QA Lead để log Bug ở Sprint 2 (`BR-EVT-03` ẩn thời điểm điểm danh với `MEMBER`; hệ thống cho phép điểm danh trước ngày diễn ra sự kiện).
  - **Điểm tự kiểm chứng nổi bật:** Tự đối chiếu `community-events.yaml` và đính chính ghi chú `Post:` nằm ở `components/schemas` (hợp lệ), không bị AI dẫn hướng log bug sai.
- **Nhật ký AI:** *[Chờ TV4 bổ sung cụ thể công cụ AI, prompt và AI response trong `TV4_note.md`]*.

### 2.5 TV5 — Ngo Xuan Thang (Module 5: Di sản, Danh bạ, Dashboard & Reports)
- **Chi tiết đầy đủ:** *Chờ nộp `qa/reports/weekly/sprint-1/TV5_note.md` (sẽ cập nhật lên `v1.1`).*
- **Đã làm & test như nào (tổng hợp từ PR #4 & Jira `TEST-13`):**
  - Dựng Docker local, nạp dữ liệu demo, mở kiểm tra Web (`/heritage`, `/directory`, `/dashboard`, `/reports`) + Swagger UI và đính kèm 6 ảnh bằng chứng lên `TEST-13`.
  - Viết `qa/test-cases/M5_heritage-dashboard/scope-analysis.md` (185 dòng): đủ 23 API operations (11 paths), bảng mã lỗi (`401/403/400/404/409 HER_001/413/415`) và tiêu chí kiểm tra xuất CSV/PDF.
  - **Phát hiện lệch đặc tả nổi bật (Mục 7):** Chỉ ra 2 điểm mâu thuẫn thật giữa SRS và OpenAPI (`BR-DIR-03` quyền sửa hồ sơ đã gắn `user_id`; tham số `mediaId` khai báo nhầm sang `GET /heritage/stories` thay vì `GET /heritage/photos`).
- **Nhật ký AI:** *[Chờ TV5 bổ sung cụ thể công cụ AI, prompt và AI response trong `TV5_note.md`]*.

---

## 3. Bảng Tra cứu Nhanh để Show trực tiếp khi Giảng viên gọi (Quick Demo Index)

| Thành viên | Hạng mục / Test tiêu biểu sẵn sàng show | Đường dẫn mở ngay (GitHub / Local / Jira) |
| :--- | :--- | :--- |
| **TV1 — Gia Huy 1** | Smoke Test RBAC 4 vai trò (`SMK-01..15`, `15/15 PASS`) | `qa/test-cases/M1_auth-rbac/smoke-checklist.md` · Lệnh: `powershell -ExecutionPolicy Bypass -File qa\test-cases\M1_auth-rbac\run-smoke-test.ps1` · Jira `TEST-9` (3 ảnh) |
| **TV2 — Nguyễn Minh Trí** | Phân tích 24 API Gia phả, `BR-GEN-*` & cây gia phả 5 đời | `qa/test-cases/M2_genealogy/scope-analysis.md` · [PR #1](https://github.com/Dpghmusic3156/KCPM/pull/1) · Jira `TEST-10` (2 ảnh) |
| **TV3 — Hiệp Nguyễn** | *(Chưa nộp `TEST-11`)* | Jira `TEST-11` |
| **TV4 — Hoàng Nguyễn Vũ** | Dùng thử luồng Sự kiện/RSVP/Điểm danh & 2 điểm lệch `BR-EVT-03` | `qa/test-cases/M4_events/scope-analysis.md` (Mục 5 & 6) · [PR #5](https://github.com/Dpghmusic3156/KCPM/pull/5) · Jira `TEST-12` (4 ảnh) |
| **TV5 — Ngo Xuan Thang** | 23 API Di sản/Dashboard & 2 xung đột SRS vs OpenAPI (`BR-DIR-03`, `mediaId`) | `qa/test-cases/M5_heritage-dashboard/scope-analysis.md` (Mục 2 & 7) · [PR #4](https://github.com/Dpghmusic3156/KCPM/pull/4) · Jira `TEST-13` (6 ảnh) |

---

## 4. Kế hoạch dự định cho Sprint 2 (Tuần 2: `29/12/2026` – `04/01/2027`)

- **Sprint 2 Goal:** Thiết kế bộ **110–135 Test Case Black-box/RBAC** (`EP`, `BVA`, `Decision Table`, `Error Guessing`) cho đủ 5 module, thực thi **Manual Test đợt 1** trên Web `localhost:3000` và log **Bug thật** lên Jira (đủ bước tái hiện + ảnh chụp màn hình).
- **Tổng khối lượng Sprint 2:** `10` thẻ (`40` Story Points), chia đều 2 thẻ/thành viên (1 thẻ thiết kế Test Case + 1 thẻ chạy Manual Test & log Bug):

| Thành viên | Mã Jira Sprint 2 | Đầu việc dự kiến | Sản phẩm nộp (GitHub + Jira) |
| :--- | :--- | :--- | :--- |
| **TV1 — Gia Huy 1** | `TEST-14`, `TEST-15` (8 pts) | Viết 25–30 TC (EP/BVA + Ma trận RBAC 4 role) & chạy Manual Test Auth/Admin | `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv` + Jira Bugs + `TV1_note.md` |
| **TV2 — Nguyễn Minh Trí** | `TEST-16`, `TEST-17` (8 pts) | Viết 25–30 TC (ngày tháng BVA, chống vòng lặp, `/tree`, `/relationship`) & chạy Manual Test | `qa/test-cases/M2_genealogy/M2_genealogy_test-cases.csv` + Jira Bugs + `TV2_note.md` |
| **TV3 — Hiệp Nguyễn** | `TEST-18`, `TEST-19` (8 pts) | *(Hoàn thành nốt `TEST-11`)* + Viết 20–25 TC Cộng đồng/Visibility/Kiểm duyệt & chạy Manual Test | `qa/test-cases/M3_community/M3_community_test-cases.csv` + Jira Bugs + `TV3_note.md` |
| **TV4 — Hoàng Nguyễn Vũ** | `TEST-20`, `TEST-21` (8 pts) | Viết 20–25 TC Sự kiện/RSVP/Điểm danh/Ảnh & chạy Manual Test (log 2 Bug `BR-EVT-03` & điểm danh trước giờ) | `qa/test-cases/M4_events/M4_events_test-cases.csv` + Jira Bugs + `TV4_note.md` |
| **TV5 — Ngo Xuan Thang** | `TEST-22`, `TEST-23` (8 pts) | Viết 20–25 TC Di sản/Danh bạ không dấu/Dashboard/CSV-PDF & chạy Manual Test (kiểm chứng 2 lệch SRS/OpenAPI) | `qa/test-cases/M5_heritage-dashboard/M5_heritage-dashboard_test-cases.csv` + Jira Bugs + `TV5_note.md` |

- **Lịch chốt Weekly Report Sprint 2 (`v2.0`):** Các thành viên nộp `qa/reports/weekly/sprint-2/TVx_note.md` trước **22:00 Thứ 6 (`01/01/2027`)** để `TV1` tổng hợp `WEEKLY_REPORT_SPRINT_2_v2.0.md` trước buổi học **Chiều Thứ 7 (`02/01/2027`)**.
