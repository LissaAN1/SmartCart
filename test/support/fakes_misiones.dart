import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/misiones/domain/entities/mision.dart';
import 'package:smartcart/features/misiones/domain/repository/misiones_repository.dart';
import 'package:smartcart/features/misiones/domain/usecases/get_misiones_usecase.dart';

import 'fakes.dart';

Mision misionDePrueba(
  int n, {
  MotivoMision motivo = MotivoMision.sinPrecio,
  int puntos = 20,
}) =>
    Mision(
      idProducto: 'p$n',
      producto: 'Producto $n',
      idComercio: 'c$n',
      comercio: 'Comercio $n',
      motivo: motivo,
      puntos: puntos,
    );

class FakeMisionesRepository implements MisionesRepository {
  final lista = <Mision>[];
  Object? listaError;

  @override
  Future<PagedResult<Mision>> misiones(PageRequest request) async {
    if (listaError != null) throw listaError!;
    final filas = lista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }
}

class MisionesEnv extends TestEnv {
  final misiones = FakeMisionesRepository();

  GetMisionesUseCase get getMisiones =>
      GetMisionesUseCase(colaborador: colaboradorActivo, misiones: misiones);
}
