# Báo cáo Tổng kết Kiểm thử (Test Summary Report) — FamilyConnect

- **Dự án:** FamilyConnect (`KCPM`)
- **Phạm vi:** Web Frontend (`Next.js 15`) + Backend REST API (`Spring Boot 3.3`)
- **Thời gian thực hiện:** 5 Sprint (Tuần 1 – Tuần 5)
- **Nhóm thực hiện:** TV1 (Gia Huy 1), TV2 (Nguyễn Minh Trí), TV3 (Hiệp Nguyễn), TV4 (Hoàng Nguyễn Vũ), TV5 (Ngo Xuan Thang)

---

## 1. Tóm tắt kết quả thực thi Test Case

| Module | Phụ trách | Tổng Test Case | Pass | Fail | Blocked / Skip | Tỷ lệ Pass (%) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: |
| M1: Auth, RBAC & Admin | TV1 — Gia Huy 1 | 0 | 0 | 0 | 0 | 0% |
| M2: Gia phả & Xưng hô | TV2 — Nguyễn Minh Trí | 0 | 0 | 0 | 0 | 0% |
| M3: Cộng đồng & Kiểm duyệt | TV3 — Hiệp Nguyễn | 0 | 0 | 0 | 0 | 0% |
| M4: Sự kiện & RSVP | TV4 — Hoàng Nguyễn Vũ | 0 | 0 | 0 | 0 | 0% |
| M5: Di sản, Danh bạ & Dashboard | TV5 — Ngo Xuan Thang | 0 | 0 | 0 | 0 | 0% |
| **Tổng cộng** | **5 thành viên** | **0** | **0** | **0** | **0** | **0%** |

---

## 2. Tổng hợp Bug phát hiện (Trích xuất từ Jira `TEST`)

### 2.1 Theo mức độ nghiêm trọng (Severity)
| Severity | Tổng số Bug | Đã sửa & Verify (Done) | Còn mở (Open) |
| :--- | :---: | :---: | :---: |
| Highest (Blocker/Critical) | 0 | 0 | 0 |
| High (Major) | 0 | 0 | 0 |
| Medium (Moderate) | 0 | 0 | 0 |
| Low (Minor/UI) | 0 | 0 | 0 |

### 2.2 Danh sách các Bug tiêu biểu
| Mã Jira | Module | Tóm tắt lỗi | Severity | Trạng thái |
| :--- | :--- | :--- | :--- | :--- |
| `TEST-xx` | | | | |

---

## 3. Kết quả Kiểm thử Tự động & Hiệu năng
- **API Testing (Postman / Newman):** Tổng số request / assertion pass (đính kèm link `qa/reports/newman-*.html`).
- **Automation E2E (Playwright):** Tổng số spec / kịch bản pass (đính kèm ảnh chụp Playwright HTML Report).
- **Performance Testing (k6 / JMeter):** Bảng p95 latency cho API `/tree`, `/posts`, `/directory/members` so với NFR-12.

---

## 4. Đánh giá chất lượng & Khuyến nghị phát hành
- **Điểm mạnh của hệ thống:** ...
- **Rủi ro tồn đọng:** ...
- **Kết luận (Go / Conditional Go / No-Go):** ...
