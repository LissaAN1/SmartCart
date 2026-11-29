import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/domain/usecases/moderar_reporte_usecase.dart';

/// Algo que el administrador hace con un reporte de la bandeja (HU-27).
abstract class ModerarReporteEvent {
  final ReporteModeracion reporte;

  ModerarReporteEvent(this.reporte);
}

/// Valida el reporte de un colaborador.
class ReporteValidado extends ModerarReporteEvent {
  ReporteValidado(super.reporte);
}

/// Rechaza el reporte de un colaborador con su [motivo].
class ReporteRechazado extends ModerarReporteEvent {
  final String motivo;

  ReporteRechazado(super.reporte, this.motivo);
}

/// Rechaza el reporte y sanciona al colaborador, con su [motivo].
class ReporteSancionado extends ModerarReporteEvent {
  final String motivo;

  ReporteSancionado(super.reporte, this.motivo);
}

/// Marca como revisado el reporte de precio incorrecto de un cliente.
class ReporteMarcadoRevisado extends ModerarReporteEvent {
  ReporteMarcadoRevisado(super.reporte);
}

enum ModerarReporteStatus { initial, loading, success, failure }

/// Estado único de la moderación. [exitos] cuenta las decisiones guardadas: la
/// pantalla reacciona a que cambie para recargar la bandeja, sin perder el
/// aviso si dos decisiones seguidas salen igual.
class ModerarReporteState {
  final ModerarReporteStatus status;
  final int exitos;

  /// Qué reporte se está procesando (para mostrarle el indicador).
  final String? idEnProceso;
  final String? mensaje;

  const ModerarReporteState({
    this.status = ModerarReporteStatus.initial,
    this.exitos = 0,
    this.idEnProceso,
    this.mensaje,
  });

  @override
  String toString() =>
      'ModerarReporteState(${status.name}, exitos: $exitos, mensaje: $mensaje)';
}

/// Convierte las decisiones del administrador en llamadas al caso de uso de la
/// HU-27. Atiende una a la vez: un segundo toque mientras se procesa la
/// primera no la repite.
class ModerarReporteBloc
    extends Bloc<ModerarReporteEvent, ModerarReporteState> {
  final ModerarReporteUseCase _moderar;

  ModerarReporteBloc({required ModerarReporteUseCase moderar})
      : _moderar = moderar,
        super(const ModerarReporteState()) {
    on<ReporteValidado>(
      (e, emit) => _run(
        emit,
        e,
        'Validaste el reporte. El precio quedó publicado.',
        () => _moderar.validar(e.reporte),
      ),
    );
    on<ReporteRechazado>(
      (e, emit) => _run(
        emit,
        e,
        'Rechazaste el reporte y se restó la reputación del colaborador.',
        () => _moderar.rechazar(e.reporte, motivo: e.motivo),
      ),
    );
    on<ReporteSancionado>(
      (e, emit) => _run(
        emit,
        e,
        'Sancionaste al colaborador y rechazaste su reporte.',
        () => _moderar.sancionar(e.reporte, motivo: e.motivo),
      ),
    );
    on<ReporteMarcadoRevisado>(
      (e, emit) => _run(
        emit,
        e,
        'Marcaste el reporte como revisado.',
        () => _moderar.marcarRevisado(e.reporte),
      ),
    );
  }

  Future<void> _run(
    Emitter<ModerarReporteState> emit,
    ModerarReporteEvent evento,
    String mensajeExito,
    Future<void> Function() accion,
  ) async {
    if (state.status == ModerarReporteStatus.loading) return;
    emit(ModerarReporteState(
      status: ModerarReporteStatus.loading,
      exitos: state.exitos,
      idEnProceso: evento.reporte.id,
    ));
    try {
      await accion();
      emit(ModerarReporteState(
        status: ModerarReporteStatus.success,
        exitos: state.exitos + 1,
        mensaje: mensajeExito,
      ));
    } on AuthFailure catch (e) {
      emit(ModerarReporteState(
        status: ModerarReporteStatus.failure,
        exitos: state.exitos,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(ModerarReporteState(
        status: ModerarReporteStatus.failure,
        exitos: state.exitos,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
