# Hướng dẫn Performance Testing cơ bản — Sprint 4 (`TV5`)

## Mục tiêu (đối chiếu SRS NFR-12)
- API cây gia phả (`GET /api/v1/families/{familyId}/tree`): **p95 < 1000 ms**
- API bảng tin (`GET /api/v1/posts`) & danh bạ (`GET /api/v1/directory/members`): **p95 < 1000 ms**, tỷ lệ lỗi **< 1%**

## Công cụ lựa chọn (chọn 1 trong 2)
1. **k6** (nhẹ, chạy trực tiếp bằng file JS — có thể tham khảo cách cấu hình trong `docker/perf/` nhưng tự viết script test mới trong `qa/performance/load-test.js`).
2. **Apache JMeter** (có giao diện GUI dễ chụp ảnh biểu đồ Summary Report & Response Time Graph đưa vào báo cáo — lưu file `.jmx` vào `qa/performance/`).

## Các chỉ số cần ghi nhận vào báo cáo
- Số người dùng ảo (Virtual Users / Threads): VD `10`, `30`, `50` VU trong 1–2 phút.
- Throughput (Requests/sec).
- Latency: `Average`, `p90`, `p95`, `Max` (ms).
- Error rate (%).
