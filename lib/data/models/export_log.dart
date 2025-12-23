class ExportLog {
  final String jigCode;
  final int quantity;
  final DateTime exportedAt;
  final String? user;

  const ExportLog({
    required this.jigCode,
    required this.quantity,
    required this.exportedAt,
    this.user,
  });
}

