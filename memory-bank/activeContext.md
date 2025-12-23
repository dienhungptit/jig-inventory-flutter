# Active Context

- Trạng thái hiện tại: đã gỡ toàn bộ mã React Native/Expo và triển khai lại app Flutter với 2 màn Tìm kiếm (nhập/QR) và Chi tiết & Xuất. Đã kết nối trực tiếp PostgreSQL qua repo `postgres`, hiển thị thông tin Jig (ảnh/note/vendor), validate tồn và xuất.
- Mục tiêu ngắn hạn: hoàn thiện UX (loading/error, cảnh báo tồn thấp), kiểm thử thực địa với DB LAN, bổ sung log/xác thực nếu cần.
- Quy tắc cần giữ: không cho xuất vượt tồn; disable Xuất khi tồn = 0; mọi lỗi phải giải thích rõ; giới hạn code nhập/QR 50 ký tự, quét lỗi phải tự bật lại camera.
- Quyết định chờ làm rõ: nguồn dữ liệu Jig (API hay local), lưu log ở đâu, có yêu cầu đăng nhập hay không; bảo mật mật khẩu xuất (hiện hardcode 8989).
- 22/12/2025: theo yêu cầu hiện tại, app sẽ kết nối thẳng PostgreSQL nội bộ (không backend). Đã thêm cấu hình DB trong `Env` (Host 192.168.11.8, Port 5432, DB Warehouse_db, user postgres) và triển khai repo Postgres trực tiếp (bảng `warehouse`, cột `jig_code, jig_name, qty, position, supply, note, picture, safety_inventory`).
- Next steps đề xuất:
  - Kiểm thử quét QR/nhập code với DB thật, đảm bảo tìm kiếm ≤ 5s và camera tự bật lại khi lỗi.
  - Củng cố bảo mật mật khẩu xuất (thay hardcode bằng cơ chế phù hợp).
  - Bổ sung logging/analytics và UI cảnh báo tồn thấp rõ hơn nếu cần.

