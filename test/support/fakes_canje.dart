import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/domain/repository/canje_repository.dart';
import 'package:smartcart/features/canje/domain/usecases/canjear_incentivo_usecase.dart';
import 'package:smartcart/features/canje/domain/usecases/get_incentivos_usecase.dart';
import 'package:smartcart/features/canje/domain/usecases/get_mis_canjes_usecase.dart';
import 'package:smartcart/features/canje/presentation/bloc/canjear_bloc.dart';
import 'package:smartcart/features/puntos/domain/entities/resumen_puntos.dart';

import 'fakes_validacion.dart';

/// Un incentivo de prueba.
Incentivo incentivo(int n, {int costo = 100}) => Incentivo(
      id: 'i$n',
      nombre: 'Incentivo $n',
      descripcion: 'Descripción del incentivo $n',
      costoPuntos: costo,
    );

/// Un canje de prueba.
Canje canje(int n, {int puntos = 100}) => Canje(
      id: 'c$n',
      nombre: 'Incentivo $n',
      puntos: puntos,
      creadoEn: DateTime(2026, 11, 20, 9, n),
    );

/// Repositorio de canjes en memoria. Canjear resta el costo del saldo del
/// repositorio de puntos y agrega el canje al historial, como hace la base.
class FakeCanjeRepository implements CanjeRepository {
  final FakePuntosRepository _puntos;
  final incentivosLista = <Incentivo>[];
  final canjesLista = <Canje>[];
  Object? incentivosError;
  Object? canjearError;
  Object? canjesError;
  int llamadasCanjear = 0;

  FakeCanjeRepository(this._puntos);

  @override
  Future<PagedResult<Incentivo>> incentivos(PageRequest request) async {
    if (incentivosError != null) throw incentivosError!;
    final filas =
        incentivosLista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }

  @override
  Future<ResultadoCanje> canjear(String idIncentivo) async {
    llamadasCanjear++;
    if (canjearError != null) throw canjearError!;
    final elegido = incentivosLista.firstWhere((i) => i.id == idIncentivo);
    final saldo = _puntos.resumenActual.saldo - elegido.costoPuntos;
    final actual = _puntos.resumenActual;
    _puntos.resumenActual = ResumenPuntos(
      saldo: saldo,
      acumulados: actual.acumulados,
      nivel: actual.nivel,
      reputacion: actual.reputacion,
    );
    canjesLista.insert(
        0, canje(canjesLista.length + 1, puntos: elegido.costoPuntos));
    return ResultadoCanje(idCanje: 'c${canjesLista.length}', saldoNuevo: saldo);
  }

  @override
  Future<PagedResult<Canje>> canjes(PageRequest request) async {
    if (canjesError != null) throw canjesError!;
    final filas =
        canjesLista.skip(request.from).take(request.pageSize + 1).toList();
    return PagedResult.fromRows(filas, request);
  }
}

/// TestEnv con lo de la HU-26.
class CanjeEnv extends ValidacionEnv {
  late final canje = FakeCanjeRepository(puntos);

  GetIncentivosUseCase get getIncentivos =>
      GetIncentivosUseCase(colaborador: colaboradorActivo, canje: canje);
  CanjearIncentivoUseCase get canjearIncentivo => CanjearIncentivoUseCase(
        colaborador: colaboradorActivo,
        puntos: puntos,
        canje: canje,
      );
  GetMisCanjesUseCase get getMisCanjes =>
      GetMisCanjesUseCase(colaborador: colaboradorActivo, canje: canje);
  CanjearBloc canjearBloc() => CanjearBloc(canjear: canjearIncentivo);
}
