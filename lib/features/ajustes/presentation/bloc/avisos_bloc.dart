import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/ajustes/domain/usecases/avisos_usecases.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';

abstract class AvisosEvent {}

class AvisosConsultados extends AvisosEvent {}

class AvisosCambiados extends AvisosEvent {
  final bool activos;

  AvisosCambiados(this.activos);
}

enum AvisosStatus { initial, loading, ready, failure }

class AvisosState {
  final AvisosStatus status;
  final bool activos;
  final String? mensaje;

  const AvisosState({
    this.status = AvisosStatus.initial,
    this.activos = true,
    this.mensaje,
  });
}

class AvisosBloc extends Bloc<AvisosEvent, AvisosState> {
  final GetAvisosActivosUseCase _consultar;
  final GuardarAvisosUseCase _guardar;

  AvisosBloc({
    required GetAvisosActivosUseCase consultar,
    required GuardarAvisosUseCase guardar,
  })  : _consultar = consultar,
        _guardar = guardar,
        super(const AvisosState()) {
    on<AvisosConsultados>(_onConsultados);
    on<AvisosCambiados>(_onCambiados);
  }

  Future<void> _onConsultados(
    AvisosConsultados event,
    Emitter<AvisosState> emit,
  ) async {
    emit(const AvisosState(status: AvisosStatus.loading));
    try {
      final activos = await _consultar();
      emit(AvisosState(status: AvisosStatus.ready, activos: activos));
    } on AuthFailure catch (e) {
      emit(AvisosState(status: AvisosStatus.failure, mensaje: e.message));
    } catch (_) {
      emit(const AvisosState(
        status: AvisosStatus.failure,
        mensaje: 'No pudimos cargar tus avisos. Inténtalo de nuevo.',
      ));
    }
  }

  Future<void> _onCambiados(
    AvisosCambiados event,
    Emitter<AvisosState> emit,
  ) async {
    final anterior = state.activos;
    emit(AvisosState(status: AvisosStatus.ready, activos: event.activos));
    try {
      await _guardar(event.activos);
    } on AuthFailure catch (e) {
      emit(AvisosState(
        status: AvisosStatus.ready,
        activos: anterior,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(AvisosState(
        status: AvisosStatus.ready,
        activos: anterior,
        mensaje: 'No pudimos guardar el cambio. Inténtalo de nuevo.',
      ));
    }
  }
}
