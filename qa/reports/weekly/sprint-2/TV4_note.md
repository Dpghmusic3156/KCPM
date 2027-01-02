# Weekly Member Note — Sprint 2 (`TV4 — Hoàng Nguyễn Vũ`)

- **Sprint:** Sprint 2 (Tuần 2: `28/12/2026` – `04/01/2027`)
- **Thành viên:** `TV4` — Hoàng Nguyễn Vũ
- **Module phụ trách:** Module 4 — Sự kiện giỗ chạp, RSVP & Điểm danh
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2027-01-02`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `1/2` thẻ Done (**50%**), thẻ còn lại đang chờ review | Story Points: `5/8`
- **Bug đã log:** 3 (`TEST-47`, `TEST-48`, `TEST-49`)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR / Commit | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-20`](https://giahuy552345.atlassian.net/browse/TEST-20) | Thiết kế 30 Test Case Black-box Module Sự kiện | `Done` | [PR #19](https://github.com/Dpghmusic3156/KCPM/pull/19) (merged `63aa3fa`), commit `a29acd1` | `qa/test-cases/M4_events/M4_events_test-cases.csv`, `test-design-log.md` |
| [`TEST-21`](https://giahuy552345.atlassian.net/browse/TEST-21) | Chạy Manual Test & log Bug | `In Review` | [PR #22](https://github.com/Dpghmusic3156/KCPM/pull/22) | CSV đã có kết quả, `test-execution-sprint2.md`, `bug-reports-sprint2.md` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường chạy thật:** Windows 11 + Docker Desktop, 3 container `healthy`, Web `http://localhost:3000`, API `http://localhost:8080/api/v1`, dữ liệu `seed-demo.ps1`.
- **Các bước đã thực hiện & kiểm thử:**
  1. Viết 30 Test Case từ 13 hạng mục trong `scope-analysis.md`, dùng EP, BVA, Decision Table và Error Guessing.
  2. Chạy ngày 02/01/2027 với Phúc, Hùng (`BRANCH_ADMIN`), Hà, Lan, Khoa, Minh (`MEMBER`), Tú (chờ duyệt) và Quý (họ Trần). AI chạy thay bằng script trên web và API, xem mục 3.
  3. Với nhắc lịch, chờ qua mốc 24 giờ và 1 giờ thật, kiểm tra thông báo trước và sau mốc.
  4. Ghi Actual Result, Status vào CSV; tạo 3 Bug trên Jira.
- **Kết quả thực tế:** **25 Pass / 3 Fail / 2 Blocked** trên 30 Test Case.

| Bug | Test Case | Lỗi | Severity |
| :--- | :--- | :--- | :--- |
| [`TEST-47`](https://giahuy552345.atlassian.net/browse/TEST-47) | TC-EVT-024 | `MEMBER` không xem được thời điểm điểm danh, trái BR-EVT-03 | Major |
| [`TEST-48`](https://giahuy552345.atlassian.net/browse/TEST-48) | TC-EVT-006 | Tạo được sự kiện trong quá khứ (SRS chưa quy định) | Minor |
| [`TEST-49`](https://giahuy552345.atlassian.net/browse/TEST-49) | TC-EVT-025 | Điểm danh được khi sự kiện chưa diễn ra (SRS chưa quy định) | Minor |

- **Blocked:** TC-EVT-009 và 022 còn thiếu phần `SYSTEM_ADMIN` vì `.env` chưa cấu hình `BOOTSTRAP_ADMIN`. Các vai trò khác đều đúng kỳ vọng.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log — BẮT BUỘC)
- **Công cụ / Model AI đã dùng:** Claude Code (Claude Opus) trong ứng dụng Claude desktop.
- **Đã nhờ AI làm gì (Prompt tóm tắt):**
  - Viết bộ Test Case cho `TEST-20`, ghi nhật ký đã làm gì và vì sao.
  - Kiểm tra `TEST-21` có xung đột với `TEST-20` không.
  - Chạy 30 Test Case, soạn Bug Report, hướng dẫn tạo Bug trên Jira, commit và mở PR.
- **AI đã trả lời / đề xuất / test thế nào (AI Response):**
  - Đọc SRS, OpenAPI, mã nguồn rồi viết 30 Test Case. Vì AI có đọc mã nguồn nên bộ test không phải black-box thuần túy; kỳ vọng nghiệp vụ vẫn lấy từ SRS, OpenAPI hoặc thống nhất nhóm.
  - Chạy test thật: điều khiển trình duyệt trên `/events`, gọi API bằng script Python, chụp 4 ảnh bằng chứng.
  - Script chờ nhắc lịch của AI bị lỗi ở lần đầu. AI phát hiện trước mốc giờ, sửa và chạy lại, sau đó cả 2 test Pass.
  - Ghi `Blocked` cho 2 Test Case chưa chạy đủ vai trò, không ghi Pass.
- **Thành viên tự kiểm chứng & chỉnh sửa lại (Human Verification):**
  - **Đổi kỳ vọng của TC-EVT-006:** AI ban đầu ghi là được tạo sự kiện trong quá khứ vì SRS không cấm. Em cho rằng đây là Bug nên yêu cầu sửa; kết quả chạy là Fail và đã log `TEST-48`.
  - Yêu cầu AI ghi rõ nhật ký và lý do trước khi cho mở PR `TEST-20`.
  - Đối chiếu ảnh bằng chứng với Test Case, phát hiện cách đặt tên dễ nhầm (sự kiện `023` dùng cho TC-EVT-024) và hỏi lại trước khi log Bug.
  - Tự đăng nhập Phúc và Hà trên web để xem lại 3 lỗi AI báo (TC-EVT-006, 024, 025).
  - Tự tạo 3 Bug trên Jira.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi (Quick Demo Cheat Sheet)
- **1 test tiêu biểu để show:** TC-EVT-024 / Bug [`TEST-47`](https://giahuy552345.atlassian.net/browse/TEST-47) — thành viên không xem được thông tin điểm danh.
- **Mở nhanh ở đâu:**
  - File: `qa/test-cases/M4_events/M4_events_test-cases.csv` (tìm `TC-EVT-024`) và `bug-reports-sprint2.md` (Bug 1)
  - Tài liệu gốc: `docs/01-srs/use-cases/community-events.md`, BR-EVT-03 (dòng 224)
  - Bằng chứng: 2 ảnh `TC-EVT-024_1`, `TC-EVT-024_2` trên thẻ `TEST-47`
  - Cách chạy lại trực tiếp (bật Docker Desktop và app trước giờ học):
    1. Đăng nhập `phuc@demo.familyconnect.vn`, vào `/events`, tab "Đã qua", mở người tham dự của `[QA TEST-21] 023`: Hùng có "Đã điểm danh".
    2. Mở cửa sổ ẩn danh, đăng nhập `ha@demo.familyconnect.vn`, mở cùng sự kiện: Hùng chỉ có "Có thể".
- **Tóm tắt câu trả lời 2 dòng (nếu thầy hỏi "tại sao Fail?"):**
  - BR-EVT-03 và OpenAPI ghi thành viên được xem thời điểm điểm danh.
  - Thực tế web của Hà không hiện và API trả `attendedAt = null`, trong khi Phúc thấy bình thường, nên kết luận Fail.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 3)
- **Mã Jira tuần tới:** [`TEST-27`](https://giahuy552345.atlassian.net/browse/TEST-27) (5 pts)
- **Kế hoạch cụ thể:**
  - Viết Postman Collection cho Events: events, RSVP, participants, attendance, media và quyền điểm danh `403`, lưu tại `qa/postman/M4_events.postman_collection.json`.
  - Cấu hình `BOOTSTRAP_ADMIN` trong `.env` local để chạy nốt TC-EVT-009 và 022.
  - Chạy lại `TEST-47`, `TEST-48`, `TEST-49` nếu đã được sửa.
