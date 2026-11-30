import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';

abstract class QuejasRepository {
  Future<void> crear({required String asunto, required String descripcion});

  Future<PagedResult<Queja>> misQuejas(PageRequest request);

  Future<PagedResult<Queja>> bandeja(PageRequest request);

  Future<void> ponerEnRevision(String idQueja);

  Future<void> resolver(String idQueja, {required String respuesta});
}
