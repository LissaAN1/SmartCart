import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAjustesDataSource {
  final SupabaseClient _client;

  SupabaseAjustesDataSource({required SupabaseClient client})
      : _client = client;

  Future<void> actualizarPerfil({
    required String nombre,
    required String? telefono,
  }) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.actualizarMiPerfil,
        params: {'p_nombre': nombre, 'p_telefono': telefono},
      );
    });
  }

  Future<void> cambiarContrasena(String nueva) {
    return traducirErroresSupabase(() async {
      await _client.auth.updateUser(UserAttributes(password: nueva));
    });
  }

  Future<void> actualizarNegocio(DatosNegocio datos) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.actualizarMiComercio,
        params: {
          'p_nombre': datos.nombre,
          'p_direccion': datos.direccion,
          'p_hora_apertura': datos.horaApertura,
          'p_hora_cierre': datos.horaCierre,
        },
      );
    });
  }

  Future<bool> avisosActivos() {
    return traducirErroresSupabase(() async {
      final activos = await _client.rpc(SupabaseFunctions.misAvisosActivos);
      return activos as bool? ?? true;
    });
  }

  Future<void> guardarAvisos(bool activos) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.guardarAvisosActivos,
        params: {'p_activos': activos},
      );
    });
  }
}
