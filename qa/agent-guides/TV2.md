# Mission Brief — TV2: Nguyễn Minh Trí (Module 2: Gia phả, Cây gia phả & Tra cứu xưng hô)

> **Prompt nhanh để giao cho AI Agent:**
> ```text
> Đọc AGENTS.md và qa/agent-guides/TV2.md. Tôi là TV2 (phụ trách Module 2: Gia phả, Cây gia phả & Tra cứu xưng hô). Hãy giúp tôi thực hiện nhiệm vụ cho ticket [điền mã TEST-xx] theo đúng chuẩn và lưu kết quả vào đúng đường dẫn quy định.
> ```

---

## 1. Phạm vi phụ trách
- **Epic Jira:** [`TEST-3`](https://giahuy552345.atlassian.net/browse/TEST-3) (`[EPIC] Module 2 - Gia phả, Cây gia phả & Xưng hô`)
- **Web Routes (`http://localhost:3000`):** `/families`, `/members`, `/persons`, `/tree`, `/relationship` (và 2 case negative fallback của `/assistant` ở `TEST-36`)
- **Tài liệu & mã nguồn AI Agent cần đọc trước:**
  - `docs/01-srs/use-cases/genealogy.md`
  - `docs/04-api/openapi/genealogy.yaml`
  - `backend/src/main/java/com/familyconnect/modules/genealogy/`
  - `frontend/src/app/families/`, `members/`, `persons/`, `tree/`, `relationship/`
  - Checklist chi tiết: `qa/test-cases/M2_genealogy/README.md`

---

## 2. Danh sách Ticket Jira theo 5 Sprint

| Sprint | Jira Key | Story Points | Nhiệm vụ chính | File đầu ra bắt buộc |
| :--- | :--- | :---: | :--- | :--- |
| **Sprint 1** | [`TEST-10`](https://giahuy552345.atlassian.net/browse/TEST-10) | 3 | Dựng Docker local + seed demo, phân tích SRS/OpenAPI `genealogy.yaml` và lập checklist phạm vi test | `qa/test-cases/M2_genealogy/scope-analysis.md` + ảnh chụp chạy app lên `TEST-10` |
| **Sprint 2** | [`TEST-16`](https://giahuy552345.atlassian.net/browse/TEST-16) | 5 | Thiết kế 25–30 Test Case Black-box (EP/BVA/Error Guessing) cho dòng họ, chi họ, thành viên, quan hệ cha-con, hôn nhân, báo tử, `/tree`, `/relationship` | `qa/test-cases/M2_genealogy/M2_genealogy_test-cases.csv` |
| **Sprint 2** | [`TEST-17`](https://giahuy552345.atlassian.net/browse/TEST-17) | 3 | Chạy Manual Test Web trên `localhost:3000`, cập nhật Pass/Fail & log Jira Bug chi tiết | Cập nhật CSV + tạo Jira `Bug` (kèm ảnh) |
| **Sprint 3** | [`TEST-25`](https://giahuy552345.atlassian.net/browse/TEST-25) | 5 | Viết Postman API Test Collection cho `genealogy.yaml` (CRUD, tree, relationships, vòng lặp cha-con bất hợp lệ, 400/403/404) | `qa/postman/M2_genealogy.postman_collection.json` |
| **Sprint 4** | [`TEST-31`](https://giahuy552345.atlassian.net/browse/TEST-31) | 5 | Viết tối thiểu 2 kịch bản Playwright E2E: (1) mở `/tree` & mở rộng node, (2) tra cứu xưng hô trên `/relationship` | `qa/e2e/tests/M2_genealogy.spec.ts` |
| **Sprint 4** | [`TEST-36`](https://giahuy552345.atlassian.net/browse/TEST-36) | 2 | Rà soát & Retest Bug đợt 1, thêm 2 test case negative cho `/assistant` khi `GEMINI_API_KEY` để trống (đảm bảo không crash) | Cập nhật CSV + comment kết quả Retest lên `TEST-36` |
| **Sprint 5** | [`TEST-38`](https://giahuy552345.atlassian.net/browse/TEST-38) | 3 | Chạy Regression cuối (Manual critical + Postman + Playwright) & chốt bảng Pass/Fail, trạng thái Bug gửi TV1 | Cập nhật CSV + tóm tắt số liệu lên `TEST-38` |

---

## 3. Trọng tâm kỹ thuật để AI Agent không bỏ sót
- **Tính toàn vẹn đồ thị gia phả:** Test trường hợp tạo vòng lặp (con làm cha của ông nội), thêm chính mình làm cha/mẹ, vượt quá 2 cha/mẹ ruột, kết hôn với chính mình.
- **Biên ngày tháng (BVA):** Ngày sinh > ngày mất, ngày sinh con sớm hơn cha/mẹ, ngày sinh trong tương lai.
- **Thuật toán xưng hô Việt Nam (`/relationship`):** Test đa dạng cặp quan hệ (nội vs ngoại, chú/bác/cậu/cô/dì, dâu/rể/dượng, cùng 1 người, 2 người không cùng quan hệ).
- **Phân quyền theo Chi:** Tài khoản `hung@demo.familyconnect.vn` (Trưởng Chi 3) thử sửa/xóa người thuộc Chi khác; tài khoản `ha@demo.familyconnect.vn` (`MEMBER`) thử gọi API xóa/sửa thành viên (phải trả `403`).

---

## 4. Definition of Done (Checklist trước khi kéo `Done` trên Jira)
- [ ] Làm trên nhánh `qa/TEST-<số>-...`, commit bắt đầu bằng `TEST-<số>: ...` và đã tạo PR merge vào `main`.
- [ ] Chỉ chỉnh sửa trong phạm vi `qa/test-cases/M2_genealogy/`, `qa/postman/M2_genealogy...`, `qa/e2e/tests/M2_genealogy...`.
- [ ] Đã comment tiến độ + đính kèm ảnh chụp / report lên thẻ Jira `TEST-<số>` bằng tài khoản cá nhân.
