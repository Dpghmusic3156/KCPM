# Hướng dẫn Backend API Testing (Postman + Newman) — Sprint 3

## 1. Import OpenAPI vào Postman
1. Bật Docker local để Backend chạy tại `http://localhost:8080`.
2. Mở Postman → **Import** → chọn các file trong `docs/04-api/openapi/` (hoặc nhập URL Swagger `http://localhost:8080/v3/api-docs`):
   - `TV1`: `auth.yaml` → lưu thành `qa/postman/M1_auth.postman_collection.json`
   - `TV2`: `genealogy.yaml` → lưu thành `qa/postman/M2_genealogy.postman_collection.json`
   - `TV3`: `community-events.yaml` (Community) → lưu thành `qa/postman/M3_community.postman_collection.json`
   - `TV4`: `community-events.yaml` (Events) → lưu thành `qa/postman/M4_events.postman_collection.json`
   - `TV5`: `heritage-directory-dashboard.yaml` → lưu thành `qa/postman/M5_heritage_dashboard.postman_collection.json`

## 2. Tạo Postman Environment dùng chung (`qa/postman/local.postman_environment.json`)
Định nghĩa các biến:
- `baseUrl`: `http://localhost:8080/api/v1`
- `adminToken`: token đăng nhập `SYSTEM_ADMIN`
- `branchAdminToken`: token đăng nhập `phuc@demo.familyconnect.vn`
- `memberToken`: token đăng nhập `ha@demo.familyconnect.vn`
- `pendingToken`: token đăng nhập `tu@demo.familyconnect.vn`

## 3. Mẫu script Assertion (`Tests` tab trong Postman)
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

pm.test("Response time < 1000ms", function () {
    pm.expect(pm.response.responseTime).to.be.below(1000);
});
```

## 4. Chạy tự động & Xuất báo cáo HTML bằng Newman
```powershell
npx newman run qa/postman/M1_auth.postman_collection.json -e qa/postman/local.postman_environment.json --reporters cli,htmlextra --reporter-htmlextra-export qa/reports/newman-M1.html
```
*(Nếu lần đầu chạy chưa có `htmlextra`, dùng `npm install -g newman newman-reporter-htmlextra`.)*
