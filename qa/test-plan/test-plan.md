# Kế hoạch Kiểm thử (Test Plan) — FamilyConnect

- **Dự án kiểm thử:** FamilyConnect — Nền tảng Cộng đồng Gia đình số (`KCPM`)
- **Phiên bản tài liệu:** 1.0 (Khởi tạo Sprint 1)
- **Thời gian thực hiện:** 5 tuần (5 Sprint Scrum, mỗi Sprint = 1 tuần)
- **Nhóm thực hiện:** 5 thành viên — `TV1` Gia Huy 1 (QA Lead), `TV2` Nguyễn Minh Trí, `TV3` Hiệp Nguyễn, `TV4` Hoàng Nguyễn Vũ, `TV5` Ngo Xuan Thang
- **Công cụ quản lý:** Jira Cloud (`TEST`) + GitHub (`Dpghmusic3156/KCPM`)

---

## 1. Mục tiêu kiểm thử
1. Xác minh các chức năng cốt lõi trên **Web Frontend** (`Next.js 15`) và **Backend REST API** (`Spring Boot 3.3`) hoạt động đúng theo đặc tả `docs/01-srs/srs.md` và OpenAPI `docs/04-api/openapi/*.yaml`.
2. Kiểm tra nghiêm ngặt **xác thực (JWT + Refresh Token)** và **phân quyền 4 vai trò (RBAC)**: `GUEST`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` nhằm ngăn rò rỉ dữ liệu dòng họ.
3. Phát hiện, ghi nhận (log bug có chứng cứ) và theo dõi vòng đời lỗi trên Jira, đồng thời xây dựng bộ kiểm thử tự động (API Postman/Newman + Web E2E Playwright) phục vụ Regression Testing.

---

## 2. Phạm vi kiểm thử (Scope)

### 2.1 Trong phạm vi (In-Scope)
- **Module 1 — Auth, RBAC & Quản trị (`TV1`):** Đăng ký, đăng nhập, refresh token, đăng xuất, đổi/quên mật khẩu, hồ sơ cá nhân, xin vào gia đình, duyệt yêu cầu, phân quyền dòng họ, quản trị hệ thống (`/admin/*`).
- **Module 2 — Gia phả & Xưng hô (`TV2`):** Quản lý dòng họ, chi họ, thành viên, quan hệ cha mẹ – con, hôn nhân, báo tử & xác nhận, cây gia phả tương tác, tra cứu xưng hô "A là gì của B".
- **Module 3 — Cộng đồng & Kiểm duyệt (`TV3`):** Tạo/sửa/xóa bài đăng, upload ảnh, bình luận, cảm xúc, phạm vi hiển thị (cả dòng họ / chi / con cháu), thông báo ghim, báo cáo & kiểm duyệt vi phạm.
- **Module 4 — Sự kiện (`TV4`):** Tạo/sửa/xóa sự kiện giỗ chạp, RSVP, danh sách người tham dự, điểm danh, thư viện ảnh sự kiện, thông báo nhắc lịch.
- **Module 5 — Di sản, Danh bạ & Dashboard (`TV5`):** Tài liệu lịch sử (PDF), câu chuyện, thư viện ảnh, người tiêu biểu, tìm kiếm danh bạ không dấu theo nghề/nơi ở/thế hệ, thống kê dashboard, xuất CSV & PDF.
- **Kiểm thử phi chức năng cơ bản:** Hiệu năng các API trọng yếu (đối chiếu NFR-12: cây gia phả < 1 giây) và kiểm tra quyền riêng tư cơ bản (NFR-13).

### 2.2 Ngoài phạm vi (Out-of-Scope)
- Ứng dụng di động Android/Expo (`mobile/`).
- Đánh giá chất lượng mô hình ngôn ngữ lớn (Gemini AI / RAG) do phụ thuộc API key trả phí bên ngoài *(chỉ kiểm tra 1–2 case negative khi `GEMINI_API_KEY` rỗng để đảm bảo hệ thống không crash)*.
- Kiểm thử High Availability 2 node Nginx (`docker-compose.ha.yml`) và tấn công thâm nhập chuyên sâu (Penetration Testing).

---

## 3. Chiến lược & Kỹ thuật kiểm thử

| Mức độ / Loại test | Kỹ thuật áp dụng | Công cụ | Thời điểm |
| :--- | :--- | :--- | :--- |
| **Smoke Testing** | Kiểm tra luồng sống còn sau khi dựng Docker | Trình duyệt + Swagger UI | Sprint 1 |
| **Functional / Manual Web** | Phân vùng tương đương (EP), Giá trị biên (BVA), Bảng quyết định (Decision Table cho RBAC), Đoán lỗi (Error Guessing) | Chrome / Edge DevTools + Excel/CSV Test Case | Sprint 2 |
| **API Testing** | Kiểm tra mã HTTP (200/201/400/401/403/404/409), JSON Schema `{ success, data, error }`, Auth/RBAC | Postman + Newman | Sprint 3 |
| **E2E Automation** | Kịch bản luồng người dùng cốt lõi (Happy path & Critical path) | Playwright (TypeScript) | Sprint 4 |
| **Performance Testing** | Load test cơ bản đo p95 response time & error rate | k6 hoặc Apache JMeter | Sprint 4 |
| **Retest & Regression** | Chạy lại bộ Postman + Playwright + kiểm tra lại các Bug đã xử lý | Postman + Playwright + Jira | Sprint 4–5 |

---

## 4. Môi trường & Dữ liệu kiểm thử
- **Hạ tầng:** Docker Desktop chạy `docker-compose.yml` (PostgreSQL 16 + pgvector, Spring Boot 3.3 trên `:8080`, Next.js 15 trên `:3000`).
- **Dữ liệu kiểm thử:** Seed chuẩn qua `docker/seed-demo.ps1` (53 thành viên giả, 5 thế hệ, các chi họ và 4 vai trò mẫu).
- **Trình duyệt mục tiêu:** Google Chrome (mới nhất) và Microsoft Edge ở độ phân giải Desktop (`1366×768` / `1920×1080`) + kiểm tra nhanh responsive Mobile (`390×844`).

---

## 5. Lịch trình 5 Sprint (Scrum trên Jira)

| Sprint | Thời gian | Mục tiêu chính (Sprint Goal) | Sản phẩm bàn giao (Deliverables) |
| :--- | :--- | :--- | :--- |
| **Sprint 1** | Tuần 1 | Thiết lập GitHub, Jira, môi trường Docker & Test Plan | Môi trường chạy local cho 5/5 thành viên, `test-plan.md`, Backlog 5 tuần trên Jira |
| **Sprint 2** | Tuần 2 | Thiết kế Test Case Black-box & chạy Manual Test đợt 1 | 5 bộ Test Case (`qa/test-cases/M1..M5`), danh sách Bug thật trên Jira có ảnh/video |
| **Sprint 3** | Tuần 3 | Kiểm thử toàn bộ Backend REST API & RBAC | 5 Postman Collections (`qa/postman/`) + báo cáo Newman HTML |
| **Sprint 4** | Tuần 4 | Tự động hóa E2E Web, kiểm thử hiệu năng & Retest | Bộ Playwright E2E (`qa/e2e/`), báo cáo k6/JMeter (`qa/performance/`), cập nhật Bug |
| **Sprint 5** | Tuần 5 | Kiểm thử hồi quy & Tổng kết báo cáo | Kết quả Regression cuối, `test-summary-report.md`, đóng toàn bộ Sprint trên Jira |

---

## 6. Tiêu chí Vào / Ra & Phân loại mức độ lỗi

### Tiêu chí bắt đầu (Entry Criteria)
- Môi trường Docker lên trạng thái `healthy` đủ 3 container (`db`, `backend`, `frontend`).
- Dữ liệu seed demo được nạp thành công, Swagger UI truy cập được.

### Tiêu chí kết thúc (Exit Criteria)
- 100% test case mức độ `High` / `Critical` đã được thực thi.
- Không còn lỗi `Blocker` / `Critical` nào chưa được ghi nhận và đánh giá rủi ro rõ ràng trong báo cáo.
- Toàn bộ API Collection (Postman) và E2E Suite (Playwright) chạy được ổn định và lưu trong repo GitHub.

### Quy ước Severity (Mức độ nghiêm trọng của Bug trên Jira)
- **Highest (Blocker/Critical):** Crash app, lỗi 500 trên luồng chính, hỏng xác thực/rò rỉ dữ liệu trái quyền (RBAC bypass), mất dữ liệu.
- **High (Major):** Chức năng chính sai nghiệp vụ (VD: tra cứu xưng hô sai, duyệt thành viên không đổi quyền, xuất PDF lỗi) và không có cách lách.
- **Medium (Moderate):** Lỗi chức năng phụ, validation thiếu nhưng hệ thống không crash, có workaround.
- **Low (Minor/UI):** Lỗi chính tả, lệch layout nhỏ, thông báo lỗi chưa thân thiện.
