/// Una recompensa que el colaborador puede canjear por puntos (HU-26).
class Incentivo {
  final String id;
  final String nombre;
  final String descripcion;
  final int costoPuntos;

  const Incentivo({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.costoPuntos,
  });
}
