import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/domain/incentivo_validators.dart';

Future<BorradorIncentivo?> pedirIncentivo(
  BuildContext context, {
  IncentivoAdmin? incentivo,
}) {
  return showDialog<BorradorIncentivo>(
    context: context,
    builder: (_) => _IncentivoFormDialog(incentivo: incentivo),
  );
}

class _IncentivoFormDialog extends StatefulWidget {
  final IncentivoAdmin? incentivo;

  const _IncentivoFormDialog({this.incentivo});

  @override
  State<_IncentivoFormDialog> createState() => _IncentivoFormDialogState();
}

class _IncentivoFormDialogState extends State<_IncentivoFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _descripcion;
  late final TextEditingController _costo;
  late bool _activo;

  @override
  void initState() {
    super.initState();
    final incentivo = widget.incentivo;
    _nombre = TextEditingController(text: incentivo?.nombre ?? '');
    _descripcion = TextEditingController(text: incentivo?.descripcion ?? '');
    _costo = TextEditingController(
      text: incentivo == null ? '' : '${incentivo.costoPuntos}',
    );
    _activo = incentivo?.activo ?? true;
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _costo.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      BorradorIncentivo(
        id: widget.incentivo?.id,
        nombre: _nombre.text.trim(),
        descripcion: _descripcion.text.trim(),
        costoPuntos: int.parse(_costo.text.trim()),
        activo: _activo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.incentivo == null ? 'Nuevo incentivo' : 'Editar incentivo',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const Key('incentivo-nombre'),
                controller: _nombre,
                maxLength: IncentivoValidators.nombreMaximo,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
                validator: IncentivoValidators.nombre,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('incentivo-descripcion'),
                controller: _descripcion,
                minLines: 2,
                maxLines: 4,
                maxLength: IncentivoValidators.descripcionMaxima,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: IncentivoValidators.descripcion,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const Key('incentivo-costo'),
                controller: _costo,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Costo en puntos',
                  border: OutlineInputBorder(),
                ),
                validator: IncentivoValidators.costo,
              ),
              SwitchListTile(
                key: const Key('incentivo-activo'),
                contentPadding: EdgeInsets.zero,
                title: const Text('Disponible para canjear'),
                value: _activo,
                onChanged: (value) => setState(() => _activo = value),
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
        TextButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
