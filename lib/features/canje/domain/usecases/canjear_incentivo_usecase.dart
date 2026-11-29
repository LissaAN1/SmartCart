import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/canje/domain/canje_reglas.dart';
import 'package:smartcart/features/canje/domain/entities/canje.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/domain/repository/canje_repository.dart';
import 'package:smartcart/features/puntos/domain/repository/puntos_repository.dart';
import 'package:smartcart/features/reportes/domain/usecases/get_colaborador_activo_usecase.dart';

/// Canjea un incentivo con los puntos del colaborador. Si el saldo no alcanza,
/// avisa cuántos puntos faltan sin llegar a la base; la base lo vuelve a
/// comprobar al descontar.
class CanjearIncentivoUseCase {
  final GetColaboradorActivoUseCase _colaborador;
  final PuntosRepository _puntos;
  final CanjeRepository _canje;

  CanjearIncentivoUseCase({
    required GetColaboradorActivoUseCase colaborador,
    required PuntosRepository puntos,
    required CanjeRepository canje,
  })  : _colaborador = colaborador,
        _puntos = puntos,
        _canje = canje;

  Future<ResultadoCanje> call(Incentivo incentivo) async {
    await _colaborador();
    final resumen = await _puntos.resumen();
    final faltan = CanjeReglas.puntosQueFaltan(
      saldo: resumen.saldo,
      costo: incentivo.costoPuntos,
    );
    if (faltan > 0) {
      throw AuthFailure(CanjeReglas.mensajeFaltan(faltan));
    }
    return _canje.canjear(incentivo.id);
  }
}
