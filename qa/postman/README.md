# Hướng dẫn Backend API Testing (Postman + Newman) — Sprint 3

## 1. Cấu trúc bộ file Postman của nhóm (`qa/postman/`)
- **Environment dùng chung:** `qa/postman/local.postman_environment.json` (`FamilyConnect - Local Docker`, đã khai báo sẵn `baseUrl = http://localhost:8080/api/v1`, tài khoản demo 5 vai trò, UUID Họ Nguyễn/Trần & Chi 1/2/3, và các biến token tự động cập nhật).
- **Collection từng Main Flow (chuẩn Postman Collection v2.1.0):**
  - `TV1`: `qa/postman/M1_auth-rbac.postman_collection.json` *(66 requests · 195 assertions · đã chạy pass 100% qua Newman)*
  - `TV2`: `qa/postman/M2_genealogy.postman_collection.json`
  - `TV3`: `qa/postman/M3_community.postman_collection.json`
  - `TV4`: `qa/postman/M4_events.postman_collection.json`
  - `TV5`: `qa/postman/M5_heritage_dashboard.postman_collection.json`

## 2. Import vào Postman Desktop (Workspace / Environment / Collection)
1. Bật Docker local để Backend chạy tại `http://localhost:8080`.
2. Mở Postman → chọn/tạo **Workspace** nhóm (VD: `KCPM - FamilyConnect`).
3. Bấm **Import** → kéo thả cả 2 file:
   - `qa/postman/local.postman_environment.json`
   - `qa/postman/M1_auth-rbac.postman_collection.json` *(hoặc file module của bạn)*
4. Ở góc trên bên phải Postman, chọn Environment **`FamilyConnect - Local Docker`**.
5. Bấm **Run** trên Collection (hoặc chạy folder `01. Auth Setup (Login 5 Roles)` trước để tự điền toàn bộ `adminToken`, `branchAdminToken`, `hungToken`, `memberToken`, `pendingToken`, `bearerToken`).

## 3. Biến Environment dùng chung (`local.postman_environment.json`)
- **URL & IDs mẫu:** `baseUrl`, `nguyenFamilyId`, `tranFamilyId`, `chi1Id`, `chi2Id`, `chi3Id`.
- **Tài khoản mẫu:** `adminEmail`, `adminPassword`, `phucEmail`, `hungEmail`, `haEmail`, `tuEmail`, `quyEmail`, `demoPassword`.
- **Token tự điền khi chạy Login:** `bearerToken`, `adminToken`, `branchAdminToken`, `hungToken`, `memberToken`, `pendingToken`.

## 4. Mẫu script Assertion (`Tests` tab trong Postman)
Mọi API của FamilyConnect trả envelope `{ success, data, error }`:

```javascript
pm.test("Status code is 200", function () {
    pm.response.to.have.status(200);
});

pm.test("Response follows standard envelope", function () {
    const json = pm.response.json();
    pm.expect(json).to.have.property("success", true);
    pm.expect(json).to.have.property("data");
});

pm.test("Response time < 1500ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(1500);
});
```

## 5. Chạy tự động bằng Newman CLI
```powershell
npx --yes newman run qa/postman/M1_auth-rbac.postman_collection.json `
  -e qa/postman/local.postman_environment.json
```
*(Muốn xuất thêm báo cáo HTML: thêm `--reporters cli,htmlextra --reporter-htmlextra-export qa/reports/api-newman-report/newman-M1.html`.)*
