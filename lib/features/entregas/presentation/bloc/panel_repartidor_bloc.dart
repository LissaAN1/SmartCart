import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/domain/usecases/entregas_usecases.dart';

abstract class PanelRepartidorEvent {}

/// Al abrir el Home, al volver de la ruta y al cambiar la disponibilidad.
class PanelSolicitado extends PanelRepartidorEvent {}

/// Escenarios 1 y 2: "Aceptar Pedido".
class SolicitudAceptada extends PanelRepartidorEvent {
  final SolicitudEntrega solicitud;

  SolicitudAceptada(this.solicitud);
}

class PanelRepartidorState {
  final PanelRepartidor? panel;
  final bool cargando;

  /// La solicitud que se está aceptando (su botón queda inactivo).
  final String? aceptando;

  /// Cambia cada vez que se acepta una: la pantalla abre la ruta.
  final int rutasAbiertas;

  /// Cambia cada vez que la lista de solicitudes debe recargarse (se aceptó
  /// una o ya no estaba disponible).
  final int recargas;
  final AvisoUi? aviso;

  const PanelRepartidorState({
    this.panel,
    this.cargando = false,
    this.aceptando,
    this.rutasAbiertas = 0,
    this.recargas = 0,
    this.aviso,
  });

  ResumenRepartidor get resumen =>
      panel?.resumen ?? const ResumenRepartidor();
  EntregaEnCurso? get enCurso => panel?.enCurso;

  PanelRepartidorState copyWith({
    PanelRepartidor? panel,
    bool? cargando,
    String? aceptando,
    bool limpiarAceptando = false,
    int? rutasAbiertas,
    int? recargas,
    AvisoUi? aviso,
  }) {
    return PanelRepartidorState(
      panel: panel ?? this.panel,
      cargando: cargando ?? this.cargando,
      aceptando: limpiarAceptando ? null : aceptando ?? this.aceptando,
      rutasAbiertas: rutasAbiertas ?? this.rutasAbiertas,
      recargas: recargas ?? this.recargas,
      aviso: aviso ?? this.aviso,
    );
  }
}

/// HU-22: el Home del repartidor (resumen de hoy, entrega en curso) y
/// aceptar una solicitud. Cada evento hace una sola llamada a un caso de
/// uso; la lista de solicitudes la lleva su propio `PaginatedBloc`.
class PanelRepartidorBloc
    extends Bloc<PanelRepartidorEvent, PanelRepartidorState> {
  final GetPanelRepartidorUseCase _panel;
  final AceptarEntregaUseCase _aceptar;
  int _avisos = 0;

  PanelRepartidorBloc({
    required GetPanelRepartidorUseCase panel,
    required AceptarEntregaUseCase aceptar,
  })  : _panel = panel,
        _aceptar = aceptar,
        super(const PanelRepartidorState()) {
    on<PanelSolicitado>(_onSolicitado);
    on<SolicitudAceptada>(_onAceptada);
  }

  Future<void> _onSolicitado(
    PanelSolicitado event,
    Emitter<PanelRepartidorState> emit,
  ) async {
    emit(state.copyWith(cargando: true));
    try {
      final panel = await _panel();
      emit(state.copyWith(panel: panel, cargando: false));
    } on AuthFailure catch (e) {
      emit(state.copyWith(
          cargando: false, aviso: _aviso(e.message, esError: true)));
    } catch (_) {
      emit(state.copyWith(
          cargando: false, aviso: _aviso(_inesperado, esError: true)));
    }
  }

  Future<void> _onAceptada(
    SolicitudAceptada event,
    Emitter<PanelRepartidorState> emit,
  ) async {
    // Un segundo toque mientras se envía no acepta dos veces.
    if (state.aceptando != null) return;
    emit(state.copyWith(aceptando: event.solicitud.idOrden));
    try {
      final entrega = await _aceptar(event.solicitud);
      emit(state.copyWith(
        panel: PanelRepartidor(resumen: state.resumen, enCurso: entrega),
        limpiarAceptando: true,
        rutasAbiertas: state.rutasAbiertas + 1,
        recargas: state.recargas + 1,
        aviso: _aviso('¡Pedido aceptado! Ve a recogerlo a ${entrega.comercio}.'),
      ));
    } on AuthFailure catch (e) {
      // Escenario 2: otro repartidor la tomó; la lista se actualiza.
      emit(state.copyWith(
        limpiarAceptando: true,
        recargas: state.recargas + 1,
        aviso: _aviso(e.message, esError: true),
      ));
    } catch (_) {
      emit(state.copyWith(
          limpiarAceptando: true, aviso: _aviso(_inesperado, esError: true)));
    }
  }

  AvisoUi _aviso(String texto, {bool esError = false}) =>
      AvisoUi(id: ++_avisos, texto: texto, esError: esError);

  static const _inesperado = 'Ocurrió un error inesperado. Inténtalo de nuevo.';
}
