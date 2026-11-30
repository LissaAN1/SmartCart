import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseReferidosDataSource {
  final SupabaseClient _client;

  SupabaseReferidosDataSource({required SupabaseClient client})
      : _client = client;

  Future<String> miCodigo() {
    return traducirErroresSupabase(() async {
      final codigo = await _client.rpc(SupabaseFunctions.miCodigoReferido);
      return codigo as String;
    });
  }

  Future<void> usarCodigo(String codigo) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.usarCodigoReferido,
        params: {'p_codigo': codigo},
      );
    });
  }

  Future<PagedResult<Referido>> referidos(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.misReferidos,
        params: {
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toReferido(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Referido _toReferido(Map<String, dynamic> row) {
    return Referido(
      nombre: row[SupabaseColumns.referidoNombre] as String,
      puntos: (row[SupabaseColumns.referidoPuntos] as num).toInt(),
      creadoEn: DateTime.parse(row[SupabaseColumns.referidoCreadoEn] as String),
    );
  }
}
