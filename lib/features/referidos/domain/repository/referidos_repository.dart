import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';

abstract class ReferidosRepository {
  Future<String> miCodigo();

  Future<void> usarCodigo(String codigo);

  Future<PagedResult<Referido>> referidos(PageRequest request);
}
