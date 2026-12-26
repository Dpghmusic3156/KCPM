# M2 Genealogy — Scope Analysis (TEST-10)

## 1. Mục tiêu & Phạm vi
- Cơ sở thiết kế **25–30 test case** cho Module 2 (Gia phả — `com.familyconnect.modules.genealogy`) ở Sprint 2, bám sát `docs/04-api/openapi/genealogy.yaml` (v0.4.0, base `/api/v1`) và `docs/01-srs/use-cases/genealogy.md` (UC-GEN-01 đến UC-GEN-08, BR-GEN-01 đến BR-GEN-30).
- Môi trường xác thực local: Docker HA (`docker-compose.ha.yml`, 5/5 container healthy), Web `http://localhost:3000`, API/Nginx `http://localhost:8080/api/v1`, dữ liệu demo **Họ Nguyễn – Nam Định (demo)** đã nạp qua `docker/seed-demo.ps1` (53 người, 5 đời, 4 chi).
- Ghi nhận môi trường Codespaces: cổng `8080` bị khóa `Private` ở phía tổ chức gây `401` khi preflight `OPTIONS`; luồng API & UI đã được xác minh trên local.

## 2. Danh sách Endpoint theo `docs/04-api/openapi/genealogy.yaml`

### 2.1 Families & Branches (UC-GEN-01, UC-GEN-02)
- `GET /api/v1/families` — Danh sách gia đình của người dùng (tối đa 1 theo BR-GEN-15).
- `POST /api/v1/families` — Tạo gia đình (`GEN_013` nếu đã thuộc gia đình; `SYSTEM_ADMIN` tạo hộ không trở thành thành viên).
- `GET /api/v1/families/{familyId}` — Xem chi tiết gia đình.
- `PUT /api/v1/families/{familyId}` — Sửa gia đình (`BRANCH_ADMIN`, `SYSTEM_ADMIN`).
- `DELETE /api/v1/families/{familyId}` — Xóa mềm gia đình (`SYSTEM_ADMIN`, `GEN_001` nếu còn thành viên).
- `GET /api/v1/families/{familyId}/branches` — Danh sách chi họ.
- `POST /api/v1/families/{familyId}/branches` — Tạo chi họ (`GEN_003` nếu vòng lặp chi cha).
- `GET /api/v1/families/{familyId}/branch-heads` — Trưởng chi từng chi (chọn tay hoặc theo dòng, BR-GEN-29).
- `PUT /api/v1/branches/{branchId}/head` — Chọn tay trưởng chi (`personId: null` quay về theo dòng).
- `PUT /api/v1/branches/{branchId}` — Sửa chi họ (`GEN_003`).
- `DELETE /api/v1/branches/{branchId}` — Xóa mềm chi họ (`GEN_002` nếu còn thành viên/chi con).

### 2.2 Persons & Death Reports (UC-GEN-03, BR-GEN-19..26)
- `GET /api/v1/families/{familyId}/persons` — Danh sách thành viên (lọc `q`, `branchId`, `isDeceased`, phân trang, ẩn trường nhạy cảm theo BR-GEN-10).
- `POST /api/v1/families/{familyId}/persons` — Thêm thành viên (`GEN_012`, `GEN_014`).
- `GET /api/v1/persons/me` — Hồ sơ gắn với tài khoản đang đăng nhập.
- `GET /api/v1/persons/{personId}` — Xem hồ sơ thành viên.
- `PUT /api/v1/persons/{personId}` — Sửa thành viên (gửi đủ trường tránh ghi đè; chuyển `MARRIED` -> `WIDOWED` nếu đánh dấu mất).
- `DELETE /api/v1/persons/{personId}` — Xóa mềm thành viên (`GEN_004` nếu còn quan hệ/hôn nhân).
- `PUT /api/v1/persons/{personId}/death` — Báo mất trực tiếp hoặc khôi phục khi báo nhầm (BR-GEN-21).
- `GET /api/v1/persons/{personId}/account-candidates` — Tài khoản cùng dòng họ có thể gắn thay (BR-GEN-23).
- `POST /api/v1/persons/{personId}/account-replacements` — Thay tài khoản gắn với hồ sơ (`GEN_014`, `CONFLICT_001`, `PERM_001`).
- `POST /api/v1/persons/{personId}/death-reports` — Con ruột báo mất, chờ xác nhận 7 ngày (BR-GEN-24).
- `GET /api/v1/persons/{personId}/death-reports/latest` — Báo mất gần nhất / trạng thái hết hạn (`EXPIRED`).
- `POST /death-reports/{reportId}/confirmations` — Xác nhận báo mất (1 lần xác nhận đủ kích hoạt hệ quả BR-GEN-21).
- `POST /api/v1/persons/{personId}/relatives` — Tạo người thân mới và nối quan hệ trong 1 giao dịch (`CHILD`, `PARENT`, `SPOUSE`; hỗ trợ `otherParentId`, `divorcePrevious`, `foundBranch`).

### 2.3 Parents & Marriages (UC-GEN-04, UC-GEN-05)
- `POST /api/v1/persons/{personId}/parents` — Thêm cha/mẹ (`BIOLOGICAL`, `ADOPTED`, `STEP`; `GEN_005`, `GEN_006`, `GEN_007`, `GEN_008`, `GEN_010`).
- `DELETE /api/v1/persons/{personId}/parents/{parentId}` — Gỡ quan hệ cha-mẹ-con.
- `POST /api/v1/marriages` — Thêm hôn nhân (`GEN_009`, `GEN_010`, `GEN_011`).
- `PUT /api/v1/marriages/{marriageId}` — Đổi trạng thái hôn nhân (`MARRIED`, `DIVORCED`, `WIDOWED`; `MEMBER` là vợ/chồng chỉ được chuyển `DIVORCED`).
- `DELETE /api/v1/marriages/{marriageId}` — Xóa hôn nhân nhập nhầm.

### 2.4 Tree & Relationships (UC-GEN-06, UC-GEN-07, UC-GEN-08)
- `GET /api/v1/families/{familyId}/tree` — Lấy `nodes`/`edges` cho React Flow (`rootId` mặc định tổ tiên, `depth` 1..10 mặc định 3, lazy-load `hasMoreChildren`, cờ `divorced`/`locked`/`leaderRole`).
- `GET /api/v1/relationships` — Truy vấn quan hệ A là gì của B kèm `path`, `commonAncestorId`, `stepsFromA`, `stepsFromB` (`personA`, `personB`; không có quan hệ trả 200 với `supported: false`).

## 3. Quy tắc nghiệp vụ & RBAC trọng tâm theo `docs/01-srs/use-cases/genealogy.md`
- **Ràng buộc ngày tháng & tuổi:**
  - Người còn sống bắt buộc có `birth_date` (BR-GEN-17); người đã mất có thể chỉ có `birth_year`; `death_date >= birth_date` (BR-GEN-08).
  - Cha/mẹ phải sinh trước con (`GEN_007` nếu sinh sau hoặc cùng ngày); chênh lệch `< 15` năm chỉ cảnh báo ở UI, backend không chặn (BR-GEN-04).
  - Trẻ em `< 16` tuổi không được gán `user_id` (`GEN_012`, BR-GEN-16) và bị ẩn thông tin nhạy cảm với `MEMBER` (BR-GEN-10).
- **Chống vòng lặp & giới hạn quan hệ:**
  - Chống vòng lặp tổ tiên qua recursive CTE (`GEN_006`, BR-GEN-03) và vòng lặp chi họ (`GEN_003`, BR-GEN-12).
  - Tối đa 1 cha ruột + 1 mẹ ruột (`BIOLOGICAL`, `GEN_005`, BR-GEN-02); `ADOPTED`/`STEP` tách riêng (BR-GEN-13).
  - Cấm kết hôn giữa người trực hệ/anh chị em ruột hoặc gán vợ/chồng (kể cả đã ly hôn/góa) làm cha/mẹ của nhau (`GEN_010`, BR-GEN-07).
  - Mỗi thời điểm tối đa 1 hôn nhân `MARRIED` (`GEN_009`); khi mất tự chuyển `WIDOWED` (BR-GEN-08).
- **RBAC & Phạm vi quyền (BR-GEN-14, BR-GEN-20, BR-GEN-21, BR-GEN-23, BR-GEN-24, BR-GEN-28, BR-GEN-29):**
  - Chưa xác minh gọi API dữ liệu gia đình -> `403 PERM_002`; sai gia đình/IDOR -> `403 PERM_001`.
  - `MEMBER` (đã xác minh): chỉ xem cây/danh sách/tra quan hệ; tự sửa hồ sơ của mình (`PUT /persons/{id}`) và chuyển `DIVORCED` hôn nhân của chính mình (BR-GEN-28).
  - `BRANCH_ADMIN` (Trưởng chi / Trưởng họ): quản lý theo `branch_id` (hoặc toàn gia đình nếu `branch_id` null); chỉ sửa hồ sơ chưa gắn tài khoản qua `PUT /persons/{id}` (BR-GEN-20), nhưng được báo mất/khôi phục cả hồ sơ đã gắn tài khoản qua `PUT /persons/{id}/death` (ngoại lệ BR-GEN-21).
  - `SYSTEM_ADMIN`: quản trị toàn cục, không tự trở thành thành viên/trưởng họ khi tạo gia đình hộ; chỉ sửa hồ sơ chưa gắn tài khoản (BR-GEN-20).
  - Người ngoài tộc đã ly hôn hoàn toàn (`DIVORCED` hết) hiển thị `divorced: true`, `locked: true` (khung mờ, không mở được hồ sơ) với người xem không phải quản lý dòng họ (BR-GEN-28).
- **Mã lỗi riêng (HTTP 409):** `GEN_001`..`GEN_014` (xem mục 7.2 `genealogy.md`).

## 4. Phân bổ 25–30 Test Case dự kiến (Sprint 2)
- **Families & Branches (5 TC):** tạo/xem/sửa/xóa gia đình (`GEN_013`, `GEN_001`), tạo/sửa/xóa chi (`GEN_003`, `GEN_002`), trưởng chi theo dòng vs chọn tay (BR-GEN-29/30).
- **Persons & Death Reports (7 TC):** CRUD, UTF-8, ẩn dữ liệu `< 16` tuổi (`BR-GEN-10`), `PUT` không ghi đè mất dữ liệu, `PUT /death` & revert (BR-GEN-21), thay tài khoản (BR-GEN-23), báo mất con ruột & hết hạn 7 ngày (BR-GEN-24).
- **Parents & Marriages (6 TC):** cha-mẹ ruột/nuôi/kế (`GEN_005`, `GEN_007`, `GEN_008`), chặn vòng lặp (`GEN_006`), hôn nhân/ly hôn/góa (`GEN_009`, `GEN_010`, `GEN_011`), `POST /relatives` atomic (BR-GEN-26/27/28).
- **Tree & Relationships (5 TC):** cây 5 đời/4 chi, `depth` biên (0/1/10/11), lazy-load `hasMoreChildren`, node `divorced`/`locked`, truy vấn `GET /relationships` (có quan hệ & `supported: false`).
- **RBAC & Auth/CORS (5–6 TC):** `401 AUTH_002`, `403 PERM_002` (chưa xác minh), `403 PERM_001` (IDOR khác họ/chi), `MEMBER` cố tình `DELETE`/`POST` bị chặn.
