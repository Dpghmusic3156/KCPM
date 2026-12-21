# Hướng dẫn Import Backlog 5 tuần & Kết nối GitHub vào Jira (`TEST`)

Link Jira của nhóm: https://giahuy552345.atlassian.net/jira/software/projects/TEST

---

## Bước 1: Mời đủ 5 thành viên vào Project Jira
1. Mở Jira project `TEST` → **Project settings** (Cài đặt dự án) → **Access** (Quyền truy cập) → **Add people**.
2. Nhập email của đủ **5 thành viên** với vai trò **Member** (hoặc **Administrator** cho nhóm trưởng `TV1`).

---

## Bước 2: Import file `backlog-5-weeks.csv` vào Jira (mất 1 phút)
File `qa/jira/backlog-5-weeks.csv` đã chuẩn bị sẵn **6 Epics + 35 Tasks/Stories** chia đều cho **5 tuần (Sprint 1 → Sprint 5)** và gắn nhãn rõ `TV1` → `TV5`.

### Cách import trên Jira Cloud:
1. Ở thanh menu trên cùng Jira, chọn **Filters** → **View all issues** (hoặc vào **Settings ⚙️ → System → External System Import → CSV**).
2. Chọn **Import issues from CSV** và tải lên file:
   `qa/jira/backlog-5-weeks.csv`
3. Chọn **Import to Project:** `TEST` (project của nhóm), giữ **File encoding:** `UTF-8`, **Delimiter:** `,`.
4. Ở bước **Map fields (Ánh xạ cột)**, chọn đúng bảng sau:

| Cột trong CSV | Chọn Jira Field tương ứng |
| :--- | :--- |
| `Issue ID` | `Issue Id` |
| `Issue Type` | `Issue Type` *(tích chọn "Map field value" nếu cần: Epic → Epic, Story → Story, Task → Task)* |
| `Summary` | `Summary` |
| `Description` | `Description` |
| `Priority` | `Priority` |
| `Story Points` | `Story point estimate` (Team-managed) hoặc `Story Points` (Company-managed) |
| `Labels` | `Labels` |
| `Parent` | `Parent` *(để tự động gom Task/Story vào đúng Epic)* |
| `Sprint` | `Sprint` *(hoặc bỏ trống rồi kéo vào 5 Sprint thủ công trong Backlog — kéo thủ công thường sạch và chắc chắn tạo đủ 5 Sprint)* |

5. Bấm **Begin Import**.

### Sau khi Import xong:
1. Vào tab **Backlog**, tạo 5 Sprint: `Sprint 1 (Tuần 1)` → `Sprint 5 (Tuần 5)` (nếu CSV chưa tự tạo).
2. Lọc theo Label `TV1`, `TV2`, `TV3`, `TV4`, `TV5` và **Assign (Giao việc)** hàng loạt cho đúng tài khoản Jira của từng bạn.
3. Chọn **Start Sprint** cho `Sprint 1 (Tuần 1)` với thời hạn **1 tuần** (7 ngày). **Chỉ Start từng Sprint một theo đúng tuần hiện tại!** (Không start 5 Sprint cùng lúc để biểu đồ Burndown Chart đẹp và chân thực).

---

## Bước 3: Kết nối GitHub (`Dpghmusic3156/KCPM`) vào Jira (Ăn điểm cộng cực mạnh)
1. Trong Jira project `TEST`, vào **Project settings → Apps → Toolchain** (hoặc **Apps → Explore more apps** tìm **GitHub for Jira** — miễn phí).
2. Cài **GitHub for Jira** → bấm **Connect GitHub organization** → chọn tài khoản `Dpghmusic3156` và cấp quyền cho repo **`KCPM`**.
3. Từ lúc này trở đi, bất kỳ nhánh, commit hoặc Pull Request nào trên GitHub có chứa mã ticket (ví dụ `TEST-7: Add auth test cases`) sẽ **tự động hiện ở mục Development bên phải thẻ Jira**!
