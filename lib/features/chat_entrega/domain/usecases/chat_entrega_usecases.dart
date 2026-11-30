import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/chat_entrega/domain/chat_validators.dart';
import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:smartcart/features/chat_entrega/domain/repository/chat_entrega_repository.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

class GetMensajesEntregaUseCase {
  final GetSesionActivaUseCase _sesion;
  final ChatEntregaRepository _chat;

  GetMensajesEntregaUseCase({
    required GetSesionActivaUseCase sesion,
    required ChatEntregaRepository chat,
  })  : _sesion = sesion,
        _chat = chat;

  Future<List<MensajeEntrega>> call(String idOrden) async {
    _sesion();
    return _chat.mensajes(idOrden);
  }
}

class EnviarMensajeEntregaUseCase {
  final GetSesionActivaUseCase _sesion;
  final ChatEntregaRepository _chat;

  EnviarMensajeEntregaUseCase({
    required GetSesionActivaUseCase sesion,
    required ChatEntregaRepository chat,
  })  : _sesion = sesion,
        _chat = chat;

  Future<void> call(String idOrden, String texto) async {
    final error = ChatValidators.mensaje(texto);
    if (error != null) throw AuthFailure(error);
    _sesion();
    await _chat.enviar(idOrden, texto.trim());
  }
}
