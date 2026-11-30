import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/utils/json_helpers.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseChatEntregaDataSource {
  final SupabaseClient _client;

  SupabaseChatEntregaDataSource({required SupabaseClient client})
      : _client = client;

  Future<List<MensajeEntrega>> mensajes(String idOrden) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.mensajesEntrega,
        params: {'p_id_orden': idOrden},
      ) as List<dynamic>;
      return [
        for (final row in rows) _toMensaje(row as Map<String, dynamic>),
      ];
    });
  }

  Future<void> enviar(String idOrden, String texto) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.enviarMensajeEntrega,
        params: {'p_id_orden': idOrden, 'p_texto': texto},
      );
    });
  }

  MensajeEntrega _toMensaje(Map<String, dynamic> row) {
    return MensajeEntrega(
      id: parseInt(row[SupabaseColumns.mensajeId]) ?? 0,
      mio: row[SupabaseColumns.mensajeMio] as bool? ?? false,
      autor: row[SupabaseColumns.mensajeAutor] as String? ?? '',
      texto: row[SupabaseColumns.mensajeTexto] as String? ?? '',
      creadoEn:
          parseDate(row[SupabaseColumns.mensajeCreadoEn])?.toLocal() ??
              DateTime.now(),
    );
  }
}
