import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/aprobaciones/domain/validators/aprobacion_validators.dart';

/// Pide el motivo para rechazar o sancionar un reporte (HU-27). [titulo] y
/// [confirmar] cambian según la acción. Devuelve el motivo escrito, o `null`
/// si el administrador cancela. No deja confirmar con el motivo inválido:
/// muestra el error en el mismo diálogo.
Future<String?> pedirMotivoModeracion(
  BuildContext context, {
  required String titulo,
  required String confirmar,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _MotivoModeracionDialog(titulo: titulo, confirmar: confirmar),
  );
}

class _MotivoModeracionDialog extends StatefulWidget {
  final String titulo;
  final String confirmar;

  const _MotivoModeracionDialog({required this.titulo, required this.confirmar});

  @override
  State<_MotivoModeracionDialog> createState() =>
      _MotivoModeracionDialogState();
}

class _MotivoModeracionDialogState extends State<_MotivoModeracionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirmar() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titulo),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('motivo-moderacion'),
          controller: _controller,
          autofocus: true,
          minLines: 3,
          maxLines: 5,
          maxLength: AprobacionValidators.motivoMaximo,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Motivo',
            hintText: 'El colaborador lo verá en su aviso',
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
          validator: AprobacionValidators.motivoRechazo,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: _confirmar,
          child: Text(
            widget.confirmar,
            style: const TextStyle(color: ColoresEstado.rojo),
          ),
        ),
      ],
    );
  }
}
