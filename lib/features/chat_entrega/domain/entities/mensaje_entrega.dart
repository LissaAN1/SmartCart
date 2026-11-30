class MensajeEntrega {
  final int id;
  final bool mio;
  final String autor;
  final String texto;
  final DateTime creadoEn;

  const MensajeEntrega({
    required this.id,
    required this.mio,
    required this.autor,
    required this.texto,
    required this.creadoEn,
  });
}
