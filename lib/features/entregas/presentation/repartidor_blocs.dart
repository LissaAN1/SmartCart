import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/presentation/bloc/panel_repartidor_bloc.dart';

/// HU-22: los Blocs del Home del repartidor. Los crea y los cierra el
/// `RolShell`, igual que el carrito del cliente (`ClienteBlocs`).
class RepartidorBlocs {
  final PanelRepartidorBloc panel;
  final PaginatedBloc<SolicitudEntrega> solicitudes;

  const RepartidorBlocs({required this.panel, required this.solicitudes});

  /// Lee el resumen, la entrega en curso y los pedidos disponibles. Sirve
  /// también para recargar (al volver de la ruta o al cambiar la
  /// disponibilidad).
  void cargar() {
    panel.add(PanelSolicitado());
    solicitudes.add(PaginatedStarted());
  }

  Future<void> cerrar() async {
    await panel.close();
    await solicitudes.close();
  }
}
