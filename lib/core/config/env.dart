class Env {
  /// Cấu hình kết nối PostgreSQL nội bộ (đi chung mạng với điện thoại).
  static const String dbHost = '192.168.11.8';
  static const int dbPort = 5432;
  static const String dbName = 'Warehouse_db';
  static const String dbUser = 'postgres';
  static const String dbPassword = 'admin';

  /// Bật SSL nếu DB yêu cầu (khuyến nghị dùng VPN/SSL khi có thể).
  static const bool dbUseSsl = false;

  /// Giữ lại cho trường hợp cần gọi API nội bộ (nếu chuyển sang có backend sau này).
  static const String apiBaseUrl = 'http://192.168.1.10:8080';
}

