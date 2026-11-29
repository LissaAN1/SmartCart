import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/cart/presentation/bloc/carrito_bloc.dart';
import 'package:smartcart/features/cliente/presentation/cliente_blocs.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/ofertas/presentation/widgets/oferta_widgets.dart';

/// Crea la lista paginada de las ofertas de una categoría (`null` = todas).
/// La entrega el `AppRouter` con GetIt; la pantalla no sabe de dónde vienen
/// los datos.
typedef CrearListaOfertas = PaginatedBloc<OfertaCercana> Function(
  String? categoria,
);

/// Pestaña "Ofertas" del cliente (y "Ver todas" del Home): las promociones
/// vigentes de los comercios aprobados, dentro de su radio si guardó su
/// ubicación (HU-19), con filtro por categoría y cargadas por páginas.
/// Tocar una abre su detalle de precios (HU-13); el carrito agrega el
/// producto (HU-17).
class OfertasPage extends StatefulWidget {
  final CrearListaOfertas crearLista;

  const OfertasPage({super.key, required this.crearLista});

  static const sinOfertas =
      'No hay ofertas vigentes cerca de ti por ahora.';

  @override
  State<OfertasPage> createState() => _OfertasPageState();
}

class _OfertasPageState extends State<OfertasPage> {
  String? _categoria;

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.cliente;
    final cliente = clienteBlocsOrNull(context);
    final pagina = PantallaRol(
      tema: t,
      barraSuperior: const BarraTituloRol(titulo: 'Ofertas', mostrarAtras: true),
      cuerpo: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              children: [
                for (final categoria in [null, ...CategoriasOferta.todas])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(categoria ?? 'Todas'),
                      selected: _categoria == categoria,
                      onSelected: (_) => setState(() => _categoria = categoria),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            // Cada categoría tiene su propia lista: al cambiarla se pide de
            // nuevo desde la primera página.
            child: BlocProvider<PaginatedBloc<OfertaCercana>>(
              key: ValueKey(_categoria),
              create: (_) =>
                  widget.crearLista(_categoria)..add(PaginatedStarted()),
              child: PaginatedListView<OfertaCercana>(
                emptyMessage: _categoria == null
                    ? OfertasPage.sinOfertas
                    : 'No hay ofertas de $_categoria cerca de ti por ahora.',
                itemBuilder: (context, oferta) => OfertaTile(
                  key: ValueKey('oferta-${oferta.idProducto}'),
                  oferta: oferta,
                  onTap: () => abrirDetalleOferta(context, oferta, cliente),
                  onAgregar: cliente == null
                      ? null
                      : () => cliente.carrito
                          .add(CarritoProductoAgregado(oferta.idProducto)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (cliente == null) return pagina;
    // El carrito avisa si se agregó (o si falló).
    return BlocListener<CarritoBloc, CarritoState>(
      bloc: cliente.carrito,
      listenWhen: (antes, ahora) =>
          ahora.aviso != null && ahora.aviso!.id != antes.aviso?.id,
      listener: (context, state) {
        if (esPantallaActual(context)) mostrarAviso(context, state.aviso!);
      },
      child: pagina,
    );
  }
}
