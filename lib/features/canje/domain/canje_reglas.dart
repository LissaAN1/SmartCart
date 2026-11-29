/// Reglas del canje de puntos (HU-26).
///
/// La base las vuelve a aplicar en `canjear_incentivo()` (ver
/// docs/sql/sprint3_hu26.sql); aquí están como funciones puras para avisar
/// antes de enviar y poder probarlas.
abstract final class CanjeReglas {
  /// ¿Alcanza el [saldo] para un incentivo de [costo] puntos?
  static bool alcanza({required int saldo, required int costo}) =>
      saldo >= costo;

  /// Cuántos puntos faltan para el incentivo; 0 si ya alcanza.
  static int puntosQueFaltan({required int saldo, required int costo}) =>
      alcanza(saldo: saldo, costo: costo) ? 0 : costo - saldo;

  /// El mensaje que se muestra cuando el saldo no alcanza.
  static String mensajeFaltan(int faltan) =>
      'Te faltan $faltan puntos para canjear este incentivo.';
}
