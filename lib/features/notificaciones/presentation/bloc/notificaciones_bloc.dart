import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/notificaciones/domain/entities/notificacion.dart';
import 'package:smartcart/features/notificaciones/domain/usecases/get_notificaciones_no_leidas_usecase.dart';
import 'package:smartcart/features/notificaciones/domain/usecases/marcar_notificaciones_leidas_usecase.dart';

abstract class NotificacionesEvent {}

/// Al entrar al Home: busca las notificaciones sin leer.
class NotificacionesStarted extends NotificacionesEvent {}

/// La persona cerró el aviso: se marcan como leídas.
class NotificacionesVistas extends NotificacionesEvent {}

/// La persona tocó la campana del Home: volvemos a buscar los avisos sin leer
/// (por ejemplo, el cambio de estado de una orden, HU-21 y HU-23) sin tener
/// que salir y volver a entrar a la app.
class NotificacionesRevisadas extends NotificacionesEvent {}

/// Notificaciones sin leer que todavía no se le han mostrado a la persona.
class NotificacionesState {
  final List<Notificacion> porMostrar;

  /// Cuántas veces la campana no encontró avisos nuevos (o no pudo leerlos).
  /// Cambia en cada revisión para que la pantalla muestre
  /// [resultadoRevision] aunque el mensaje se repita.
  final int revisiones;
  final String? resultadoRevision;

  const NotificacionesState({
    this.porMostrar = const [],
    this.revisiones = 0,
    this.resultadoRevision,
  });

  static const sinAvisos = 'No tienes avisos nuevos.';
  static const errorRevision =
      'No pudimos revisar tus avisos. Inténtalo de nuevo.';
}

/// Muestra una vez las notificaciones sin leer (por ejemplo, la decisión
/// del administrador, HU-24) y las marca como leídas al verlas.
///
/// Una notificación es un dato de apoyo: si no se puede leer o marcar, se
/// registra en el log y la persona sigue usando la app con normalidad.
class NotificacionesBloc
    extends Bloc<NotificacionesEvent, NotificacionesState> {
  final GetNotificacionesNoLeidasUseCase _noLeidas;
  final MarcarNotificacionesLeidasUseCase _marcarLeidas;

  NotificacionesBloc({
    required GetNotificacionesNoLeidasUseCase noLeidas,
    required MarcarNotificacionesLeidasUseCase marcarLeidas,
  })  : _noLeidas = noLeidas,
        _marcarLeidas = marcarLeidas,
        super(const NotificacionesState()) {
    on<NotificacionesStarted>(_onStarted);
    on<NotificacionesVistas>(_onVistas);
    on<NotificacionesRevisadas>(_onRevisadas);
  }

  Future<void> _onRevisadas(
    NotificacionesRevisadas event,
    Emitter<NotificacionesState> emit,
  ) async {
    // Si el diálogo ya está abierto no lo duplicamos.
    if (state.porMostrar.isNotEmpty) return;
    String resultado;
    try {
      final pendientes = await _noLeidas();
      if (pendientes.isNotEmpty) {
        emit(NotificacionesState(
            porMostrar: pendientes, revisiones: state.revisiones));
        return;
      }
      resultado = NotificacionesState.sinAvisos;
    } catch (e) {
      developer.log('No se pudieron leer: $e',
          name: 'smartcart.notificaciones');
      resultado = NotificacionesState.errorRevision;
    }
    emit(NotificacionesState(
      revisiones: state.revisiones + 1,
      resultadoRevision: resultado,
    ));
  }

  Future<void> _onStarted(
    NotificacionesStarted event,
    Emitter<NotificacionesState> emit,
  ) async {
    try {
      final pendientes = await _noLeidas();
      if (pendientes.isNotEmpty) {
        emit(NotificacionesState(
            porMostrar: pendientes, revisiones: state.revisiones));
      }
    } catch (e) {
      developer.log('No se pudieron leer: $e',
          name: 'smartcart.notificaciones');
    }
  }

  Future<void> _onVistas(
    NotificacionesVistas event,
    Emitter<NotificacionesState> emit,
  ) async {
    final vistas = state.porMostrar;
    if (vistas.isEmpty) return;
    emit(NotificacionesState(revisiones: state.revisiones));
    try {
      await _marcarLeidas(vistas);
    } catch (e) {
      developer.log('No se pudieron marcar: $e',
          name: 'smartcart.notificaciones');
    }
  }
}
