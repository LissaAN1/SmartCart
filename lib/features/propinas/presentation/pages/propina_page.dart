import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/propinas/domain/propina_validators.dart';
import 'package:smartcart/features/propinas/presentation/bloc/propina_bloc.dart';

class PropinaPage extends StatefulWidget {
  const PropinaPage({super.key});

  @override
  State<PropinaPage> createState() => _PropinaPageState();
}

class _PropinaPageState extends State<PropinaPage> {
  int? _monto;

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.cliente;
    return BlocConsumer<PropinaBloc, PropinaState>(
      listenWhen: (anterior, actual) =>
          actual.mensaje != null && anterior.mensaje != actual.mensaje,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje!)));
      },
      builder: (context, estado) => PantallaRol(
        tema: t,
        barraSuperior: const BarraTituloRol(
          titulo: 'Propina para tu repartidor',
          mostrarAtras: true,
        ),
        cuerpo: _cuerpo(context, estado),
      ),
    );
  }

  Widget _cuerpo(BuildContext context, PropinaState estado) {
    final t = TemaRol.of(context);
    if (estado.status == PropinaStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(estado.mensaje ?? 'No pudimos cargar la propina.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: t.textoGris)),
              TextButton(
                onPressed: () =>
                    context.read<PropinaBloc>().add(PropinaConsultada()),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }
    if (estado.status != PropinaStatus.ready) {
      return const Center(child: CircularProgressIndicator());
    }
    if (estado.yaDejo) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: TarjetaSuave(
          child: Text(
            'Dejaste una propina de ${formatoCop(estado.dejada)}. ¡Gracias!',
            key: const Key('propina-dejada'),
            style: TextStyle(
                fontSize: 15, fontWeight: FontWeight.w700, color: t.texto),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Text(
          'Es opcional. Tu repartidor recibe un aviso con el valor que elijas.',
          style: TextStyle(fontSize: 13.5, color: t.textoGris),
        ),
        const TituloSeccion(titulo: 'ELIGE UN VALOR'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final monto in PropinaValidators.sugeridas)
              ChoiceChip(
                key: Key('propina-$monto'),
                label: Text(formatoCop(monto)),
                selected: _monto == monto,
                onSelected: (_) => setState(() => _monto = monto),
              ),
          ],
        ),
        const SizedBox(height: 20),
        BotonPrimario(
          texto: 'Dejar propina',
          cargando: estado.enviando,
          onTap: estado.enviando
              ? null
              : () => context.read<PropinaBloc>().add(PropinaEnviada(_monto)),
        ),
      ],
    );
  }
}
