import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/domain/usecases/ordenes_comercio_usecases.dart';

abstract class OrdenComercioEvent {}

/// El comercio pidió pasar la orden a otro estado (avanzar o rechazar).
class EstadoOrdenSolicitado extends OrdenComercioEvent {
  final EstadoOrden estado;

  EstadoOrdenSolicitado(this.estado);
}

class OrdenComercioState {
  final OrdenComercio orden;

  /// Se está guardando un cambio: no se acepta otro.
  final bool guardando;

  final AvisoUi? aviso;

  const OrdenComercioState({
    required this.orden,
    this.guardando = false,
    this.aviso,
  });
}

/// HU-21: el detalle de una orden del comercio y sus cambios de estado.
class OrdenComercioBloc extends Bloc<OrdenComercioEvent, OrdenComercioState> {
  final CambiarEstadoOrdenUseCase _cambiar;

  int _avisos = 0;

  OrdenComercioBloc({
    required OrdenComercio orden,
    required CambiarEstadoOrdenUseCase cambiar,
  })  : _cambiar = cambiar,
        super(OrdenComercioState(orden: orden)) {
    on<EstadoOrdenSolicitado>(_onSolicitado);
  }

  AvisoUi _aviso(String texto, {bool esError = false}) =>
      AvisoUi(id: ++_avisos, texto: texto, esError: esError);

  Future<void> _onSolicitado(
    EstadoOrdenSolicitado event,
    Emitter<OrdenComercioState> emit,
  ) async {
    // Un segundo toque mientras se guarda no avanza dos veces.
    if (state.guardando) return;
    final orden = state.orden;
    emit(OrdenComercioState(orden: orden, guardando: true));
    try {
      final nueva = await _cambiar(orden, event.estado);
      emit(OrdenComercioState(
        orden: nueva,
        aviso: _aviso(
            'Orden #${nueva.numero}: ${nueva.estado.label}. Avisamos al cliente.'),
      ));
    } catch (e) {
      emit(OrdenComercioState(
        orden: orden,
        aviso: _aviso(
          e is AuthFailure
              ? e.message
              : 'Ocurrió un error inesperado. Inténtalo de nuevo.',
          esError: true,
        ),
      ));
    }
  }
}
