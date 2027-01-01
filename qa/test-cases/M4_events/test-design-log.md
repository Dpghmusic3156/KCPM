# Nhật ký thiết kế Test Case — Module 4 (TEST-20)

- **Ticket:** `TEST-20` | **Sprint:** 2 | **Phụ trách:** TV4 — Hoàng Nguyễn Vũ | **Ngày:** 01/01/2027
- **Sản phẩm:** [`M4_events_test-cases.csv`](M4_events_test-cases.csv) (30 test case; tất cả `Not Run` tại thời điểm TEST-20, kết quả chạy được cập nhật ở TEST-21)
- **Người thực hiện:** AI (Claude Code) đọc tài liệu và soạn bản nháp theo yêu cầu của TV4. TV4 rà soát trước khi mở PR.

---

## 1. Đã làm gì và vì sao

| # | Việc đã làm | Lý do |
| :---: | :--- | :--- |
| 1 | Tạo nhánh `qa/TEST-20-events-test-cases` từ `main` mới nhất | Nhánh TEST-12 đã merge; mỗi ticket dùng một nhánh riêng theo `AGENTS.md` |
| 2 | Đọc `AGENTS.md`, brief TV4, README của M4, mẫu CSV và file của TV1, TV3 | Giữ đúng 14 cột, cách ghi kỹ thuật và mức ưu tiên giống cả nhóm |
| 3 | Đọc SRS (UC-EVT-01 → 05, BR-EVT, BR-COM) và OpenAPI phần Events | Đây là căn cứ chính của cột Expected Result |
| 4 | Đọc mã nguồn backend, frontend của phần Sự kiện (không sửa) | Lấy đúng tên nút, câu thông báo lỗi và biết chức năng nào chỉ thử được qua API |
| 5 | Đọc `docker/seed-demo.ps1` | Chọn đúng tài khoản, vai trò, chi. Phát hiện 2 sự kiện mẫu (20/12 và 27/12/2026) đã qua ngày, nên nhiều test case phải tạo sự kiện mới |
| 6 | Viết 30 test case từ 13 hạng mục trong `scope-analysis.md` | Ticket ghi tối thiểu 20–25; 30 để đủ cả phân quyền, ảnh và nhắc lịch, bằng số lượng của TV1 và TV3 |
| 7 | Dùng ngày tương đối (hôm nay + 7 ngày) | Test case vẫn chạy lại được ở Sprint 5 (regression) |
| 8 | Để trống Actual Result, Status là `Not Run` | App chưa chạy lúc viết; không được ghi kết quả khi chưa test thật |
| 9 | Kiểm tra file bằng script: đủ 14 cột, 30 mã không trùng, không thiếu ô bắt buộc | Tránh lỗi định dạng khi mở hoặc import |
| 10 | Rà lại và sửa 2 chỗ: email gõ sai ở TC-EVT-029; ghi chú thông báo 24 giờ ở TC-EVT-030 | Tránh người chạy test dùng sai tài khoản hoặc đếm nhầm thông báo |

---

## 2. Vì sao chọn kỹ thuật này

| Kỹ thuật | Test case (TC-EVT) | Lý do |
| :--- | :--- | :--- |
| **BVA** (giá trị biên) | 003–006, 016, 028–030 | Quy tắc có mốc cụ thể: 255 và 5000 ký tự, giờ bắt đầu, 5 MB, 24 giờ và 1 giờ. Lỗi hay nằm ngay sát mốc |
| **EP** (phân vùng tương đương) | 001, 002, 007, 013, 014, 017–021, 023, 026, 027 | Dữ liệu chia được thành nhóm hợp lệ và không hợp lệ, mỗi nhóm chỉ cần thử giá trị đại diện |
| **Decision Table** (bảng quyết định) | 009, 011, 015, 022, 024 | Kết quả phụ thuộc nhiều điều kiện: vai trò, chi, người tạo; hoặc trạng thái cũ và mới |
| **Error Guessing** (đoán lỗi) | 008, 010, 012, 025 | Tình huống dễ bị bỏ sót: sửa một phần, hủy khi đã có dữ liệu, truy cập chéo gia đình, điểm danh sớm |

Mức ưu tiên: `Highest` cho luồng chính và phân quyền; `High` cho kiểm tra dữ liệu và chức năng phụ; `Medium` cho trường hợp ít gặp.

---

## 3. Các quyết định cần biết

| Test case | Quyết định | Lý do |
| :--- | :--- | :--- |
| TC-EVT-006 | Kỳ vọng không cho tạo sự kiện trong quá khứ | TV4 quyết định coi đây là Bug. Lý do AI gợi ý thêm: sự kiện dùng để mời và phản hồi tham dự, mà sự kiện đã bắt đầu thì không RSVP được (BR-EVT-02). Bản nháp đầu của AI để kỳ vọng ngược lại vì SRS không cấm. SRS không quy định, phải ghi rõ khi log Bug; nên báo TV1 |
| TC-EVT-024 | Kỳ vọng `MEMBER` xem được thời điểm điểm danh | BR-EVT-03 và OpenAPI ghi như vậy. Lần dùng thử 25/12 Hà không thấy, mã nguồn cũng trả giá trị rỗng, nên có thể Fail. Vẫn giữ kỳ vọng theo tài liệu, không sửa theo hành vi của app |
| TC-EVT-025 | Kỳ vọng không cho điểm danh trước giờ diễn ra | Theo thống nhất với TV1 trong `WEEKLY_REPORT_SPRINT_1_v1.0.md`. SRS không quy định, phải ghi rõ khi log Bug |
| TC-EVT-009, 022 | Gộp nhiều vai trò vào một test case | Nhìn được cả bảng quyền. Khi chạy, ghi kết quả từng vai trò; một ô sai thì cả test case Fail |

**Không viết test case cho:**
- Chuyển đổi lịch âm/dương: README ghi "nếu có", nhưng form và API Sự kiện không có chức năng này.
- Lỗi `Post:` trong OpenAPI: đã kiểm tra ở TEST-12, không phải lỗi.
- Ứng dụng mobile và chất lượng AI: ngoài phạm vi.

---

## 4. Giới hạn

- Chưa chạy thử test case nào. Các bước có thể cần chỉnh khi thực hiện ở `TEST-21`.
- AI có đọc mã nguồn, nên đây không phải black-box thuần túy. Kỳ vọng nghiệp vụ vẫn lấy từ SRS, OpenAPI hoặc thống nhất nhóm; từ mã nguồn lấy câu chữ trên giao diện và chi tiết tài liệu không ghi rõ (ví dụ HTTP 400 khi giá trị RSVP sai kiểu).
- Chưa chuẩn bị tệp ảnh mẫu cho TC-EVT-026 → 028. SYSTEM_ADMIN ở TC-EVT-009, 022 cần cấu hình `BOOTSTRAP_ADMIN` trong `.env`.
- TC-EVT-029, 030 phải chờ nhắc lịch chạy thật, mỗi test khoảng 15–20 phút.
