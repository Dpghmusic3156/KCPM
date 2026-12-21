# Module 2 — Gia phả, Cây gia phả & Tra cứu xưng hô (`TV2`)

## 1. Tài liệu tham chiếu gốc
- Use cases: `docs/01-srs/use-cases/genealogy.md`
- OpenAPI spec: `docs/04-api/openapi/genealogy.yaml`

## 2. Màn hình Web cần test (`http://localhost:3000`)
- `/families`, `/members`, `/persons`
- `/tree` (Cây gia phả tương tác — tải 3 đời rồi mở dần)
- `/relationship` (Tra cứu "A là gì của B" theo xưng hô Việt Nam)

## 3. Endpoints Backend API (`/api/v1`)
- Families & Branches: `GET/POST /families`, `GET/PUT/DELETE /families/{familyId}`, `GET/POST /families/{familyId}/branches`, `GET /families/{familyId}/branch-heads`, `PUT /branches/{branchId}/head`, `PUT/DELETE /branches/{branchId}`
- Persons & Death Reports: `GET/POST /families/{familyId}/persons`, `GET /persons/me`, `GET/PUT/DELETE /persons/{personId}`, `PUT /persons/{personId}/death`, `POST /persons/{personId}/death-reports`, `GET /persons/{personId}/death-reports/latest`, `POST /death-reports/{reportId}/confirmations`, `GET /persons/{personId}/account-candidates`, `POST /persons/{personId}/account-replacements`
- Relations & Tree: `POST /persons/{personId}/relatives`, `POST /persons/{personId}/parents`, `DELETE /persons/{personId}/parents/{parentId}`, `POST /marriages`, `PUT/DELETE /marriages/{marriageId}`, `GET /families/{familyId}/tree`, `GET /relationships`

## 4. Trọng tâm thiết kế Test Case (25–30 cases)
- [ ] **Nghiệp vụ ngày tháng (BVA):** Ngày sinh > ngày mất, ngày sinh con < ngày sinh cha/mẹ, ngày trong tương lai.
- [ ] **Quan hệ bất hợp lệ (Negative):** Thêm chính mình làm cha/mẹ, tạo vòng lặp (con làm cha của ông nội), vượt quá 2 cha/mẹ ruột, kết hôn với chính mình.
- [ ] **Cây gia phả (`/tree`):** Tải 3 thế hệ đầu, click mở rộng thế hệ sâu hơn, kiểm tra node không bị chồng/mất kết nối.
- [ ] **Tra cứu xưng hô (`/relationship`):** Test nhiều cặp quan hệ (cha-con, ông nội/ông ngoại, chú/bác/cậu/cô/dì, dâu/rể/dượng, cùng 1 người, 2 người không có quan hệ).
- [ ] **Phân quyền:** `MEMBER` có sửa/xóa được thành viên không thuộc phạm vi của mình không? `BRANCH_ADMIN` Chi 3 có sửa được Chi khác không?

> Copy `../TEMPLATE_test-cases.csv` thành `M2_genealogy_test-cases.csv` trong thư mục này để viết bài.
