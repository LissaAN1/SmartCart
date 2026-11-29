/// De quién viene un reporte de la bandeja de moderación (HU-27).
enum TipoReporteModeracion {
  /// Reporte de precio de un colaborador que espera confirmación (HU-15).
  colaborador('colaborador'),

  /// Precio señalado como incorrecto por un cliente (HU-13).
  cliente('cliente');

  const TipoReporteModeracion(this.dbName);

  /// Valor que devuelve `reportes_a_moderar()` en la columna `tipo`.
  final String dbName;

  static TipoReporteModeracion fromDbName(String? value) {
    for (final tipo in TipoReporteModeracion.values) {
      if (tipo.dbName == value) return tipo;
    }
    return TipoReporteModeracion.cliente;
  }
}

/// Una fila de la bandeja del administrador: un reporte disputado o
/// sospechoso (HU-27).
class ReporteModeracion {
  final TipoReporteModeracion tipo;
  final String id;
  final String producto;
  final String comercio;

  /// El precio que reportó el colaborador o el que el cliente veía.
  final int precio;

  /// El precio registrado hoy, o `null` si el producto no tiene precio.
  final int? precioActual;
  final String? motivo;
  final DateTime creadoEn;

  const ReporteModeracion({
    required this.tipo,
    required this.id,
    required this.producto,
    required this.comercio,
    required this.precio,
    this.precioActual,
    this.motivo,
    required this.creadoEn,
  });

  bool get esDeColaborador => tipo == TipoReporteModeracion.colaborador;
}
