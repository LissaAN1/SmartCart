abstract final class ChatValidators {
  static const maximo = 300;

  static String? mensaje(String? value) {
    final texto = value?.trim() ?? '';
    if (texto.isEmpty) return 'Escribe un mensaje.';
    if (texto.length > maximo) {
      return 'El mensaje no puede superar $maximo caracteres.';
    }
    return null;
  }
}
