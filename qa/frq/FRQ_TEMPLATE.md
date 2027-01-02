# ĐẶC TẢ YÊU CẦU CHỨC NĂNG (FUNCTIONAL REQUIREMENTS — FRQs)

| Thông tin chung | Chi tiết |
| :--- | :--- |
| **Dự án / Hệ thống** | FamilyConnect — Digital Family Community Platform (Web + REST API) |
| **Mã dự án (`ProjectCode`)** | `KCPM` |
| **Thành viên thực hiện** | `TV<x>` — `<Họ và tên đầy đủ>` *(MSSV: `<nếu có>`)* |
| **Main Flow phụ trách** | **Main Flow `<x>`: `<Tên Main Flow>`** (`M<x>_<module>` · Epic Jira `TEST-<y>`) |
| **Phiên bản tài liệu** | `v1.0` |
| **Ngày cập nhật** | `<YYYY-MM-DD>` |
| **Tài liệu nguồn đối chiếu** | `docs/01-srs/use-cases/<file>.md`, `docs/04-api/openapi/<file>.yaml`, mã nguồn `backend/` & `frontend/` |

---

## 1. Tổng quan Main Flow & Danh mục FRQs

### 1.1. Mô tả luồng chính (Main Flow)
> `<Mô tả ngắn 3–5 dòng chuỗi nghiệp vụ đầu-cuối của Main Flow: Actor bắt đầu từ đâu → đi qua các chức năng nào → trạng thái kết thúc là gì.>`

`[Bước 1: ...]` → `[Bước 2: ...]` → `[Bước 3: ...]` → `[Bước 4: ...]`

### 1.2. Danh mục các FRQ trong Main Flow

| Mã FRQ | Tên chức năng | Route Web / API Endpoint | Vai trò được phép (`x-roles`) | Tham chiếu SRS / UC | Test Case phủ |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `FRQ1` | `<Tên chức năng 1>` | `/<route>` · `<METHOD> /api/v1/...` | `<GUEST / MEMBER / ...>` | `UC-xxx-01`, `BR-xxx-01` | `TC-xxx-001..005` |
| `FRQ2` | `<Tên chức năng 2>` | `/<route>` · `<METHOD> /api/v1/...` | `<...>` | `UC-xxx-02`, `BR-xxx-02` | `TC-xxx-006..009` |

---

## 2. Đặc tả chi tiết từng FRQ

> **Quy ước trình bày thống nhất cho mọi FRQ:**
> - **Input:** Liệt kê dạng tập tham số `{ param1, param2, ... }` kèm bảng chi tiết nguồn, kiểu dữ liệu, bắt buộc/tùy chọn.
> - **Constraints (`s.t.`):** Nêu rõ mọi ràng buộc định dạng, biên min/max, so khớp trường UI, quy tắc nghiệp vụ (`BR-*`), giới hạn tốc độ (`Rate Limit`) và phân quyền (`RBAC`).
> - **Expected Output & Trạng thái:** Nêu rõ **HTTP Status**, **Payload trả về**, **Trạng thái dữ liệu (DB State)**, **Trạng thái giao diện (UI State)** cho cả luồng thành công và bảng các trường hợp ngoại lệ/lỗi.

---

### FRQ1: `<Tên chức năng>` (`<METHOD> /api/v1/...` · Web `/<route>`)

- **Mô tả ngắn:** `<1–2 câu mô tả mục tiêu chức năng>`
- **Actor / Phân quyền:** `<GUEST / MEMBER / BRANCH_ADMIN / SYSTEM_ADMIN>`
- **Tiền điều kiện (Preconditions):** `<VD: Chưa đăng nhập; email chưa tồn tại trong bảng users>`

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ param1, param2, param3, ... }`

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `param1` | Body JSON / UI Form | `string` | Có | `<Mô tả ngắn>` |
| `param2` | Path / Query / Header | `UUID` / `int` | Không | `<Mô tả ngắn>` |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `param1`: `<định dạng, trim/lowercase, độ dài min..max, duy nhất...>` (`BR-xxx-01`)
- `param2`: `<miền giá trị hợp lệ, so khớp giữa các trường nếu có...>` (`BR-xxx-02`)
- **Ràng buộc nghiệp vụ / RBAC / Rate Limit:** `<quyền truy cập, cô lập gia đình/chi, giới hạn số lần gọi...>`

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **HTTP Status:** `<200 OK / 201 Created>`
  - **Response JSON:** `{ "success": true, "data": { ... } }` *(nêu rõ trường KHÔNG trả về như `password_hash`, `token_hash` nếu liên quan)*
  - **Trạng thái dữ liệu (DB State):** `<bảng nào được tạo/cập nhật, cột status chuyển sang giá trị gì, ghi audit_log gì>`
  - **Trạng thái giao diện (UI State):** `<thông báo Toast/banner, xóa form, lưu localStorage, điều hướng sang route nào>`
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi (`error.code`) | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `<VD: Sai định dạng / vượt biên>` | `400` | `VALID_001` | `details[]` chỉ rõ `field` + thông điệp; DB không đổi |
| `<VD: Thiếu/sai token>` | `401` | `AUTH_002` | Xóa token, chuyển về `/login` |
| `<VD: Sai quyền / khác chi / khác họ>` | `403` | `PERM_001` | Chặn thao tác, không lộ dữ liệu |
| `<VD: Không tồn tại tài nguyên>` | `404` | `NOT_FOUND_001` | Báo không tìm thấy |
| `<VD: Trùng lặp / xung đột trạng thái>` | `409` | `<AUTH_004 / ...>` | Không ghi đè dữ liệu |

#### 4. Truy vết Kiểm thử (Test Traceability)
- **Test Case liên quan:** `TC-xxx-001`, `TC-xxx-002` (`qa/test-cases/M<x>_.../M<x>_..._test-cases.csv`)
- **Bug phát hiện ở Sprint 2 (nếu có):** `<TEST-xx hoặc Không có>`

---

## 3. Tổng hợp Ràng buộc Biên & Ma trận Phân quyền của Main Flow

### 3.1. Bảng tổng hợp giá trị biên tham số (Boundary Summary)

| Tham số / Quy tắc | Miền hợp lệ | Biên không hợp lệ | Mã lỗi kỳ vọng | FRQ liên quan |
| :--- | :--- | :--- | :--- | :--- |
| `<Tên tham số>` | `<min .. max>` | `<min-1, max+1>` | `400 VALID_001` | `FRQ1` |

### 3.2. Tóm tắt quy tắc phân quyền / trạng thái cốt lõi
- `<Tóm tắt 3–5 gạch đầu dòng quy tắc RBAC, cô lập dữ liệu chéo gia đình/chi, hoặc vòng đời trạng thái chính của Main Flow>`
