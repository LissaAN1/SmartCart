import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/propinas/domain/usecases/propinas_usecases.dart';

abstract class PropinaEvent {}

class PropinaConsultada extends PropinaEvent {}

class PropinaEnviada extends PropinaEvent {
  final int? monto;

  PropinaEnviada(this.monto);
}

enum PropinaStatus { initial, loading, ready, failure }

class PropinaState {
  final PropinaStatus status;

  /// Lo que el cliente ya dejó en esta orden; 0 si todavía no deja propina.
  final int dejada;
  final bool enviando;
  final String? mensaje;

  const PropinaState({
    this.status = PropinaStatus.initial,
    this.dejada = 0,
    this.enviando = false,
    this.mensaje,
  });

  bool get yaDejo => dejada > 0;
}

class PropinaBloc extends Bloc<PropinaEvent, PropinaState> {
  final String idOrden;
  final GetPropinaUseCase _consultar;
  final DejarPropinaUseCase _dejar;

  PropinaBloc({
    required this.idOrden,
    required GetPropinaUseCase consultar,
    required DejarPropinaUseCase dejar,
  })  : _consultar = consultar,
        _dejar = dejar,
        super(const PropinaState()) {
    on<PropinaConsultada>(_onConsultada);
    on<PropinaEnviada>(_onEnviada);
  }

  Future<void> _onConsultada(
    PropinaConsultada event,
    Emitter<PropinaState> emit,
  ) async {
    emit(const PropinaState(status: PropinaStatus.loading));
    try {
      final dejada = await _consultar(idOrden);
      emit(PropinaState(status: PropinaStatus.ready, dejada: dejada));
    } on AuthFailure catch (e) {
      emit(PropinaState(status: PropinaStatus.failure, mensaje: e.message));
    } catch (_) {
      emit(const PropinaState(
        status: PropinaStatus.failure,
        mensaje: 'No pudimos cargar la propina. Inténtalo de nuevo.',
      ));
    }
  }

  Future<void> _onEnviada(
    PropinaEnviada event,
    Emitter<PropinaState> emit,
  ) async {
    if (state.enviando) return;
    emit(PropinaState(
      status: state.status,
      dejada: state.dejada,
      enviando: true,
    ));
    try {
      await _dejar(idOrden, event.monto);
      emit(PropinaState(
        status: PropinaStatus.ready,
        dejada: event.monto!,
        mensaje: 'Gracias, tu repartidor recibirá tu propina.',
      ));
    } on AuthFailure catch (e) {
      emit(PropinaState(
        status: state.status,
        dejada: state.dejada,
        mensaje: e.message,
      ));
    } catch (_) {
      emit(PropinaState(
        status: state.status,
        dejada: state.dejada,
        mensaje: 'No pudimos enviar la propina. Inténtalo de nuevo.',
      ));
    }
  }
}
