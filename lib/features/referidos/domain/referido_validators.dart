abstract final class ReferidoValidators {
  static final _patron = RegExp(r'^SC[A-Z0-9]{6}$');

  static String? codigo(String? value) {
    final codigo = value?.trim().toUpperCase() ?? '';
    if (codigo.isEmpty) return 'Escribe el código de tu amigo.';
    if (!_patron.hasMatch(codigo)) {
      return 'El código tiene el formato SC1234AB.';
    }
    return null;
  }
}
