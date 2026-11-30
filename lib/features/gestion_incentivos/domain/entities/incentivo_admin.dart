class IncentivoAdmin {
  final String id;
  final String nombre;
  final String descripcion;
  final int costoPuntos;
  final bool activo;

  const IncentivoAdmin({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.costoPuntos,
    required this.activo,
  });
}

class BorradorIncentivo {
  final String? id;
  final String nombre;
  final String descripcion;
  final int costoPuntos;
  final bool activo;

  const BorradorIncentivo({
    this.id,
    required this.nombre,
    required this.descripcion,
    required this.costoPuntos,
    required this.activo,
  });
}
