import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'repositories/jig_repository.dart';
import 'repositories/postgres_jig_repository.dart';

/// Provider cho JigRepository. Mặc định dùng PostgreSQL trực tiếp.
final jigRepositoryProvider = Provider<JigRepository>((ref) {
  return PostgresJigRepository();
});

