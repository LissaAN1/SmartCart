import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/utils/json_helpers.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único archivo que habla con Supabase para las ofertas del cliente: la
/// función `ofertas_cerca` (docs/sql/sprint3_ofertas_home.sql).
class SupabaseOfertasDataSource {
  final SupabaseClient _client;

  SupabaseOfertasDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<OfertaCercana>> ofertasCerca(
    PageRequest request, {
    String? categoria,
  }) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.ofertasCerca,
        params: {
          'p_categoria': categoria,
          // Una fila de más indica si hay otra página (ver PageRequest).
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toOferta(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  OfertaCercana _toOferta(Map<String, dynamic> row) => OfertaCercana(
        clave: row[SupabaseColumns.ofertaHomeClave].toString(),
        idProducto: row[SupabaseColumns.ofertaHomeProducto].toString(),
        nombre: row[SupabaseColumns.ofertaHomeNombre] as String? ?? '',
        marca: row[SupabaseColumns.ofertaHomeMarca] as String?,
        categoria: row[SupabaseColumns.ofertaHomeCategoria] as String? ?? '',
        fotoUrl: row[SupabaseColumns.ofertaHomeFoto] as String?,
        idComercio: row[SupabaseColumns.ofertaHomeComercioId].toString(),
        comercio: row[SupabaseColumns.ofertaHomeComercio] as String? ?? '',
        precio: parseInt(row[SupabaseColumns.ofertaHomePrecio]) ?? 0,
        precioNormal: parseInt(row[SupabaseColumns.ofertaHomePrecioNormal]) ?? 0,
        distanciaM: parseDouble(row[SupabaseColumns.ofertaHomeDistancia]),
      );
}
