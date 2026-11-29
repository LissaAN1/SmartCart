import 'dart:async';

import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/catalog/domain/usecases/get_comercio_aprobado_usecase.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';
import 'package:smartcart/features/orders/domain/repository/ordenes_comercio_repository.dart';
import 'package:smartcart/features/orders/domain/usecases/ordenes_comercio_usecases.dart';
import 'package:smartcart/features/orders/presentation/bloc/orden_comercio_bloc.dart';
import 'package:smartcart/features/orders/presentation/bloc/resumen_ordenes_bloc.dart';

import 'fakes.dart';

/// Una orden de ejemplo: 2 arroces y 1 leche, $ 10.000.
OrdenComercio ordenComercio({
  String id = 'o1',
  int numero = 1001,
  String cliente = 'Carlos Rodríguez',
  EstadoOrden estado = EstadoOrden.generada,
  TipoEntrega tipoEntrega = TipoEntrega.recogida,
  int total = 10000,
}) =>
    OrdenComercio(
      id: id,
      numero: numero,
      cliente: cliente,
      estado: estado,
      tipoEntrega: tipoEntrega,
      total: total,
      creadoEn: DateTime(2026, 11, 28, 9, 15),
      productos: const [
        ProductoOrden(
            nombre: 'Arroz blanco', marca: 'Diana', cantidad: 2,
            precioUnitario: 3000),
        ProductoOrden(nombre: 'Leche entera', cantidad: 1,
            precioUnitario: 4000),
      ],
    );

/// Las órdenes del comercio en memoria. Calcula los totales como la base:
/// ventas = lo completado; activos = lo que no ha terminado.
class FakeOrdenesComercioRepository implements OrdenesComercioRepository {
  /// De la más reciente a la más antigua.
  final lista = <OrdenComercio>[];
  final cambios = <({String id, EstadoOrden estado})>[];

  Object? listaError;
  Object? cambiarError;
  Object? totalesError;
  int consultasTotales = 0;

  /// Si se asigna, `cambiarEstado` espera a que se complete.
  Completer<void>? gate;

  @override
  Future<PagedResult<OrdenComercio>> ordenes(PageRequest request) async {
    if (listaError != null) throw listaError!;
    return PagedResult.fromRows(
      lista.skip(request.from).take(request.pageSize + 1).toList(),
      request,
    );
  }

  @override
  Future<void> cambiarEstado(String idOrden, EstadoOrden estado) async {
    cambios.add((id: idOrden, estado: estado));
    await gate?.future;
    if (cambiarError != null) throw cambiarError!;
    final i = lista.indexWhere((o) => o.id == idOrden);
    if (i < 0) throw const AuthFailure('Esa orden no es de tu comercio.');
    lista[i] = lista[i].conEstado(estado);
  }

  @override
  Future<TotalesOrdenes> totales() async {
    consultasTotales++;
    if (totalesError != null) throw totalesError!;
    bool terminada(OrdenComercio o) =>
        o.estado.completada || o.estado == EstadoOrden.rechazada;
    return TotalesOrdenes(
      ventasHoy: lista
          .where((o) => o.estado.completada)
          .fold(0, (s, o) => s + o.total),
      pedidosActivos: lista.where((o) => !terminada(o)).length,
    );
  }
}

final _fakesDeOrdenesComercio =
    Expando<FakeOrdenesComercioRepository>('fakesDeOrdenesComercio');

/// Casos de uso y Blocs de las órdenes del comercio (HU-21).
extension EntornoOrdenesComercio on TestEnv {
  FakeOrdenesComercioRepository get ordenesComercio =>
      _fakesDeOrdenesComercio[this] ??= FakeOrdenesComercioRepository();

  /// Sesión de un comercio aprobado.
  void iniciarSesionComoComercioAprobado() {
    iniciarSesionCon({UserRole.comercio});
    comercios.stored = comercioConEstado(ApprovalStatus.aprobado);
  }

  GetComercioAprobadoUseCase get _comercioAprobado =>
      GetComercioAprobadoUseCase(auth: auth, comercios: comercios);

  GetOrdenesComercioUseCase get getOrdenesComercio => GetOrdenesComercioUseCase(
      comercio: _comercioAprobado, ordenes: ordenesComercio);
  CambiarEstadoOrdenUseCase get cambiarEstadoOrden => CambiarEstadoOrdenUseCase(
      comercio: _comercioAprobado, ordenes: ordenesComercio);
  GetResumenOrdenesUseCase get getResumenOrdenes => GetResumenOrdenesUseCase(
      comercio: _comercioAprobado, ordenes: ordenesComercio);

  OrdenComercioBloc ordenComercioBloc(OrdenComercio orden) =>
      OrdenComercioBloc(orden: orden, cambiar: cambiarEstadoOrden);
  ResumenOrdenesBloc resumenOrdenesBloc() =>
      ResumenOrdenesBloc(obtener: getResumenOrdenes);
  PaginatedBloc<OrdenComercio> ordenesComercioBloc({int pageSize = 20}) =>
      PaginatedBloc<OrdenComercio>(
        fetchPage: getOrdenesComercio.call,
        errorMessageFor: mensajeDeFallo,
        pageSize: pageSize,
      );
}
