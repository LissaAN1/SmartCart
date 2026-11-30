import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:smartcart/features/chat_entrega/domain/repository/chat_entrega_repository.dart';
import 'package:smartcart/features/chat_entrega/domain/usecases/chat_entrega_usecases.dart';
import 'package:smartcart/features/chat_entrega/presentation/bloc/chat_entrega_bloc.dart';
import 'package:smartcart/features/propinas/domain/repository/propinas_repository.dart';
import 'package:smartcart/features/propinas/domain/usecases/propinas_usecases.dart';
import 'package:smartcart/features/propinas/presentation/bloc/propina_bloc.dart';
import 'package:smartcart/features/quejas/domain/usecases/get_sesion_activa_usecase.dart';

import 'fakes.dart';

MensajeEntrega mensajeDePrueba(
  int n, {
  bool mio = false,
  String? texto,
}) =>
    MensajeEntrega(
      id: n,
      mio: mio,
      autor: mio ? 'Yo' : 'Camila',
      texto: texto ?? 'Mensaje $n',
      creadoEn: DateTime(2026, 5, 20, 10, n),
    );

class FakeChatEntregaRepository implements ChatEntregaRepository {
  final lista = <MensajeEntrega>[];
  final enviados = <String>[];
  Object? error;

  @override
  Future<List<MensajeEntrega>> mensajes(String idOrden) async {
    if (error != null) throw error!;
    return List.of(lista);
  }

  @override
  Future<void> enviar(String idOrden, String texto) async {
    if (error != null) throw error!;
    enviados.add(texto);
    lista.add(mensajeDePrueba(lista.length + 1, mio: true, texto: texto));
  }
}

class FakePropinasRepository implements PropinasRepository {
  int dejada = 0;
  final montos = <int>[];
  Object? error;

  @override
  Future<int> propina(String idOrden) async {
    if (error != null) throw error!;
    return dejada;
  }

  @override
  Future<void> dejar(String idOrden, int monto) async {
    if (error != null) throw error!;
    montos.add(monto);
    dejada = monto;
  }
}

class ChatPropinasEnv extends TestEnv {
  final chat = FakeChatEntregaRepository();
  final propinas = FakePropinasRepository();

  GetSesionActivaUseCase get sesion => GetSesionActivaUseCase(auth: auth);

  GetMensajesEntregaUseCase get getMensajes =>
      GetMensajesEntregaUseCase(sesion: sesion, chat: chat);
  EnviarMensajeEntregaUseCase get enviarMensaje =>
      EnviarMensajeEntregaUseCase(sesion: sesion, chat: chat);
  GetPropinaUseCase get getPropina =>
      GetPropinaUseCase(sesion: sesion, propinas: propinas);
  DejarPropinaUseCase get dejarPropina =>
      DejarPropinaUseCase(sesion: sesion, propinas: propinas);

  ChatEntregaBloc chatBloc() => ChatEntregaBloc(
        idOrden: 'o1',
        mensajes: getMensajes,
        enviar: enviarMensaje,
      );
  PropinaBloc propinaBloc() => PropinaBloc(
        idOrden: 'o1',
        consultar: getPropina,
        dejar: dejarPropina,
      );
}
