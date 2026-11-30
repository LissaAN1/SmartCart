import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabasePropinasDataSource {
  final SupabaseClient _client;

  SupabasePropinasDataSource({required SupabaseClient client})
      : _client = client;

  Future<int> propina(String idOrden) {
    return traducirErroresSupabase(() async {
      final monto = await _client.rpc(
        SupabaseFunctions.propinaOrden,
        params: {'p_id_orden': idOrden},
      );
      return (monto as num?)?.toInt() ?? 0;
    });
  }

  Future<void> dejar(String idOrden, int monto) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.dejarPropina,
        params: {'p_id_orden': idOrden, 'p_monto': monto},
      );
    });
  }
}
