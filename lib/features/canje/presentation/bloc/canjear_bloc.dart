import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/domain/usecases/canjear_incentivo_usecase.dart';

abstract class CanjearEvent {}

/// El colaborador pidió canjear [incentivo].
class IncentivoCanjeado extends CanjearEvent {
  final Incentivo incentivo;

  IncentivoCanjeado(this.incentivo);

  @override
  String toString() => 'IncentivoCanjeado(${incentivo.nombre})';
}

enum CanjearStatus { initial, loading, success, failure }

/// Estado único del canje. [exitos] cuenta los canjes guardados: la pantalla
/// reacciona a que cambie para recargar sus puntos, sin perder el aviso si
/// dos canjes seguidos salen igual.
class CanjearState {
  final CanjearStatus status;
  final int exitos;

  /// Qué incentivo se está procesando (para mostrarle el indicador).
  final String? idEnProceso;
  final String? mensaje;

  const CanjearState({
    this.status = CanjearStatus.initial,
    this.exitos = 0,
    this.idEnProceso,
    this.mensaje,
  });

  @override
  String toString() =>
      'CanjearState(${status.name}, exitos: $exitos, mensaje: $mensaje)';
}

/// Convierte "canjear" en la llamada al caso de uso de la HU-26. Atiende un
/// canje a la vez: un segundo toque mientras se procesa el primero no lo
/// repite.
class CanjearBloc extends Bloc<CanjearEvent, CanjearState> {
  final CanjearIncentivoUseCase _canjear;

  CanjearBloc({required CanjearIncentivoUseCase canjear})
      : _canjear = canjear,
        super(const CanjearState()) {
    on<IncentivoCanjeado>(_onCanjeado);
  }

  Future<void> _onCanjeado(
    IncentivoCanjeado event,
    Emitter<CanjearState> emit,
  ) async {
    if (state.status == CanjearStatus.loading) return;
    emit(CanjearState(
      status: CanjearStatus.loading,
      exitos: state.exitos,
      idEnProceso: event.incentivo.id,
    ));
    try {
      final resultado = await _canjear(event.incentivo);
      emit(CanjearState(
        status: CanjearStatus.success,
        exitos: state.exitos + 1,
        mensaje: 'Canjeaste ${event.incentivo.nombre}. '
            'Te quedan ${resultado.saldoNuevo} puntos.',
      ));
    } on AuthFailure catch (e) {
      emit(CanjearState(
        status: CanjearStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(CanjearState(
        status: CanjearStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
