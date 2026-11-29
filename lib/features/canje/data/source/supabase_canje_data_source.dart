import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único archivo que habla con Supabase para el canje de puntos (HU-26): las
/// funciones `incentivos_disponibles`, `canjear_incentivo` y `mis_canjes`.
class SupabaseCanjeDataSource {
  final SupabaseClient _client;

  SupabaseCanjeDataSource({required SupabaseClient client}) : _client = client;

  Future<PagedResult<Incentivo>> incentivos(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.incentivosDisponibles,
        params: _paginacion(request),
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toIncentivo(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Future<ResultadoCanje> canjear(String idIncentivo) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.canjearIncentivo,
        params: {'p_id_incentivo': idIncentivo},
      ) as List<dynamic>;
      final row = rows.first as Map<String, dynamic>;
      return ResultadoCanje(
        idCanje: row[SupabaseColumns.canjeId].toString(),
        saldoNuevo: (row[SupabaseColumns.canjeSaldoNuevo] as num).toInt(),
      );
    });
  }

  Future<PagedResult<Canje>> canjes(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.misCanjes,
        params: _paginacion(request),
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toCanje(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  /// Una fila de más indica si hay otra página (ver PageRequest).
  Map<String, dynamic> _paginacion(PageRequest request) => {
        'p_limite': request.pageSize + 1,
        'p_desplazamiento': request.from,
      };

  Incentivo _toIncentivo(Map<String, dynamic> row) {
    return Incentivo(
      id: row[SupabaseColumns.incentivoId].toString(),
      nombre: row[SupabaseColumns.incentivoNombre] as String,
      descripcion: row[SupabaseColumns.incentivoDescripcion] as String? ?? '',
      costoPuntos: (row[SupabaseColumns.incentivoCosto] as num).toInt(),
    );
  }

  Canje _toCanje(Map<String, dynamic> row) {
    return Canje(
      id: row[SupabaseColumns.canjeId].toString(),
      nombre: row[SupabaseColumns.canjeNombre] as String,
      puntos: (row[SupabaseColumns.canjePuntos] as num).toInt(),
      creadoEn: DateTime.parse(
        row[SupabaseColumns.canjeCreadoEn].toString(),
      ).toLocal(),
    );
  }
}
