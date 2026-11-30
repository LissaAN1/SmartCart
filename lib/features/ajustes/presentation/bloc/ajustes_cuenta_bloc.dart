import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/ajustes/domain/usecases/actualizar_perfil_usecase.dart';
import 'package:smartcart/features/ajustes/domain/usecases/cambiar_contrasena_usecase.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';

abstract class AjustesCuentaEvent {}

class PerfilGuardado extends AjustesCuentaEvent {
  final String nombre;
  final String telefono;

  PerfilGuardado({required this.nombre, required this.telefono});
}

class ContrasenaCambiada extends AjustesCuentaEvent {
  final String nueva;
  final String repetida;

  ContrasenaCambiada({required this.nueva, required this.repetida});
}

enum AjustesCuentaStatus { initial, loading, success, failure }

class AjustesCuentaState {
  final AjustesCuentaStatus status;
  final int exitos;
  final String? mensaje;

  const AjustesCuentaState({
    this.status = AjustesCuentaStatus.initial,
    this.exitos = 0,
    this.mensaje,
  });
}

class AjustesCuentaBloc extends Bloc<AjustesCuentaEvent, AjustesCuentaState> {
  final ActualizarPerfilUseCase _actualizarPerfil;
  final CambiarContrasenaUseCase _cambiarContrasena;

  AjustesCuentaBloc({
    required ActualizarPerfilUseCase actualizarPerfil,
    required CambiarContrasenaUseCase cambiarContrasena,
  })  : _actualizarPerfil = actualizarPerfil,
        _cambiarContrasena = cambiarContrasena,
        super(const AjustesCuentaState()) {
    on<PerfilGuardado>((event, emit) => _ejecutar(
          emit,
          () =>
              _actualizarPerfil(nombre: event.nombre, telefono: event.telefono),
          'Guardamos tus datos.',
        ));
    on<ContrasenaCambiada>((event, emit) => _ejecutar(
          emit,
          () =>
              _cambiarContrasena(nueva: event.nueva, repetida: event.repetida),
          'Cambiaste tu contraseña.',
        ));
  }

  Future<void> _ejecutar(
    Emitter<AjustesCuentaState> emit,
    Future<void> Function() accion,
    String exito,
  ) async {
    if (state.status == AjustesCuentaStatus.loading) return;
    emit(AjustesCuentaState(
      status: AjustesCuentaStatus.loading,
      exitos: state.exitos,
    ));
    try {
      await accion();
      emit(AjustesCuentaState(
        status: AjustesCuentaStatus.success,
        exitos: state.exitos + 1,
        mensaje: exito,
      ));
    } on AuthFailure catch (e) {
      emit(AjustesCuentaState(
        status: AjustesCuentaStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(AjustesCuentaState(
        status: AjustesCuentaStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
