import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/domain/usecases/actualizar_negocio_usecase.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';

abstract class AjustesNegocioEvent {}

class NegocioGuardado extends AjustesNegocioEvent {
  final DatosNegocio datos;

  NegocioGuardado(this.datos);
}

enum AjustesNegocioStatus { initial, loading, success, failure }

class AjustesNegocioState {
  final AjustesNegocioStatus status;
  final String? mensaje;

  const AjustesNegocioState({
    this.status = AjustesNegocioStatus.initial,
    this.mensaje,
  });
}

class AjustesNegocioBloc
    extends Bloc<AjustesNegocioEvent, AjustesNegocioState> {
  final ActualizarNegocioUseCase _actualizar;

  AjustesNegocioBloc({required ActualizarNegocioUseCase actualizar})
      : _actualizar = actualizar,
        super(const AjustesNegocioState()) {
    on<NegocioGuardado>(_onGuardado);
  }

  Future<void> _onGuardado(
    NegocioGuardado event,
    Emitter<AjustesNegocioState> emit,
  ) async {
    if (state.status == AjustesNegocioStatus.loading) return;
    emit(const AjustesNegocioState(status: AjustesNegocioStatus.loading));
    try {
      await _actualizar(event.datos);
      emit(const AjustesNegocioState(
        status: AjustesNegocioStatus.success,
        mensaje: 'Guardamos los datos de tu negocio.',
      ));
    } on AuthFailure catch (e) {
      emit(AjustesNegocioState(
        status: AjustesNegocioStatus.failure,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(const AjustesNegocioState(
        status: AjustesNegocioStatus.failure,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
