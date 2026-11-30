import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/ajustes_cuenta_bloc.dart';
import 'package:smartcart/features/ajustes/presentation/bloc/avisos_bloc.dart';
import 'package:smartcart/features/auth/domain/entities/profile.dart';
import 'package:smartcart/features/auth/domain/validators/auth_validators.dart';

class AjustesCuentaArgs {
  final Profile profile;
  final RolTema tema;

  const AjustesCuentaArgs({required this.profile, required this.tema});
}

class AjustesCuentaPage extends StatefulWidget {
  final Profile profile;
  final RolTema tema;

  const AjustesCuentaPage({
    super.key,
    required this.profile,
    required this.tema,
  });

  @override
  State<AjustesCuentaPage> createState() => _AjustesCuentaPageState();
}

class _AjustesCuentaPageState extends State<AjustesCuentaPage> {
  final _datosKey = GlobalKey<FormState>();
  final _contrasenaKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _telefono;
  final _nueva = TextEditingController();
  final _repetida = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.profile.fullName);
    _telefono = TextEditingController(text: widget.profile.phone ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    _nueva.dispose();
    _repetida.dispose();
    super.dispose();
  }

  void _guardarDatos() {
    if (!(_datosKey.currentState?.validate() ?? false)) return;
    context.read<AjustesCuentaBloc>().add(
          PerfilGuardado(nombre: _nombre.text, telefono: _telefono.text),
        );
  }

  void _cambiarContrasena() {
    if (!(_contrasenaKey.currentState?.validate() ?? false)) return;
    context.read<AjustesCuentaBloc>().add(
          ContrasenaCambiada(nueva: _nueva.text, repetida: _repetida.text),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.de(widget.tema);
    return MultiBlocListener(
      listeners: [
        BlocListener<AjustesCuentaBloc, AjustesCuentaState>(
          listenWhen: (anterior, actual) =>
              anterior.status != actual.status &&
              (actual.status == AjustesCuentaStatus.success ||
                  actual.status == AjustesCuentaStatus.failure),
          listener: (context, state) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
            if (state.status == AjustesCuentaStatus.success) {
              _nueva.clear();
              _repetida.clear();
            }
          },
        ),
        if (widget.tema == RolTema.cliente)
          BlocListener<AvisosBloc, AvisosState>(
            listenWhen: (anterior, actual) =>
                actual.mensaje != null && anterior.mensaje != actual.mensaje,
            listener: (context, state) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
            },
          ),
      ],
      child: PantallaRol(
        tema: t,
        barraSuperior: const BarraTituloRol(
          titulo: 'Ajustes de cuenta',
          mostrarAtras: true,
        ),
        cuerpo: BlocBuilder<AjustesCuentaBloc, AjustesCuentaState>(
          builder: (context, estado) {
            final cargando = estado.status == AjustesCuentaStatus.loading;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                const TituloSeccion(titulo: 'MIS DATOS'),
                Form(
                  key: _datosKey,
                  child: Column(
                    children: [
                      TextFormField(
                        key: const Key('ajustes-nombre'),
                        controller: _nombre,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nombre completo',
                          border: OutlineInputBorder(),
                        ),
                        validator: AuthValidators.fullName,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('ajustes-telefono'),
                        controller: _telefono,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Teléfono',
                          border: OutlineInputBorder(),
                        ),
                        validator: AuthValidators.phone,
                      ),
                      const SizedBox(height: 14),
                      BotonPrimario(
                        texto: 'Guardar datos',
                        cargando: cargando,
                        onTap: cargando ? null : _guardarDatos,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const TituloSeccion(titulo: 'CONTRASEÑA'),
                Form(
                  key: _contrasenaKey,
                  child: Column(
                    children: [
                      TextFormField(
                        key: const Key('ajustes-contrasena'),
                        controller: _nueva,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Contraseña nueva',
                          border: OutlineInputBorder(),
                        ),
                        validator: AuthValidators.newPassword,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('ajustes-contrasena-repetida'),
                        controller: _repetida,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Repite la contraseña',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            AuthValidators.confirmPassword(value, _nueva.text),
                      ),
                      const SizedBox(height: 14),
                      BotonSuave(
                        texto: 'Cambiar contraseña',
                        onTap: cargando ? null : _cambiarContrasena,
                      ),
                    ],
                  ),
                ),
                if (widget.tema == RolTema.cliente) ...[
                  const SizedBox(height: 24),
                  const TituloSeccion(titulo: 'NOTIFICACIONES'),
                  BlocBuilder<AvisosBloc, AvisosState>(
                    builder: (context, avisos) => SwitchListTile(
                      key: const Key('ajustes-avisos'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Recibir avisos'),
                      subtitle: const Text(
                        'Cambios de estado de tus órdenes y novedades',
                      ),
                      value: avisos.activos,
                      onChanged: avisos.status == AvisosStatus.ready
                          ? (value) => context
                              .read<AvisosBloc>()
                              .add(AvisosCambiados(value))
                          : null,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
