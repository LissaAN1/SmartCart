import 'package:smartcart/core/pagination/paged_result.dart';
import 'package:smartcart/features/moderacion/domain/entities/reporte_moderacion.dart';

/// Contrato de la moderación de reportes de precios (HU-27). Las reglas de
/// reputación las aplica la base de datos; la app solo envía la decisión.
abstract class ModeracionRepository {
  /// Los reportes disputados o sospechosos, del más reciente al más antiguo.
  Future<PagedResult<ReporteModeracion>> bandeja(PageRequest request);

  /// Valida el reporte de un colaborador: el precio queda publicado.
  Future<void> validar(String idReporte);

  /// Rechaza el reporte de un colaborador con su [motivo].
  Future<void> rechazar(String idReporte, {required String motivo});

  /// Rechaza el reporte y sanciona al colaborador por abuso.
  Future<void> sancionar(String idReporte, {required String motivo});

  /// Marca como revisado el reporte de precio incorrecto de un cliente.
  Future<void> marcarRevisado(String idReporte);
}
