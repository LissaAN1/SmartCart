import 'package:smartcart/features/chat_entrega/data/source/supabase_chat_entrega_data_source.dart';
import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:smartcart/features/chat_entrega/domain/repository/chat_entrega_repository.dart';

class ChatEntregaRepositoryImpl implements ChatEntregaRepository {
  final SupabaseChatEntregaDataSource _dataSource;

  ChatEntregaRepositoryImpl({required SupabaseChatEntregaDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<MensajeEntrega>> mensajes(String idOrden) =>
      _dataSource.mensajes(idOrden);

  @override
  Future<void> enviar(String idOrden, String texto) =>
      _dataSource.enviar(idOrden, texto);
}
