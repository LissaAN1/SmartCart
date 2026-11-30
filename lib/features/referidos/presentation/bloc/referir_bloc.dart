import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/usecases/referidos_usecases.dart';

abstract class ReferirEvent {}

class CodigoConsultado extends ReferirEvent {}

class CodigoUsado extends ReferirEvent {
  final String codigo;

  CodigoUsado(this.codigo);
}

enum ReferirStatus { initial, loading, ready, failure }

class ReferirState {
  final ReferirStatus status;
  final String? codigo;
  final bool enviando;
  final int usos;
  final String? mensaje;

  const ReferirState({
    this.status = ReferirStatus.initial,
    this.codigo,
    this.enviando = false,
    this.usos = 0,
    this.mensaje,
  });

  ReferirState copyWith({
    ReferirStatus? status,
    String? codigo,
    bool? enviando,
    int? usos,
    String? mensaje,
  }) {
    return ReferirState(
      status: status ?? this.status,
      codigo: codigo ?? this.codigo,
      enviando: enviando ?? this.enviando,
      usos: usos ?? this.usos,
      mensaje: mensaje,
    );
  }
}

class ReferirBloc extends Bloc<ReferirEvent, ReferirState> {
  final GetMiCodigoReferidoUseCase _miCodigo;
  final UsarCodigoReferidoUseCase _usarCodigo;

  ReferirBloc({
    required GetMiCodigoReferidoUseCase miCodigo,
    required UsarCodigoReferidoUseCase usarCodigo,
  })  : _miCodigo = miCodigo,
        _usarCodigo = usarCodigo,
        super(const ReferirState()) {
    on<CodigoConsultado>(_onConsultado);
    on<CodigoUsado>(_onUsado);
  }

  Future<void> _onConsultado(
    CodigoConsultado event,
    Emitter<ReferirState> emit,
  ) async {
    emit(const ReferirState(status: ReferirStatus.loading));
    try {
      final codigo = await _miCodigo();
      emit(ReferirState(status: ReferirStatus.ready, codigo: codigo));
    } on AuthFailure catch (e) {
      emit(ReferirState(status: ReferirStatus.failure, mensaje: e.message));
    } catch (_) {
      emit(const ReferirState(
        status: ReferirStatus.failure,
        mensaje: 'No pudimos cargar tu código. Inténtalo de nuevo.',
      ));
    }
  }

  Future<void> _onUsado(CodigoUsado event, Emitter<ReferirState> emit) async {
    if (state.enviando) return;
    emit(state.copyWith(enviando: true));
    try {
      await _usarCodigo(event.codigo);
      emit(state.copyWith(
        enviando: false,
        usos: state.usos + 1,
        mensaje:
            'Listo, ganaste ${RecompensaReferido.amigo} puntos por usar el código de tu amigo.',
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(enviando: false, mensaje: e.message));
    } catch (_) {
      emit(state.copyWith(
        enviando: false,
        mensaje: 'Ocurrió un error inesperado. Inténtalo de nuevo.',
      ));
    }
  }
}
