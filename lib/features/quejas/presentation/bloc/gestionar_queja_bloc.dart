import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/quejas/domain/entities/queja.dart';
import 'package:smartcart/features/quejas/domain/usecases/gestionar_queja_usecase.dart';

abstract class GestionarQuejaEvent {}

class QuejaEnRevision extends GestionarQuejaEvent {
  final Queja queja;

  QuejaEnRevision(this.queja);
}

class QuejaResuelta extends GestionarQuejaEvent {
  final Queja queja;
  final String respuesta;

  QuejaResuelta(this.queja, this.respuesta);
}

enum GestionarQuejaStatus { initial, loading, success, failure }

class GestionarQuejaState {
  final GestionarQuejaStatus status;
  final int exitos;
  final String? idEnProceso;
  final String? mensaje;

  const GestionarQuejaState({
    this.status = GestionarQuejaStatus.initial,
    this.exitos = 0,
    this.idEnProceso,
    this.mensaje,
  });
}

class GestionarQuejaBloc
    extends Bloc<GestionarQuejaEvent, GestionarQuejaState> {
  final GestionarQuejaUseCase _gestionar;

  GestionarQuejaBloc({required GestionarQuejaUseCase gestionar})
      : _gestionar = gestionar,
        super(const GestionarQuejaState()) {
    on<QuejaEnRevision>((event, emit) => _ejecutar(
          emit,
          event.queja,
          () => _gestionar.ponerEnRevision(event.queja),
          'La queja quedó en revisión.',
        ));
    on<QuejaResuelta>((event, emit) => _ejecutar(
          emit,
          event.queja,
          () => _gestionar.resolver(event.queja, respuesta: event.respuesta),
          'Respondiste la queja. El usuario recibió un aviso.',
        ));
  }

  Future<void> _ejecutar(
    Emitter<GestionarQuejaState> emit,
    Queja queja,
    Future<void> Function() accion,
    String exito,
  ) async {
    if (state.status == GestionarQuejaStatus.loading) return;
    emit(GestionarQuejaState(
      status: GestionarQuejaStatus.loading,
      exitos: state.exitos,
      idEnProceso: queja.id,
    ));
    try {
      await accion();
      emit(GestionarQuejaState(
        status: GestionarQuejaStatus.success,
        exitos: state.exitos + 1,
        mensaje: exito,
      ));
    } on AuthFailure catch (e) {
      emit(GestionarQuejaState(
        status: GestionarQuejaStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(GestionarQuejaState(
        status: GestionarQuejaStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
