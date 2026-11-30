import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/utils/json_helpers.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/ubicacion/domain/entities/ubicacion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único archivo que lee y escribe las entregas del repartidor (HU-22,
/// docs/sql/sprint3_hu22.sql). Todo pasa por funciones de la base, que
/// validan quién llama.
class SupabaseEntregasDataSource {
  final SupabaseClient _client;

  SupabaseEntregasDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<SolicitudEntrega>> solicitudes(PageRequest request) {
    return _proteger(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.solicitudesEntrega,
        params: {
          // Una fila de más indica que hay otra página (PagedResult).
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      );
      return PagedResult.fromRows(
        [
          for (final row in _filas(rows))
            SolicitudEntrega(
              idOrden: row[SupabaseColumns.ordenId].toString(),
              numero: parseInt(row[SupabaseColumns.ordenNumero]) ?? 0,
              comercio: row[SupabaseColumns.entregaComercio] as String? ?? '',
              direccionComercio:
                  row[SupabaseColumns.entregaComercioDireccion] as String? ??
                      '',
              direccionEntrega:
                  row[SupabaseColumns.ordenDireccionEntrega] as String?,
              distanciaM: parseDouble(row[SupabaseColumns.entregaDistancia]),
              tarifa: parseInt(row[SupabaseColumns.entregaTarifa]) ?? 0,
              productos: parseInt(row[SupabaseColumns.ordenProductos]) ?? 0,
            ),
        ],
        request,
      );
    });
  }

  Future<void> aceptar(String idOrden) {
    return _proteger(() async {
      await _client.rpc(
        SupabaseFunctions.aceptarEntrega,
        params: {'p_id_orden': idOrden},
      );
    });
  }

  Future<EntregaEnCurso?> enCurso() {
    return _proteger(() async {
      final filas = _filas(await _client.rpc(SupabaseFunctions.entregaEnCurso));
      if (filas.isEmpty) return null;
      final row = filas.first;
      return EntregaEnCurso(
        idOrden: row[SupabaseColumns.ordenId].toString(),
        numero: parseInt(row[SupabaseColumns.ordenNumero]) ?? 0,
        estado: EstadoOrden.fromDbName(
            row[SupabaseColumns.ordenEstado] as String?),
        total: parseInt(row[SupabaseColumns.ordenTotal]) ?? 0,
        productos: parseInt(row[SupabaseColumns.ordenProductos]) ?? 0,
        tarifa: parseInt(row[SupabaseColumns.entregaTarifa]) ?? 0,
        asignadaEn:
            _fecha(row[SupabaseColumns.entregaAsignadaEn]) ?? DateTime.now(),
        recogidaEn: _fecha(row[SupabaseColumns.entregaRecogidaEn]),
        comercio: row[SupabaseColumns.entregaComercio] as String? ?? '',
        comercioDireccion:
            row[SupabaseColumns.entregaComercioDireccion] as String? ?? '',
        comercioTelefono:
            row[SupabaseColumns.entregaComercioTelefono] as String?,
        comercioUbicacion: _ubicacion(
          row[SupabaseColumns.ordenComercioLatitud],
          row[SupabaseColumns.ordenComercioLongitud],
        ),
        cliente: row[SupabaseColumns.entregaCliente] as String? ?? '',
        clienteTelefono: row[SupabaseColumns.entregaClienteTelefono] as String?,
        direccionEntrega:
            row[SupabaseColumns.ordenDireccionEntrega] as String?,
        ubicacionEntrega: _ubicacion(
          row[SupabaseColumns.entregaLatitud],
          row[SupabaseColumns.entregaLongitud],
        ),
        distanciaM: parseDouble(row[SupabaseColumns.entregaDistancia]),
      );
    });
  }

  Future<void> confirmarRecogida(String idOrden) {
    return _proteger(() async {
      await _client.rpc(
        SupabaseFunctions.confirmarRecogidaEntrega,
        params: {'p_id_orden': idOrden},
      );
    });
  }

  Future<EntregaFinalizada> confirmarEntrega(String idOrden, String codigo) {
    return _proteger(() async {
      final filas = _filas(await _client.rpc(
        SupabaseFunctions.confirmarEntrega,
        params: {'p_id_orden': idOrden, 'p_codigo': codigo},
      ));
      if (filas.isEmpty) {
        throw const AuthFailure('No encontramos esa entrega.');
      }
      final row = filas.first;
      return EntregaFinalizada(
        numero: parseInt(row[SupabaseColumns.ordenNumero]) ?? 0,
        tarifa: parseInt(row[SupabaseColumns.entregaTarifa]) ?? 0,
        total: parseInt(row[SupabaseColumns.ordenTotal]) ?? 0,
        minutos: parseInt(row[SupabaseColumns.entregaMinutos]) ?? 1,
        direccionEntrega:
            row[SupabaseColumns.ordenDireccionEntrega] as String?,
        entregadaEn:
            _fecha(row[SupabaseColumns.entregaEntregadaEn]) ?? DateTime.now(),
        puntos: parseInt(row[SupabaseColumns.entregaPuntos]) ?? 0,
      );
    });
  }

  Future<ResumenRepartidor> resumenHoy() {
    return _proteger(() async {
      final filas =
          _filas(await _client.rpc(SupabaseFunctions.resumenRepartidorHoy));
      if (filas.isEmpty) return const ResumenRepartidor();
      final row = filas.first;
      return ResumenRepartidor(
        entregas: parseInt(row[SupabaseColumns.resumenEntregas]) ?? 0,
        ganancias: parseInt(row[SupabaseColumns.resumenGanancias]) ?? 0,
        distanciaM: parseDouble(row[SupabaseColumns.entregaDistancia]) ?? 0,
        calificacion: parseDouble(row[SupabaseColumns.resumenCalificacion]),
        calificaciones:
            parseInt(row[SupabaseColumns.resumenCalificaciones]) ?? 0,
        propinas: parseInt(row[SupabaseColumns.resumenPropinas]) ?? 0,
        puntosSmart: parseInt(row[SupabaseColumns.resumenPuntosSmart]) ?? 0,
      );
    });
  }

  static List<Map<String, dynamic>> _filas(dynamic rows) => [
        if (rows is List)
          for (final row in rows)
            if (row is Map) Map<String, dynamic>.from(row),
      ];

  static Ubicacion? _ubicacion(dynamic lat, dynamic lon) {
    final latitud = parseDouble(lat);
    final longitud = parseDouble(lon);
    if (latitud == null || longitud == null) return null;
    return Ubicacion(latitud: latitud, longitud: longitud);
  }

  /// La base guarda la hora en UTC; se muestra en la del dispositivo.
  static DateTime? _fecha(dynamic valor) => parseDate(valor)?.toLocal();

  /// Traduce los errores del SDK a [AuthFailure]. Los mensajes de las
  /// funciones (P0001) ya vienen en español y el traductor común los deja
  /// pasar tal cual.
  Future<T> _proteger<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on AuthFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
    } on Exception {
      throw connectionFailure();
    }
  }
}
