# Mission Brief — TV5: Ngo Xuan Thang (Module 5: Di sản, Danh bạ, Dashboard & Performance)

> **Prompt nhanh để giao cho AI Agent:**
> ```text
> Đọc AGENTS.md và qa/agent-guides/TV5.md. Tôi là TV5 (phụ trách Module 5: Di sản, Danh bạ, Dashboard & Performance). Hãy giúp tôi thực hiện nhiệm vụ cho ticket [điền mã TEST-xx] theo đúng chuẩn và lưu kết quả vào đúng đường dẫn quy định.
> ```

---

## 1. Phạm vi phụ trách
- **Epic Jira:** [`TEST-6`](https://giahuy552345.atlassian.net/browse/TEST-6) (`[EPIC] Module 5 - Di sản, Danh bạ & Báo cáo`)
- **Web Routes (`http://localhost:3000`):** `/heritage`, `/heritage/photos`, `/heritage/documents`, `/directory`, `/search`, `/dashboard`, `/reports`
- **Tài liệu & mã nguồn AI Agent cần đọc trước:**
  - `docs/01-srs/use-cases/heritage-directory-dashboard.md` và NFR-12 trong `docs/01-srs/srs.md`
  - `docs/04-api/openapi/heritage-directory-dashboard.yaml`
  - `backend/src/main/java/com/familyconnect/modules/heritage/`, `directory/`, `dashboard/`
  - `frontend/src/app/heritage/`, `directory/`, `search/`, `dashboard/`, `reports/`
  - Checklist chi tiết: `qa/test-cases/M5_heritage-dashboard/README.md` và `qa/performance/README.md`

---

## 2. Danh sách Ticket Jira theo 5 Sprint

| Sprint | Jira Key | Story Points | Nhiệm vụ chính | File đầu ra bắt buộc |
| :--- | :--- | :---: | :--- | :--- |
| **Sprint 1** | [`TEST-13`](https://giahuy552345.atlassian.net/browse/TEST-13) | 3 | Dựng Docker local + seed demo, phân tích SRS/OpenAPI `heritage-directory-dashboard.yaml` & lập checklist phạm vi test | `qa/test-cases/M5_heritage-dashboard/scope-analysis.md` + ảnh chụp chạy app lên `TEST-13` |
| **Sprint 2** | [`TEST-22`](https://giahuy552345.atlassian.net/browse/TEST-22) | 5 | Thiết kế 20–25 Test Case Black-box cho tài liệu PDF/câu chuyện/ảnh/người tiêu biểu, tìm kiếm danh bạ không dấu, dashboard & xuất CSV/PDF | `qa/test-cases/M5_heritage-dashboard/M5_heritage-dashboard_test-cases.csv` |
| **Sprint 2** | [`TEST-23`](https://giahuy552345.atlassian.net/browse/TEST-23) | 3 | Chạy Manual Test Web (gồm mở kiểm tra file CSV/PDF xuất ra) & log Jira Bug | Cập nhật CSV + tạo Jira `Bug` (kèm ảnh) |
| **Sprint 3** | [`TEST-28`](https://giahuy552345.atlassian.net/browse/TEST-28) | 5 | Viết Postman API Test Collection cho `heritage-directory-dashboard.yaml` (directory, profiles, heritage CRUD, statistics, export CSV/PDF, 403 RBAC) | `qa/postman/M5_heritage_dashboard.postman_collection.json` |
| **Sprint 4** | [`TEST-34`](https://giahuy552345.atlassian.net/browse/TEST-34) | 4 | Viết tối thiểu 2 kịch bản Playwright E2E: (1) tìm kiếm không dấu trên `/directory`, (2) mở `/dashboard` & `/reports` bằng `BRANCH_ADMIN` | `qa/e2e/tests/M5_heritage-dashboard.spec.ts` |
| **Sprint 4** | [`TEST-35`](https://giahuy552345.atlassian.net/browse/TEST-35) | 3 | Chạy Performance Test (k6 hoặc JMeter) cho các API trọng yếu (`/tree`, `/posts`, `/directory/members`), đối chiếu NFR-12 (< 1s) | `qa/performance/load-test.js` (hoặc `.jmx`) + `qa/performance/results-report.md` |
| **Sprint 5** | [`TEST-41`](https://giahuy552345.atlassian.net/browse/TEST-41) | 4 | Chạy Regression cuối Module 5 & tổng hợp bảng/biểu đồ số liệu toàn dự án (Pass/Fail, Bug theo Severity) đưa vào báo cáo & slide | Cập nhật CSV + biểu đồ số liệu gửi TV1 & gắn lên `TEST-41` |

---

## 3. Trọng tâm kỹ thuật để AI Agent không bỏ sót
- **Tìm kiếm tiếng Việt không dấu (`/directory`):** Test cặp có dấu vs không dấu (`"Nguyễn"` vs `"Nguyen"`, `"Hà Nội"` vs `"Ha Noi"`), lọc kết hợp nhiều tiêu chí, ký tự đặc biệt (`%`, `_`, `'`).
- **Kiểm tra nội dung file Export (CSV/PDF):** Không chỉ check HTTP 200 — phải kiểm tra `Content-Type`, dung lượng > 0, mở file kiểm tra font tiếng Việt UTF-8 và đối chiếu số dòng với dữ liệu 53 người sau seed.
- **Phân quyền Dashboard/Reports:** Dùng token `MEMBER` (`ha@demo.familyconnect.vn`) truy cập `/dashboard`, `/reports` và gọi `GET /api/v1/dashboard/statistics` — bắt buộc bị chặn (`403`).
- **Performance Test (`TEST-35`):** Chỉ tham khảo cách cấu hình trong `docker/perf/`, phải tự viết kịch bản mới trong `qa/performance/` và ghi số liệu chạy thật trên máy bạn (`p90`, `p95`, `throughput`, `error rate`).

---

## 4. Definition of Done (Checklist trước khi kéo `Done` trên Jira)
- [ ] Làm trên nhánh `qa/TEST-<số>-...`, commit bắt đầu bằng `TEST-<số>: ...` và đã tạo PR merge vào `main`.
- [ ] Chỉ chỉnh sửa trong phạm vi `qa/test-cases/M5_heritage-dashboard/`, `qa/postman/M5_...`, `qa/e2e/tests/M5_...`, `qa/performance/`.
- [ ] Đã comment tiến độ + đính kèm ảnh chụp / report lên thẻ Jira `TEST-<số>` bằng tài khoản cá nhân.
