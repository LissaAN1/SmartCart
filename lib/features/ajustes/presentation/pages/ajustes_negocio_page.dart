import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/domain/entities/datos_negocio.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_negocio_bloc.dart';
import 'package:smartcart/features/comercio/domain/entities/comercio.dart';
import 'package:smartcart/features/comercio/domain/validators/comercio_validators.dart';

class AjustesNegocioPage extends StatefulWidget {
  final Comercio comercio;

  const AjustesNegocioPage({super.key, required this.comercio});

  @override
  State<AjustesNegocioPage> createState() => _AjustesNegocioPageState();
}

class _AjustesNegocioPageState extends State<AjustesNegocioPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _direccion;
  late final TextEditingController _apertura;
  late final TextEditingController _cierre;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.comercio.nombre);
    _direccion = TextEditingController(text: widget.comercio.direccion);
    _apertura = TextEditingController(text: widget.comercio.horaApertura);
    _cierre = TextEditingController(text: widget.comercio.horaCierre);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _direccion.dispose();
    _apertura.dispose();
    _cierre.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AjustesNegocioBloc>().add(
          NegocioGuardado(
            DatosNegocio(
              nombre: _nombre.text,
              direccion: _direccion.text,
              horaApertura: _apertura.text,
              horaCierre: _cierre.text,
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AjustesNegocioBloc, AjustesNegocioState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == AjustesNegocioStatus.success ||
              actual.status == AjustesNegocioStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        if (state.status == AjustesNegocioStatus.success) {
          Navigator.of(context).pop(true);
        }
      },
      child: PantallaRol(
        tema: TemaRol.comercio,
        barraSuperior: const BarraTituloRol(
          titulo: 'Ajustes del negocio',
          mostrarAtras: true,
        ),
        cuerpo: BlocBuilder<AjustesNegocioBloc, AjustesNegocioState>(
          builder: (context, estado) {
            final cargando = estado.status == AjustesNegocioStatus.loading;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        key: const Key('negocio-nombre'),
                        controller: _nombre,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del establecimiento',
                          border: OutlineInputBorder(),
                        ),
                        validator: ComercioValidators.nombre,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('negocio-direccion'),
                        controller: _direccion,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Dirección',
                          border: OutlineInputBorder(),
                        ),
                        validator: ComercioValidators.direccion,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFormField(
                              key: const Key('negocio-apertura'),
                              controller: _apertura,
                              keyboardType: TextInputType.datetime,
                              decoration: const InputDecoration(
                                labelText: 'Apertura',
                                hintText: 'HH:mm',
                                border: OutlineInputBorder(),
                              ),
                              validator: ComercioValidators.hora,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              key: const Key('negocio-cierre'),
                              controller: _cierre,
                              keyboardType: TextInputType.datetime,
                              decoration: const InputDecoration(
                                labelText: 'Cierre',
                                hintText: 'HH:mm',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) => ComercioValidators.cierre(
                                  value, _apertura.text),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      BotonPrimario(
                        texto: 'Guardar cambios',
                        cargando: cargando,
                        onTap: cargando ? null : _guardar,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
