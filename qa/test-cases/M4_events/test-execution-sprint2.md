# Báo cáo thực thi kiểm thử Sprint 2 — Module 4 (Sự kiện, RSVP & Điểm danh)

- **Ticket:** `TEST-21` | **Phụ trách:** TV4 — Hoàng Nguyễn Vũ | **Ngày chạy:** 02/01/2027
- **Người thực hiện:** AI (Claude Code) chạy thay theo yêu cầu của TV4. TV4 tạo 3 Bug trên Jira.
- **Môi trường:** Docker local (`db`, `backend`, `frontend` đều `healthy`), commit `f384cde`, dữ liệu `seed-demo.ps1`
- **Tài khoản:** `phuc`, `hung` (BRANCH_ADMIN); `ha`, `lan`, `khoa`, `minh` (MEMBER); `tu` (chờ duyệt); `quy` (họ Trần)

## 1. Kết quả

| Trạng thái | Số lượng | Test case |
| :--- | :---: | :--- |
| **Pass** | 25 | Các test case còn lại |
| **Fail** | 3 | TC-EVT-006, 024, 025 |
| **Blocked** | 2 | TC-EVT-009, 022 |
| **Tổng** | 30 | Chi tiết ở cột Actual Result của `M4_events_test-cases.csv` |

**Blocked:** các phần của Hà, Hùng, Phúc đều đúng kỳ vọng. Chưa chạy được phần `SYSTEM_ADMIN` vì `.env` chưa cấu hình `BOOTSTRAP_ADMIN_EMAIL`, `BOOTSTRAP_ADMIN_PASSWORD`.

## 2. Lỗi tìm thấy

Chi tiết trong [`bug-reports-sprint2.md`](bug-reports-sprint2.md).

| Jira | Test case | Lỗi | Severity | Căn cứ |
| :--- | :--- | :--- | :--- | :--- |
| [`TEST-47`](https://giahuy552345.atlassian.net/browse/TEST-47) | TC-EVT-024 | `MEMBER` không xem được thời điểm điểm danh | Major | BR-EVT-03, OpenAPI |
| [`TEST-48`](https://giahuy552345.atlassian.net/browse/TEST-48) | TC-EVT-006 | Tạo được sự kiện trong quá khứ | Minor | Đề xuất của TV4, SRS chưa quy định |
| [`TEST-49`](https://giahuy552345.atlassian.net/browse/TEST-49) | TC-EVT-025 | Điểm danh được khi sự kiện chưa diễn ra | Minor | Thống nhất với TV1, SRS chưa quy định |

## 3. Cách chạy

- **Web:** thao tác trên `/events` bằng script trong trình duyệt (điền form, bấm nút, chọn tệp), đọc lại nội dung hiển thị và chụp màn hình.
- **API:** gọi trực tiếp `http://localhost:8080/api/v1` bằng script Python thay cho Swagger, cùng request.
- **Nhắc lịch:** chờ qua mốc thật, kiểm tra trước mốc, sau mốc 2 phút và sau 5 phút nữa.

**Khác với bước ghi trong CSV:**
- TC-EVT-003: tên 1 và 255 ký tự tạo qua API; trên web chỉ kiểm tra ô nhập cắt ở 255 ký tự.
- TC-EVT-014: ba lựa chọn RSVP gửi qua API, sau đó đối chiếu trên web. Việc bấm nút RSVP trên web được thử ở TC-EVT-015.
- TC-EVT-016: rút ngắn thời gian chờ còn khoảng 25 giây trước giờ bắt đầu.
- TC-EVT-022: dùng sự kiện Chi 3 mới do Hùng tạo, không dùng sự kiện seed.
- TC-EVT-029, 030: đếm thông báo qua API; trên web chỉ xem chuông của Hà.

## 4. Dữ liệu thử

Sự kiện thử có nhãn `[QA TEST-21]`, đã hủy sau khi chạy. Giữ lại 3 sự kiện để xem lại lỗi: `UI 006 -1 ngày` (TC-EVT-006), `014` (TC-EVT-025), `023` (TC-EVT-024). Không sửa dữ liệu có sẵn.
