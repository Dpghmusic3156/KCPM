# Mẫu Báo Lỗi (Bug Report Template) cho Jira

Khi tìm thấy lỗi (dù là lỗi UI, sai nghiệp vụ hay lỗi API), tạo Issue loại **Bug** trên Jira `TEST` và dán khung sau vào ô **Description**:

```markdown
### 1. Môi trường (Environment)
- **URL / Endpoint:** (VD: http://localhost:3000/relationship hoặc GET /api/v1/relationships)
- **Tài khoản / Vai trò:** (VD: ha@demo.familyconnect.vn - MEMBER)
- **Trình duyệt / Công cụ:** (VD: Chrome 131 / Postman)
- **Commit / Phiên bản:** (VD: main)

### 2. Điều kiện tiên quyết (Preconditions)
- Đã nạp dữ liệu demo (`docker/seed-demo.ps1`).
- Đã đăng nhập bằng tài khoản trên.

### 3. Các bước tái hiện (Steps to Reproduce)
1. Truy cập trang ...
2. Nhập dữ liệu ...
3. Nhấn nút ...

### 4. Kết quả mong đợi (Expected Result)
- Hệ thống phải ... (trích dẫn SRS / OpenAPI nếu có).

### 5. Kết quả thực tế (Actual Result)
- Hệ thống trả về / hiển thị ...

### 6. Mức độ & Bằng chứng (Severity & Attachments)
- **Severity:** Blocker / Critical / Major / Minor
- **Ảnh chụp màn hình / Video / Response JSON:** (Đính kèm trực tiếp file vào thẻ Jira)
```
