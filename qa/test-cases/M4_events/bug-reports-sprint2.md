# Bug Report Sprint 2 — Module 4 (TEST-21)

Ba lỗi dưới đây soạn theo `qa/jira/bug-report-template.md`, đã được TV4 tạo trên Jira.

**Môi trường chung:** Docker local, commit `f384cde`, ngày 02/01/2027; trình duyệt trong ứng dụng Claude (Chromium) và gọi API trực tiếp; dữ liệu `seed-demo.ps1`.

---

## Bug 1 — `[TV4][M4] MEMBER không xem được thời điểm điểm danh của người tham dự`

- **Jira:** [`TEST-47`](https://giahuy552345.atlassian.net/browse/TEST-47) | **Test case:** TC-EVT-024 | **Severity:** Major
- **URL / Endpoint:** `/events`, `GET /api/v1/events/{id}/participants`
- **Tài khoản:** `ha@demo.familyconnect.vn` (MEMBER), đối chiếu `phuc@demo.familyconnect.vn` (BRANCH_ADMIN)

**Các bước tái hiện**
1. Đăng nhập Phúc, mở `/events`, chọn một sự kiện toàn họ có Hùng trong danh sách.
2. Mở danh sách người tham dự, tick "Đã có mặt" cho Hùng. Phúc thấy "Đã điểm danh".
3. Đăng nhập Hà, mở cùng danh sách.
4. Dùng token của Hà gọi `GET /api/v1/events/{id}/participants`.

**Kết quả mong đợi:** Hà thấy thời điểm điểm danh. BR-EVT-03: "danh sách chỉ gồm họ tên, RSVP và thời điểm điểm danh"; mô tả trong OpenAPI cũng vậy.

**Kết quả thực tế:** Web của Hà không có thông tin điểm danh. API trả `attendedAt: null` cho mọi người, kể cả dòng của chính Hà, trong khi token của Phúc nhận được giá trị.

**Gợi ý nguyên nhân:** `EventService.participants()` chỉ trả `attendedAt` cho `BRANCH_ADMIN` và `SYSTEM_ADMIN`. Nếu đây là chủ ý thì cần sửa SRS và OpenAPI.

---

## Bug 2 — `[TV4][M4] Tạo được sự kiện có thời gian bắt đầu trong quá khứ`

- **Jira:** [`TEST-48`](https://giahuy552345.atlassian.net/browse/TEST-48) | **Test case:** TC-EVT-006 | **Severity:** Minor
- **URL / Endpoint:** `/events`, `POST /api/v1/events`
- **Tài khoản:** `ha@demo.familyconnect.vn` (MEMBER)

**Các bước tái hiện**
1. Đăng nhập Hà, mở `/events`.
2. Nhập tên, chọn thời gian bắt đầu là hôm qua, nhấn "Tạo sự kiện".
3. Mở tab "Đã qua".

**Kết quả mong đợi:** Hệ thống báo lỗi ở thời gian bắt đầu và không tạo sự kiện. **SRS chưa quy định**; đây là đề xuất của TV4. Sự kiện đã bắt đầu thì không ai RSVP được (BR-EVT-02).

**Kết quả thực tế:** Không có cảnh báo, API trả HTTP 201. Sự kiện nằm ngay ở tab "Đã qua" và bị khóa RSVP. Lỗi xảy ra cả khi thời gian chỉ trễ 1 phút.

---

## Bug 3 — `[TV4][M4] Điểm danh được khi sự kiện chưa diễn ra`

- **Jira:** [`TEST-49`](https://giahuy552345.atlassian.net/browse/TEST-49) | **Test case:** TC-EVT-025 | **Severity:** Minor
- **URL / Endpoint:** `/events`, `PUT /api/v1/events/{id}/participants/{participantId}/attendance`
- **Tài khoản:** `phuc@demo.familyconnect.vn` (BRANCH_ADMIN)

**Các bước tái hiện**
1. Phúc tạo sự kiện toàn họ bắt đầu sau 7 ngày; Hà chọn "Tham dự".
2. Phúc mở danh sách người tham dự, tick "Đã có mặt" cho Hà.

**Kết quả mong đợi:** Không cho điểm danh khi sự kiện chưa bắt đầu. **SRS chưa quy định**; kỳ vọng theo thống nhất với TV1 trong `WEEKLY_REPORT_SPRINT_1_v1.0.md`.

**Kết quả thực tế:** Web hiện "Đã điểm danh", API trả HTTP 200 kèm `attendedAt`.
