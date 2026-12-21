# Checklist Scrum Hàng Tuần (Để Jira Đẹp Khi Giảng Viên Chấm)

Mỗi tuần = **1 Sprint (7 ngày)**. Giảng viên sẽ xem **lịch sử hoạt động (Activity/History), Burndown Chart và phân bổ Assignee**, vì vậy cả 5 bạn tuyệt đối không để Chủ nhật mới kéo 1 lèo từ `To Do` sang `Done`.

---

## 1. Đầu tuần — Sprint Planning (Thứ 2, 15–30 phút)
- [ ] Cả nhóm review lại các thẻ trong Sprint mới (mỗi người đều có ít nhất 1–2 thẻ được Assign rõ tên mình).
- [ ] Kiểm tra mỗi thẻ đều có **Description** rõ ràng, **Story Points**, **Epic Link (Parent)** và **Assignee**.
- [ ] Nhóm trưởng (`TV1`) bấm **Start Sprint** (chọn Duration = `1 week`, ghi **Sprint Goal** ngắn gọn).

## 2. Giữa tuần — Cập nhật tiến độ thật (Thứ 3 – Thứ 6)
- [ ] Ai bắt đầu làm việc nào thì kéo thẻ sang **`In Progress`** (không để cả tuần ở `To Do`).
- [ ] Mỗi người comment ít nhất **1 cập nhật tiến độ** trên thẻ của mình (VD: *"Đã viết xong 15/25 test case, đang test phần phân quyền BRANCH_ADMIN"*).
- [ ] Tạo **Bug** thật trên Jira ngay khi phát hiện lỗi (kèm ảnh chụp màn hình / JSON response).
- [ ] Khi commit/push bài lên GitHub `KCPM`, luôn gắn mã `TEST-<số>` vào tên nhánh và commit message.

## 3. Cuối tuần — Sprint Review & Retrospective (Chủ nhật, 15 phút)
- [ ] Kiểm tra các thẻ đã hoàn tất đều có **bằng chứng** (link PR/commit GitHub, file CSV test case, ảnh chụp kết quả Postman/Playwright) rồi kéo sang **`Done`**.
- [ ] Ghi ngắn **Biên bản họp Sprint Review & Retro** (3 dòng: *Tuần này làm được gì? Gặp vướng mắc gì? Tuần sau cải thiện gì?*) vào comment của 1 thẻ tổng kết hoặc lưu vào `qa/reports/sprint-notes.md`.
- [ ] Nhóm trưởng bấm **Complete Sprint** (thẻ nào chưa xong thì chuyển sang Sprint kế tiếp — đây là chuyện bình thường trong Scrum).
