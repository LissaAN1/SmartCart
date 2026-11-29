import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único archivo que habla con Supabase para la moderación de reportes
/// (HU-27): las funciones `reportes_a_moderar`, `moderar_reporte` y
/// `revisar_reporte_incorrecto`.
class SupabaseModeracionDataSource {
  final SupabaseClient _client;

  SupabaseModeracionDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<ReporteModeracion>> bandeja(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.reportesAModerar,
        params: {
          // Una fila de más: indica si hay otra página (ver PageRequest).
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toReporte(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Future<void> moderar(String idReporte, String accion, {String? motivo}) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.moderarReporte,
        params: {
          'p_id_reporte': idReporte,
          'p_accion': accion,
          'p_motivo': motivo,
        },
      );
    });
  }

  Future<void> marcarRevisado(String idReporte) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.revisarReporteIncorrecto,
        params: {'p_id_reporte': idReporte},
      );
    });
  }

  ReporteModeracion _toReporte(Map<String, dynamic> row) {
    return ReporteModeracion(
      tipo: TipoReporteModeracion.fromDbName(
        row[SupabaseColumns.moderacionTipo] as String?,
      ),
      id: row[SupabaseColumns.moderacionId].toString(),
      producto: row[SupabaseColumns.moderacionProducto] as String? ?? '',
      comercio: row[SupabaseColumns.moderacionComercio] as String? ?? '',
      precio: (row[SupabaseColumns.moderacionPrecio] as num).toInt(),
      precioActual:
          (row[SupabaseColumns.moderacionPrecioActual] as num?)?.toInt(),
      motivo: row[SupabaseColumns.moderacionMotivo] as String?,
      creadoEn: DateTime.parse(
        row[SupabaseColumns.moderacionCreadoEn].toString(),
      ).toLocal(),
    );
  }
}
