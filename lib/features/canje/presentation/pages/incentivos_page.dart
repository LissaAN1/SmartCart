import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';
import 'package:smartcart/features/canje/presentation/bloc/canjear_bloc.dart';
import 'package:smartcart/features/canje/presentation/widgets/incentivo_card.dart';
import 'package:smartcart/features/puntos/presentation/bloc/resumen_puntos_bloc.dart';

/// HU-26: los incentivos que el colaborador puede canjear por sus puntos. La
/// lista se carga por páginas y el botón de arriba abre el historial de
/// canjes.
///
/// Necesita un `PaginatedBloc<Incentivo>`, un `CanjearBloc` y un
/// `ResumenPuntosBloc` arriba en el árbol (los provee `AppRouter`).
class IncentivosPage extends StatelessWidget {
  const IncentivosPage({super.key});

  void _recargar(BuildContext context) {
    context.read<ResumenPuntosBloc>().add(ResumenPuntosStarted());
    context.read<PaginatedBloc<Incentivo>>().add(PaginatedStarted());
  }

  Future<void> _confirmar(BuildContext context, Incentivo incentivo) async {
    final bloc = context.read<CanjearBloc>();
    final acepto = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Canjear incentivo'),
        content: Text(
          '¿Canjear ${incentivo.nombre} por ${incentivo.costoPuntos} puntos?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Canjear'),
          ),
        ],
      ),
    );
    if (acepto == true) bloc.add(IncentivoCanjeado(incentivo));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.colaborador;
    return BlocListener<CanjearBloc, CanjearState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == CanjearStatus.success ||
              actual.status == CanjearStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        // El saldo cambió: se vuelve a leer para habilitar o no cada botón.
        if (state.status == CanjearStatus.success) _recargar(context);
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: 'Canjear puntos',
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Mis canjes',
              icon: Icon(Icons.history, color: t.texto),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.misCanjes),
            ),
            IconButton(
              tooltip: 'Actualizar',
              icon: Icon(Icons.refresh, color: t.texto),
              onPressed: () => _recargar(context),
            ),
          ],
        ),
        cuerpo: PaginatedListView<Incentivo>(
          emptyMessage: 'Por ahora no hay incentivos disponibles.',
          encabezado: const _Saldo(),
          itemBuilder: (context, incentivo) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BlocBuilder<CanjearBloc, CanjearState>(
              builder: (context, estado) {
                final ocupado = estado.status == CanjearStatus.loading;
                return BlocBuilder<ResumenPuntosBloc, ResumenPuntosState>(
                  builder: (context, puntos) => IncentivoCard(
                    incentivo: incentivo,
                    saldo: puntos.resumen?.saldo,
                    cargando: ocupado && estado.idEnProceso == incentivo.id,
                    onCanjear:
                        ocupado ? null : () => _confirmar(context, incentivo),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Saldo extends StatelessWidget {
  const _Saldo();

  String _texto(ResumenPuntosState state) {
    final resumen = state.resumen;
    if (resumen != null) return '${resumen.saldo} pts';
    if (state.status == ResumenPuntosStatus.failure) {
      return state.errorMessage ?? 'No pudimos cargar tus puntos.';
    }
    return '...';
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TarjetaSuave(
        child: Row(
          children: [
            Icon(Icons.stars_rounded, color: t.primario),
            const SizedBox(width: 12),
            Text('Tus puntos',
                style: TextStyle(fontSize: 14, color: t.textoGris)),
            const Spacer(),
            BlocBuilder<ResumenPuntosBloc, ResumenPuntosState>(
              builder: (context, state) => Text(
                _texto(state),
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: t.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
