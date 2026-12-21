# Module 5 — Di sản, Danh bạ, Thống kê & Báo cáo (`TV5`)

## 1. Tài liệu tham chiếu gốc
- Use cases: `docs/01-srs/use-cases/heritage-directory-dashboard.md`
- OpenAPI spec: `docs/04-api/openapi/heritage-directory-dashboard.yaml`

## 2. Màn hình Web cần test (`http://localhost:3000`)
- `/heritage`, `/heritage/photos`, `/heritage/documents`
- `/directory`, `/search`
- `/dashboard`, `/reports` (Chỉ `BRANCH_ADMIN` và `SYSTEM_ADMIN`)

## 3. Endpoints Backend API (`/api/v1`)
- Directory: `GET /directory/members`, `GET/PUT /directory/members/{personId}/profession-profile`, `GET/PUT /directory/members/{personId}/education-profile`
- Heritage: `GET/POST /heritage/documents`, `GET/PATCH/DELETE /heritage/documents/{id}`, `GET/POST /heritage/stories`, `GET/PATCH/DELETE /heritage/stories/{id}`, `GET /heritage/photos`, `GET/POST /heritage/outstanding-members`, `PATCH/DELETE /heritage/outstanding-members/{id}`
- Dashboard & Export: `GET /dashboard/statistics`, `GET /dashboard/reports/members`, `GET /dashboard/reports/{reportType}/pdf`

## 4. Trọng tâm thiết kế Test Case (20–25 cases)
- [ ] **Tìm kiếm Danh bạ tiếng Việt (`/directory`):** Gõ có dấu vs không dấu (VD: `"Nguyen"` vs `"Nguyễn"`), lọc kết hợp nghề nghiệp + nơi ở + thế hệ, tìm kiếm từ khóa không tồn tại / ký tự đặc biệt (`%`, `'`, `SQL injection` cơ bản).
- [ ] **Kho Di sản (`/heritage/*`):** Upload/xem tài liệu PDF, thử tải file không phải PDF, tạo/sửa/xóa câu chuyện và người tiêu biểu.
- [ ] **Dashboard & Báo cáo (`/dashboard`, `/reports`):**
  - Kiểm tra phân quyền: `MEMBER` có vào xem thống kê hoặc gọi thẳng `/api/v1/dashboard/reports/members` được không (`403`)?
  - Đối chiếu số liệu thống kê (tổng số thành viên, nam/nữ, còn sống/đã mất) với dữ liệu thật trong DB (53 người sau seed).
  - Xuất **CSV** và **PDF**: Mở file tải về kiểm tra lỗi font tiếng Việt UTF-8, đầy đủ cột và dữ liệu.

> Copy `../TEMPLATE_test-cases.csv` thành `M5_heritage-dashboard_test-cases.csv` trong thư mục này để viết bài.
