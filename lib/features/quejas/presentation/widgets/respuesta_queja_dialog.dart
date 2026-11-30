import 'package:flutter/material.dart';
import 'package:smartcart/features/quejas/domain/queja_validators.dart';

Future<String?> pedirRespuestaQueja(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _RespuestaQuejaDialog(),
  );
}

class _RespuestaQuejaDialog extends StatefulWidget {
  const _RespuestaQuejaDialog();

  @override
  State<_RespuestaQuejaDialog> createState() => _RespuestaQuejaDialogState();
}

class _RespuestaQuejaDialogState extends State<_RespuestaQuejaDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Responder queja'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('respuesta-queja'),
          controller: _controller,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: QuejaValidators.textoMaximo,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Respuesta',
            hintText: 'El usuario la verá en su aviso',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          validator: QuejaValidators.respuesta,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _enviar, child: const Text('Responder')),
      ],
    );
  }
}
