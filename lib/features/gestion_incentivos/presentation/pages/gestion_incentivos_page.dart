import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/core/ui/pagination/paginated_list_view.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/gestion_incentivos/domain/entities/incentivo_admin.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/bloc/guardar_incentivo_bloc.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/widgets/incentivo_admin_card.dart';
import 'package:smartcart/features/gestion_incentivos/presentation/widgets/incentivo_form_dialog.dart';

class GestionIncentivosPage extends StatelessWidget {
  const GestionIncentivosPage({super.key});

  Future<void> _abrirFormulario(
    BuildContext context, {
    IncentivoAdmin? incentivo,
  }) async {
    final bloc = context.read<GuardarIncentivoBloc>();
    final borrador = await pedirIncentivo(context, incentivo: incentivo);
    if (borrador != null) bloc.add(IncentivoGuardado(borrador));
  }

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.admin;
    return BlocListener<GuardarIncentivoBloc, GuardarIncentivoState>(
      listenWhen: (anterior, actual) =>
          anterior.status != actual.status &&
          (actual.status == GuardarIncentivoStatus.success ||
              actual.status == GuardarIncentivoStatus.failure),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.mensaje ?? '')));
        if (state.status == GuardarIncentivoStatus.success) {
          context
              .read<PaginatedBloc<IncentivoAdmin>>()
              .add(PaginatedStarted());
        }
      },
      child: PantallaRol(
        tema: t,
        barraSuperior: BarraTituloRol(
          titulo: 'Incentivos',
          mostrarAtras: true,
          acciones: [
            IconButton(
              tooltip: 'Nuevo incentivo',
              icon: Icon(Icons.add, color: t.texto),
              onPressed: () => _abrirFormulario(context),
            ),
          ],
        ),
        cuerpo: PaginatedListView<IncentivoAdmin>(
          emptyMessage: 'No hay información disponible',
          itemBuilder: (context, incentivo) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IncentivoAdminCard(
              incentivo: incentivo,
              onEditar: () => _abrirFormulario(context, incentivo: incentivo),
            ),
          ),
        ),
      ),
    );
  }
}
