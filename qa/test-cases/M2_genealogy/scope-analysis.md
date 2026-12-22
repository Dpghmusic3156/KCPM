# Scope Analysis — Module 2: Gia phả, Cây gia phả & Xưng hô (TV2)

- **Ticket:** TEST-10 | **Sprint:** 1
- **Nguồn đối chiếu:** `docs/01-srs/use-cases/genealogy.md`, `docs/04-api/openapi/genealogy.yaml`

## 1. Routes & Màn hình phụ trách
- `/families`, `/members`, `/persons`, `/tree`, `/relationship`

## 2. Nhóm chức năng cần kiểm thử
- CRUD dòng họ, chi họ, thành viên, báo tử & RBAC theo chi
- Quan hệ cha - con & hôn nhân (ràng buộc đồ thị, chu trình, ngày tháng BVA)
- Cây gia phả (`/tree`) & tra cứu xưng hô (`/relationship`)

## 3. Tài khoản demo đã tạo (pass: Demo@2026)
- `phuc@demo.familyconnect.vn`, `hung@demo.familyconnect.vn`, `ha@demo.familyconnect.vn`, `tu@demo.familyconnect.vn`
- Ghi chú: mới seed 4 user qua API (`HTTP 201`), chưa chạy full 53 người từ `docker/seed-demo.ps1`.
