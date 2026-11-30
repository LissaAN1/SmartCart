import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/referidos/domain/entities/referido.dart';
import 'package:smartcart/features/referidos/domain/referido_validators.dart';
import 'package:smartcart/features/referidos/presentation/bloc/referir_bloc.dart';
import 'package:smartcart/features/referidos/presentation/widgets/referido_card.dart';

class ReferirPage extends StatefulWidget {
  const ReferirPage({super.key});

  @override
  State<ReferirPage> createState() => _ReferirPageState();
}

class _ReferirPageState extends State<ReferirPage> {
  final _formKey = GlobalKey<FormState>();
  final _codigo = TextEditingController();

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  void _usar() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ReferirBloc>().add(CodigoUsado(_codigo.text));
  }

  Future<void> _copiar(String codigo) async {
    await Clipboard.setData(ClipboardData(text: codigo));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Copiamos tu código.')));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.colaborador;
    return BlocListener<ReferirBloc, ReferirState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && anterior.mensaje != actual.mensaje ||
          anterior.usos != actual.usos,
      listener: (context, state) {
        if (state.mensaje != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
        }
        if (state.usos > 0) _codigo.clear();
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: const BarraTituloRol(
          titulo: 'Referir a un amigo',
          mostrarAtras: true,
        ),
        cuerpo: PaginatedListView<Referido>(
          emptyMessage: 'Aún no te ha usado nadie',
          encabezado: BlocBuilder<ReferirBloc, ReferirState>(
            builder: (context, estado) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TituloSeccion(titulo: 'TU CÓDIGO'),
                TarjetaSuave(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Comparte tu código. Ganas ${RecompensaReferido.referidor} puntos por cada amigo que lo use y él gana ${RecompensaReferido.amigo}.',
                        style: TextStyle(fontSize: 13.5, color: t.textoGris),
                      ),
                      const SizedBox(height: 12),
                      _CodigoFila(
                        estado: estado,
                        onCopiar: _copiar,
                        onReintentar: () =>
                            context.read<ReferirBloc>().add(CodigoConsultado()),
                      ),
                    ],
                  ),
                ),
                const TituloSeccion(titulo: '¿TE INVITÓ UN AMIGO?'),
                TarjetaSuave(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          key: const Key('referir-codigo'),
                          controller: _codigo,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            labelText: 'Código de tu amigo',
                            hintText: 'SC1234AB',
                            border: OutlineInputBorder(),
                          ),
                          validator: ReferidoValidators.codigo,
                        ),
                        const SizedBox(height: 12),
                        BotonPrimario(
                          texto: 'Usar código',
                          cargando: estado.enviando,
                          onTap: estado.enviando ? null : _usar,
                        ),
                      ],
                    ),
                  ),
                ),
                const TituloSeccion(titulo: 'AMIGOS QUE USARON TU CÓDIGO'),
              ],
            ),
          ),
          itemBuilder: (context, referido) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ReferidoCard(referido: referido),
          ),
        ),
      ),
    );
  }
}

class _CodigoFila extends StatelessWidget {
  final ReferirState estado;
  final Future<void> Function(String codigo) onCopiar;
  final VoidCallback onReintentar;

  const _CodigoFila({
    required this.estado,
    required this.onCopiar,
    required this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    if (estado.status == ReferirStatus.failure) {
      return Row(
        children: [
          Expanded(
            child: Text(estado.mensaje ?? '',
                style: TextStyle(fontSize: 13, color: t.textoGris)),
          ),
          TextButton(onPressed: onReintentar, child: const Text('Reintentar')),
        ],
      );
    }
    final codigo = estado.codigo;
    if (codigo == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Row(
      children: [
        Expanded(
          child: Text(codigo,
              key: const Key('referir-mi-codigo'),
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                  color: t.texto)),
        ),
        IconButton(
          tooltip: 'Copiar código',
          icon: Icon(Icons.copy_outlined, color: t.primario),
          onPressed: () => onCopiar(codigo),
        ),
      ],
    );
  }
}
