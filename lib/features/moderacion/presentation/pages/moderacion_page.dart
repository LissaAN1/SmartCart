import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';
import 'package:smartcart/features/moderacion/presentation/bloc/moderar_reporte_bloc.dart';
import 'package:smartcart/features/moderacion/presentation/widgets/motivo_moderacion_dialog.dart';
import 'package:smartcart/features/moderacion/presentation/widgets/reporte_moderacion_card.dart';

/// HU-27: la bandeja de reportes de precios disputados (señalados por
/// clientes) o sospechosos (de colaboradores que esperan confirmación). La
/// lista se carga por páginas.
///
/// Necesita un `PaginatedBloc<ReporteModeracion>` y un `ModerarReporteBloc`
/// arriba en el árbol (los provee `AppRouter`).
class ModeracionPage extends StatelessWidget {
  const ModeracionPage({super.key});

  Future<void> _rechazar(BuildContext context, ReporteModeracion r) async {
    final bloc = context.read<ModerarReporteBloc>();
    final motivo = await pedirMotivoModeracion(
      context,
      titulo: 'Rechazar reporte',
      confirmar: 'Rechazar',
    );
    if (motivo != null) bloc.add(ReporteRechazado(r, motivo));
  }

  Future<void> _sancionar(BuildContext context, ReporteModeracion r) async {
    final bloc = context.read<ModerarReporteBloc>();
    final motivo = await pedirMotivoModeracion(
      context,
      titulo: 'Sancionar al colaborador',
      confirmar: 'Sancionar',
    );
    if (motivo != null) bloc.add(ReporteSancionado(r, motivo));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.admin;
    return BlocListener<ModerarReporteBloc, ModerarReporteState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == ModerarReporteStatus.success ||
              actual.status == ModerarReporteStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        // Ya no está pendiente: se recarga para que desaparezca de la bandeja.
        if (state.status == ModerarReporteStatus.success) {
          context
              .read<PaginatedBloc<ReporteModeracion>>()
              .add(PaginatedStarted());
        }
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: 'Moderación de reportes',
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Actualizar',
              icon: Icon(Icons.refresh, color: t.texto),
              onPressed: () => context
                  .read<PaginatedBloc<ReporteModeracion>>()
                  .add(PaginatedStarted()),
            ),
          ],
        ),
        cuerpo: PaginatedListView<ReporteModeracion>(
          emptyMessage: 'No hay información disponible',
          itemBuilder: (context, reporte) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BlocBuilder<ModerarReporteBloc, ModerarReporteState>(
              builder: (context, estado) {
                final ocupado = estado.status == ModerarReporteStatus.loading;
                return ReporteModeracionCard(
                  reporte: reporte,
                  ocupado: ocupado,
                  esteOcupado: ocupado && estado.idEnProceso == reporte.id,
                  onValidar: () => context
                      .read<ModerarReporteBloc>()
                      .add(ReporteValidado(reporte)),
                  onRechazar: () => _rechazar(context, reporte),
                  onSancionar: () => _sancionar(context, reporte),
                  onRevisado: () => context
                      .read<ModerarReporteBloc>()
                      .add(ReporteMarcadoRevisado(reporte)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
