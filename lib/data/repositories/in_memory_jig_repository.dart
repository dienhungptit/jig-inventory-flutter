import '../models/jig.dart';
import 'jig_repository.dart';

/// Repo tạm thời dùng in-memory; thay thế bằng triển khai API khi backend sẵn sàng.
class InMemoryJigRepository implements JigRepository {
  final Map<String, Jig> _store = {
    'JIG001': const Jig(
      code: 'JIG001',
      name: 'Jig hàn A',
      location: 'Kệ A1',
      quantity: 12,
      note: 'Ưu tiên line 1',
      vendor: 'NCC Alpha',
      imageUrl: '',
      safetyInventory: 3,
    ),
    'JIG002': const Jig(
      code: 'JIG002',
      name: 'Jig kẹp B',
      location: 'Kệ B2',
      quantity: 0,
      note: 'Hỏng 1 chiếc',
      vendor: 'NCC Beta',
      imageUrl: '',
      safetyInventory: 2,
    ),
    'JIG003': const Jig(
      code: 'JIG003',
      name: 'Jig kiểm C',
      location: 'Kệ C3',
      quantity: 5,
      note: 'Có túi phụ kiện',
      vendor: 'NCC Gamma',
      imageUrl: '',
      safetyInventory: 1,
    ),
  };

  @override
  Future<Jig?> findByCode(String code) async {
    final normalized = code.trim().toUpperCase();
    return _store[normalized];
  }

  @override
  Future<Jig> export(String code, int quantity) async {
    final normalized = code.trim().toUpperCase();
    final jig = _store[normalized];
    if (jig == null) {
      throw Exception('Không tìm thấy Jig');
    }
    if (quantity <= 0) {
      throw Exception('Số lượng phải > 0');
    }
    if (quantity > jig.quantity) {
      throw Exception('Không được xuất quá tồn');
    }
    final updated = jig.copyWith(quantity: jig.quantity - quantity);
    _store[normalized] = updated;
    return updated;
  }
}

