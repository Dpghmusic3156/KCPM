# Mission Brief — TV3: Hiệp Nguyễn (Module 3: Cộng đồng, Bình luận & Kiểm duyệt)

> **Prompt nhanh để giao cho AI Agent:**
> ```text
> Đọc AGENTS.md và qa/agent-guides/TV3.md. Tôi là TV3 (phụ trách Module 3: Cộng đồng & Kiểm duyệt). Hãy giúp tôi thực hiện nhiệm vụ cho ticket [điền mã TEST-xx] theo đúng chuẩn và lưu kết quả vào đúng đường dẫn quy định.
> ```

---

## 1. Phạm vi phụ trách
- **Epic Jira:** [`TEST-4`](https://giahuy552345.atlassian.net/browse/TEST-4) (`[EPIC] Module 3 - Cộng đồng & Kiểm duyệt`)
- **Web Routes (`http://localhost:3000`):** `/community`, `/kiem-duyet`, `/admin/kiem-duyet`
- **Tài liệu & mã nguồn AI Agent cần đọc trước:**
  - `docs/01-srs/use-cases/community-events.md` (phần Community & Moderation)
  - `docs/04-api/openapi/community-events.yaml` (các endpoint `/posts`, `/comments`, `/reactions`, `/media`, `/announcements`, `/notifications`, `/content-reports`) và `/admin/content-reports` trong `auth.yaml`
  - `backend/src/main/java/com/familyconnect/modules/community/`
  - `frontend/src/app/community/`, `kiem-duyet/`, `admin/`
  - Checklist chi tiết: `qa/test-cases/M3_community/README.md`

---

## 2. Danh sách Ticket Jira theo 5 Sprint

| Sprint | Jira Key | Story Points | Nhiệm vụ chính | File đầu ra bắt buộc |
| :--- | :--- | :---: | :--- | :--- |
| **Sprint 1** | [`TEST-11`](https://giahuy552345.atlassian.net/browse/TEST-11) | 3 | Dựng Docker local + seed demo, phân tích SRS/OpenAPI phần Community & lập checklist phạm vi test | `qa/test-cases/M3_community/scope-analysis.md` + ảnh chụp chạy app lên `TEST-11` |
| **Sprint 2** | [`TEST-18`](https://giahuy552345.atlassian.net/browse/TEST-18) | 5 | Thiết kế 20–25 Test Case Black-box cho bài đăng, upload ảnh, bình luận/trả lời, cảm xúc, phạm vi xem, thông báo ghim, báo cáo & kiểm duyệt | `qa/test-cases/M3_community/M3_community_test-cases.csv` |
| **Sprint 2** | [`TEST-19`](https://giahuy552345.atlassian.net/browse/TEST-19) | 3 | Chạy Manual Test Web trên `/community`, `/kiem-duyet`, `/admin/kiem-duyet` với nhiều vai trò & log Jira Bug | Cập nhật CSV + tạo Jira `Bug` (kèm ảnh) |
| **Sprint 3** | [`TEST-26`](https://giahuy552345.atlassian.net/browse/TEST-26) | 5 | Viết Postman API Test Collection cho phần Community (CRUD posts/comments/reactions/media/announcements/reports, lỗi quyền 403) | `qa/postman/M3_community.postman_collection.json` |
| **Sprint 4** | [`TEST-32`](https://giahuy552345.atlassian.net/browse/TEST-32) | 5 | Viết tối thiểu 2 kịch bản Playwright E2E: (1) tạo bài đăng + bình luận + thả cảm xúc, (2) gửi báo cáo vi phạm & kiểm tra màn hình kiểm duyệt | `qa/e2e/tests/M3_community.spec.ts` |
| **Sprint 5** | [`TEST-39`](https://giahuy552345.atlassian.net/browse/TEST-39) | 3 | Chạy Regression cuối (Manual critical + Postman + Playwright) & chốt bảng Pass/Fail, trạng thái Bug gửi TV1 | Cập nhật CSV + tóm tắt số liệu lên `TEST-39` |

---

## 3. Trọng tâm kỹ thuật để AI Agent không bỏ sót
- **Phạm vi hiển thị bài đăng (Visibility):** Tạo bài chỉ dành cho *"Chi của tôi"* hoặc *"Con cháu của tôi"*, sau đó dùng tài khoản Chi khác kiểm tra cả trên UI lẫn gọi trực tiếp `GET /api/v1/posts/{id}` xem có bị rò rỉ dữ liệu không.
- **Quyền sở hữu (Ownership/IDOR):** Dùng token `MEMBER` A gọi `PATCH`/`DELETE` vào bài viết hoặc bình luận của `MEMBER` B (bắt buộc trả `403`).
- **Upload tệp (`/media`):** Test ảnh JPG/PNG hợp lệ, tệp sai định dạng (`.txt`, `.exe`), tệp quá dung lượng cho phép.
- **Bảo mật nhập liệu cơ bản (XSS):** Thử chèn `<script>alert('xss')</script>` vào nội dung bài đăng/bình luận để đảm bảo giao diện không thực thi script.

---

## 4. Definition of Done (Checklist trước khi kéo `Done` trên Jira)
- [ ] Làm trên nhánh `qa/TEST-<số>-...`, commit bắt đầu bằng `TEST-<số>: ...` và đã tạo PR merge vào `main`.
- [ ] Chỉ chỉnh sửa trong phạm vi `qa/test-cases/M3_community/`, `qa/postman/M3_community...`, `qa/e2e/tests/M3_community...`.
- [ ] Đã comment tiến độ + đính kèm ảnh chụp / report lên thẻ Jira `TEST-<số>` bằng tài khoản cá nhân.
