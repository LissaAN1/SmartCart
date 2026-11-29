import 'package:smartcart/core/constants/supabase_tables.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/utils/json_helpers.dart';
import 'package:smartcart/features/auth/data/source/supabase_error_mapper.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Único archivo que habla con Supabase para las órdenes del comercio
/// (HU-21, docs/sql/sprint3_hu21.sql): `ordenes_de_mi_comercio`,
/// `cambiar_estado_orden` y `resumen_ordenes_comercio`.
class SupabaseOrdenesComercioDataSource {
  final SupabaseClient _client;

  SupabaseOrdenesComercioDataSource({required SupabaseClient client})
      : _client = client;

  Future<PagedResult<OrdenComercio>> ordenes(PageRequest request) {
    return traducirErroresSupabase(() async {
      final rows = await _client.rpc(
        SupabaseFunctions.ordenesDeMiComercio,
        params: {
          // Una fila de más: indica si hay otra página (ver PageRequest).
          'p_limite': request.pageSize + 1,
          'p_desplazamiento': request.from,
        },
      ) as List<dynamic>;
      return PagedResult.fromRows(
        [for (final r in rows) ordenDesdeFila(r as Map<String, dynamic>)],
        request,
      );
    });
  }

  Future<void> cambiarEstado(String idOrden, EstadoOrden estado) {
    return traducirErroresSupabase(() async {
      await _client.rpc(
        SupabaseFunctions.cambiarEstadoOrden,
        params: {'p_id_orden': idOrden, 'p_estado': estado.dbName},
      );
    });
  }

  Future<TotalesOrdenes> totales() {
    return traducirErroresSupabase(() async {
      final json = Map<String, dynamic>.from(
          await _client.rpc(SupabaseFunctions.resumenOrdenesComercio) as Map);
      return TotalesOrdenes(
        ventasHoy: parseInt(json[SupabaseColumns.resumenVentasHoy]) ?? 0,
        pedidosActivos:
            parseInt(json[SupabaseColumns.resumenPedidosActivos]) ?? 0,
      );
    });
  }

  static OrdenComercio ordenDesdeFila(Map<String, dynamic> row) {
    final productos = row[SupabaseColumns.ordenProductos];
    return OrdenComercio(
      id: row[SupabaseColumns.ordenId].toString(),
      numero: parseInt(row[SupabaseColumns.ordenNumero]) ?? 0,
      cliente: row[SupabaseColumns.ordenCliente] as String? ?? '',
      estado:
          EstadoOrden.fromDbName(row[SupabaseColumns.ordenEstado] as String?),
      tipoEntrega: TipoEntrega.fromDbName(
          row[SupabaseColumns.ordenTipoEntrega] as String?),
      total: parseInt(row[SupabaseColumns.ordenTotal]) ?? 0,
      // La base guarda la hora en UTC; se muestra en la del dispositivo.
      creadoEn: (parseDate(row[SupabaseColumns.ordenCreadoEn]) ?? DateTime.now())
          .toLocal(),
      productos: [
        if (productos is List)
          for (final p in productos) _producto(Map<String, dynamic>.from(p as Map)),
      ],
    );
  }

  static ProductoOrden _producto(Map<String, dynamic> json) => ProductoOrden(
        nombre: json[SupabaseColumns.lineaNombre] as String? ?? '',
        marca: json[SupabaseColumns.lineaMarca] as String?,
        cantidad: parseInt(json[SupabaseColumns.lineaCantidad]) ?? 0,
        precioUnitario:
            parseInt(json[SupabaseColumns.ordenPrecioUnitario]) ?? 0,
      );
}
