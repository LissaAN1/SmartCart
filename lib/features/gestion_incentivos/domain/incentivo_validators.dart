abstract final class IncentivoValidators {
  static const nombreMinimo = 3;
  static const nombreMaximo = 60;
  static const descripcionMaxima = 200;
  static const costoMaximo = 100000;

  static String? nombre(String? value) {
    final nombre = value?.trim() ?? '';
    if (nombre.isEmpty) return 'Escribe el nombre del incentivo.';
    if (nombre.length < nombreMinimo) {
      return 'El nombre debe tener al menos $nombreMinimo caracteres.';
    }
    if (nombre.length > nombreMaximo) {
      return 'El nombre no puede superar $nombreMaximo caracteres.';
    }
    return null;
  }

  static String? descripcion(String? value) {
    final descripcion = value?.trim() ?? '';
    if (descripcion.length > descripcionMaxima) {
      return 'La descripción no puede superar $descripcionMaxima caracteres.';
    }
    return null;
  }

  static String? costo(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe el costo en puntos.';
    final costo = int.tryParse(texto);
    if (costo == null) return 'El costo debe ser un número entero.';
    if (costo < 1) return 'El costo debe ser de al menos 1 punto.';
    if (costo > costoMaximo) {
      return 'El costo no puede superar $costoMaximo puntos.';
    }
    return null;
  }
}
