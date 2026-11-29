// Home del CLIENTE: búsqueda (HU-12), comparación (HU-18), mapa (HU-19),
// exploración (HU-17) y las ofertas reales cerca del cliente, filtradas por
// categoría (docs/sql/sprint3_ofertas_home.sql).
import 'package:flutter/material.dart';
import 'package:smartcart/components/error_message.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/ui/roles/roles_ui.dart';
import '../widgets/cliente_widgets.dart';

class ClienteHomeScreen extends StatefulWidget {
  final ValueChanged<int>? onTab;
  final String nombre;

  /// HU-17: cuántos productos hay en el carrito (el número de la pestaña).
  final int itemsCarrito;

  /// HU-17: abre la exploración de productos y comercios. Sin él avisa
  /// "próximamente".
  final VoidCallback? onAbrirExplorar;

  /// HU-13: abre la búsqueda (HU-12) con el texto escrito. Lo da el
  /// `RolShell` para que la búsqueda lleve el carrito y los favoritos del
  /// cliente; sin él, la abre sin ellos.
  final ValueChanged<String>? onBuscar;

  /// HU-18: abre la comparación del carrito ("Comparar"). Sin él avisa
  /// "próximamente".
  final VoidCallback? onComparar;

  /// HU-19: abre el mapa con la ubicación, el radio y los comercios
  /// cercanos. Sin él avisa "próximamente".
  final VoidCallback? onAbrirMapa;

  /// HU-21 y HU-23: la campana vuelve a revisar los avisos sin leer. Sin él
  /// avisa "próximamente".
  final VoidCallback? onAvisos;

  /// Las ofertas reales (la primera página); las consulta el `RolShell`.
  final List<OfertaCercana> ofertas;
  final bool cargandoOfertas;
  final String? errorOfertas;
  final VoidCallback? onReintentarOfertas;

  /// La categoría que filtra las ofertas; `null` = todas.
  final String? categoria;

  /// El cliente tocó una categoría: la elegida, o `null` si tocó la que ya
  /// estaba elegida (vuelve a todas).
  final ValueChanged<String?>? onCategoria;

  /// "Ver todas": abre la pantalla "Ofertas".
  final VoidCallback? onVerOfertas;
  final ValueChanged<OfertaCercana>? onAbrirOferta;
  final ValueChanged<OfertaCercana>? onAgregarOferta;

  /// Cuántas ofertas se muestran en el Home; el resto, en "Ver todas".
  static const ofertasEnHome = 10;

  static const sinOfertas = 'No hay ofertas vigentes cerca de ti por ahora.';

  const ClienteHomeScreen({
    super.key,
    this.onTab,
    required this.nombre,
    this.itemsCarrito = 0,
    this.onAbrirExplorar,
    this.onBuscar,
    this.onAbrirMapa,
    this.onComparar,
    this.onAvisos,
    this.ofertas = const [],
    this.cargandoOfertas = false,
    this.errorOfertas,
    this.onReintentarOfertas,
    this.categoria,
    this.onCategoria,
    this.onVerOfertas,
    this.onAbrirOferta,
    this.onAgregarOferta,
  });

  @override
  State<ClienteHomeScreen> createState() => _ClienteHomeScreenState();
}

class _ClienteHomeScreenState extends State<ClienteHomeScreen> {
  /// HU-12: abre la búsqueda, con el texto escrito si lo hay.
  void _buscar([String texto = '']) {
    final onBuscar = widget.onBuscar;
    if (onBuscar != null) {
      onBuscar(texto.trim());
      return;
    }
    Navigator.of(context)
        .pushNamed(AppRoutes.busqueda, arguments: texto.trim());
  }

  /// Los íconos de las categorías del catálogo, en el orden de
  /// [CategoriasOferta.todas].
  static const _iconos = [
    Icons.shopping_cart_outlined,
    Icons.auto_awesome_outlined,
    Icons.sell_outlined,
    Icons.trending_up,
    Icons.local_cafe_outlined,
    Icons.bakery_dining_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return PantallaRol(
      tema: TemaRol.cliente,
      navItems: navCliente(itemsCarrito: widget.itemsCarrito),
      tabActiva: 0,
      onTab: widget.onTab,
      barraSuperior: EncabezadoSaludo(
        nombre: widget.nombre,
        acciones: [
          BotonCircular(icono: Icons.search, onTap: _buscar),
          BotonCircular(
              icono: Icons.place_outlined,
              onTap: widget.onAbrirMapa ?? () => mostrarProximamente(context)),
          BotonCircular(
              icono: Icons.notifications_none,
              onTap: widget.onAvisos ?? () => mostrarProximamente(context)),
        ],
      ),
      cuerpo: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          // ══ BÚSQUEDA ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BuscadorComparar(
              onBuscar: _buscar,
              onComparar:
                  widget.onComparar ?? () => mostrarProximamente(context),
            ),
          ),

          // ══ CATEGORÍAS ══
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: TituloSeccion(titulo: 'CATEGORÍAS'),
          ),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: CategoriasOferta.todas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final nombre = CategoriasOferta.todas[i];
                final elegida = widget.categoria == nombre;
                return CategoriaItem(
                  icono: _iconos[i],
                  nombre: nombre,
                  seleccionada: elegida,
                  // Tocar la elegida vuelve a mostrar todas las ofertas.
                  onTap: () => widget.onCategoria?.call(elegida ? null : nombre),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // ══ BANNER ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: BannerPromo(
              etiqueta: 'NUEVO',
              sobretitulo: 'Ahorro inteligente',
              titulo: 'Arma tu carrito y compáralo ahora',
              descripcion:
                  'Encuentra el mejor precio entre los comercios de SmartCart.',
              textoBoton: 'Comenzar ahora',
              iconoGrande: Icons.shopping_cart_outlined,
              onBoton:
                  widget.onAbrirExplorar ?? () => mostrarProximamente(context),
            ),
          ),

          // ══ OFERTAS ══
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TituloSeccion(
              titulo: widget.categoria == null
                  ? 'OFERTAS CERCA DE TI'
                  : 'OFERTAS DE ${widget.categoria!.toUpperCase()}',
              accion: 'Ver todas  ›',
              onAccion:
                  widget.onVerOfertas ?? () => mostrarProximamente(context),
            ),
          ),
          _ofertas(context),
        ],
      ),
    );
  }
  /// Las ofertas reales: cargando, error, vacío o la lista horizontal.
  Widget _ofertas(BuildContext context) {
    final t = TemaRol.cliente;
    final ofertas = widget.ofertas;
    if (ofertas.isEmpty && widget.cargandoOfertas) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (ofertas.isEmpty && widget.errorOfertas != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            ErrorMessage(message: widget.errorOfertas!),
            TextButton(
              onPressed: widget.onReintentarOfertas,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (ofertas.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Text(
          widget.categoria == null
              ? ClienteHomeScreen.sinOfertas
              : 'No hay ofertas de ${widget.categoria} cerca de ti por ahora.',
          style: TextStyle(fontSize: 14, color: t.textoGris),
        ),
      );
    }
    final visibles = ofertas.take(ClienteHomeScreen.ofertasEnHome).toList();
    return SizedBox(
      height: 352,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: visibles.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          final o = visibles[i];
          return Align(
            alignment: Alignment.topCenter,
            child: OfertaCard(
              key: ValueKey('oferta-home-${o.idProducto}'),
              tienda: o.comercio,
              nombre: o.nombre,
              precio: formatoCop(o.precio),
              precioAnterior: formatoCop(o.precioNormal),
              etiqueta: '-${o.descuentoPorcentaje}%',
              imagenUrl: o.fotoUrl,
              onTap: widget.onAbrirOferta == null
                  ? null
                  : () => widget.onAbrirOferta!(o),
              onAgregar: widget.onAgregarOferta == null
                  ? null
                  : () => widget.onAgregarOferta!(o),
            ),
          );
        },
      ),
    );
  }
}
