# Weekly Member Note — Sprint 2 (`TV5 — Ngo Xuan Thang`)

- **Sprint:** Sprint 2 (Tuần 2: `28/12/2026` – `04/01/2027`)
- **Thành viên:** `TV5` — Ngo Xuan Thang
- **Module phụ trách:** Di sản, Danh bạ, Dashboard & Performance
- **Phiên bản note:** `v1.0` | **Ngày cập nhật:** `2027-01-01`

---

## 1. Tiến độ & Tỷ lệ hoàn thành cá nhân
- **Tỷ lệ hoàn thành:** `2/2` thẻ (**100%**) | Story Points: `8/8` (**100%**)
- **Chi tiết thẻ Jira:**

| Mã Jira | Công việc | Trạng thái | Link PR | File đầu ra |
| :--- | :--- | :---: | :--- | :--- |
| [`TEST-22`](https://giahuy552345.atlassian.net/browse/TEST-22) | Thiết kế 23 test case black-box Module 5 | `Done` | [PR #12](https://github.com/Dpghmusic3156/KCPM/pull/12) | `M5_heritage-dashboard_test-cases.csv` |
| [`TEST-23`](https://giahuy552345.atlassian.net/browse/TEST-23) | Chạy manual test và log bug | `Done` | [PR #17](https://github.com/Dpghmusic3156/KCPM/pull/17) | CSV đã cập nhật, bug `TEST-44` |

---

## 2. Chi tiết đã làm & cách thực hiện kiểm thử (How I Tested)
- **Môi trường:** Windows, Docker local, Web `localhost:3000`, API `localhost:8080`, dữ liệu seed demo (53 người).
- **Cách làm:**
  1. Test tay trên Web: tìm kiếm danh bạ, phân quyền, câu chuyện, dashboard, mở file CSV và 3 file PDF.
  2. Chạy 10 case qua API bằng script PowerShell trên máy mình.
- **Kết quả:** `22 Pass`, `0 Fail`, `1 Not Run` (`TC-M5-023`, chưa cấu hình `SYSTEM_ADMIN`).
- **2 điểm lệch SRS/OpenAPI:** app xử lý đúng SRS (`TC-M5-009` trả 403, `TC-M5-016` lọc đúng theo `mediaId`); phần chưa ghi là ở OpenAPI.
- **Bug:** `TEST-44` (Minor) — tiêu đề mục trong PDF chạm bảng phía trên hoặc bị tách khỏi nội dung sang trang khác.

---

## 3. Nhật ký sử dụng AI (AI Usage & Response Log)
- **Công cụ AI:** Claude
- **Đã nhờ AI làm gì:** soạn test case, hướng dẫn chạy từng bước, viết script chạy case API, soạn bug report và note này.
- **AI đã trả lời / hỗ trợ thế nào:**
  - Đọc SRS, OpenAPI, code của Module 5 và soạn 23 test case.
  - Đối chiếu ảnh kết quả tôi gửi, chỉ ra lỗi trình bày trong PDF.
- **Tự kiểm chứng:**
  - Tự chạy trên máy, so số liệu giữa danh bạ, dashboard, CSV và PDF (53 người, Hà Nội 14 người).
  - Tự tạo bug `TEST-44` trên Jira kèm ảnh và file PDF.

---

## 4. Kịch bản Show nhanh 30 giây khi giảng viên hỏi
- **Test tiêu biểu:** `TC-M5-002` — tìm kiếm tiếng Việt không dấu.
- **Demo:** đăng nhập `ha@demo.familyconnect.vn` → `localhost:3000/directory` → gõ `nguyen` → bấm **Tìm thành viên**.
- **Mong đợi / Thực tế:** ra cùng kết quả như `Nguyễn` (24 thành viên) — `Pass`.

---

## 5. Dự định Sprint tuần tiếp theo (Sprint 3)
- **Mã Jira:** [`TEST-28`](https://giahuy552345.atlassian.net/browse/TEST-28) (5 pts)
- **Kế hoạch:** viết Postman collection cho API Di sản, Danh bạ, Dashboard (gồm 400, 401, 403, 404 và export CSV/PDF), lưu tại `qa/postman/`.
