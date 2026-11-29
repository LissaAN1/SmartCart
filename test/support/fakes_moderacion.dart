import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/repository/moderacion_repository.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_bandeja_moderacion_usecase.dart';
import 'package:smartcart/features/moderacion/domain/usecases/moderar_reporte_usecase.dart';
import 'package:smartcart/features/moderacion/presentation/bloc/moderar_reporte_bloc.dart';

import 'fakes.dart';

/// Un reporte de colaborador sospechoso: 9.000 reportado contra 4.900.
ReporteModeracion reporteDeColaborador(int n) => ReporteModeracion(
      tipo: TipoReporteModeracion.colaborador,
      id: 'rc$n',
      producto: 'Producto $n',
      comercio: 'Minimercado La Esquina',
      precio: 9000,
      precioActual: 4900,
      motivo: 'El precio es muy distinto al registrado.',
      creadoEn: DateTime(2026, 11, 20, 10, n),
    );

/// Un reporte de precio incorrecto de un cliente.
ReporteModeracion reporteDeCliente(int n) => ReporteModeracion(
      tipo: TipoReporteModeracion.cliente,
      id: 'ri$n',
      producto: 'Producto $n',
      comercio: 'Minimercado La Esquina',
      precio: 4900,
      precioActual: 4900,
      motivo: 'El precio de la góndola es otro.',
      creadoEn: DateTime(2026, 11, 20, 9, n),
    );

/// Repositorio de moderación en memoria. Cada decisión saca el reporte de la
/// bandeja, como hace la base, y queda anotada en [acciones].
class FakeModeracionRepository implements ModeracionRepository {
  final bandejaLista = <ReporteModeracion>[];
  final acciones = <String>[];
  Object? bandejaError;
  Object? accionError;

  @override
  Future<PagedResult<ReporteModeracion>> bandeja(PageRequest request) async {
    if (bandejaError != null) throw bandejaError!;
    final filas =
        bandejaLista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }

  @override
  Future<void> validar(String idReporte) => _decidir('validar', idReporte);

  @override
  Future<void> rechazar(String idReporte, {required String motivo}) =>
      _decidir('rechazar', idReporte, motivo: motivo);

  @override
  Future<void> sancionar(String idReporte, {required String motivo}) =>
      _decidir('sancionar', idReporte, motivo: motivo);

  @override
  Future<void> marcarRevisado(String idReporte) =>
      _decidir('revisar', idReporte);

  Future<void> _decidir(String accion, String id, {String? motivo}) async {
    if (accionError != null) throw accionError!;
    acciones.add(motivo == null ? '$accion $id' : '$accion $id: $motivo');
    bandejaLista.removeWhere((r) => r.id == id);
  }
}

/// TestEnv con lo de la HU-27.
class ModeracionEnv extends TestEnv {
  final moderacion = FakeModeracionRepository();

  GetAdministradorActivoUseCase get administradorActivo =>
      GetAdministradorActivoUseCase(auth: auth, profiles: profiles);
  GetBandejaModeracionUseCase get getBandeja => GetBandejaModeracionUseCase(
      administrador: administradorActivo, moderacion: moderacion);
  ModerarReporteUseCase get moderarReporte => ModerarReporteUseCase(
      administrador: administradorActivo, moderacion: moderacion);
  ModerarReporteBloc moderarReporteBloc() =>
      ModerarReporteBloc(moderar: moderarReporte);
}
