# Mission Brief — TV4: Hoàng Nguyễn Vũ (Module 4: Sự kiện giỗ chạp, RSVP & Điểm danh)

> **Prompt nhanh để giao cho AI Agent:**
> ```text
> Đọc AGENTS.md và qa/agent-guides/TV4.md. Tôi là TV4 (phụ trách Module 4: Sự kiện giỗ chạp, RSVP & Điểm danh). Hãy giúp tôi thực hiện nhiệm vụ cho ticket [điền mã TEST-xx] theo đúng chuẩn và lưu kết quả vào đúng đường dẫn quy định.
> ```

---

## 1. Phạm vi phụ trách
- **Epic Jira:** [`TEST-5`](https://giahuy552345.atlassian.net/browse/TEST-5) (`[EPIC] Module 4 - Sự kiện giỗ chạp, RSVP & Điểm danh`)
- **Web Routes (`http://localhost:3000`):** `/events`
- **Tài liệu & mã nguồn AI Agent cần đọc trước:**
  - `docs/01-srs/use-cases/community-events.md` (phần Events)
  - `docs/04-api/openapi/community-events.yaml` (các endpoint `/events`, `/events/{id}/rsvp`, `/events/{id}/participants`, `/attendance`, `/events/{id}/media`, `/participants/{id}`)
  - `backend/src/main/java/com/familyconnect/modules/events/`
  - `frontend/src/app/events/`
  - Checklist chi tiết: `qa/test-cases/M4_events/README.md`

---

## 2. Danh sách Ticket Jira theo 5 Sprint

| Sprint | Jira Key | Story Points | Nhiệm vụ chính | File đầu ra bắt buộc |
| :--- | :--- | :---: | :--- | :--- |
| **Sprint 1** | [`TEST-12`](https://giahuy552345.atlassian.net/browse/TEST-12) | 3 | Dựng Docker local + seed demo, phân tích SRS/OpenAPI phần Events & lập checklist phạm vi test | `qa/test-cases/M4_events/scope-analysis.md` + ảnh chụp chạy app lên `TEST-12` |
| **Sprint 2** | [`TEST-20`](https://giahuy552345.atlassian.net/browse/TEST-20) | 5 | Thiết kế 20–25 Test Case Black-box (EP/BVA/RBAC) cho tạo/sửa/xóa sự kiện, RSVP, danh sách tham dự, điểm danh, ảnh sự kiện & nhắc lịch | `qa/test-cases/M4_events/M4_events_test-cases.csv` |
| **Sprint 2** | [`TEST-21`](https://giahuy552345.atlassian.net/browse/TEST-21) | 3 | Chạy Manual Test Web trên `/events` với `BRANCH_ADMIN` và `MEMBER` & log Jira Bug | Cập nhật CSV + tạo Jira `Bug` (kèm ảnh) |
| **Sprint 3** | [`TEST-27`](https://giahuy552345.atlassian.net/browse/TEST-27) | 5 | Viết Postman API Test Collection cho phần Events (events, RSVP, participants, attendance, media, quyền điểm danh 403) | `qa/postman/M4_events.postman_collection.json` |
| **Sprint 4** | [`TEST-33`](https://giahuy552345.atlassian.net/browse/TEST-33) | 5 | Viết tối thiểu 2 kịch bản Playwright E2E: (1) tạo sự kiện mới & kiểm tra danh sách, (2) thành viên RSVP & kiểm tra cập nhật số lượng | `qa/e2e/tests/M4_events.spec.ts` |
| **Sprint 5** | [`TEST-40`](https://giahuy552345.atlassian.net/browse/TEST-40) | 3 | Chạy Regression cuối (Manual critical + Postman + Playwright) & chốt bảng Pass/Fail, trạng thái Bug gửi TV1 | Cập nhật CSV + tóm tắt số liệu lên `TEST-40` |

---

## 3. Trọng tâm kỹ thuật để AI Agent không bỏ sót
- **Lỗi OpenAPI spec có sẵn để kiểm chứng:** Trong `docs/04-api/openapi/community-events.yaml` tại đường dẫn `/participants/{id}` đang viết hoa `Post:` thay vì `post:`. Hãy kiểm tra tác động khi import vào Postman / OpenAPI validator và cân nhắc log 1 Bug tài liệu/API contract nếu công cụ báo lỗi.
- **Biên thời gian (BVA):** Thời gian kết thúc < thời gian bắt đầu, ngày sự kiện trong quá khứ, tiêu đề rỗng hoặc quá dài.
- **Độ nhất quán số đếm RSVP:** Đổi qua lại liên tục giữa *Tham gia / Có thể / Không tham gia* — đảm bảo tổng số người tham dự không bị cộng dồn hoặc trừ âm.
- **Phân quyền điểm danh:** `BRANCH_ADMIN` điểm danh được, `MEMBER` thường gọi `PUT /api/v1/events/{id}/participants/{participantId}/attendance` phải bị từ chối (`403`).

---

## 4. Definition of Done (Checklist trước khi kéo `Done` trên Jira)
- [ ] Làm trên nhánh `qa/TEST-<số>-...`, commit bắt đầu bằng `TEST-<số>: ...` và đã tạo PR merge vào `main`.
- [ ] Chỉ chỉnh sửa trong phạm vi `qa/test-cases/M4_events/`, `qa/postman/M4_events...`, `qa/e2e/tests/M4_events...`.
- [ ] Đã comment tiến độ + đính kèm ảnh chụp / report lên thẻ Jira `TEST-<số>` bằng tài khoản cá nhân.
