# ĐẶC TẢ YÊU CẦU CHỨC NĂNG (FUNCTIONAL REQUIREMENTS — FRQs)

| Thông tin chung | Chi tiết |
| :--- | :--- |
| **Dự án / Hệ thống** | FamilyConnect — Digital Family Community Platform (Web Next.js 15 + REST API Spring Boot 3.3 + PostgreSQL 16) |
| **Mã dự án (`ProjectCode`)** | `KCPM` |
| **Thành viên thực hiện** | `TV1` — **Đặng Phạm Gia Huy** *(QA Lead / Scrum Master)* |
| **Main Flow phụ trách** | **Main Flow 1: Phân quyền, Xác thực & Quản trị hệ thống** (`M1_auth-rbac` · Epic Jira `TEST-2`) |
| **Phiên bản tài liệu** | `v1.0` |
| **Ngày cập nhật** | `2027-01-02` |
| **Tài liệu nguồn đối chiếu** | `docs/01-srs/use-cases/auth.md` (`UC-AUTH-01..15`, `BR-AUTH-01..26`), `docs/04-api/openapi/auth.yaml`, `docs/01-srs/privacy.md`, mã nguồn `backend/modules/auth/*` & `frontend/src/app/*` |

---

## 1. Tổng quan Main Flow & Danh mục FRQs

### 1.1. Mô tả luồng chính (Main Flow 1: Phân quyền, Xác thực & Quản trị)
> Main Flow 1 kiểm soát toàn bộ vòng đời tài khoản, phiên đăng nhập JWT, xác minh thành viên gia đình, ma trận phân quyền RBAC 4 vai trò (`GUEST`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`) và các công cụ quản trị vận hành hệ thống.
>
> **Lưu ý thiết kế quan trọng của hệ thống:** FamilyConnect **không gửi email OTP** khi đăng ký hoặc quên mật khẩu. Thay vào đó: (1) tài khoản mới đăng ký có trạng thái `ACTIVE` nhưng chưa xác minh gia đình (`NONE` → xin tham gia → `PENDING` → Trưởng chi/Trưởng họ duyệt → `APPROVED`); (2) quên mật khẩu dùng **mã 8 ký tự dùng một lần** (hết hạn 30 phút) do Trưởng họ hoặc `SYSTEM_ADMIN` cấp tay.

`[Khách đăng ký (/register)]` → `[Đăng nhập nhận JWT + Refresh Token (/login)]` → `[Xin tham gia gia đình bằng mã gia đình/chi (/join-family)]` → `[Trưởng chi / Trưởng họ duyệt (/join-requests)]` → `[Truy cập dữ liệu gia đình qua bộ lọc RBAC 5 bước]` → `[Bổ nhiệm Trưởng chi (/family-roles) & Quản trị hệ thống (/admin/*)]`

### 1.2. Danh mục 14 FRQ trong Main Flow 1

| Mã FRQ | Tên chức năng | Route Web / API Endpoint | Vai trò (`x-roles`) | Tham chiếu SRS | Test Case phủ |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `FRQ1` | Đăng ký tài khoản | `/register` · `POST /api/v1/users` | `GUEST` (công khai) | `UC-AUTH-01`, `BR-AUTH-01..03` | `TC-AUTH-001..005` |
| `FRQ2` | Đăng nhập & Giới hạn tốc độ | `/login` · `POST /api/v1/auth/login` | `GUEST` (công khai) | `UC-AUTH-02`, `BR-AUTH-04..06` | `TC-AUTH-006..009` |
| `FRQ3` | Làm mới Token xoay vòng & Đăng xuất | `POST /api/v1/auth/refresh`, `DELETE /api/v1/auth/sessions/current` | Công khai / Đã đăng nhập | `UC-AUTH-03`, `BR-AUTH-05..06` | `TC-AUTH-010..011` |
| `FRQ4` | Đổi mật khẩu | `/profile/password` · `PUT /api/v1/users/me/password` | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` | `UC-AUTH-04`, `BR-AUTH-02, 05` | `TC-AUTH-012..013` |
| `FRQ5` | Đặt lại mật khẩu bằng mã 1 lần | `/forgot-password` · `POST /users/{id}/password-reset-codes`, `POST /auth/password-resets` | Trưởng họ / `SYSTEM_ADMIN` (cấp), `GUEST` (nhập) | `UC-AUTH-15`, `BR-AUTH-24` | `TC-AUTH-014..015` |
| `FRQ6` | Xem & cập nhật hồ sơ cá nhân | `/profile/account` · `GET`, `PATCH /api/v1/users/me` | Mọi tài khoản đã đăng nhập (kể cả `PENDING`) | `UC-AUTH-05`, `BR-AUTH-03, 19` | `TC-AUTH-016` |
| `FRQ7` | Kiểm tra, Xin tham gia & Hủy yêu cầu gia đình | `/join-family`, `/pending-approval` · `GET /users/me/membership`, `POST /join-requests`, `DELETE /join-requests/{id}` | `MEMBER` (chưa xác minh) | `UC-AUTH-06`, `BR-AUTH-08..09` | `TC-AUTH-017..018` |
| `FRQ8` | Xem & Duyệt / Từ chối yêu cầu tham gia | `/join-requests` · `GET /join-requests`, `PATCH /join-requests/{id}` | `BRANCH_ADMIN`, `SYSTEM_ADMIN` | `UC-AUTH-07`, `BR-AUTH-10..11` | `TC-AUTH-019..021` |
| `FRQ9` | Bổ nhiệm & Thu quyền Trưởng chi | `/family-roles` · `GET`, `PUT /api/v1/families/{familyId}/accounts[/{userId}]` | Trưởng họ (`branchId=null`), `SYSTEM_ADMIN` | `UC-AUTH-14`, `BR-AUTH-22` | `TC-AUTH-022` |
| `FRQ10` | Kiểm soát truy cập RBAC & Cô lập chéo gia đình | Bộ lọc JWT + `MembershipQuery` trên mọi API bảo vệ | Mọi Actor (5 bước lọc) | `UC-AUTH-13`, `BR-AUTH-07`, `privacy.md` | `TC-AUTH-023..024` |
| `FRQ11` | Quản lý người dùng (Khóa, Vai trò, Gia đình) | `/admin/nguoi-dung` · `GET /admin/users`, `PATCH /admin/users/{id}`, `PUT .../roles`, `PUT .../membership` | `SYSTEM_ADMIN` | `UC-AUTH-08`, `BR-AUTH-13..14` | `TC-AUTH-025..026` |
| `FRQ12` | Xem & lọc Nhật ký kiểm toán (Audit Log) | `/admin/nhat-ky` · `GET /api/v1/admin/audit-logs` | `SYSTEM_ADMIN` | `UC-AUTH-10`, `BR-AUTH-16, 19` | `TC-AUTH-027` |
| `FRQ13` | Sao lưu & Khôi phục dữ liệu | `/admin/sao-luu` · `POST/GET /admin/backups`, `POST /admin/restores` | `SYSTEM_ADMIN` | `UC-AUTH-11`, `BR-AUTH-17` | `TC-AUTH-028` |
| `FRQ14` | Xem & cập nhật Cấu hình hệ thống | `/admin/cau-hinh` · `GET /admin/configs`, `PUT /admin/configs/{key}` | `SYSTEM_ADMIN` | `UC-AUTH-12`, `BR-AUTH-18` | `TC-AUTH-029..030` |

---

## 2. Đặc tả chi tiết từng FRQ

---

### FRQ1: Đăng ký tài khoản (`POST /api/v1/users` · Web `/register`)

- **Mô tả ngắn:** Khách tạo tài khoản mới bằng email và mật khẩu. Tài khoản khởi tạo ở trạng thái `ACTIVE`, vai trò toàn hệ thống `[MEMBER]`, chưa gắn gia đình nào và **không gửi email OTP**.
- **Actor / Phân quyền:** `GUEST` (công khai, `security: []`).
- **Tiền điều kiện:** Email chưa tồn tại trong bảng `users` (các bản ghi có `deleted_at IS NULL`).

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ email, password, fullName, dateOfBirth, phone }` *(lưu ý: form `/register` trên Web thực tế gồm đúng 5 trường này, không có trường nhập lại mật khẩu)*.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `email` | Body JSON / UI `/register` | `string` (`email`) | Có | Địa chỉ email đăng nhập |
| `password` | Body JSON / UI `/register` | `string` | Có | Mật khẩu tài khoản |
| `fullName` | Body JSON / UI `/register` | `string` | Có | Họ và tên hiển thị |
| `dateOfBirth` | Body JSON / UI `/register` | `string` (`YYYY-MM-DD`) | Có | Ngày sinh dùng kiểm tra điều kiện đủ 16 tuổi |
| `phone` | Body JSON / UI `/register` | `string \| null` | Không | Số điện thoại liên hệ (tùy chọn; UI gửi `null` nếu để trống) |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `email`: không rỗng (`@NotBlank`), tự cắt khoảng trắng đầu/cuối (`trim`) trước khi kiểm `@Email` (`AuthRequests.Register`), chuyển chữ thường (`lowercase`), tối đa `255` ký tự, duy nhất không phân biệt hoa thường trên `users WHERE deleted_at IS NULL` (`BR-AUTH-01`).
- `password`: bắt buộc (`@NotNull`), độ dài **`8 .. 72` ký tự** (giới hạn 72 byte của BCrypt), lưu dưới dạng hash BCrypt (`BR-AUTH-02`).
- `fullName`: không chỉ gồm khoảng trắng (`@NotBlank`), tối đa `150` ký tự.
- `dateOfBirth`: bắt buộc, phải trước ngày hiện tại (`@Past`), và tính đến ngày đăng ký **phải đủ từ `16` tuổi trở lên** (`dob + 16 năm <= hôm nay`, `BR-AUTH-03`).
- `phone`: nếu có gửi (khác `null`), phải khớp regex Việt Nam `^(\+84|0)[0-9]{9,10}$`.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **HTTP Status:** `201 Created` *(không dùng `200` vì tạo mới tài nguyên; không gửi OTP)*.
  - **Response JSON:** `{ "success": true, "data": { id, email (đã trim + lowercase), fullName, phone, dateOfBirth, roles: ["MEMBER"], status: "ACTIVE", createdAt, updatedAt } }` — **tuyệt đối không trả `password_hash`** (`BR-AUTH-19`).
  - **Trạng thái dữ liệu (DB State):** Tạo mới bản ghi `users` (`status = ACTIVE`), gán `MEMBER` ở `user_role`, chưa có `member_verification` (`membership = NONE`), ghi `audit_log` hành động `USER_REGISTERED`.
  - **Trạng thái giao diện (UI State):** Không tự động đăng nhập; chuyển hướng sang `/login?registered=1` và hiện Toast xanh `"Đã tạo tài khoản — Mời bạn đăng nhập."`.
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Email sai định dạng / rỗng, mật khẩu `< 8` hoặc `> 72` ký tự, họ tên rỗng/`> 150`, SĐT sai regex, hoặc tuổi `< 16` | `400` | `VALID_001` | `error.details[]` chỉ rõ từng `field` + `message` tương ứng; DB không tạo bản ghi |
| Email đã tồn tại (kể cả khác chữ hoa/thường như `HA@DEMO...`) | `409` | `AUTH_004` | `"Email đã được đăng ký"`; UI đánh dấu đỏ ô Email; DB không đổi |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-001` → `TC-AUTH-005` (`5/5 Pass`). **Bug:** Không có.

---

### FRQ2: Đăng nhập & Giới hạn tốc độ (`POST /api/v1/auth/login` · Web `/login`)

- **Mô tả ngắn:** Xác thực bằng email và mật khẩu để cấp cặp `accessToken` (JWT HS256) và `refreshToken`, kèm hồ sơ và trạng thái tham gia gia đình (`membership`) để frontend điều hướng đúng màn hình.
- **Actor / Phân quyền:** `GUEST` (công khai, `security: []`).
- **Tiền điều kiện:** Tài khoản tồn tại và ở trạng thái `ACTIVE`; chưa vượt giới hạn 5 lần/phút theo `(IP, email)`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ email, password }` + metadata hệ thống `clientIp` (lấy từ request).

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `email` | Body JSON / UI `/login` | `string` (`email`) | Có | Email đăng nhập |
| `password` | Body JSON / UI `/login` | `string` | Có | Mật khẩu tài khoản |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `email`: không rỗng, tự cắt khoảng trắng đầu/cuối (`trim`) và chuyển chữ thường trước khi so khớp (`AuthRequests.Login`, `BR-AUTH-01`).
- `password`: không rỗng (`@NotBlank`), so khớp BCrypt với `users.password_hash`.
- **Rate Limit (`BR-AUTH-04`):** Tối đa **`5` lần/phút** theo cặp `(IP, email chuẩn hóa)` — vượt lần thứ 6 bị chặn trước khi xác thực.
- **Chống dò email (`BR-AUTH-04`):** Sai email và sai mật khẩu phải trả **cùng một HTTP status, mã lỗi và thông điệp giống hệt nhau**; trạng thái `LOCKED` chỉ được báo khi mật khẩu đã khớp đúng.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **HTTP Status:** `200 OK`.
  - **Response JSON:** `{ "success": true, "data": { accessToken, refreshToken, tokenType: "Bearer", expiresIn (mặc định 900 giây), user, membership: { status, role, familyId, branchId, joinRequestId, rejectReason, canCreateFamily } } }`.
  - **Trạng thái dữ liệu (DB State):** Lưu `SHA-256(refreshToken)` vào bảng `refresh_token` (hạn mặc định 7 ngày), cập nhật `users.last_login_at = now()`, ghi `audit_log` hành động `LOGIN_SUCCESS`.
  - **Trạng thái giao diện (UI State):** Lưu token vào `localStorage` (`BR-AUTH-06`), điều hướng theo `routeAfterLogin`:
    - `SYSTEM_ADMIN` → `/admin/nguoi-dung` (hoặc trang quản trị)
    - `membership.status = APPROVED` → `/` (trang chủ gia đình)
    - `membership.status = PENDING` → `/pending-approval`
    - `membership.status = NONE` hoặc `REJECTED` → `/join-family`
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Thiếu/sai định dạng `email` hoặc trống `password` | `400` | `VALID_001` | Lỗi validation theo từng trường |
| Sai mật khẩu **hoặc** email không tồn tại | `401` | `AUTH_001` | Cùng chuỗi `"Sai email hoặc mật khẩu"`; ghi `LOGIN_FAILED`; không cấp token |
| Đúng mật khẩu nhưng `users.status = LOCKED` | `403` | `AUTH_003` | `"Tài khoản đã bị khóa"`; ghi `LOGIN_BLOCKED`; không cấp token |
| Gọi vượt `5` lần/phút cùng `(IP, email)` | `429` | `RATE_001` | Kèm header `Retry-After` (giây); UI khóa nút Đăng nhập đến hết `Retry-After` |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-006` → `TC-AUTH-009` (`4/4 Pass`). **Bug:** Không có.

---

### FRQ3: Làm mới Token xoay vòng & Đăng xuất (`POST /api/v1/auth/refresh`, `DELETE /api/v1/auth/sessions/current`)

- **Mô tả ngắn:** Cấp cặp token mới theo cơ chế refresh token dùng một lần (rotation) khi access token hết hạn; hoặc thu hồi toàn bộ refresh token khi người dùng đăng xuất.
- **Actor / Phân quyền:** `/auth/refresh`: công khai (xác thực bằng `refreshToken` trong body); `/auth/sessions/current`: mọi vai trò đã đăng nhập (`MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`).
- **Tiền điều kiện:** Có `refreshToken` còn hạn chưa bị thu hồi (với refresh) hoặc `accessToken` hợp lệ (với logout).

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** Refresh: `{ refreshToken }` · Logout: `{ Header Authorization: Bearer <accessToken> }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `refreshToken` | Body JSON (`POST /auth/refresh`) | `string` | Có | Chuỗi refresh token ngẫu nhiên (không phải JWT) |
| `Authorization` | Header (`DELETE /auth/sessions/current`) | `Bearer <JWT>` | Có | Access token hiện tại của người dùng |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `refreshToken`: không rỗng (`@NotBlank`), so khớp theo `SHA-256(refreshToken)` trong bảng `refresh_token`; phải thỏa `revoked_at IS NULL`, `expires_at > now()`, và tài khoản chủ sở hữu có `users.status = ACTIVE` (`BR-AUTH-05`).
- **Dùng một lần (Rotation):** Sau khi làm mới thành công, token cũ lập tức bị đánh dấu `revoked_at = now()`, không thể dùng lại lần 2.
- **Rate Limit (`/auth/refresh`):** Tối đa `20` lần/phút theo IP (`RefreshRateLimiter`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **Refresh (`200 OK`):** Trả `{ "success": true, "data": { accessToken (mới), refreshToken (mới), tokenType: "Bearer", expiresIn } }`. DB: token cũ có `revoked_at != null`, thêm bản ghi hash token mới. Client lưu cặp mới và gọi lại request ban đầu tối đa 1 lần.
  - **Logout (`200 OK`):** Trả `{ "success": true, "data": null }`. DB: đặt `revoked_at = now()` cho **toàn bộ** refresh token chưa thu hồi của user, ghi `audit_log` hành động `LOGOUT`. UI: xóa sạch token khỏi `localStorage` và chuyển về `/login`.
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `refreshToken` rỗng | `400` | `VALID_001` | Lỗi thiếu trường `refreshToken` |
| `refreshToken` sai, hết hạn, đã thu hồi/dùng lại; hoặc thiếu/sai JWT ở Logout | `401` | `AUTH_002` | Client xóa token đã lưu và điều hướng về `/login` |
| Tài khoản chủ sở hữu đã bị khóa (`LOCKED`) | `403` | `AUTH_003` | Chặn cấp token mới, xóa phiên trên client |
| Vượt giới hạn gọi refresh theo IP (`20`/phút) | `429` | `RATE_001` | Kèm header `Retry-After` |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-010`, `TC-AUTH-011` (`2/2 Pass`). **Bug:** Không có.

---

### FRQ4: Đổi mật khẩu (`PUT /api/v1/users/me/password` · Web `/profile/password`)

- **Mô tả ngắn:** Người dùng đã đăng nhập tự đổi mật khẩu khi nhớ mật khẩu hiện tại; hệ thống thu hồi toàn bộ refresh token để buộc đăng nhập lại trên các thiết bị khác.
- **Actor / Phân quyền:** Mọi tài khoản đã đăng nhập (`MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`), kể cả khi chưa xác minh gia đình.
- **Tiền điều kiện:** Đã đăng nhập với `accessToken` hợp lệ và `users.status = ACTIVE`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ currentPassword, newPassword }` *(trên Web `/profile/password` có thêm ô `confirmPassword` kiểm khớp phía client)*.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `currentPassword` | Body JSON / UI | `string` | Có | Mật khẩu hiện tại |
| `newPassword` | Body JSON / UI | `string` | Có | Mật khẩu mới muốn đặt |
| `confirmPassword` | UI `/profile/password` (client-only) | `string` | Có (UI) | Xác nhận nhập lại mật khẩu mới |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `currentPassword`: không rỗng, phải khớp BCrypt với `users.password_hash` hiện tại.
- `newPassword`: độ dài **`8 .. 72` ký tự** (`BR-AUTH-02`).
- `confirmPassword` (trên Web `AccountForms.tsx`): bắt buộc khớp tuyệt đối `newPassword === confirmPassword` (`"Mật khẩu nhập lại không khớp"`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **HTTP Status:** `200 OK`, Response: `{ "success": true, "data": null }`.
  - **Trạng thái dữ liệu (DB State):** Cập nhật `users.password_hash = BCrypt(newPassword)`, đặt `revoked_at = now()` cho mọi `refresh_token` của user (`BR-AUTH-05`), ghi `audit_log` hành động `PASSWORD_CHANGED` (không ghi mật khẩu).
  - **Trạng thái giao diện (UI State):** Chuyển sang `/login?reason=password-changed` kèm Toast `"Đã đổi mật khẩu — Mời bạn đăng nhập lại."`.
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `currentPassword` sai | `400` | `VALID_001` | `details[0].field = "currentPassword"` (không trả `401 AUTH_001`); mật khẩu cũ giữ nguyên |
| `newPassword` `< 8` hoặc `> 72` ký tự; hoặc `confirmPassword` không khớp (UI) | `400` / UI | `VALID_001` | Báo lỗi ngay dưới ô tương ứng; DB không đổi |
| Thiếu/sai token hoặc tài khoản bị khóa | `401` / `403` | `AUTH_002` / `AUTH_003` | Chặn truy cập |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-012`, `TC-AUTH-013` (`2/2 Pass`). **Bug:** Không có.

---

### FRQ5: Đặt lại mật khẩu bằng mã dùng một lần (`POST /users/{userId}/password-reset-codes`, `POST /auth/password-resets` · Web `/forgot-password`)

- **Mô tả ngắn:** Vì hệ thống không gửi email OTP, luồng gồm 2 bước: (a) Trưởng họ hoặc `SYSTEM_ADMIN` cấp mã 8 ký tự một lần; (b) Khách nhập email, mã và mật khẩu mới để đặt lại mật khẩu.
- **Actor / Phân quyền:** Bước cấp mã: Trưởng họ (`BRANCH_ADMIN` với `branchId = null`) hoặc `SYSTEM_ADMIN`; Bước đặt lại: `GUEST` (công khai).
- **Tiền điều kiện:** Tài khoản mục tiêu tồn tại và chưa xóa mềm; khi đặt lại phải có mã chưa dùng, chưa hết hạn 30 phút và chưa sai đủ 5 lần.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** Bước cấp mã: `{ Path userId, Header Authorization }` · Bước đặt lại: `{ email, code, newPassword }` *(UI `/forgot-password` có thêm `confirm`)*.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `userId` | Path (`/users/{userId}/password-reset-codes`) | `UUID` | Có | ID tài khoản cần cấp mã đặt lại |
| `email` | Body JSON / UI `/forgot-password` | `string` (`email`) | Có | Email tài khoản quên mật khẩu |
| `code` | Body JSON / UI `/forgot-password` | `string` | Có | Mã 8 ký tự nhận từ Trưởng họ / Admin |
| `newPassword` | Body JSON / UI `/forgot-password` | `string` | Có | Mật khẩu mới |
| `confirm` | UI `/forgot-password` (client-only) | `string` | Có (UI) | Nhập lại mật khẩu mới |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- **Phân quyền cấp mã (`BR-AUTH-24`):** Trưởng chi có gán chi (`branchId != null`) và `MEMBER` không được cấp (`403 PERM_001`). Không ai được tự cấp cho mình (`403`). Trưởng họ chỉ cấp cho thành viên `APPROVED` cùng dòng họ, không được cấp cho trưởng họ khác hoặc `SYSTEM_ADMIN`.
- `email`: theo `BR-AUTH-01` phải cắt khoảng trắng đầu/cuối và chuyển chữ thường trước khi kiểm định dạng/so khớp.
- `code`: không rỗng, tối đa `20` ký tự, tự động trim & uppercase; sinh từ bảng 32 ký tự `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (bỏ `0, O, 1, I`), dài 8 ký tự, hết hạn sau `30` phút, **sai 5 lần tự hủy mềm** (`MAX_ATTEMPTS = 5`).
- `newPassword`: `8 .. 72` ký tự (`BR-AUTH-02`); trên UI phải khớp `confirm`.
- **Rate Limit (`UC-AUTH-15 5c`):** Bước đặt lại dùng chung giới hạn `5` lần/phút theo `(IP, email)` với đăng nhập (`429 RATE_001`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (Happy Path):**
  - **Cấp mã (`201 Created`):** Trả `{ "success": true, "data": { code: "<8 ký tự>", expiresAt } }` — **chỉ trả mã gốc 1 lần duy nhất**. DB: hủy mềm các mã cũ chưa dùng của `userId`, lưu `BCrypt(code)` vào `password_reset_code`, ghi `PASSWORD_RESET_CODE_ISSUED` (không ghi mã).
  - **Đặt lại mật khẩu (`200 OK`):** Trả `{ "success": true, "data": null }`. DB: đặt `used_at = now()` cho mã, cập nhật `password_hash`, thu hồi mọi `refresh_token`, giữ nguyên trạng thái khóa (`status`), ghi `PASSWORD_RESET`. UI: chuyển sang `/login?reason=password-reset`.
- **Các trường hợp ngoại lệ / lỗi (Error Paths):**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Email không có, mã sai, hết hạn (`> 30` phút), đã dùng hoặc đã sai đủ `5` lần | `400` | `VALID_001` | `details[0].field = "code"`, cùng một thông báo không lộ email tồn tại; tăng `failed_attempts` (đủ 5 → `deleted_at = now()`) |
| Trưởng chi có gán chi / `MEMBER` gọi cấp mã; tự cấp cho mình; trưởng họ cấp cho trưởng họ khác hoặc quản trị *(theo SRS `UC-AUTH-15 1a`)* | `403` | `PERM_001` | Chặn cấp mã |
| `userId` không tồn tại hoặc thuộc dòng họ khác | `404` | `NOT_FOUND_001` | Không lộ tài khoản dòng họ khác |
| Quá `5` lần/phút trên `/auth/password-resets` | `429` | `RATE_001` | Kèm header `Retry-After` |

#### 4. Truy vết Kiểm thử & Sai lệch phát hiện ở Sprint 2
- **Test Case:** `TC-AUTH-014` (**Fail**), `TC-AUTH-015` (**Pass**).
- **2 Bug thật đã log Jira:**
  - [`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45) *(Major)*: `AuthRequests.PasswordReset` (`AuthRequests.java:71-85`) thiếu `email = trim(email)` → gửi email có khoảng trắng đầu/cuối bị trả `400 VALID_001` (`field=email`), vi phạm `BR-AUTH-01`.
  - [`TEST-46`](https://giahuy552345.atlassian.net/browse/TEST-46) *(Minor)*: `PasswordResetService.java:78` kiểm `!target.verified()` trước nên Trưởng họ cấp mã cho `SYSTEM_ADMIN` trả `404 NOT_FOUND_001` thay vì `403 PERM_001` như SRS `UC-AUTH-15 1a`.

---

### FRQ6: Xem & cập nhật hồ sơ cá nhân (`GET`, `PATCH /api/v1/users/me` · Web `/profile/account`)

- **Mô tả ngắn:** Người dùng xem và tự sửa họ tên, số điện thoại, ngày sinh của chính mình (kể cả khi đang ở trạng thái `PENDING` chưa được duyệt vào gia đình); không cho phép đổi email.
- **Actor / Phân quyền:** Mọi người đã đăng nhập (`MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`).
- **Tiền điều kiện:** `accessToken` hợp lệ, `users.status = ACTIVE`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `GET`: `{ Header Authorization }` · `PATCH`: `{ fullName?, phone?, dateOfBirth? }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `fullName` | Body JSON (`PATCH`) / UI | `string` | Không* | Họ và tên mới |
| `phone` | Body JSON (`PATCH`) / UI | `string \| null` | Không* | SĐT mới (`null` để xóa SĐT; không gửi là giữ nguyên) |
| `dateOfBirth` | Body JSON (`PATCH`) / UI | `string` (`YYYY-MM-DD`) | Không* | Ngày sinh mới |

*(Lưu ý: phải gửi ít nhất 1 trong 3 trường — `!nothingSent()`.)*

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `email`: **bất biến** — không có trong `UpdateProfile` DTO; ô Email trên `/profile/account` đặt `readOnly disabled` (`BR-AUTH-01`).
- `fullName`: nếu gửi, không được chỉ chứa khoảng trắng (`(?s).*\S.*`), tối đa `150` ký tự.
- `phone`: nếu gửi khác `null`, khớp regex `^(\+84|0)[0-9]{9,10}$`.
- `dateOfBirth`: nếu gửi, phải trước hôm nay (`@Past`) và đảm bảo **đủ từ `16` tuổi** (`BR-AUTH-03`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):** Trả `{ "success": true, "data": User }` (không lộ `password_hash`). Với `PATCH`: cập nhật cột tương ứng trong `users`, ghi `PROFILE_UPDATED`, UI hiện Toast xanh `"Đã lưu — Hồ sơ đã được cập nhật."` và làm mới tên trên thanh điều hướng.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Không gửi trường nào, `fullName` rỗng/`> 150`, `phone` sai regex, hoặc `dateOfBirth` `< 16` tuổi | `400` | `VALID_001` | Báo lỗi chi tiết theo từng `field`; DB giữ nguyên |
| Thiếu/sai token hoặc tài khoản `LOCKED` | `401` / `403` | `AUTH_002` / `AUTH_003` | Chặn truy cập |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-016` (`Pass`). **Bug:** Không có.

---

### FRQ7: Kiểm tra trạng thái, Xin tham gia & Hủy yêu cầu gia đình (`GET /users/me/membership`, `POST /join-requests`, `DELETE /join-requests/{id}` · Web `/join-family`, `/pending-approval`)

- **Mô tả ngắn:** Thành viên chưa thuộc gia đình nhập mã gia đình (`familyId`) hoặc mã chi (`branchId`) để gửi yêu cầu xin gia nhập, theo dõi trạng thái chờ duyệt/từ chối và tự hủy yêu cầu khi còn `PENDING`.
- **Actor / Phân quyền:** `MEMBER` chưa xác minh (`SYSTEM_ADMIN` không được xin tham gia gia đình theo `BR-AUTH-08`).
- **Tiền điều kiện:** Đã đăng nhập (`ACTIVE`); với `POST`: chưa có `member_verification` ở trạng thái `PENDING` hoặc `APPROVED`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `POST`: `{ code, message? }` · `DELETE`: `{ Path id }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `code` | Body JSON (`POST /join-requests`) / UI | `UUID` | Có | Mã gia đình (`familyId`) hoặc mã chi (`branchId`) |
| `message` | Body JSON (`POST /join-requests`) / UI | `string \| null` | Không | Lời nhắn giới thiệu để trưởng chi đối chiếu |
| `id` | Path (`DELETE /join-requests/{id}`) | `UUID` | Có | ID yêu cầu tham gia cần hủy |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `code`: bắt buộc là UUID hợp lệ, phải tồn tại trong module Gia phả (`findFamilyName` hoặc `findBranchFamily`, `BR-AUTH-09`).
- `message`: tối đa `255` ký tự.
- **Một gia đình mỗi người (`BR-AUTH-08`):** Không được có đồng thời > 1 bản ghi `PENDING`/`APPROVED`; `SYSTEM_ADMIN` bị chặn `403 PERM_001`.
- **Chính chủ khi hủy (`BR-AUTH-11`):** Chỉ người tạo yêu cầu được hủy yêu cầu của chính mình và chỉ khi `status = PENDING`.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công:**
  - `GET /users/me/membership` (`200 OK`): trả bản ghi `PENDING`/`APPROVED` hiện tại, hoặc bản `REJECTED` gần nhất (kèm `rejectReason`), hoặc `NONE`.
  - `POST /join-requests` (`201 Created`): tạo `member_verification` (`role = MEMBER`, `status = PENDING` nếu `membership.approval_mode = MANUAL`, hoặc **`status = APPROVED` ngay lập tức** nếu `membership.approval_mode = AUTO`), ghi `JOIN_REQUESTED`. UI chuyển sang `/pending-approval` (hoặc `/` nếu `AUTO`).
  - `DELETE /join-requests/{id}` (`200 OK`, `data: null`): đổi `status` → `CANCELLED` (giữ lịch sử), ghi `JOIN_CANCELLED`; `membership` quay về `NONE`, UI về `/join-family`.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Thiếu `code` / sai định dạng UUID / `message > 255` ký tự | `400` | `VALID_001` | Báo lỗi chi tiết theo trường |
| `SYSTEM_ADMIN` gửi yêu cầu; hoặc user hủy yêu cầu của người khác (IDOR) | `403` | `PERM_001` | Chặn thao tác |
| `code` không khớp gia đình/chi nào, hoặc `id` hủy không tồn tại | `404` | `NOT_FOUND_001` | Cùng thông báo, không lộ loại mã |
| Đã thuộc gia đình hoặc đang có yêu cầu `PENDING` | `409` | `AUTH_005` | Không tạo trùng |
| Hủy yêu cầu không còn ở trạng thái `PENDING` | `409` | `AUTH_006` | Không thay đổi trạng thái |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-017`, `TC-AUTH-018`, `TC-AUTH-030` (`3/3 Pass`). **Bug:** Không có.

---

### FRQ8: Xem danh sách & Duyệt / Từ chối yêu cầu tham gia (`GET /join-requests`, `PATCH /join-requests/{id}` · Web `/join-requests`)

- **Mô tả ngắn:** Trưởng chi, Trưởng họ hoặc `SYSTEM_ADMIN` xem các yêu cầu `PENDING` trong phạm vi quản lý và phê duyệt (có thể gắn hồ sơ trên cây gia phả / đặt chi) hoặc từ chối kèm lý do.
- **Actor / Phân quyền:** `BRANCH_ADMIN` (trong phạm vi gia đình/chi), `SYSTEM_ADMIN` (mọi gia đình).
- **Tiền điều kiện:** Có yêu cầu `PENDING` nằm trong phạm vi quản lý của người duyệt.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `GET`: `{ status?, familyId?, page?, size?, sort? }` · `PATCH`: `{ Path id, Body { status, rejectReason?, personId?, branchId? } }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `status` (query) | Query (`GET`) | Enum (`PENDING`, `APPROVED`, `REJECTED`, `CANCELLED`, `REMOVED`) | Không | Mặc định `PENDING` |
| `familyId` (query) | Query (`GET`) | `UUID` | Không | Chỉ có tác dụng với `SYSTEM_ADMIN` |
| `page`, `size`, `sort` | Query (`GET`) | `int`, `int`, `string` | Không | `page >= 0`, `size: 1..100` (mặc định 20), `createdAt,desc\|asc` |
| `id` | Path (`PATCH`) | `UUID` | Có | ID yêu cầu tham gia |
| `status` (body) | Body JSON (`PATCH`) | Enum (`APPROVED`, `REJECTED`) | Có | Quyết định duyệt hoặc từ chối |
| `rejectReason` | Body JSON (`PATCH`) | `string \| null` | Không | Lý do từ chối (tối đa `255` ký tự) |
| `personId` | Body JSON (`PATCH`) | `UUID \| null` | Không | ID hồ sơ `person` sẵn có trên cây để gắn tài khoản |
| `branchId` | Body JSON (`PATCH`) | `UUID \| null` | Không | Đặt chi cho thành viên khi duyệt (nếu bỏ trống giữ chi của yêu cầu) |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- **Phạm vi duyệt (`BR-AUTH-10`):** Trưởng chi có `branchId` chỉ thấy & duyệt yêu cầu thuộc chi mình và chi con (`isBranchWithin`); yêu cầu không chọn chi chỉ Trưởng họ (`branchId = null`) và `SYSTEM_ADMIN` duyệt được.
- **Trạng thái nguồn (`UC-AUTH-07 3b`):** Chỉ xử lý yêu cầu đang `PENDING`.
- **Gắn hồ sơ (`BR-AUTH-11`):** Nếu truyền `personId`, hồ sơ phải thuộc cùng `familyId`, từ `16` tuổi trở lên (`BR-GEN-16`) và chưa gắn tài khoản khác.
- `rejectReason`: tối đa `255` ký tự.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):**
  - `GET`: trả danh sách phân trang `JoinRequestData` (kèm `applicantEmail`, `applicantDateOfBirth` để đối chiếu hồ sơ).
  - `PATCH` → `APPROVED`: cập nhật `status = APPROVED`, `reviewed_by`, `reviewed_at`, `branch_id`; gắn `person.user_id` nếu có `personId`; ghi `JOIN_APPROVED`. **Hiệu lực tức thì:** người xin dùng ngay **accessToken cũ** gọi `/posts`, `/tree` nhận `200 OK` không cần đăng nhập lại (`BR-AUTH-11`).
  - `PATCH` → `REJECTED`: cập nhật `status = REJECTED`, `reject_reason`, ghi `JOIN_REJECTED`; người xin thấy lý do trên `/pending-approval` và được phép gửi lại yêu cầu mới (`201`).
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `status` body thiếu/sai enum, `rejectReason > 255`, `size > 100`, hoặc `personId` vi phạm quy tắc gia phả (`GEN_*`) | `400` | `VALID_001` / `GEN_*` | Yêu cầu giữ nguyên `PENDING` |
| `MEMBER` gọi; hoặc `BRANCH_ADMIN` duyệt yêu cầu ngoài chi/gia đình khác; hoặc gán `branchId` ngoài phạm vi | `403` | `PERM_001` | Chặn thao tác |
| Yêu cầu `id` hoặc `branchId` không tồn tại trong gia đình | `404` | `NOT_FOUND_001` | Báo không tìm thấy |
| Yêu cầu không còn ở trạng thái `PENDING` | `409` | `AUTH_006` | Không xử lý lại |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-019`, `TC-AUTH-020`, `TC-AUTH-021` (`3/3 Pass`). **Bug:** Không có.

---

### FRQ9: Bổ nhiệm & Thu quyền Trưởng chi trong dòng họ (`GET`, `PUT /api/v1/families/{familyId}/accounts[/{userId}]` · Web `/family-roles`)

- **Mô tả ngắn:** Trưởng họ xem danh sách tài khoản đã xác minh trong dòng họ (đã ẩn thông tin liên hệ cá nhân) để bổ nhiệm Trưởng chi / đồng quản lý dòng họ hoặc thu quyền về `MEMBER`.
- **Actor / Phân quyền:** Trưởng họ (`BRANCH_ADMIN` có `branchId = null` của đúng dòng họ) hoặc `SYSTEM_ADMIN`.
- **Tiền điều kiện:** Người được bổ nhiệm/thu quyền phải là thành viên `APPROVED` trong `familyId`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `GET`: `{ Path familyId, Query page?, size? }` · `PUT`: `{ Path familyId, Path userId, Body { role, branchId? } }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `familyId` | Path | `UUID` | Có | ID dòng họ |
| `userId` | Path (`PUT`) | `UUID` | Có | ID tài khoản cần đổi vai trò trong họ |
| `role` | Body JSON (`PUT`) | Enum (`MEMBER`, `BRANCH_ADMIN`) | Có | Vai trò mới trong gia đình |
| `branchId` | Body JSON (`PUT`) | `UUID \| null` | Không | Chi quản lý (`null` với `BRANCH_ADMIN` = Trưởng họ) |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- **Phân quyền (`BR-AUTH-22`):** Trưởng chi có gán chi (`branchId != null`), `MEMBER`, hoặc Trưởng họ của dòng họ khác đều bị chặn `403 PERM_001`.
- **Chống mất Trưởng họ (`BR-AUTH-22`):** Không được tự đổi vai trò của chính mình và không được thu quyền Trưởng họ cuối cùng của dòng họ (`409 ADM_001`).
- **Quyền riêng tư (`BR-AUTH-22`):** Danh sách `GET` **tuyệt đối chỉ trả `userId, fullName, role, branchId, branchName`**, không lộ `email` hay `phone`.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):**
  - `GET`: trả danh sách phân trang sắp theo `fullName`, không chứa email/SĐT.
  - `PUT`: cập nhật `member_verification.role` và `branch_id` (có hiệu lực ngay ở request tiếp theo), ghi `MEMBERSHIP_CHANGED` (kèm giá trị cũ/mới), trả `FamilyAccount` sau cập nhật.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Thiếu `role` hoặc `size > 100` | `400` | `VALID_001` | Từ chối cập nhật |
| Trưởng chi có gán chi / `MEMBER` / Trưởng họ dòng họ khác gọi | `403` | `PERM_001` | Chặn truy cập |
| `userId` không phải thành viên `APPROVED` của `familyId`, hoặc `branchId` không thuộc `familyId` | `404` | `NOT_FOUND_001` | Báo không tìm thấy |
| Tự đổi vai trò của mình hoặc thu quyền Trưởng họ cuối cùng | `409` | `ADM_001` | Giữ nguyên vai trò hiện tại |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-022` (`Pass`). **Bug:** Không có.

---

### FRQ10: Kiểm soát truy cập theo vai trò (RBAC) & Cô lập dữ liệu chéo gia đình (`UC-AUTH-13`)

- **Mô tả ngắn:** Bộ lọc bảo mật bắt buộc thực thi trên mọi API không công khai (`JwtAuthenticationFilter` + `MembershipQuery`) nhằm xác định vai trò hiệu lực, chặn tài khoản bị khóa/chưa duyệt và cô lập tuyệt đối dữ liệu giữa các gia đình khác nhau.
- **Actor / Phân quyền:** Mọi Actor (`GUEST`, `LOCKED`, `PENDING`, `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN`).
- **Tiền điều kiện:** Request gọi vào bất kỳ API nào thuộc nhóm tài khoản, dữ liệu gia đình (`/families/*`, `/persons/*`, `/tree`, `/posts`, `/events`, ...) hoặc quản trị (`/admin/*`).

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ Header Authorization: Bearer <JWT>, Path/Query familyId?, branchId?, resourceId? }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `Authorization` | HTTP Header | `Bearer <JWT HS256>` | Có | Chứa claims `sub` (userId), `roles` (`MEMBER`/`SYSTEM_ADMIN`), `iat`, `exp` |
| `familyId` / `branchId` | Path / Query / Resource DB | `UUID` | Tùy API | Định danh phạm vi dữ liệu mục tiêu |

#### 2. Các ràng buộc & Thứ tự kiểm tra 5 bước (`Constraints / s.t.` — `auth.md` mục 4.3)
Hệ thống đánh giá tuần tự và dừng ngay ở bước vi phạm đầu tiên:
1. **Bước 1 — JWT hợp lệ:** Có header Bearer, chữ ký HS256 đúng `JWT_SECRET`, chưa hết hạn `exp`.
2. **Bước 2 — Trạng thái tài khoản:** Tra DB `users.status = ACTIVE` mỗi request (khóa có hiệu lực tức thì).
3. **Bước 3 — Xác minh gia đình (chỉ với API dữ liệu gia đình):** Có `member_verification.status = APPROVED` hoặc có vai trò `SYSTEM_ADMIN`. *(Nhóm `/admin/**` bỏ qua bước 3 để đi thẳng bước 4.)*
4. **Bước 4 — Vai trò hiệu lực khớp `x-roles`:** Thứ tự ưu tiên `SYSTEM_ADMIN` > `BRANCH_ADMIN` (tra từ `member_verification`) > `MEMBER`.
5. **Bước 5 — Cô lập phạm vi (`BR-AUTH-07`, `privacy.md` mục 5):** Đúng `family_id` của người gọi (chặn Cross-Family IDOR), đúng `branch_id` + chi con (với `BRANCH_ADMIN`), đúng chủ sở hữu.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công:** Đạt cả 5 bước → chuyển request tới Controller/Service (`200`/`201`).
- **Các trường hợp ngoại lệ / lỗi (Chuẩn `SecurityErrorHandlers` & `GlobalExceptionHandler`):**

| Bước chặn / Tình huống | HTTP | Mã lỗi | Phản hồi & Hành vi Client |
| :--- | :---: | :--- | :--- |
| Bước 1: Thiếu, sai chữ ký hoặc hết hạn JWT (`GUEST`) | `401` | `AUTH_002` | Client thử refresh 1 lần; thất bại → xóa token, về `/login` |
| Bước 2: Tài khoản bị khóa (`LOCKED`) | `403` | `AUTH_003` | Chặn ngay mọi API; client xóa token, chuyển `/login?reason=locked` |
| Bước 3: Thành viên `PENDING`/`NONE` gọi API dữ liệu gia đình (`/posts`, `/tree`, `/persons`) | `403` | `PERM_002` | Client chuyển hướng `/pending-approval` hoặc `/join-family` |
| Bước 4 & 5: Thiếu vai trò (`/admin/*`), sai chi, hoặc thành viên Họ Nguyễn gọi dữ liệu Họ Trần | `403` | `PERM_001` | Tuyệt đối không rò rỉ dữ liệu dòng họ khác |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-023`, `TC-AUTH-024` (`2/2 Pass`). **Bug:** Không có.

---

### FRQ11: Quản lý người dùng — Tìm kiếm, Khóa/Mở khóa, Đổi vai trò & Gán gia đình (`GET /admin/users`, `PATCH /admin/users/{userId}`, `PUT .../roles`, `PUT .../membership` · Web `/admin/nguoi-dung`)

- **Mô tả ngắn:** Quản trị viên tìm kiếm không dấu tiếng Việt, xem chi tiết, khóa/mở khóa tài khoản, cấp/thu quyền `SYSTEM_ADMIN`, hoặc gán người dùng vào gia đình với vai trò `MEMBER`/`BRANCH_ADMIN`.
- **Actor / Phân quyền:** Chỉ `SYSTEM_ADMIN`.
- **Tiền điều kiện:** Đăng nhập bằng tài khoản `SYSTEM_ADMIN` đang `ACTIVE`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** Tìm kiếm: `{ q?, status?, role?, page?, size?, sort? }` · Khóa/Mở: `{ userId, status, lockReason? }` · Đổi vai trò: `{ userId, roles[] }` · Gán gia đình: `{ userId, familyId, branchId?, role }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `q`, `status`, `role` | Query (`GET /admin/users`) | `string(<=100)`, `UserStatus`, `GlobalRole` | Không | Tìm tên/email không phân biệt hoa thường & dấu tiếng Việt |
| `userId` | Path | `UUID` | Có | ID người dùng mục tiêu |
| `status`, `lockReason` | Body (`PATCH /admin/users/{id}`) | Enum (`ACTIVE`/`LOCKED`), `string(<=255)` | Có / Khi `LOCKED` | Trạng thái khóa & lý do khóa |
| `roles` | Body (`PUT .../roles`) | `GlobalRole[]` (`MEMBER`, `SYSTEM_ADMIN`) | Có | Danh sách vai trò toàn hệ thống mới (luôn gồm `MEMBER`) |
| `familyId`, `branchId`, `role` | Body (`PUT .../membership`) | `UUID`, `UUID \| null`, `MemberRole` | Có / Không / Có | Gia đình, chi quản lý và vai trò gán |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- **Khóa tài khoản (`BR-AUTH-13`):** Khi `status = LOCKED`, `lockReason` **bắt buộc không rỗng** và tối đa `255` ký tự.
- **Chống tự khóa & mất Admin cuối (`BR-AUTH-13`):** Không tự khóa mình, không tự gỡ `SYSTEM_ADMIN` của mình, không khóa/thu quyền `SYSTEM_ADMIN` hoạt động cuối cùng (`409 ADM_001`).
- **Tách biệt `SYSTEM_ADMIN` với gia đình (`BR-AUTH-08`, `BR-AUTH-13`):** Không gán `SYSTEM_ADMIN` cho người đang có `member_verification` `PENDING`/`APPROVED`, và không gán gia đình cho tài khoản đang mang quyền `SYSTEM_ADMIN` (`400 VALID_001`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):** Trả `AdminUserData` (không chứa `password_hash`).
  - Khóa: đặt `status = LOCKED`, lưu `lock_reason`, **thu hồi toàn bộ `refresh_token`**, chặn ngay các request dùng JWT cũ (`403 AUTH_003`), ghi `USER_LOCKED`. Mở khóa: về `ACTIVE`, ghi `USER_UNLOCKED`.
  - Đổi vai trò / Gán gia đình: cập nhật ngay (nếu đổi sang gia đình khác, bản cũ chuyển `REMOVED` và gỡ liên kết `person` cũ qua `GenealogyPort.unlinkAccount`), ghi `ROLE_CHANGED` / `MEMBERSHIP_CHANGED`.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Khóa thiếu `lockReason`; gán gia đình cho `SYSTEM_ADMIN`; cấp `SYSTEM_ADMIN` cho thành viên đã/đang xin vào họ; `roles` rỗng | `400` | `VALID_001` | DB không thay đổi |
| Người gọi không phải `SYSTEM_ADMIN` | `403` | `PERM_001` | Chặn truy cập |
| `userId`, `familyId`, hoặc `branchId` không tồn tại | `404` | `NOT_FOUND_001` | Báo không tìm thấy |
| Tự khóa/tự thu quyền mình hoặc khóa/thu quyền `SYSTEM_ADMIN` cuối cùng | `409` | `ADM_001` | Giữ nguyên trạng thái Admin |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-025`, `TC-AUTH-026` (`2/2 Pass`). **Bug:** Không có.

---

### FRQ12: Xem & lọc Nhật ký kiểm toán Audit Log (`GET /api/v1/admin/audit-logs` · Web `/admin/nhat-ky`)

- **Mô tả ngắn:** Quản trị viên tra cứu, lọc nhật ký các thao tác nhạy cảm trên toàn hệ thống theo dạng chỉ đọc (append-only, không có API sửa/xóa).
- **Actor / Phân quyền:** Chỉ `SYSTEM_ADMIN`.
- **Tiền điều kiện:** Đã đăng nhập `SYSTEM_ADMIN`.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `{ actorUserId?, familyId?, action?, from?, to?, page?, size?, sort? }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `actorUserId`, `familyId` | Query | `UUID` | Không | Lọc theo người thực hiện hoặc dòng họ |
| `action` | Query | `string` (`<= 60`) | Không | Khớp chính xác mã hành động (`USER_LOCKED`, `CONFIG_CHANGED`, ...) |
| `from`, `to` | Query | `ISO-8601 date-time` | Không | Khoảng thời gian `createdAt` (`from <= to`) |
| `page`, `size`, `sort` | Query | `int`, `int`, `string` | Không | `page >= 0`, `size: 1..100` (mặc định 20), `createdAt,desc\|asc` |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `size` bắt buộc trong đoạn `1 .. 100`, `page >= 0`, `from <= to`.
- **Bảo mật dữ liệu nhạy cảm (`BR-AUTH-16`, `BR-AUTH-19`):** Trường `detail` trong nhật ký **tuyệt đối không lưu mật khẩu, JWT, refresh token hay mã đặt lại mật khẩu gốc**; chỉ `SYSTEM_ADMIN` mới xem được địa chỉ IP.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):** Trả `PageResponse<AuditLogData>` gồm `{ id, actorUserId, actorRole, action, targetType, targetId, familyId, ipAddress, detail, createdAt }` + `meta: { page, size, total }`, mặc định sắp mới nhất trước; không làm thay đổi DB.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `size > 100` (VD: `101`), `page < 0`, hoặc `from > to` / sai định dạng ISO-8601 | `400` | `VALID_001` | Báo lỗi tham số lọc/phân trang |
| Không phải `SYSTEM_ADMIN` | `403` | `PERM_001` | Chặn truy cập |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-027` (`Pass`). **Bug:** Không có.

---

### FRQ13: Sao lưu & Khôi phục dữ liệu (`POST/GET /api/v1/admin/backups`, `POST /api/v1/admin/restores` · Web `/admin/sao-luu`)

- **Mô tả ngắn:** Quản trị viên tạo bản sao lưu PostgreSQL (kèm bảng vector) + thư mục uploads thành tệp `.tar.gz`, xem danh sách bản sao lưu và khôi phục dữ liệu kèm xác nhận bắt buộc `RESTORE`.
- **Actor / Phân quyền:** Chỉ `SYSTEM_ADMIN`.
- **Tiền điều kiện:** Không có tác vụ sao lưu/khôi phục nào khác đang chạy (`ReentrantLock`); thư mục `backups/` khả dụng.

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `POST /backups`: `{}` · `GET /backups`: `{ page?, size? }` · `POST /restores`: `{ backupId, confirmText }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `page`, `size` | Query (`GET /backups`) | `int` | Không | `page >= 0`, `size: 1..100` |
| `backupId` | Body JSON (`POST /restores`) | `string` | Có | Mã tệp sao lưu (không kèm đuôi `.tar.gz`) |
| `confirmText` | Body JSON (`POST /restores`) | `string` | Có | Chuỗi xác nhận ghi đè dữ liệu |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.`)
- `confirmText`: phải bằng **chính xác chuỗi in hoa `"RESTORE"`** (phân biệt hoa thường; `"restore"` bị chặn `400 VALID_001`, `BR-AUTH-17`).
- `backupId`: phải khớp đúng regex `^familyconnect-\d{8}-\d{6}$` (`BackupService.BACKUP_ID`, chống path traversal) và tồn tại tệp `<backupId>.tar.gz` trong thư mục sao lưu.
- **Độc quyền tiến trình (`BR-AUTH-17`):** Tại một thời điểm chỉ chạy tối đa 1 tác vụ backup/restore (`409 ADM_003`).

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công:**
  - `POST /admin/backups` (`201 Created`): chạy `backup.sh`, tạo `<id>.tar.gz`, ghi `BACKUP_CREATED`, trả `{ id, fileName, fileSizeBytes, createdAt }`.
  - `GET /admin/backups` (`200 OK`): liệt kê phân trang mới nhất trước.
  - `POST /admin/restores` (`200 OK`): chạy `restore.sh`, ghi đè DB + uploads, **thu hồi toàn bộ `refresh_token`** (`BR-AUTH-17`), ghi `RESTORE_COMPLETED`, trả `{ backupId, restoredAt }`.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| `confirmText != "RESTORE"` hoặc `backupId` sai regex `familyconnect-\d{8}-\d{6}` | `400` | `VALID_001` | Từ chối trước khi chạy script; DB an toàn |
| Không phải `SYSTEM_ADMIN` | `403` | `PERM_001` | Chặn truy cập |
| `backupId` đúng định dạng nhưng tệp không tồn tại | `404` | `NOT_FOUND_001` | Báo không tìm thấy |
| Đang có tác vụ backup/restore khác đang chạy | `409` | `ADM_003` | Không chạy chồng |
| Bản sao lưu khác phiên bản Flyway migration với DB hiện tại (exit code 3) | `409` | `CONFLICT_001` | Dừng trước `pg_restore`, không làm hỏng DB hiện tại |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-028` (`Pass`). **Bug:** Không có.

---

### FRQ14: Xem & cập nhật Cấu hình hệ thống (`GET /api/v1/admin/configs`, `PUT /api/v1/admin/configs/{key}` · Web `/admin/cau-hinh`)

- **Mô tả ngắn:** Quản trị viên xem và chỉnh sửa các tham số vận hành khởi tạo sẵn qua Flyway (áp dụng động qua `SystemConfigQuery` trong vòng 60 giây mà không cần khởi động lại backend).
- **Actor / Phân quyền:** Chỉ `SYSTEM_ADMIN`.
- **Tiền điều kiện:** Khóa `key` đã tồn tại trong bảng `system_config` (không cho tạo/xóa khóa qua API).

#### 1. Tham số truyền vào (`Input`)
- **Tập tham số:** `GET`: `{ Header Authorization }` · `PUT`: `{ Path key, Body { value } }`.

| Tham số | Nguồn | Kiểu dữ liệu | Bắt buộc | Mô tả |
| :--- | :--- | :--- | :---: | :--- |
| `key` | Path (`PUT /admin/configs/{key}`) | `string` | Có | Tên khóa cấu hình (khớp `^[a-z0-9_.]{3,100}$`) |
| `value` | Body JSON (`PUT`) | `string` | Có | Giá trị cấu hình mới dưới dạng chuỗi |

#### 2. Các ràng buộc với tham số (`Constraints / s.t.` — `SystemConfigService.RULES`, `BR-AUTH-18`)
- `app.name`: chuỗi không rỗng sau trim, `1 .. 100` ký tự.
- `ai.search.enabled`, `ai.chat.enabled`, `ai.summary.enabled`: một trong `{ "true", "false" }`.
- `ai.chat.limit_per_hour`: số nguyên `1 .. 200` (mặc định `20`).
- `upload.max_image_mb`: số nguyên `1 .. 5`.
- `upload.allowed_image_types`: tập con không rỗng của `{ jpg, png, webp }`.
- `membership.approval_mode`: một trong `{ "MANUAL", "AUTO" }` (mặc định `MANUAL`).
- `auth.access_token_minutes`: số nguyên **`5 .. 60`** phút (mặc định `15`).
- `auth.refresh_token_days`: số nguyên **`1 .. 30`** ngày (mặc định `7`).
- **Không lưu bí mật (`BR-AUTH-18`):** `JWT_SECRET`, `POSTGRES_PASSWORD`, `GEMINI_API_KEY` chỉ nằm ở biến môi trường, tuyệt đối không xuất hiện trong `GET /admin/configs`.

#### 3. Output kỳ vọng (`Expected Output & Trạng thái`)
- **Luồng thành công (`200 OK`):**
  - `GET`: trả danh sách đầy đủ khóa cấu hình kèm `value`, `valueType`, `group`, `defaultValue`, `description`, `updatedBy`, `updatedAt`.
  - `PUT`: lưu `value` đã chuẩn hóa vào `system_config`, xóa bộ nhớ đệm (`CACHE_TTL = 60s`), ghi `CONFIG_CHANGED` kèm `{ key, oldValue, newValue }`, trả đối tượng cấu hình mới. Khi `membership.approval_mode = AUTO`, yêu cầu `POST /join-requests` lập tức nhận `status = APPROVED`.
- **Các trường hợp ngoại lệ / lỗi:**

| Điều kiện vi phạm | HTTP | Mã lỗi | Phản hồi chi tiết & Trạng thái |
| :--- | :---: | :--- | :--- |
| Giá trị sai kiểu hoặc ngoài khoảng (VD: `auth.access_token_minutes = 4` hoặc `61`) | `400` | `VALID_001` | Giữ nguyên giá trị cũ |
| Không phải `SYSTEM_ADMIN` | `403` | `PERM_001` | Chặn truy cập |
| Khóa `key` không tồn tại (VD: `key.khong.ton.tai`) | `404` | `NOT_FOUND_001` | Không tự tạo khóa mới |

#### 4. Truy vết Kiểm thử
- **Test Case:** `TC-AUTH-029`, `TC-AUTH-030` (`2/2 Pass`). **Bug:** Không có.

---

## 3. Tổng hợp Ràng buộc Biên & Ma trận Phân quyền của Main Flow 1

### 3.1. Bảng tổng hợp giá trị biên tham số (Boundary Summary)

| Tham số / Quy tắc | Miền hợp lệ | Giá trị biên không hợp lệ | Mã lỗi kỳ vọng | FRQ |
| :--- | :--- | :--- | :--- | :--- |
| Độ dài mật khẩu (`BR-AUTH-02`) | `8 .. 72` ký tự | `7` ký tự, `73` ký tự | `400 VALID_001` | `FRQ1, 4, 5` |
| Tuổi đăng ký / cập nhật hồ sơ (`BR-AUTH-03`) | `>= 16` tuổi | `15` tuổi 364 ngày (`dob > hôm nay - 16 năm`) | `400 VALID_001` | `FRQ1, 6` |
| Giới hạn đăng nhập / đặt lại MK (`BR-AUTH-04`) | `1 .. 5` lần/phút (IP + email) | Lần thứ `6` trong cửa sổ 60 giây | `429 RATE_001` + `Retry-After` | `FRQ2, 5` |
| Số lần nhập sai mã đặt lại MK (`BR-AUTH-24`) | `0 .. 4` lần sai (còn hạn 30 phút) | Lần sai thứ `5` → hủy mềm mã | `400 VALID_001` (`field=code`) | `FRQ5` |
| Kích thước trang danh sách `size` | `1 .. 100` | `0`, `101` | `400 VALID_001` | `FRQ8, 9, 11..13` |
| Thời hạn Access Token (`auth.access_token_minutes`) | `5 .. 60` phút | `4` phút, `61` phút | `400 VALID_001` | `FRQ14` |
| Chuỗi xác nhận khôi phục (`confirmText`) | Chính xác `"RESTORE"` | `""`, `"restore"` (chữ thường) | `400 VALID_001` | `FRQ13` |

### 3.2. Tóm tắt quy tắc phân quyền & trạng thái cốt lõi
- **Thứ tự kiểm tra cố định (Mục 4.3 SRS):** `401 AUTH_002` (JWT) → `403 AUTH_003` (`LOCKED`) → `403 PERM_002` (chưa duyệt gọi API gia đình) → `403 PERM_001` (thiếu vai trò hoặc sai phạm vi gia đình/chi).
- **Hiệu lực tức thì không cần cấp lại JWT:** Trạng thái `LOCKED`, trạng thái duyệt `APPROVED` và vai trò `BRANCH_ADMIN` được tra trực tiếp từ CSDL ở mỗi request thay vì đóng cứng trong JWT claims.
- **Tách biệt quản trị & gia đình (`BR-AUTH-08`, `BR-AUTH-13`):** `SYSTEM_ADMIN` không thuộc bất kỳ gia đình nào; không cho phép tự khóa hoặc thu quyền quản trị viên / trưởng họ cuối cùng (`409 ADM_001`).
- **Kết quả kiểm chứng thực tế Sprint 2 (`TEST-15`):** Đã thực thi trực tiếp `30/30` Test Case tương ứng `FRQ1..FRQ14` (**29 Pass / 1 Fail**), phát hiện và ghi nhận 2 Bug thật ở `FRQ5` ([`TEST-45`](https://giahuy552345.atlassian.net/browse/TEST-45), [`TEST-46`](https://giahuy552345.atlassian.net/browse/TEST-46)).
