import 'package:flutter/material.dart';
import 'package:smartcart/features/quejas/domain/queja_validators.dart';

typedef DatosQueja = ({String asunto, String descripcion});

Future<DatosQueja?> pedirQueja(BuildContext context) {
  return showDialog<DatosQueja>(
    context: context,
    builder: (_) => const _QuejaFormDialog(),
  );
}

class _QuejaFormDialog extends StatefulWidget {
  const _QuejaFormDialog();

  @override
  State<_QuejaFormDialog> createState() => _QuejaFormDialogState();
}

class _QuejaFormDialogState extends State<_QuejaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _asunto = TextEditingController();
  final _descripcion = TextEditingController();

  @override
  void dispose() {
    _asunto.dispose();
    _descripcion.dispose();
    super.dispose();
  }

  void _enviar() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, (
        asunto: _asunto.text.trim(),
        descripcion: _descripcion.text.trim(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva queja'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('queja-asunto'),
                controller: _asunto,
                maxLength: QuejaValidators.asuntoMaximo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Asunto',
                  border: OutlineInputBorder(),
                ),
                validator: QuejaValidators.asunto,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('queja-descripcion'),
                controller: _descripcion,
                minLines: 3,
                maxLines: 6,
                maxLength: QuejaValidators.textoMaximo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Cuéntanos qué pasó',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: QuejaValidators.descripcion,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _enviar, child: const Text('Enviar')),
      ],
    );
  }
}
