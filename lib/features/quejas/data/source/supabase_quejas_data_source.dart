import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseQuejasDataSource {
  final SupabaseClient _client;

  SupabaseQuejasDataSource({required SupabaseClient client})
      : _client = client;

  Future<void> crear({required String asunto, required String descripcion}) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.crearQueja,
        params: {'p_asunto': asunto, 'p_descripcion': descripcion},
      );
    });
  }

  Future<PagedResult<Queja>> misQuejas(PageRequest request) =>
      _lista(SupabaseFunctions.misQuejas, request);

  Future<PagedResult<Queja>> bandeja(PageRequest request) =>
      _lista(SupabaseFunctions.quejasAdmin, request);

  Future<void> ponerEnRevision(String idQueja) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.gestionarQueja,
        params: {
          'p_id_queja': idQueja,
          'p_estado': EstadoQueja.enRevision.dbName,
        },
      );
    });
  }

  Future<void> resolver(String idQueja, {required String respuesta}) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.gestionarQueja,
        params: {
          'p_id_queja': idQueja,
          'p_estado': EstadoQueja.resuelta.dbName,
          'p_respuesta': respuesta,
        },
      );
    });
  }

  Future<PagedResult<Queja>> _lista(String funcion, PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        funcion,
        params: {
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final row in rows) _toQueja(row as Map<String, dynamic>)],
        request,
      );
    });
  }

  Queja _toQueja(Map<String, dynamic> row) {
    return Queja(
      id: row[SupabaseColumns.quejaId].toString(),
      asunto: row[SupabaseColumns.quejaAsunto] as String,
      descripcion: row[SupabaseColumns.quejaDescripcion] as String,
      estado: EstadoQueja.fromDbName(row[SupabaseColumns.quejaEstado] as String),
      respuesta: row[SupabaseColumns.quejaRespuesta] as String?,
      autor: row[SupabaseColumns.quejaAutor] as String? ?? '',
      creadoEn: DateTime.parse(
        row[SupabaseColumns.quejaCreadoEn].toString(),
      ).toLocal(),
    );
  }
}
