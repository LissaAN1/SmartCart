import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/entregas/domain/entregas_reglas.dart';
import 'package:smartcart/features/entregas/presentation/bloc/ruta_entrega_bloc.dart';
import 'package:smartcart/features/entregas/presentation/widgets/entrega_widgets.dart';

/// HU-22 · escenario 3: "Confirmar Entrega", como en el diseño: el cliente,
/// el código de 4 dígitos que él ve en "Mis órdenes" y "Finalizar Entrega".
/// Al confirmarse vuelve a la ruta, que muestra "¡Entrega completada!".
///
/// Comparte el `RutaEntregaBloc` de "Ruta en curso".
class ConfirmarEntregaPage extends StatefulWidget {
  final LlamarTelefono llamar;

  const ConfirmarEntregaPage({super.key, this.llamar = llamarConTelefono});

  @override
  State<ConfirmarEntregaPage> createState() => _ConfirmarEntregaPageState();
}

class _ConfirmarEntregaPageState extends State<ConfirmarEntregaPage> {
  final _codigo = TextEditingController();

  @override
  void dispose() {
    _codigo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RutaEntregaBloc, RutaEntregaState>(
      listenWhen: (antes, ahora) =>
          (ahora.finalizada != null && antes.finalizada == null) ||
          (ahora.aviso != null && antes.aviso?.id != ahora.aviso?.id),
      listener: (context, state) {
        if (state.finalizada != null) {
          Navigator.of(context).pop();
          return;
        }
        mostrarAviso(context, state.aviso!);
      },
      builder: (context, state) {
        final t = TemaRol.repartidor;
        final entrega = state.entrega;
        return PantallaRol(
          tema: t,
          barraSuperior: BarraTituloRol(
            titulo: 'Confirmar Entrega',
            mostrarAtras: true,
            onAtras: () => Navigator.of(context).pop(),
          ),
          cuerpo: entrega == null
              ? const SizedBox.shrink()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  children: [
                    Text(
                      'PEDIDO EN CURSO',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 0.6,
                        color: t.textoGris,
                      ),
                    ),
                    Text(
                      '#${EntregasReglas.codigoOrden(entrega.numero)}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: t.texto,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TarjetaParada(
                      esRecogida: false,
                      numero: entrega.numero,
                      nombre: EntregasReglas.nombreCorto(entrega.cliente),
                      direccion: entrega.direccionEntrega ??
                          'Ubicación guardada del cliente',
                      telefono: entrega.clienteTelefono,
                      activa: true,
                      llamar: widget.llamar,
                    ),
                    const SizedBox(height: 18),
                    TarjetaSuave(
                      radio: 22,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.verified_user_outlined,
                                  color: t.primario),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Código de Verificación',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: t.primario,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Pídele a ${EntregasReglas.nombreCorto(entrega.cliente)} '
                            'el código de 4 dígitos que ve en Mis órdenes.',
                            style: TextStyle(fontSize: 13.5, color: t.textoGris),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            key: const Key('campo-codigo'),
                            controller: _codigo,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 4,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (_) => setState(() {}),
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 16,
                              color: t.texto,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: '----',
                              filled: true,
                              fillColor: t.fondo,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(color: t.borde),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    BotonPrimario(
                      key: const Key('boton-finalizar'),
                      texto: 'Finalizar Entrega',
                      iconoFinal: Icons.chevron_right,
                      cargando: state.enviando,
                      onTap: EntregasReglas.codigoValido(_codigo.text)
                          ? () => context
                              .read<RutaEntregaBloc>()
                              .add(EntregaConfirmada(_codigo.text))
                          : null,
                    ),
                  ],
                ),
        );
      },
    );
  }
}
