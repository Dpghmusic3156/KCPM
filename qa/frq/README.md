# Thiết kế lại Functional Requirements (FRQs) — Template thống nhất của nhóm `KCPM`

- **Bài tập LMS:** `Thiết kế các functional RQs` | **Hạn nộp:** `23:00 Thứ 6, 08/01/2027`
- **Hình thức nộp:** Cá nhân tự nộp file PDF lên LMS theo đúng định dạng tên file thống nhất của nhóm:
  **`[ProjectCode]_Student_Name.pdf`** với `ProjectCode` thống nhất là **`KCPM`**.

---

## 1. Phân công Main Flow & Tên file nộp cá nhân (5 thành viên = 5 Main Flow)

| Thành viên | Main Flow phụ trách | File Markdown trên Git (`qa/frq/`) | Tên file PDF nộp lên LMS |
| :--- | :--- | :--- | :--- |
| **TV1 — Đặng Phạm Gia Huy** | **Main Flow 1:** Phân quyền, Xác thực & Quản trị (`M1_auth-rbac`, `TEST-2`) | `qa/frq/TV1_M1_FRQ.md` | `KCPM_Dang_Pham_Gia_Huy.pdf` |
| **TV2 — Nguyễn Minh Trí** | **Main Flow 2:** Gia phả, Cây gia phả & Tra cứu xưng hô (`M2_genealogy`, `TEST-3`) | `qa/frq/TV2_M2_FRQ.md` | `KCPM_Nguyen_Minh_Tri.pdf` |
| **TV3 — Hiệp Nguyễn** | **Main Flow 3:** Cộng đồng, Bình luận & Kiểm duyệt (`M3_community`, `TEST-4`) | `qa/frq/TV3_M3_FRQ.md` | `KCPM_Hiep_Nguyen.pdf` *(đổi đúng họ tên theo DS lớp)* |
| **TV4 — Hoàng Nguyễn Vũ** | **Main Flow 4:** Sự kiện giỗ chạp, RSVP & Điểm danh (`M4_events`, `TEST-5`) | `qa/frq/TV4_M4_FRQ.md` | `KCPM_Hoang_Nguyen_Vu.pdf` |
| **TV5 — Ngô Xuân Thắng** | **Main Flow 5:** Di sản, Danh bạ, Dashboard & Báo cáo (`M5_heritage-dashboard`, `TEST-6`) | `qa/frq/TV5_M5_FRQ.md` | `KCPM_Ngo_Xuan_Thang.pdf` |

---

## 2. Quy chuẩn Template thống nhất (`FRQ_TEMPLATE.md`)

Tất cả 5 thành viên **bắt buộc dùng chung 1 khuôn trình bày** theo [`FRQ_TEMPLATE.md`](FRQ_TEMPLATE.md):
1. **Bảng thông tin chung** ở đầu trang (`ProjectCode = KCPM`, Thành viên, Main Flow, Version `v1.0`, Ngày cập nhật, Nguồn SRS/OpenAPI).
2. **Mục 1 — Tổng quan Main Flow & Danh mục FRQs:** Chuỗi luồng chính + bảng danh sách toàn bộ `FRQ1..FRQn`.
3. **Mục 2 — Đặc tả chi tiết từng `FRQ1..FRQn`:** Mỗi FRQ trình bày đúng 4 tiểu mục cố định:
   - **1. Tham số truyền vào (`Input`)** (tập `{ ... }` + bảng chi tiết nguồn/kiểu/bắt buộc).
   - **2. Các ràng buộc với tham số (`Constraints / s.t.`)** (format, biên min–max, khớp trường UI, `BR-*`, RBAC, Rate Limit).
   - **3. Output kỳ vọng (`Expected Output & Trạng thái`)** (Happy Path: HTTP + JSON + Trạng thái DB + Trạng thái UI; Error Paths: bảng mã lỗi `400`/`401`/`403`/`404`/`409`/`429`).
   - **4. Truy vết Kiểm thử** (liên kết mã `TC-*` và Bug Jira `TEST-xx` nếu có).
4. **Mục 3 — Tổng hợp Ràng buộc Biên & Phân quyền của Main Flow.**

> **Lưu ý quan trọng:** Mọi tham số, ràng buộc, HTTP code và trạng thái phải **đối chiếu 100% với code thật (`backend/`, `frontend/`), `docs/01-srs/use-cases/` và `docs/04-api/openapi/`** — không suy đoán (VD: hệ thống không gửi email OTP mà dùng mã 8 ký tự cấp tay trong `UC-AUTH-15`; nếu phát hiện code lệch SRS như `TEST-43..49` thì ghi chú rõ ở phần Truy vết / Ghi chú kiểm thử).

---

## 3. Cách xuất PDF đồng bộ 1 khuôn (giống hệt nhau giữa cả 5 người)

Nhóm đã có sẵn script **`qa/frq/render-frq-pdf.ps1`** (dùng Microsoft Edge có sẵn trên Windows, không cần cài thêm phần mềm, tự áp CSS khổ A4 thống nhất có đánh số trang và tránh cắt ngang bảng).

Sau khi viết xong file `qa/frq/TV<x>_M<x>_FRQ.md`, chạy 1 lệnh PowerShell tại thư mục gốc repo:

```powershell
powershell -ExecutionPolicy Bypass -File qa\frq\render-frq-pdf.ps1 `
  -InputMd qa\frq\TV1_M1_FRQ.md `
  -OutputPdf KCPM_Dang_Pham_Gia_Huy.pdf
```

*(Không cần commit file `.pdf` lên Git nếu nặng; chỉ commit file `.md` vào `qa/frq/` và tự nộp file `.pdf` lên LMS.)*

---

## 4. Prompt mẫu gửi cho AI Agent (cho TV2–TV5 dùng nhanh)

```text
Đọc kỹ qa/frq/FRQ_TEMPLATE.md, qa/frq/README.md và bài mẫu qa/frq/TV1_M1_FRQ.md.
Hãy thiết kế lại toàn bộ FRQs cho Main Flow của tôi (TV<x> - <Họ tên> - Module M<x>), lưu vào qa/frq/TV<x>_M<x>_FRQ.md.
Bắt buộc đối chiếu chính xác docs/01-srs/use-cases/<file>.md, docs/04-api/openapi/<file>.yaml, DTO/Service trong backend/ và form trong frontend/, đồng thời liên kết sang bộ CSV qa/test-cases/M<x>_.../ và các Bug Jira (nếu có).
Không bịa tham số hay mã lỗi. Sau khi viết xong, chạy qa/frq/render-frq-pdf.ps1 để xuất file KCPM_<Ho_Ten>.pdf cho tôi nộp LMS.
```
