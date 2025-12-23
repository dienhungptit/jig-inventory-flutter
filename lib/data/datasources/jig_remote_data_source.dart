import 'package:dio/dio.dart';
import 'dart:typed_data';
import 'dart:convert';

import '../../core/config/env.dart';
import '../models/jig.dart';

/// Data source dùng cho API nội bộ (LAN). Hiện chỉ là skeleton để mở rộng khi có endpoint.
class JigRemoteDataSource {
  JigRemoteDataSource({Dio? client})
      : _client = client ??
            Dio(
              BaseOptions(
                baseUrl: Env.apiBaseUrl,
                connectTimeout: const Duration(seconds: 5),
                receiveTimeout: const Duration(seconds: 5),
              ),
            );

  final Dio _client;

  Future<Jig?> fetchByCode(String code) async {
    // TODO: thay URL theo API thật, ví dụ: /jigs/{code}
    final res = await _client.get<Map<String, dynamic>>('/jigs/$code');
    final data = res.data;
    if (data == null) return null;
    return Jig(
      code: data['code'] as String,
      name: data['name'] as String? ?? '',
      location: data['location'] as String? ?? '',
      quantity: data['quantity'] as int? ?? 0,
      note: data['note'] as String?,
      vendor: data['vendor'] as String?,
      imageUrl: data['imageUrl'] as String?,
      imageBytes: _bytes(data['imageBytes'] ?? data['image_base64']),
      safetyInventory: data['safetyInventory'] as int? ??
          data['safety_inventory'] as int?,
    );
  }

  Future<Jig> export(String code, int quantity) async {
    // TODO: thay body/URL theo API thật.
    final res = await _client.post<Map<String, dynamic>>(
      '/jigs/$code/export',
      data: {'quantity': quantity},
    );
    final data = res.data;
    if (data == null) {
      throw Exception('Phản hồi rỗng từ server');
    }
    return Jig(
      code: data['code'] as String,
      name: data['name'] as String? ?? '',
      location: data['location'] as String? ?? '',
      quantity: data['quantity'] as int? ?? 0,
      note: data['note'] as String?,
      vendor: data['vendor'] as String?,
      imageUrl: data['imageUrl'] as String?,
      imageBytes: _bytes(data['imageBytes'] ?? data['image_base64']),
      safetyInventory: data['safetyInventory'] as int? ??
          data['safety_inventory'] as int?,
    );
  }

  Uint8List? _bytes(dynamic value) {
    if (value == null) return null;
    if (value is Uint8List) return value;
    if (value is List<int>) return Uint8List.fromList(value);
    if (value is String) {
      try {
        return Uint8List.fromList(base64Decode(value));
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

