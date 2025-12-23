# Progress

- 22/12/2025: Khởi tạo Memory Bank, ghi nhận yêu cầu nghiệp vụ chức năng Xuất Jig (trừ tồn, log, validation).
- 22/12/2025: (Cũ, đã bỏ) Prototype 2 màn bằng stack trước đó, chưa kết nối backend/lưu log thực.
- 22/12/2025: Chuyển sang Flutter, khởi tạo dự án trống (`flutter create .`). Chưa dựng lại các màn nghiệp vụ; toolchain Flutter đã OK (doctor sạch).
- 22/12/2025: Thêm kết nối Postgres trực tiếp bằng package `postgres`; repo tìm kiếm/xuất thực thi SQL trên bảng `warehouse` (các cột `jig_code, jig_name, qty, position, supply, note, picture, safety_inventory`) và ghi log `export_logs`. App đã cấu hình DB LAN: Host 192.168.11.8, Port 5432, DB Warehouse_db, user postgres.
- 23/12/2025: Dựng lại flow Flutter: màn Tìm kiếm (nhập/QR bằng `mobile_scanner`, lưu mã quét) và Chi tiết & Xuất (hiển thị ảnh/note/vendor, validate tồn, mật khẩu xuất tạm 8989). Thêm giới hạn 50 ký tự cho input/QR, tự bật lại camera khi quét/tìm lỗi.
- 23/12/2025: Cập nhật `.gitignore` cho Flutter (Pods, flutter-plugins) và chuẩn bị repo để đẩy lên GitHub `git@github.com:dienhungptit/jig-inventory-flutter.git`.

