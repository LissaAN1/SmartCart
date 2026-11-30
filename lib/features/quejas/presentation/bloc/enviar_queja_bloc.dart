import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/quejas/domain/usecases/enviar_queja_usecase.dart';

abstract class EnviarQuejaEvent {}

class QuejaEnviada extends EnviarQuejaEvent {
  final String asunto;
  final String descripcion;

  QuejaEnviada({required this.asunto, required this.descripcion});
}

enum EnviarQuejaStatus { initial, loading, success, failure }

class EnviarQuejaState {
  final EnviarQuejaStatus status;
  final int exitos;
  final String? mensaje;

  const EnviarQuejaState({
    this.status = EnviarQuejaStatus.initial,
    this.exitos = 0,
    this.mensaje,
  });
}

class EnviarQuejaBloc extends Bloc<EnviarQuejaEvent, EnviarQuejaState> {
  final EnviarQuejaUseCase _enviar;

  EnviarQuejaBloc({required EnviarQuejaUseCase enviar})
      : _enviar = enviar,
        super(const EnviarQuejaState()) {
    on<QuejaEnviada>(_onEnviada);
  }

  Future<void> _onEnviada(
    QuejaEnviada event,
    Emitter<EnviarQuejaState> emit,
  ) async {
    if (state.status == EnviarQuejaStatus.loading) return;
    emit(EnviarQuejaState(
      status: EnviarQuejaStatus.loading,
      exitos: state.exitos,
    ));
    try {
      await _enviar(asunto: event.asunto, descripcion: event.descripcion);
      emit(EnviarQuejaState(
        status: EnviarQuejaStatus.success,
        exitos: state.exitos + 1,
        mensaje: 'Recibimos tu queja. Te avisaremos cuando la respondamos.',
      ));
    } on AuthFailure catch (e) {
      emit(EnviarQuejaState(
        status: EnviarQuejaStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(EnviarQuejaState(
        status: EnviarQuejaStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
