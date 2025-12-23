# System Patterns

- Kiến trúc ứng dụng: mobile Flutter với flow 2 màn chính:
  - Tìm kiếm Jig: nhập code hoặc quét QR → tìm kiếm → điều hướng sang chi tiết.
  - Chi tiết & Xuất: hiển thị thông tin Jig, nhập số lượng xuất, gửi yêu cầu xuất; cập nhật tồn và log.
- Dữ liệu cốt lõi:
  - Jig: code, tên, vị trí, số lượng tồn, ghi chú, NCC, URL ảnh.
  - Lịch sử xuất: code Jig, số lượng xuất, thời gian, người thực hiện (nếu có đăng nhập).
- Quy tắc nghiệp vụ Xuất:
  - Số lượng xuất là số nguyên dương, ≤ tồn hiện tại.
  - Nếu tồn = 0 → disable nút Xuất hoặc hiển thị “Jig đã hết”.
  - Xuất thành công: trừ tồn, lưu log, thông báo “Xuất Jig thành công – số lượng còn lại: X”.
  - Xuất thất bại: không trừ tồn, hiển thị lý do (quá tồn, lỗi hệ thống/kết nối).
- Trải nghiệm lỗi: nếu tìm không thấy Jig → thông báo rõ ràng, không điều hướng sang chi tiết.
- Hình ảnh Jig: dùng để nhận diện, hiển thị ở màn chi tiết.
- Data access hiện tại: app Flutter kết nối trực tiếp PostgreSQL qua package `postgres`. Tìm kiếm/ xuất thực thi SQL trên bảng `warehouse` (các cột `jig_code, jig_name, qty, position, supply, note, picture, safety_inventory`). Export: transaction lock row, kiểm tra tồn, update `qty`, insert log vào `export_logs`, commit/rollback.
