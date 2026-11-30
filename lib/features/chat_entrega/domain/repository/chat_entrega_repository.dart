import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';

abstract class ChatEntregaRepository {
  Future<List<MensajeEntrega>> mensajes(String idOrden);

  Future<void> enviar(String idOrden, String texto);
}
