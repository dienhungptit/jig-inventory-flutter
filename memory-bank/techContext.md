# Tech Context

- Nền tảng hiện tại: Flutter (Flutter SDK 3.38.x) sau khi thay thế toàn bộ mã React Native/Expo.
- Thiết bị mục tiêu: mobile (Android/iOS); vẫn ưu tiên thao tác nhanh tại kho/xưởng.
- Tính năng cần bổ sung (chưa triển khai lại sau migration):
  - Quét QR: cân nhắc `mobile_scanner`, `qr_code_scanner`, hoặc `google_mlkit_barcode_scanning` cho Flutter.
  - Data layer: hiện đang kết nối trực tiếp PostgreSQL qua package `postgres` (không backend). Cấu hình LAN: Host 192.168.11.8, Port 5432, DB Warehouse_db, user postgres.
  - State & điều hướng: Flutter Navigator 2.0/router; có thể dùng Riverpod/Provider/BLoC tùy độ phức tạp.
- Phiên bản đầu: chưa yêu cầu login; nếu có sẽ gắn user vào log xuất.
- Hiệu năng/UX: tìm kiếm và phản hồi ≤ 5 giây; thông báo lỗi rõ; disable nút Xuất khi không hợp lệ.

