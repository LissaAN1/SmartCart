import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseGestionIncentivosDataSource {
  final SupabaseClient _client;

  SupabaseGestionIncentivosDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<IncentivoAdmin>> incentivos(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.incentivosAdmin,
        params: {
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toIncentivo(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Future<void> guardar(BorradorIncentivo borrador) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.guardarIncentivo,
        params: {
          'p_id': borrador.id,
          'p_nombre': borrador.nombre,
          'p_descripcion': borrador.descripcion,
          'p_costo': borrador.costoPuntos,
          'p_activo': borrador.activo,
        },
      );
    });
  }

  IncentivoAdmin _toIncentivo(Map<String, dynamic> row) {
    return IncentivoAdmin(
      id: row[SupabaseColumns.incentivoId].toString(),
      nombre: row[SupabaseColumns.incentivoNombre] as String,
      descripcion: row[SupabaseColumns.incentivoDescripcion] as String? ?? '',
      costoPuntos: (row[SupabaseColumns.incentivoCosto] as num).toInt(),
      activo: row[SupabaseColumns.incentivoActivo] as bool,
    );
  }
}
