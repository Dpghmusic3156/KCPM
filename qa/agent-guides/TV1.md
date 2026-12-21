# Mission Brief — TV1: Gia Huy 1 (QA Lead / Module 1: Auth, RBAC & Admin)

> **Prompt nhanh để giao cho AI Agent:**
> ```text
> Đọc AGENTS.md và qa/agent-guides/TV1.md. Tôi là TV1 (QA Lead, phụ trách Module 1: Auth, RBAC & Admin). Hãy giúp tôi thực hiện nhiệm vụ cho ticket [điền mã TEST-xx] theo đúng chuẩn và lưu kết quả vào đúng đường dẫn quy định.
> ```

---

## 1. Phạm vi phụ trách
- **Epic Jira:** [`TEST-1`](https://giahuy552345.atlassian.net/browse/TEST-1) (Setup/Test Plan/Report) và [`TEST-2`](https://giahuy552345.atlassian.net/browse/TEST-2) (Module 1: Auth, RBAC & Admin)
- **Web Routes (`http://localhost:3000`):** `/login`, `/register`, `/forgot-password`, `/profile`, `/join-family`, `/pending-approval`, `/join-requests`, `/family-roles`, `/admin/nguoi-dung`, `/admin/nhat-ky`, `/admin/sao-luu`, `/admin/cau-hinh`
- **Tài liệu & mã nguồn AI Agent cần đọc trước:**
  - `docs/01-srs/use-cases/auth.md` và `docs/01-srs/privacy.md`
  - `docs/04-api/openapi/auth.yaml`
  - `backend/src/main/java/com/familyconnect/modules/auth/` và `backend/src/main/java/com/familyconnect/common/config/SecurityConfig.java`
  - `frontend/src/app/login/`, `register/`, `forgot-password/`, `join-family/`, `join-requests/`, `family-roles/`, `profile/`, `admin/`
  - Checklist chi tiết: `qa/test-cases/M1_auth-rbac/README.md`

---

## 2. Danh sách Ticket Jira theo 5 Sprint

| Sprint | Jira Key | Story Points | Nhiệm vụ chính | File đầu ra bắt buộc |
| :--- | :--- | :---: | :--- | :--- |
| **Sprint 1** | [`TEST-7`](https://giahuy552345.atlassian.net/browse/TEST-7) | 2 | Mời 5 TV vào Jira/GitHub, gán Assignee, nối **GitHub for Jira**, Start Sprint 1 | Ảnh chụp cấu hình gắn lên `TEST-7` |
| **Sprint 1** | [`TEST-8`](https://giahuy552345.atlassian.net/browse/TEST-8) | 3 | Rà soát & hoàn thiện Test Plan tổng (IEEE 829 — Web + Backend API) | `qa/test-plan/test-plan.md` |
| **Sprint 1** | [`TEST-9`](https://giahuy552345.atlassian.net/browse/TEST-9) | 2 | Dựng Docker local, chạy `seed-demo.ps1`, Smoke Test 4 role demo + `SYSTEM_ADMIN` | `qa/test-cases/M1_auth-rbac/smoke-checklist.md` + ảnh chụp lên `TEST-9` |
| **Sprint 2** | [`TEST-14`](https://giahuy552345.atlassian.net/browse/TEST-14) | 5 | Thiết kế 25–30 Test Case Black-box (EP/BVA + Ma trận RBAC 4 vai trò) | `qa/test-cases/M1_auth-rbac/M1_auth-rbac_test-cases.csv` |
| **Sprint 2** | [`TEST-15`](https://giahuy552345.atlassian.net/browse/TEST-15) | 3 | Chạy Manual Test Web trên `localhost:3000`, cập nhật Pass/Fail & log Bug lên Jira | Cập nhật CSV + tạo Jira `Bug` (kèm ảnh) |
| **Sprint 3** | [`TEST-24`](https://giahuy552345.atlassian.net/browse/TEST-24) | 5 | Tạo Postman Environment chung & API Test Collection cho `auth.yaml` (200/400/401/403/404, refresh token 1 lần, rate limit) | `qa/postman/local.postman_environment.json` & `qa/postman/M1_auth.postman_collection.json` |
| **Sprint 3** | [`TEST-29`](https://giahuy552345.atlassian.net/browse/TEST-29) | 3 | Chạy tổng hợp 5 Postman Collection bằng Newman & xuất báo cáo HTML | `qa/reports/newman-summary.html` + ảnh chụp lên `TEST-29` |
| **Sprint 4** | [`TEST-30`](https://giahuy552345.atlassian.net/browse/TEST-30) | 5 | Khởi tạo khung Playwright E2E (`qa/e2e/`) & viết tối thiểu 2 spec E2E Auth/RBAC | `qa/e2e/package.json`, `playwright.config.ts`, `qa/e2e/tests/M1_auth-rbac.spec.ts` |
| **Sprint 5** | [`TEST-37`](https://giahuy552345.atlassian.net/browse/TEST-37) | 5 | Chạy Regression Module 1 & tổng hợp báo cáo cuối từ cả 5 thành viên | `qa/reports/test-summary-report.md` |
| **Sprint 5** | [`TEST-42`](https://giahuy552345.atlassian.net/browse/TEST-42) | 3 | Rà soát sạch 5 Sprint Jira, Burndown Chart, đóng Sprint 5 & chuẩn bị Slide/Demo | `qa/reports/sprint-notes.md` + Slide bảo vệ |

---

## 3. Trọng tâm kỹ thuật để AI Agent không bỏ sót
- **RBAC Matrix:** Kiểm tra chéo đầy đủ 4 vai trò (`GUEST/Pending`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`) trên cả UI lẫn API `/admin/*`.
- **Single-use Refresh Token:** Sau khi gọi `POST /api/v1/auth/refresh` thành công, gọi lại bằng refresh token cũ phải bị từ chối.
- **Login Rate Limit:** Xem `application.yml` (`login-rate-limit-per-minute: 5`) — viết test case thử đăng nhập sai liên tiếp > 5 lần/phút kiểm tra mã `429`.
- **Vai trò QA Lead:** Tạo trước `qa/postman/local.postman_environment.json` (đầu Sprint 3) và `qa/e2e/` Playwright config (đầu Sprint 4) rồi merge vào `main` sớm để TV2–TV5 pull về dùng chung.

---

## 4. Definition of Done (Checklist trước khi kéo `Done` trên Jira)
- [ ] Làm trên nhánh `qa/TEST-<số>-...`, commit bắt đầu bằng `TEST-<số>: ...` và đã tạo PR merge vào `main`.
- [ ] Kết quả Pass/Fail là kết quả chạy thật trên môi trường local (không điền ảo).
- [ ] Đã comment cập nhật tiến độ + đính kèm ảnh chụp màn hình / file report trên thẻ Jira `TEST-<số>`.
