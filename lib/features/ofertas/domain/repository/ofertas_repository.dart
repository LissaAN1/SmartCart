import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';

/// Contrato de las ofertas del cliente. La implementación con Supabase está
/// en `data/`; las pruebas usan un doble.
abstract class OfertasRepository {
  /// Una página de las promociones vigentes, primero las de mayor descuento.
  /// Con [categoria], solo las de esa categoría.
  Future<PagedResult<OfertaCercana>> ofertasCerca(
    PageRequest request, {
    String? categoria,
  });
}
