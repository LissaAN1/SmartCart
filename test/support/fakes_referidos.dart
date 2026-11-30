import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/repository/referidos_repository.dart';
import 'package:smartcart/features/referidos/domain/usecases/referidos_usecases.dart';
import 'package:smartcart/features/referidos/presentation/bloc/referir_bloc.dart';

import 'fakes.dart';

Referido referidoDePrueba(int n, {int puntos = 25}) => Referido(
      nombre: 'Amigo $n',
      puntos: puntos,
      creadoEn: DateTime(2026, 5, n),
    );

class FakeReferidosRepository implements ReferidosRepository {
  String codigo = 'SC1234AB';
  final lista = <Referido>[];
  final codigosUsados = <String>[];
  Object? error;

  @override
  Future<String> miCodigo() async {
    if (error != null) throw error!;
    return codigo;
  }

  @override
  Future<void> usarCodigo(String codigo) async {
    if (error != null) throw error!;
    codigosUsados.add(codigo);
  }

  @override
  Future<PagedResult<Referido>> referidos(PageRequest request) async {
    if (error != null) throw error!;
    final filas = lista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }
}

class ReferidosEnv extends TestEnv {
  final referidos = FakeReferidosRepository();

  GetMiCodigoReferidoUseCase get getMiCodigo => GetMiCodigoReferidoUseCase(
      colaborador: colaboradorActivo, referidos: referidos);
  UsarCodigoReferidoUseCase get usarCodigo => UsarCodigoReferidoUseCase(
      colaborador: colaboradorActivo, referidos: referidos);
  GetReferidosUseCase get getReferidos =>
      GetReferidosUseCase(colaborador: colaboradorActivo, referidos: referidos);

  ReferirBloc referirBloc() =>
      ReferirBloc(miCodigo: getMiCodigo, usarCodigo: usarCodigo);
}
