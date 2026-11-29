import 'package:smartcart/features/puntos/domain/puntos_reglas.dart';

/// Reglas de la moderación de reportes (HU-27).
///
/// La base las aplica en `moderar_reporte()` (ver docs/sql/sprint3_hu27.sql);
/// aquí están como funciones puras para documentarlas y probarlas. Si cambias
/// un valor, cámbialo en los dos lados.
///
/// El backlog dice que la sanción "resta reputación" pero no da la cifra;
/// tomamos 10, el doble de lo que resta un reporte rechazado por falso
/// ([PuntosReglas.penalizacionPorFalso]).
abstract final class ModeracionReglas {
  /// Reputación que resta una sanción.
  static const sancion = 10;

  /// La reputación después de rechazar un reporte: baja lo mismo que un
  /// reporte falso, hasta el mínimo.
  static num reputacionTrasRechazo(num actual) =>
      PuntosReglas.reputacionTrasFalso(actual);

  /// La reputación después de una sanción: baja [sancion], hasta el mínimo.
  static num reputacionTrasSancion(num actual) => (actual - sancion)
      .clamp(PuntosReglas.reputacionMinima, PuntosReglas.reputacionMaxima);
}
