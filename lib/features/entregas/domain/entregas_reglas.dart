/// HU-22: reglas y textos de las entregas que no dependen de Flutter ni de
/// Supabase, para probarlos solos.
class EntregasReglas {
  EntregasReglas._();

  static const sinDisponibilidad =
      'Activa tu disponibilidad para ver los pedidos cerca.';
  static const sinSolicitudes =
      'No hay pedidos disponibles por ahora. Te mostraremos los nuevos aquí.';
  static const sinEntregaEnCurso =
      'No tienes una entrega en curso. Acepta un pedido en Inicio.';
  static const yaNoDisponible = 'Esta solicitud ya no está disponible.';

  /// Velocidad media supuesta en moto por la ciudad, para estimar minutos.
  static const kmPorHora = 20.0;

  /// "850 m" o "1.2 km"; "—" si no se conoce.
  static String distancia(double? metros) {
    if (metros == null) return '—';
    if (metros < 1000) return '${metros.round()} m';
    return '${(metros / 1000).toStringAsFixed(1)} km';
  }

  /// Minutos estimados para recorrer [metros] (al menos 1).
  static int? minutos(double? metros) {
    if (metros == null) return null;
    final m = (metros / 1000 / kmPorHora * 60).ceil();
    return m < 1 ? 1 : m;
  }

  /// "12 min" o "—".
  static String tiempo(double? metros) {
    final m = minutos(metros);
    return m == null ? '—' : '$m min';
  }

  /// El número que ven el comercio, el cliente y el repartidor.
  static String codigoOrden(int numero) => 'SC-$numero';

  /// El código que el cliente le dice al repartidor: cuatro dígitos.
  static bool codigoValido(String codigo) =>
      RegExp(r'^[0-9]{4}$').hasMatch(codigo.trim());

  /// "Camila R.": el nombre y la inicial del apellido.
  static String nombreCorto(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (partes.isEmpty) return 'Cliente';
    if (partes.length == 1) return partes.first;
    return '${partes.first} ${partes[1].substring(0, 1).toUpperCase()}.';
  }
}
