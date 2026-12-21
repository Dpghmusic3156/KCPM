# Hướng dẫn Automation Test E2E Web (Playwright) — Sprint 4

## 1. Khởi tạo Playwright trong thư mục `qa/e2e` (do `TV1` làm đầu Sprint 4)
```powershell
cd qa/e2e
npm init -y
npm install -D @playwright/test
npx playwright install chromium
```

## 2. Phân chia 10 kịch bản E2E cho 5 thành viên
Mỗi người tạo 1 file `.spec.ts` trong `qa/e2e/tests/`:
- `M1_auth-rbac.spec.ts` (`TV1`): Đăng nhập thành công / sai mật khẩu; tài khoản `MEMBER` bị chặn truy cập `/admin/nguoi-dung`.
- `M2_genealogy.spec.ts` (`TV2`): Xem cây gia phả `/tree` & mở rộng node; tra cứu xưng hô trên `/relationship`.
- `M3_community.spec.ts` (`TV3`): Đăng bài mới, bình luận, thả cảm xúc trên `/community`; gửi báo cáo vi phạm.
- `M4_events.spec.ts` (`TV4`): Tạo sự kiện mới trên `/events`; thực hiện RSVP tham gia sự kiện.
- `M5_heritage-dashboard.spec.ts` (`TV5`): Tìm kiếm thành viên không dấu trên `/directory`; kiểm tra tải số liệu `/dashboard`.

## 3. Lệnh chạy & xem Report HTML
```powershell
npx playwright test
npx playwright show-report
```
Chụp ảnh báo cáo HTML (hoặc copy vào `qa/reports/`) và đính kèm lên thẻ Jira Sprint 4 & Sprint 5.
