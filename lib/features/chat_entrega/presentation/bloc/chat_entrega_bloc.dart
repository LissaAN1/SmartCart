import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:smartcart/features/chat_entrega/domain/usecases/chat_entrega_usecases.dart';

abstract class ChatEntregaEvent {}

class ChatConsultado extends ChatEntregaEvent {}

class MensajeEnviado extends ChatEntregaEvent {
  final String texto;

  MensajeEnviado(this.texto);
}

enum ChatEntregaStatus { initial, loading, ready, failure }

class ChatEntregaState {
  final ChatEntregaStatus status;
  final List<MensajeEntrega> mensajes;
  final bool enviando;
  final int enviados;
  final String? mensajeError;

  const ChatEntregaState({
    this.status = ChatEntregaStatus.initial,
    this.mensajes = const [],
    this.enviando = false,
    this.enviados = 0,
    this.mensajeError,
  });

  ChatEntregaState copyWith({
    ChatEntregaStatus? status,
    List<MensajeEntrega>? mensajes,
    bool? enviando,
    int? enviados,
    String? mensajeError,
  }) {
    return ChatEntregaState(
      status: status ?? this.status,
      mensajes: mensajes ?? this.mensajes,
      enviando: enviando ?? this.enviando,
      enviados: enviados ?? this.enviados,
      mensajeError: mensajeError,
    );
  }
}

class ChatEntregaBloc extends Bloc<ChatEntregaEvent, ChatEntregaState> {
  final String idOrden;
  final GetMensajesEntregaUseCase _mensajes;
  final EnviarMensajeEntregaUseCase _enviar;

  ChatEntregaBloc({
    required this.idOrden,
    required GetMensajesEntregaUseCase mensajes,
    required EnviarMensajeEntregaUseCase enviar,
  })  : _mensajes = mensajes,
        _enviar = enviar,
        super(const ChatEntregaState()) {
    on<ChatConsultado>(_onConsultado);
    on<MensajeEnviado>(_onEnviado);
  }

  Future<void> _onConsultado(
    ChatConsultado event,
    Emitter<ChatEntregaState> emit,
  ) async {
    if (state.status != ChatEntregaStatus.ready) {
      emit(state.copyWith(status: ChatEntregaStatus.loading));
    }
    try {
      final mensajes = await _mensajes(idOrden);
      emit(state.copyWith(
        status: ChatEntregaStatus.ready,
        mensajes: mensajes,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(
        status: ChatEntregaStatus.failure,
        mensajeError: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: ChatEntregaStatus.failure,
        mensajeError: 'No pudimos cargar el chat. Inténtalo de nuevo.',
      ));
    }
  }

  Future<void> _onEnviado(
    MensajeEnviado event,
    Emitter<ChatEntregaState> emit,
  ) async {
    if (state.enviando) return;
    emit(state.copyWith(enviando: true));
    try {
      await _enviar(idOrden, event.texto);
      final mensajes = await _mensajes(idOrden);
      emit(state.copyWith(
        enviando: false,
        enviados: state.enviados + 1,
        mensajes: mensajes,
      ));
    } on AuthFailure catch (e) {
      emit(state.copyWith(enviando: false, mensajeError: e.message));
    } catch (_) {
      emit(state.copyWith(
        enviando: false,
        mensajeError: 'No pudimos enviar el mensaje. Inténtalo de nuevo.',
      ));
    }
  }
}
