import 'dart:typed_data';

class Jig {
  final String code;
  final String name;
  final String location;
  final int quantity;
  final String? note;
  final String? vendor;
  final String? imageUrl;
  final int? safetyInventory;
  final Uint8List? imageBytes;

  const Jig({
    required this.code,
    required this.name,
    required this.location,
    required this.quantity,
    this.note,
    this.vendor,
    this.imageUrl,
    this.safetyInventory,
    this.imageBytes,
  });

  Jig copyWith({
    String? code,
    String? name,
    String? location,
    int? quantity,
    String? note,
    String? vendor,
    String? imageUrl,
    int? safetyInventory,
    Uint8List? imageBytes,
  }) {
    return Jig(
      code: code ?? this.code,
      name: name ?? this.name,
      location: location ?? this.location,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      vendor: vendor ?? this.vendor,
      imageUrl: imageUrl ?? this.imageUrl,
      safetyInventory: safetyInventory ?? this.safetyInventory,
      imageBytes: imageBytes ?? this.imageBytes,
    );
  }
}

