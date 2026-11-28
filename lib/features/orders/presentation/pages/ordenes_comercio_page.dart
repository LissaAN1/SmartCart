import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/comercio/presentation/widgets/comercio_widgets.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';

/// HU-21: las órdenes del comercio, de la más reciente a la más antigua, por
/// páginas. Al tocar una se abre su detalle, donde se acepta, avanza o
/// rechaza.
///
/// Necesita un `PaginatedBloc<OrdenComercio>` arriba en el árbol (lo da
/// `AppRouter`).
class OrdenesComercioPage extends StatelessWidget {
  const OrdenesComercioPage({super.key});

  Future<void> _abrir(BuildContext context, OrdenComercio orden) async {
    final lista = context.read<PaginatedBloc<OrdenComercio>>();
    await Navigator.of(context)
        .pushNamed(AppRoutes.ordenComercioDetalle, arguments: orden);
    // Releemos siempre: el estado pudo cambiar en el detalle o en la base.
    lista.add(PaginatedStarted());
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.comercio;
    return PantallaRol(
      tema: t,
      barraSuperior: BarraTituloRol(
        titulo: 'Órdenes',
        mostrarAtras: true,
        acciones: [
          IconButton(
            tooltip: 'Actualizar',
            icon: Icon(Icons.refresh, color: t.texto),
            onPressed: () => context
                .read<PaginatedBloc<OrdenComercio>>()
                .add(PaginatedStarted()),
          ),
        ],
      ),
      cuerpo: PaginatedListView<OrdenComercio>(
        emptyMessage: 'Aún no tienes órdenes.',
        itemBuilder: (context, orden) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: OrdenComercioCard(
            orden: orden,
            onVerDetalle: () => _abrir(context, orden),
          ),
        ),
      ),
    );
  }
}
