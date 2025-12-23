import '../models/jig.dart';

abstract class JigRepository {
  Future<Jig?> findByCode(String code);
  Future<Jig> export(String code, int quantity);
}

