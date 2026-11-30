enum EstadoQueja {
  abierta('abierta', 'Abierta'),
  enRevision('en_revision', 'En revisión'),
  resuelta('resuelta', 'Resuelta');

  final String dbName;
  final String nombre;

  const EstadoQueja(this.dbName, this.nombre);

  static EstadoQueja fromDbName(String value) => EstadoQueja.values.firstWhere(
        (e) => e.dbName == value,
        orElse: () => EstadoQueja.abierta,
      );
}

class Queja {
  final String id;
  final String asunto;
  final String descripcion;
  final EstadoQueja estado;
  final String? respuesta;
  final String autor;
  final DateTime creadoEn;

  const Queja({
    required this.id,
    required this.asunto,
    required this.descripcion,
    required this.estado,
    this.respuesta,
    this.autor = '',
    required this.creadoEn,
  });
}
