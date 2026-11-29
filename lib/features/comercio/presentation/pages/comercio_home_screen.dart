import 'package:smartcart/components/error_message.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/presentation/bloc/resumen_ordenes_bloc.dart';
import 'package:flutter/material.dart';
import '../../../../core/ui/roles/roles_ui.dart';
import '../widgets/comercio_widgets.dart';

/// Home del COMERCIO ("Panel del comercio"). HU-21: las ventas de hoy, los
/// pedidos activos y las órdenes recientes son las reales.
class ComercioHomeScreen extends StatelessWidget {
  final ValueChanged<int>? onTab;

  /// Nombre del establecimiento registrado (dato real).
  final String nombreComercio;

  /// HU-10: abre el catálogo ("Ir al Catálogo"). Sin él avisa "próximamente".
  final VoidCallback? onAbrirCatalogo;

  /// HU-10: abre el formulario de un producto nuevo (botón "+").
  final VoidCallback? onNuevoProducto;

  /// HU-14: el comercio aún no guardó su ubicación; se avisa y se ofrece
  /// guardarla con [onFijarUbicacion].
  final bool sinUbicacion;
  final bool ubicando;
  final String? errorUbicacion;
  final VoidCallback? onFijarUbicacion;

  /// HU-21: las órdenes del comercio; las consulta el `RolShell`. Sin ellas
  /// el Home dice "No hay información disponible".
  final ResumenOrdenesState? ordenes;
  final VoidCallback? onReintentarOrdenes;

  /// HU-21: abre la lista de órdenes ("Ver todas").
  final VoidCallback? onVerOrdenes;
  final ValueChanged<OrdenComercio>? onAbrirOrden;

  /// HU-21: la campana vuelve a revisar los avisos sin leer (por ejemplo,
  /// "Nueva orden"). Sin él avisa "próximamente".
  final VoidCallback? onAvisos;

  const ComercioHomeScreen({
    super.key,
    this.onTab,
    required this.nombreComercio,
    this.onAbrirCatalogo,
    this.onNuevoProducto,
    this.sinUbicacion = false,
    this.ubicando = false,
    this.errorUbicacion,
    this.onFijarUbicacion,
    this.ordenes,
    this.onReintentarOrdenes,
    this.onVerOrdenes,
    this.onAbrirOrden,
    this.onAvisos,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.comercio;
    return PantallaRol(
      tema: t,
      navItems: navComercio,
      tabActiva: 0,
      onTab: onTab,
      barraSuperior: BarraTituloRol(
        titulo: 'Panel del comercio',
        acciones: [
          IconButton(
            icon: Icon(Icons.notifications_none, color: t.texto),
            tooltip: 'Avisos',
            onPressed: onAvisos ?? () => mostrarProximamente(context),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: AvatarPerfil(radio: 20, nombre: nombreComercio),
          ),
        ],
      ),
      fab: FloatingActionButton(
        backgroundColor: t.primario,
        shape: const CircleBorder(),
        onPressed: onNuevoProducto ?? () => mostrarProximamente(context),
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      cuerpo: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
        children: [
          // ══ UBICACIÓN (HU-14) ══
          if (sinUbicacion) ...[
            _AvisoUbicacion(
              ubicando: ubicando,
              error: errorUbicacion,
              onTap: onFijarUbicacion,
            ),
            const SizedBox(height: 16),
          ],

          // ══ ÓRDENES (HU-21) ══
          _SeccionOrdenes(
            estado: ordenes,
            onReintentar: onReintentarOrdenes,
            onVerOrdenes: onVerOrdenes,
            onAbrirOrden: onAbrirOrden,
          ),
          const SizedBox(height: 10),

          // ══ TIP ══
          TarjetaTip(
            titulo: 'Tip de Crecimiento',
            textoAntes: 'Los comercios que actualizan su catálogo '
                'semanalmente venden un ',
            resaltado: '20% más',
            textoDespues: '.',
            textoBoton: 'Ir al Catálogo',
            onBoton: onAbrirCatalogo ?? () => mostrarProximamente(context),
          ),
        ],
      ),
    );
  }
}

/// HU-21: las cifras y las órdenes recientes del comercio, con sus estados de
/// carga, error y sin información.
class _SeccionOrdenes extends StatelessWidget {
  final ResumenOrdenesState? estado;
  final VoidCallback? onReintentar;
  final VoidCallback? onVerOrdenes;
  final ValueChanged<OrdenComercio>? onAbrirOrden;

  const _SeccionOrdenes({
    this.estado,
    this.onReintentar,
    this.onVerOrdenes,
    this.onAbrirOrden,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final estado = this.estado;
    Widget mensaje(String texto) => TarjetaSuave(
          radio: 20,
          padding: const EdgeInsets.all(18),
          child: Center(
            child: Text(texto,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: t.textoGris)),
          ),
        );

    if (estado == null) return mensaje('No hay información disponible');
    if (estado.status == ResumenOrdenesStatus.fallido) {
      return TarjetaSuave(
        radio: 20,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ErrorMessage(
                message:
                    estado.errorMessage ?? 'No pudimos cargar tus órdenes.'),
            TextButton(
                onPressed: onReintentar, child: const Text('Reintentar')),
          ],
        ),
      );
    }
    final resumen = estado.resumen;
    if (resumen == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (estado.status == ResumenOrdenesStatus.cargando)
          const LinearProgressIndicator(minHeight: 3),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TarjetaMetrica(
                  valor: formatoCop(resumen.totales.ventasHoy),
                  etiqueta: 'Ventas hoy',
                  centrada: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TarjetaMetrica(
                  valor: '${resumen.totales.pedidosActivos}',
                  etiqueta: 'Pedidos activos',
                  centrada: false,
                ),
              ),
            ],
          ),
        ),
        TituloSeccion(
          titulo: 'Órdenes Recientes',
          estilo: EstiloTitulo.grande,
          accion: 'Ver todas',
          onAccion: onVerOrdenes ?? () => mostrarProximamente(context),
        ),
        if (resumen.recientes.isEmpty)
          mensaje('Aún no tienes órdenes.')
        else
          for (final o in resumen.recientes) ...[
            OrdenComercioCard(
              orden: o,
              onVerDetalle:
                  onAbrirOrden == null ? null : () => onAbrirOrden!(o),
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

/// HU-14: sin la ubicación del comercio, los colaboradores no pueden
/// reportar precios en él (la app comprueba que estén en el lugar).
class _AvisoUbicacion extends StatelessWidget {
  final bool ubicando;
  final String? error;
  final VoidCallback? onTap;

  const _AvisoUbicacion({
    required this.ubicando,
    required this.error,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return TarjetaSuave(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_off_outlined, color: t.primarioOscuro),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Falta la ubicación de tu comercio',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: t.texto,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Estando en tu local, guárdala para que los colaboradores puedan '
            'reportar los precios de tus productos.',
            style: TextStyle(fontSize: 13, height: 1.3, color: t.textoGris),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: const TextStyle(fontSize: 12.5, color: ColoresEstado.rojo),
            ),
          ],
          const SizedBox(height: 12),
          BotonPrimario(
            texto: 'Guardar ubicación',
            cargando: ubicando,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
