abstract final class QuejaValidators {
  static const asuntoMinimo = 3;
  static const asuntoMaximo = 80;
  static const textoMinimo = 10;
  static const textoMaximo = 500;

  static String? asunto(String? value) {
    final asunto = value?.trim() ?? '';
    if (asunto.isEmpty) return 'Escribe el asunto de la queja.';
    if (asunto.length < asuntoMinimo) {
      return 'El asunto debe tener al menos $asuntoMinimo caracteres.';
    }
    if (asunto.length > asuntoMaximo) {
      return 'El asunto no puede superar $asuntoMaximo caracteres.';
    }
    return null;
  }

  static String? descripcion(String? value) {
    final descripcion = value?.trim() ?? '';
    if (descripcion.isEmpty) return 'Cuéntanos qué pasó.';
    if (descripcion.length < textoMinimo) {
      return 'Explica con al menos $textoMinimo caracteres.';
    }
    if (descripcion.length > textoMaximo) {
      return 'La descripción no puede superar $textoMaximo caracteres.';
    }
    return null;
  }

  static String? respuesta(String? value) {
    final respuesta = value?.trim() ?? '';
    if (respuesta.isEmpty) return 'Escribe la respuesta para el usuario.';
    if (respuesta.length < textoMinimo) {
      return 'La respuesta debe tener al menos $textoMinimo caracteres.';
    }
    if (respuesta.length > textoMaximo) {
      return 'La respuesta no puede superar $textoMaximo caracteres.';
    }
    return null;
  }
}
