import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseMisionesDataSource {
  final SupabaseClient _client;

  SupabaseMisionesDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<Mision>> misiones(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.misionesColaborador,
        params: {
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toMision(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Mision _toMision(Map<String, dynamic> row) {
    return Mision(
      idProducto: row[SupabaseColumns.misionIdProducto].toString(),
      producto: row[SupabaseColumns.misionProducto] as String,
      idComercio: row[SupabaseColumns.misionIdComercio].toString(),
      comercio: row[SupabaseColumns.misionComercio] as String,
      motivo: MotivoMision.fromDbName(
        row[SupabaseColumns.misionMotivo] as String,
      ),
      puntos: (row[SupabaseColumns.misionPuntos] as num).toInt(),
    );
  }
}
