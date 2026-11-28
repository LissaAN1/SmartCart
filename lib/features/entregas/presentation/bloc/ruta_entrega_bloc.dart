import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/usecases/entregas_usecases.dart';

abstract class RutaEntregaEvent {}

/// Al abrir "Ruta en curso" y al reintentar.
class RutaIniciada extends RutaEntregaEvent {}

/// "Confirmar recogida": la orden pasa a "En camino".
class RecogidaConfirmada extends RutaEntregaEvent {}

/// Escenario 3: "Finalizar Entrega" con el código del cliente.
class EntregaConfirmada extends RutaEntregaEvent {
  final String codigo;

  EntregaConfirmada(this.codigo);
}

enum RutaStatus { initial, loading, failed, ready }

class RutaEntregaState {
  final RutaStatus status;

  /// `null` con [RutaStatus.ready]: no tiene una entrega en curso.
  final EntregaEnCurso? entrega;
  final bool enviando;

  /// La entrega terminó: se muestra "¡Entrega completada!".
  final EntregaFinalizada? finalizada;
  final String? errorMessage;
  final AvisoUi? aviso;

  const RutaEntregaState({
    this.status = RutaStatus.initial,
    this.entrega,
    this.enviando = false,
    this.finalizada,
    this.errorMessage,
    this.aviso,
  });

  RutaEntregaState copyWith({
    RutaStatus? status,
    EntregaEnCurso? entrega,
    bool limpiarEntrega = false,
    bool? enviando,
    EntregaFinalizada? finalizada,
    String? errorMessage,
    AvisoUi? aviso,
  }) {
    return RutaEntregaState(
      status: status ?? this.status,
      entrega: limpiarEntrega ? null : entrega ?? this.entrega,
      enviando: enviando ?? this.enviando,
      finalizada: finalizada ?? this.finalizada,
      errorMessage: errorMessage,
      aviso: aviso ?? this.aviso,
    );
  }
}

/// HU-22: "Ruta en curso", confirmar la recogida y "Confirmar Entrega".
/// Las dos pantallas comparten este Bloc. Cada evento hace una sola llamada
/// a un caso de uso.
class RutaEntregaBloc extends Bloc<RutaEntregaEvent, RutaEntregaState> {
  final GetEntregaEnCursoUseCase _enCurso;
  final ConfirmarRecogidaEntregaUseCase _recoger;
  final ConfirmarEntregaUseCase _entregar;
  int _avisos = 0;

  RutaEntregaBloc({
    required GetEntregaEnCursoUseCase enCurso,
    required ConfirmarRecogidaEntregaUseCase recoger,
    required ConfirmarEntregaUseCase entregar,
  })  : _enCurso = enCurso,
        _recoger = recoger,
        _entregar = entregar,
        super(const RutaEntregaState()) {
    on<RutaIniciada>(_onIniciada);
    on<RecogidaConfirmada>(_onRecogida);
    on<EntregaConfirmada>(_onEntrega);
  }

  Future<void> _onIniciada(
    RutaIniciada event,
    Emitter<RutaEntregaState> emit,
  ) async {
    emit(state.copyWith(status: RutaStatus.loading));
    try {
      final entrega = await _enCurso();
      emit(state.copyWith(
        status: RutaStatus.ready,
        entrega: entrega,
        limpiarEntrega: entrega == null,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(status: RutaStatus.failed, errorMessage: e.message));
    } catch (_) {
      emit(state.copyWith(status: RutaStatus.failed, errorMessage: _inesperado));
    }
  }

  Future<void> _onRecogida(
    RecogidaConfirmada event,
    Emitter<RutaEntregaState> emit,
  ) async {
    final entrega = state.entrega;
    if (entrega == null || state.enviando) return;
    emit(state.copyWith(enviando: true));
    try {
      final actualizada = await _recoger(entrega);
      emit(state.copyWith(
        entrega: actualizada,
        enviando: false,
        aviso: _aviso('Recogida confirmada. Avisamos al cliente que vas en '
            'camino.'),
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(
          enviando: false, aviso: _aviso(e.message, esError: true)));
    } catch (_) {
      emit(state.copyWith(
          enviando: false, aviso: _aviso(_inesperado, esError: true)));
    }
  }

  Future<void> _onEntrega(
    EntregaConfirmada event,
    Emitter<RutaEntregaState> emit,
  ) async {
    final entrega = state.entrega;
    if (entrega == null || state.enviando) return;
    emit(state.copyWith(enviando: true));
    try {
      final finalizada = await _entregar(entrega, event.codigo);
      emit(state.copyWith(
        enviando: false,
        finalizada: finalizada,
        limpiarEntrega: true,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(
          enviando: false, aviso: _aviso(e.message, esError: true)));
    } catch (_) {
      emit(state.copyWith(
          enviando: false, aviso: _aviso(_inesperado, esError: true)));
    }
  }

  AvisoUi _aviso(String texto, {bool esError = false}) =>
      AvisoUi(id: ++_avisos, texto: texto, esError: esError);

  static const _inesperado = 'Ocurrió un error inesperado. Inténtalo de nuevo.';
}
