import 'package:postgres/postgres.dart';

import '../../core/config/env.dart';
import '../models/jig.dart';
import 'jig_repository.dart';
import 'dart:convert';
import 'dart:typed_data';

/// Triển khai JigRepository kết nối trực tiếp PostgreSQL (không qua backend).
class PostgresJigRepository implements JigRepository {
  PostgresJigRepository({
    Endpoint? endpoint,
    ConnectionSettings? settings,
  })  : _endpoint = endpoint ??
            Endpoint(
              host: Env.dbHost,
              port: Env.dbPort,
              database: Env.dbName,
              username: Env.dbUser,
              password: Env.dbPassword,
            ),
        _settings = settings ??
            ConnectionSettings(
              sslMode: Env.dbUseSsl ? SslMode.require : SslMode.disable,
              connectTimeout: const Duration(seconds: 5),
            );

  final Endpoint _endpoint;
  final ConnectionSettings _settings;

  String? _stringify(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is List<int>) {
      // bytea → base64 để dùng tạm trên UI (hoặc có thể bỏ qua).
      return base64Encode(value);
    }
    return value.toString();
  }

  Uint8List? _bytes(dynamic value) {
    if (value == null) return null;
    if (value is Uint8List) return value;
    if (value is List<int>) return Uint8List.fromList(value);
    if (value is String) {
      // Nếu DB lưu base64 string.
      try {
        return Uint8List.fromList(base64Decode(value));
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Future<T> _withConnection<T>(
    Future<T> Function(Connection conn) action,
  ) async {
    final conn = await Connection.open(_endpoint, settings: _settings);
    try {
      return await action(conn);
    } finally {
      await conn.close();
    }
  }

  Jig _mapRowToJig(ResultRow row) {
    final data = row.toColumnMap();
    return Jig(
      code: (data['jig_code'] ?? '') as String,
      name: (data['jig_name'] ?? '') as String,
      location: (data['position'] ?? '') as String,
      quantity: (data['qty'] ?? 0) as int,
      note: _stringify(data['note']),
      vendor: _stringify(data['supply']),
      imageUrl: _stringify(data['picture']),
      imageBytes: _bytes(data['picture']),
      safetyInventory: data['safety_inventory'] as int?,
    );
  }

  @override
  Future<Jig?> findByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;

    return _withConnection((conn) async {
      final result = await conn.execute(
        Sql.named('''
          select id,
                 jig_name,
                 jig_code,
                 qty,
                 position,
                 supply,
                 note,
                 picture,
                 safety_inventory
          from warehouse
          where jig_code = @code
          limit 1
        '''),
        parameters: {'code': normalized},
      );

      if (result.isEmpty) return null;
      return _mapRowToJig(result.first);
    });
  }

  @override
  Future<Jig> export(String code, int quantity) async {
    final normalized = code.trim().toUpperCase();
    if (quantity <= 0) {
      throw Exception('Số lượng phải > 0');
    }

    return _withConnection((conn) async {
      try {
        await conn.execute('begin');

        final stockRows = await conn.execute(
          Sql.named('''
            select id, qty
            from warehouse
            where jig_code = @code
            for update
          '''),
          parameters: {'code': normalized},
        );
        if (stockRows.isEmpty) {
          await conn.execute('rollback');
          throw Exception('Không tìm thấy Jig');
        }
        final row = stockRows.first;
        final warehouseId = row[0] as int;
        final currentQty = (row[1] ?? 0) as int;
        if (quantity > currentQty) {
          await conn.execute('rollback');
          throw Exception('Không được xuất quá tồn');
        }

        final updatedRows = await conn.execute(
          Sql.named('''
            update warehouse
            set qty = qty - @qty
            where id = @id
            returning jig_name,
                      jig_code,
                      qty,
                      position,
                      supply,
                      note,
                      picture,
                      safety_inventory
          '''),
          parameters: {'qty': quantity, 'id': warehouseId},
        );

        await conn.execute(
          Sql.named('''
            insert into transactions (jig_id, trans_type, quantity)
            values (@id, 'OUT', @qty)
          '''),
          parameters: {'id': warehouseId, 'qty': quantity},
        );

        await conn.execute('commit');

        if (updatedRows.isEmpty) {
          throw Exception('Cập nhật không thành công');
        }
        return _mapRowToJig(updatedRows.first);
      } catch (e) {
        try {
          await conn.execute('rollback');
        } catch (_) {
          // no-op
        }
        rethrow;
      }
    });
  }
}

