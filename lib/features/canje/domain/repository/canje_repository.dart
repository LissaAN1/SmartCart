import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';

/// Contrato del canje de puntos del colaborador (HU-26). La base descuenta
/// los puntos y guarda el canje en una sola operación.
abstract class CanjeRepository {
  /// Los incentivos que se pueden canjear, del más barato al más caro.
  Future<PagedResult<Incentivo>> incentivos(PageRequest request);

  /// Canjea el incentivo [idIncentivo] con los puntos de la cuenta.
  Future<ResultadoCanje> canjear(String idIncentivo);

  /// Los canjes de la cuenta, del más reciente al más antiguo.
  Future<PagedResult<Canje>> canjes(PageRequest request);
}
