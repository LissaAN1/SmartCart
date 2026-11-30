import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/chat_entrega/domain/chat_validators.dart';
import 'package:smartcart/features/chat_entrega/domain/entities/mensaje_entrega.dart';
import 'package:smartcart/features/chat_entrega/presentation/bloc/chat_entrega_bloc.dart';
import 'package:smartcart/features/seguimiento/presentation/widgets/orden_widgets.dart';

class ChatEntregaArgs {
  final String idOrden;
  final RolTema tema;
  final String titulo;

  const ChatEntregaArgs({
    required this.idOrden,
    required this.tema,
    required this.titulo,
  });
}

class ChatEntregaPage extends StatefulWidget {
  final RolTema tema;
  final String titulo;

  const ChatEntregaPage({super.key, required this.tema, required this.titulo});

  @override
  State<ChatEntregaPage> createState() => _ChatEntregaPageState();
}

class _ChatEntregaPageState extends State<ChatEntregaPage> {
  final _texto = TextEditingController();

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _enviar() {
    if (ChatValidators.mensaje(_texto.text) != null) return;
    context.read<ChatEntregaBloc>().add(MensajeEnviado(_texto.text));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.de(widget.tema);
    return BlocListener<ChatEntregaBloc, ChatEntregaState>(
      listenWhen: (anterior, actual) =>
          anterior.enviados != actual.enviados ||
          (actual.mensajeError != null &&
              actual.status == ChatEntregaStatus.ready &&
              anterior.mensajeError != actual.mensajeError),
      listener: (context, state) {
        if (state.mensajeError != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.mensajeError!)));
        } else {
          _texto.clear();
        }
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: widget.titulo,
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Actualizar',
              icon: Icon(Icons.refresh, color: t.texto),
              onPressed: () =>
                  context.read<ChatEntregaBloc>().add(ChatConsultado()),
            ),
          ],
        ),
        cuerpo: Column(
          children: [
            Expanded(
              child: BlocBuilder<ChatEntregaBloc, ChatEntregaState>(
                builder: (context, estado) => _Mensajes(estado: estado),
              ),
            ),
            _Entrada(controller: _texto, onEnviar: _enviar),
          ],
        ),
      ),
    );
  }
}

class _Mensajes extends StatelessWidget {
  final ChatEntregaState estado;

  const _Mensajes({required this.estado});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    if (estado.status == ChatEntregaStatus.failure && estado.mensajes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(estado.mensajeError ?? 'No pudimos cargar el chat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.textoGris)),
              TextButton(
                onPressed: () =>
                    context.read<ChatEntregaBloc>().add(ChatConsultado()),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    if (estado.status != ChatEntregaStatus.ready) {
      return const Center(child: CircularProgressIndicator());
    }
    if (estado.mensajes.isEmpty) {
      return Center(
        child: Text('Aún no hay mensajes. Escribe el primero.',
            style: TextStyle(color: t.textoGris)),
      );
    }
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: estado.mensajes.length,
      itemBuilder: (context, i) {
        final mensaje = estado.mensajes[estado.mensajes.length - 1 - i];
        return _Burbuja(mensaje: mensaje);
      },
    );
  }
}

class _Burbuja extends StatelessWidget {
  final MensajeEntrega mensaje;

  const _Burbuja({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final mio = mensaje.mio;
    return Align(
      alignment: mio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: mio ? t.primario : t.suave,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(mensaje.texto,
                style: TextStyle(
                    fontSize: 14.5, color: mio ? t.superficie : t.texto)),
            const SizedBox(height: 4),
            Text(horaCorta(mensaje.creadoEn),
                style: TextStyle(
                    fontSize: 11,
                    color: mio
                        ? t.superficie.withValues(alpha: 0.8)
                        : t.textoGris)),
          ],
        ),
      ),
    );
  }
}

class _Entrada extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onEnviar;

  const _Entrada({required this.controller, required this.onEnviar});

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('chat-texto'),
                controller: controller,
                minLines: 1,
                maxLines: 3,
                maxLength: ChatValidators.maximo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Escribe un mensaje',
                  counterText: '',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            BlocBuilder<ChatEntregaBloc, ChatEntregaState>(
              builder: (context, estado) => IconButton(
                key: const Key('chat-enviar'),
                tooltip: 'Enviar',
                icon: Icon(Icons.send, color: t.primario),
                onPressed: estado.enviando ? null : onEnviar,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
