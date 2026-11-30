import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/repository/gestion_incentivos_repository.dart';
import 'package:smartcart/features/gestion_incentivos/domain/usecases/get_incentivos_admin_usecase.dart';
import 'package:smartcart/features/gestion_incentivos/domain/usecases/guardar_incentivo_usecase.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/bloc/guardar_incentivo_bloc.dart';
import 'package:smartcart/features/moderacion/domain/usecases/get_administrador_activo_usecase.dart';

import 'fakes.dart';

IncentivoAdmin incentivoDePrueba(
  int n, {
  int costo = 100,
  bool activo = true,
}) =>
    IncentivoAdmin(
      id: 'i$n',
      nombre: 'Incentivo $n',
      descripcion: 'Descripción $n',
      costoPuntos: costo,
      activo: activo,
    );

class FakeGestionIncentivosRepository implements GestionIncentivosRepository {
  final lista = <IncentivoAdmin>[];
  final guardados = <BorradorIncentivo>[];
  Object? listaError;
  Object? guardarError;

  @override
  Future<PagedResult<IncentivoAdmin>> incentivos(PageRequest request) async {
    if (listaError != null) throw listaError!;
    final filas = lista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }

  @override
  Future<void> guardar(BorradorIncentivo borrador) async {
    if (guardarError != null) throw guardarError!;
    guardados.add(borrador);
    final nuevo = IncentivoAdmin(
      id: borrador.id ?? 'nuevo${lista.length}',
      nombre: borrador.nombre,
      descripcion: borrador.descripcion,
      costoPuntos: borrador.costoPuntos,
      activo: borrador.activo,
    );
    final i = lista.indexWhere((x) => x.id == nuevo.id);
    if (i == -1) {
      lista.add(nuevo);
    } else {
      lista[i] = nuevo;
    }
  }
}

class GestionIncentivosEnv extends TestEnv {
  final incentivos = FakeGestionIncentivosRepository();

  GetAdministradorActivoUseCase get administradorActivo =>
      GetAdministradorActivoUseCase(auth: auth, profiles: profiles);
  GetIncentivosAdminUseCase get getIncentivos => GetIncentivosAdminUseCase(
      administrador: administradorActivo, incentivos: incentivos);
  GuardarIncentivoUseCase get guardarIncentivo => GuardarIncentivoUseCase(
      administrador: administradorActivo, incentivos: incentivos);
  GuardarIncentivoBloc guardarIncentivoBloc() =>
      GuardarIncentivoBloc(guardar: guardarIncentivo);
}
