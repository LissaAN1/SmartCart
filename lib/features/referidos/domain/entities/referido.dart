abstract final class RecompensaReferido {
  static const referidor = 25;
  static const amigo = 10;
}

class Referido {
  final String nombre;
  final int puntos;
  final DateTime creadoEn;

  const Referido({
    required this.nombre,
    required this.puntos,
    required this.creadoEn,
  });
}
