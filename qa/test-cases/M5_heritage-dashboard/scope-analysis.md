# Scope Analysis — Module 5: Di sản, Danh bạ, Dashboard & Reports (TV5)

- **Ticket:** `TEST-13` | **Sprint:** 1 | **Phụ trách:** TV5 — Ngo Xuan Thang
- **Epic:** `TEST-6` — Module 5: Di sản, Danh bạ & Báo cáo
- **Tài liệu đối chiếu:** `docs/01-srs/use-cases/heritage-directory-dashboard.md`, `docs/04-api/openapi/heritage-directory-dashboard.yaml` (OpenAPI 3.0.3, version 1.2.0), `qa/agent-guides/TV5.md`, `qa/test-cases/M5_heritage-dashboard/README.md`
- **Phạm vi file này:** checklist phạm vi kiểm thử cho `TEST-13`. Chưa gọi API, chưa mở giao diện, chưa chạy Docker. Mọi dòng thực thi bên dưới là **Not Run**. Không ghi Pass/Fail.

---

## 1. Màn hình Web phụ trách (`http://localhost:3000`)

Nguồn route: `qa/agent-guides/TV5.md` và `qa/test-cases/M5_heritage-dashboard/README.md`. Trạng thái mở trang: **Not Run**.

- **Di sản:** `/heritage`, `/heritage/photos`, `/heritage/documents`
- **Danh bạ & tìm kiếm:** `/directory`, `/search`
- **Dashboard & báo cáo:** `/dashboard`, `/reports` (SRS và OpenAPI: chỉ `BRANCH_ADMIN` và `SYSTEM_ADMIN`; `MEMBER` không xem)

---

## 2. Danh sách 23 API (`docs/04-api/openapi/heritage-directory-dashboard.yaml`, prefix `/api/v1`)

11 path, 23 operation. Security scheme: `bearerAuth`. Envelope JSON `{ success, data, error }`. API xóa trả `200` với `{ success: true, data: null }`, không dùng `204`. `size` danh sách tối đa 100; vượt thì `400 VALID_001`. `SYSTEM_ADMIN` không thuộc gia đình nào nên phải truyền `familyId` ở API danh sách, tạo mới và thống kê.

Upload ảnh/PDF **không** có operation trong file OpenAPI này. Tài liệu ghi tải file trước bằng `POST /media` của module community (`ownerType = HERITAGE`), rồi gắn `mediaId`.

| Nhóm | Method & Endpoint | Use Case | Quyền cho phép (`x-roles`) |
| :--- | :--- | :--- | :--- |
| **Directory** | `GET /directory/members` | UC-DIR-01 (danh bạ và tìm kiếm) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Directory** | `GET /directory/members/{personId}/profession-profile` | UC-DIR-02 (xem nghề nghiệp) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Directory** | `PUT /directory/members/{personId}/profession-profile` | UC-DIR-02 (tạo 201 / ghi đè 200) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Directory** | `GET /directory/members/{personId}/education-profile` | UC-DIR-02 (xem học vấn) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Directory** | `PUT /directory/members/{personId}/education-profile` | UC-DIR-02 (tạo 201 / ghi đè 200) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/documents` | UC-HER-01 (danh sách, lọc `category`) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `POST /heritage/documents` | UC-HER-01 (thêm tài liệu) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/documents/{id}` | UC-HER-01 (chi tiết) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `PATCH /heritage/documents/{id}` | UC-HER-01 (sửa; không đổi `mediaId`) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `DELETE /heritage/documents/{id}` | UC-HER-01 (xóa mềm) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/stories` | UC-HER-02 (danh sách) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `POST /heritage/stories` | UC-HER-02 (đăng câu chuyện) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/stories/{id}` | UC-HER-02 (chi tiết) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `PATCH /heritage/stories/{id}` | UC-HER-02 (sửa) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `DELETE /heritage/stories/{id}` | UC-HER-02 (xóa) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/photos` | UC-HER-03 (thư viện ảnh; không có POST trong file này) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `GET /heritage/outstanding-members` | UC-HER-04 (danh sách) | `MEMBER`, `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `POST /heritage/outstanding-members` | UC-HER-04 (thêm) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `PATCH /heritage/outstanding-members/{id}` | UC-HER-04 (sửa) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Heritage** | `DELETE /heritage/outstanding-members/{id}` | UC-HER-04 (xóa mềm) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Dashboard** | `GET /dashboard/statistics` | UC-DSH-01 | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Dashboard** | `GET /dashboard/reports/members` | UC-DSH-02 (CSV) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |
| **Dashboard** | `GET /dashboard/reports/{reportType}/pdf` | UC-DSH-03 (`GENEALOGY`, `COMMUNITY`, `EVENTS`) | `BRANCH_ADMIN`, `SYSTEM_ADMIN` |

Tham số cần có trong test case sau (chưa gọi thử):

- Danh bạ: `keyword`, `job`, `location` (tỉnh/thành `current_province`, không phải nơi làm việc), `generation` (số nguyên, tối thiểu 1), `page`, `size`, `sort`.
- So khớp chuỗi danh bạ theo OpenAPI: chứa chuỗi, không phân biệt hoa thường và dấu (`nguyen` khớp `Nguyễn`, `ha noi` khớp `Hà Nội`).
- Dashboard / CSV / PDF: `branchId` tùy chọn; PDF bắt buộc `from` và `to` (bao gồm hai mốc, cách nhau tối đa 366 ngày, múi giờ `Asia/Ho_Chi_Minh`).
- `GET /heritage/stories` có query `mediaId` không bắt buộc. Xem mục 7.

---

## 3. Quy tắc nghiệp vụ & Ma trận kiểm tra RBAC trọng tâm

Ma trận dưới đây chép từ SRS và `x-roles` trong OpenAPI. Chưa thực thi. Ô "Không" nghĩa là tài liệu quy định từ chối (`403`), không phải kết quả đã đo.

| Chức năng | `MEMBER` đã xác minh | `BRANCH_ADMIN` | `SYSTEM_ADMIN` | Chưa đăng nhập / chưa xác minh |
| :--- | :--- | :--- | :--- | :--- |
| Xem và tìm danh bạ | Có | Có | Có (truyền `familyId`) | `401 AUTH_002` / `403 PERM_002` |
| Xem hồ sơ nghề nghiệp, học vấn | Có | Có | Có | `401` / `403 PERM_002` |
| Sửa hồ sơ của chính mình | Có | Có nếu là chính chủ | Có nếu là chính chủ | `401` / `403 PERM_002` |
| Sửa hồ sơ con dưới 16 tuổi (`parent_child`) | Có (cha/mẹ) | Có (cha/mẹ) | Có (cha/mẹ) | `403` khi không đủ quyền |
| Sửa hồ sơ người đã gắn tài khoản, không phải chính chủ | Không (`403 PERM_001`) | SRS BR-DIR-03: không. Xem mục 7 | SRS BR-DIR-03: không. Xem mục 7 | `403` |
| Xem tài liệu, câu chuyện, ảnh, người tiêu biểu | Có | Có | Có (truyền `familyId` ở danh sách) | `401` / `403 PERM_002` |
| Thêm / sửa / xóa tài liệu | Không (`403 PERM_001`) | Có (tài liệu thuộc cả gia đình, không gắn chi) | Có | `403` |
| Thêm câu chuyện | Có | Có | Có | `403 PERM_002` nếu chưa xác minh |
| Sửa / xóa câu chuyện | SRS: tác giả của mình; người khác thì `403 PERM_001` | Có | Có | `403` |
| Thêm / sửa / xóa người tiêu biểu | Không (`403 PERM_001`) | Có, trong chi của mình (BR-GEN-14) | Có | `403` |
| Xem `GET /dashboard/statistics` | Không (`403 PERM_001`) | Có; `branchId` ngoài phạm vi thì `403 PERM_001` | Có (truyền `familyId`) | `401` / `403 PERM_002` |
| Xuất CSV và PDF | Không (`403 PERM_001`) | Có, trong phạm vi chi | Có | `401` / `403 PERM_002` |

1. **Thứ tự lỗi lặp lại trong SRS:** token không hợp lệ hoặc hết hạn (`401 AUTH_002`) → chưa xác minh vào gia đình (`403 PERM_002`) → không đủ vai trò hoặc sai phạm vi gia đình/chi (`403 PERM_001`) → dữ liệu không hợp lệ (`400 VALID_001`) → không tìm thấy (`404 NOT_FOUND_001`).
2. **Danh bạ (`UC-DIR-01`, BR-DIR-01):** không truyền bộ lọc thì trả toàn bộ danh bạ. Trẻ dưới 16 tuổi không xuất hiện trong kết quả lọc nghề nghiệp / nơi ở. Trong danh bạ chung, trẻ chỉ có họ tên, quan hệ, năm sinh; liên hệ, nơi làm việc, trường học bị ẩn.
3. **Hồ sơ (`UC-DIR-02`):** mỗi người một dòng nghề nghiệp và một dòng học vấn đang active. Chưa có hồ sơ thì GET trả `404`. PUT tạo mới trả `201`, ghi đè trả `200`. `graduationYear` không bắt buộc; SRS BR-DIR-02 và OpenAPI: tối thiểu 1900, tối đa năm hiện tại + 10.
4. **Tài liệu (`UC-HER-01`, BR-HER-01):** `mediaId` phải tồn tại, `ownerType = HERITAGE`, cùng `family_id`; khác gia đình thì `403 PERM_001` (chống IDOR); không tồn tại thì `404`. Ảnh `jpg`/`png`/`webp` tối đa 5 MB; PDF tối đa 10 MB. Xóa là xóa mềm và SRS ghi giữ bản ghi `media`. `MEMBER` gọi POST/PATCH/DELETE thì `403 PERM_001`.
5. **Câu chuyện (`UC-HER-02`, BR-HER-02):** tiêu đề và nội dung không được rỗng (`400 VALID_001`). `relatedPersonId` nếu có phải cùng gia đình (`403 PERM_001` nếu khác gia đình, `404` nếu không tồn tại). Tên tác giả tra qua interface bằng người đăng.
6. **Ảnh (`UC-HER-03`, BR-HER-03):** chỉ tệp `jpg`/`png`/`webp` chưa được `heritage_document` tham chiếu. PDF và ảnh đã gắn tài liệu không nằm trong thư viện ảnh. Không có `POST /heritage/photos` trong OpenAPI module này.
7. **Người tiêu biểu (`UC-HER-04`, BR-HER-04):** mỗi người một lần trong gia đình khi chưa xóa mềm; trùng thì `409 HER_001`. `personId` khác gia đình hoặc ngoài chi của `BRANCH_ADMIN` thì `403 PERM_001`.
8. **Dashboard (`UC-DSH-01`, BR-DSH-01):** chỉ `BRANCH_ADMIN` và `SYSTEM_ADMIN`. `BRANCH_ADMIN` xem chi của mình, hoặc cả gia đình nếu không gán chi. Thống kê nghề nghiệp và nơi ở loại trẻ dưới 16 tuổi và người đã mất. `weeklyPosts` là 8 tuần gần nhất theo `Asia/Ho_Chi_Minh`; tuần không có bài thì `postCount = 0`. OpenAPI ghi cache 30 giây theo cặp `familyId` và `branchId` hiệu lực. Nhóm tuổi trong SRS: `Dưới 16`, `16-29`, `30-44`, `45-59`, `60+`.
9. **Tài khoản demo ghi trong `AGENTS.md` (chưa đăng nhập trong `TEST-13`):**
   - `phuc@demo.familyconnect.vn` — `BRANCH_ADMIN` (trưởng họ), mật khẩu `Demo@2026`
   - `hung@demo.familyconnect.vn` — `BRANCH_ADMIN` (trưởng chi 3), mật khẩu `Demo@2026`
   - `ha@demo.familyconnect.vn` — `MEMBER` đã xác minh, mật khẩu `Demo@2026`
   - `tu@demo.familyconnect.vn` — `GUEST` / chờ duyệt, mật khẩu `Demo@2026`
   - `SYSTEM_ADMIN`: email và mật khẩu theo `BOOTSTRAP_ADMIN_EMAIL` / `BOOTSTRAP_ADMIN_PASSWORD` trong `.env` (không có giá trị cố định trong `AGENTS.md`)

---

## 4. Quy tắc riêng tư trẻ em (phạm vi kiểm tra, chưa chạy)

Nguồn: SRS BR-DIR-01, BR-DSH-01, BR-DSH-02, BR-DSH-03 và phần mô tả OpenAPI. Trạng thái: **Not Run**.

- Danh bạ chung: trẻ dưới 16 tuổi chỉ trả `fullName`, `relationship`, `birthYear`; các trường còn lại là null. Không trả địa chỉ chi tiết cho mọi đối tượng.
- Tìm theo `job` hoặc `location`: trẻ dưới 16 tuổi không nằm trong kết quả.
- CSV: trẻ dưới 16 tuổi chỉ điền `id`, `fullName`, `relationship`, `birthYear`; các cột còn lại để trống. Không xuất thông tin liên hệ và địa chỉ chi tiết.
- PDF và thống kê nghề nghiệp / nơi ở: loại dữ liệu nghề nghiệp và nơi ở của trẻ dưới 16 tuổi. SRS mục dashboard: thống kê nghề và nơi ở cũng loại người đã mất.
- Hồ sơ: cha/mẹ được sửa hồ sơ con dưới 16 tuổi theo quan hệ `parent_child`.

`TV5.md` và README module 5 ghi bộ seed demo có 53 người để đối chiếu số dòng CSV và số liệu dashboard. File này chưa đọc script seed và chưa đếm dữ liệu. Con số 53 là ghi chú tài liệu, chưa phải kết quả kiểm thử.

---

## 5. Kiểm thử CSV và PDF (phạm vi, chưa chạy)

Trạng thái toàn bộ mục này: **Not Run**. HTTP 200 một mình không đủ điều kiện đạt khi sang TEST-22 / TEST-23.

**CSV — `GET /dashboard/reports/members`**

- Query `format`: OpenAPI chỉ khai báo `csv`.
- Nội dung thành công: `text/csv; charset=UTF-8`, header `Content-Disposition` dạng attachment.
- Cột camelCase: `id`, `fullName`, `birthYear`, `gender`, `relationship`, `generation`, `jobTitle`, `workLocation`.
- UTF-8 có BOM để Excel đọc tiếng Việt.
- Ô bắt đầu bằng `=`, `+`, `-`, `@` được thêm dấu `'` phía trước.
- Mỗi lần xuất ghi audit log (SRS và OpenAPI dẫn SCRUM-57). Chưa có cách kiểm audit log trong phạm vi API của file OpenAPI này.
- `MEMBER` gọi: `403 PERM_001`. `branchId` ngoài phạm vi: `403 PERM_001`.

**PDF — `GET /dashboard/reports/{reportType}/pdf`**

- `reportType` hợp lệ: `GENEALOGY`, `COMMUNITY`, `EVENTS`. Giá trị khác: `400 VALID_001`.
- `from` và `to` bắt buộc. `to` trước `from`, hoặc khoảng cách trên 366 ngày: `400 VALID_001`.
- Nội dung thành công: `application/pdf`. SRS yêu cầu tiếng Việt, tiêu đề, ngày tạo, người tạo, bảng/biểu đồ, số trang; dữ liệu rỗng và bảng nhiều trang vẫn tạo được file. Phạm vi trên PDF ghi tên gia đình và tên chi, không in UUID.
- `GENEALOGY`: tổng thành viên, thế hệ, giới tính, độ tuổi, nghề nghiệp, nơi ở; là ảnh chụp hiện tại, không lọc hồi cứu theo ngày.
- `COMMUNITY`: bài đăng, bình luận, reaction theo tuần trong khoảng ngày.
- `EVENTS`: số sự kiện, RSVP, lượt điểm danh, tỷ lệ điểm danh = RSVP `GOING` đã điểm danh / tổng RSVP `GOING`.
- `MEMBER` hoặc `branchId` ngoài phạm vi: `403 PERM_001`. Mỗi lần xuất ghi audit log.

Việc mở file, kiểm font, dung lượng lớn hơn 0 và đối chiếu số dòng chỉ làm sau khi app chạy. Chưa tải file nào trong `TEST-13`.

---

## 6. Trường hợp lỗi cần kiểm (kỳ vọng theo tài liệu, trạng thái Not Run)

| Tình huống (theo SRS / OpenAPI) | Mã tài liệu ghi | Trạng thái |
| :--- | :--- | :--- |
| Không có token hoặc token hết hạn | `401 AUTH_002` | Not Run |
| Đã đăng nhập nhưng chưa được duyệt vào gia đình | `403 PERM_002` | Not Run |
| `MEMBER` thêm/sửa/xóa tài liệu hoặc người tiêu biểu | `403 PERM_001` | Not Run |
| `MEMBER` gọi statistics, CSV hoặc PDF | `403 PERM_001` | Not Run |
| `mediaId` hoặc `personId` thuộc gia đình khác; `branchId` ngoài phạm vi | `403 PERM_001` | Not Run |
| Sửa hoặc xóa câu chuyện của người khác khi không phải admin | `403 PERM_001` | Not Run |
| Thiếu tiêu đề/nội dung, `size` > 100, `reportType` sai, khoảng ngày PDF > 366 ngày, năm tốt nghiệp vượt trần | `400 VALID_001` | Not Run |
| Hồ sơ / tài liệu / câu chuyện / người tiêu biểu không tồn tại | `404 NOT_FOUND_001` | Not Run |
| Thêm người tiêu biểu đã có (chưa xóa mềm) | `409 HER_001` | Not Run |
| Ảnh sai định dạng hoặc quá dung lượng khi upload qua community | `415 FILE_002` hoặc `413 FILE_001` | Not Run |
| Xóa mềm tài liệu, câu chuyện hoặc người tiêu biểu | `200`, `data: null` | Not Run |

`HER_001` là mã lỗi riêng của module trong SRS: HTTP 409, thông điệp "Thành viên đã tồn tại trong danh sách tiêu biểu."

---

## 7. Điểm chưa thống nhất giữa SRS và OpenAPI

Chỉ ghi khác nhau giữa hai tài liệu. Chưa đối chiếu mã nguồn và chưa quyết định bên nào đúng khi chạy.

1. **Sửa hồ sơ người đã có tài khoản.** SRS BR-DIR-03 (ghi ngày 16/11/2026, cập nhật 18/11/2026): hồ sơ đã gắn `person.user_id` chỉ chính chủ sửa; cha/mẹ vẫn sửa cho con dưới 16 tuổi; trưởng chi, trưởng họ và `SYSTEM_ADMIN` không sửa được. OpenAPI `PUT .../profession-profile` mô tả quyền của `BRANCH_ADMIN` là "trong phạm vi chi (kể cả người chưa có tài khoản)" và không lặp lại câu cấm sửa người đã gắn tài khoản. `PUT` học vấn chỉ nói "quyền giống hồ sơ nghề nghiệp".
2. **Query `mediaId`.** SRS UC-HER-03: GET thư viện ảnh có tham số tùy chọn `mediaId`, chỉ tìm ảnh trong đúng gia đình và vẫn loại PDF cùng ảnh đã gắn tài liệu. OpenAPI `GET /heritage/photos` không khai báo `mediaId`. Tham số `mediaId` nằm ở `GET /heritage/stories`, mô tả "Trả riêng ảnh này nếu thuộc thư viện của gia đình; dùng để mở nguồn từ tìm kiếm AI."

`TV5.md` gắn TEST-35 với NFR-12 và ngưỡng dưới 1 giây cho `/tree`, `/posts`, `/directory/members`. Dòng NFR-12 trong `docs/01-srs/srs.md` ghi API cây gia phả dưới 1 giây với 5.000 người và tìm kiếm ngữ nghĩa dưới 2 giây. Hai câu không trùng khớp. Performance không thuộc đầu ra của `TEST-13`.

---

## 8. Checklist môi trường và giao diện

Phiên phân tích `TEST-13` không chạy Docker, không cài phần mềm và không gọi `localhost`. Các mục dưới đây là **Not Run**.

| Hạng mục | Điều kiện tài liệu yêu cầu | Trạng thái |
| :--- | :--- | :--- |
| File `.env` | Copy từ `.env.example`; điền `POSTGRES_PASSWORD` và `JWT_SECRET` (≥ 32 ký tự); không commit | Not Run. Lần tìm file chỉ thấy `.env.example` ở thư mục gốc, không thấy `.env` |
| `GEMINI_API_KEY` | Được để trống | Not Run |
| `SYSTEM_ADMIN` | `BOOTSTRAP_ADMIN_EMAIL` / `BOOTSTRAP_ADMIN_PASSWORD`; để trống thì bỏ qua tạo admin | Not Run |
| Docker Compose | `docker compose --env-file .env up -d --build` | Not Run |
| Seed demo | `docker\seed-demo.ps1` | Not Run |
| Web | `http://localhost:3000` | Not Run |
| API | `http://localhost:8080/api/v1` | Not Run |
| Swagger | `http://localhost:8080/swagger-ui.html` | Not Run |
| `/heritage` | Trang di sản mở được sau khi đăng nhập | Not Run |
| `/heritage/photos` | Thư viện ảnh | Not Run |
| `/heritage/documents` | Kho tài liệu | Not Run |
| `/directory` | Danh bạ | Not Run |
| `/search` | Tìm kiếm | Not Run |
| `/dashboard` | `BRANCH_ADMIN` vào được; `MEMBER` bị chặn theo SRS | Not Run |
| `/reports` | `BRANCH_ADMIN` vào được; `MEMBER` bị chặn theo SRS | Not Run |
| Ảnh chụp gắn lên thẻ `TEST-13` | `TV5.md` yêu cầu ảnh app chạy được | Chưa có, vì app chưa được mở trong bước này |

Route trong `docker-compose.yml` đã đọc lúc phân tích: web `3000:3000`, backend `8080:8080`. Đó là cấu hình file, không phải bằng chứng container đang chạy.
