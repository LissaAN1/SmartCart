abstract final class PropinaValidators {
  static const minima = 500;
  static const maxima = 50000;
  static const sugeridas = [1000, 2000, 3000, 5000];

  static String? monto(int? value) {
    if (value == null) return 'Elige cuánto quieres dejar.';
    if (value < minima || value > maxima) {
      return 'La propina va de \$500 a \$50.000.';
    }
    return null;
  }
}
