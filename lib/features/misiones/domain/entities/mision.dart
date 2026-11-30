enum MotivoMision {
  sinPrecio('sin_precio', 'Sin precio registrado'),
  desactualizado('desactualizado', 'Precio desactualizado');

  final String dbName;
  final String texto;

  const MotivoMision(this.dbName, this.texto);

  static MotivoMision fromDbName(String value) =>
      MotivoMision.values.firstWhere(
        (m) => m.dbName == value,
        orElse: () => MotivoMision.desactualizado,
      );
}

class Mision {
  final String idProducto;
  final String producto;
  final String idComercio;
  final String comercio;
  final MotivoMision motivo;
  final int puntos;

  const Mision({
    required this.idProducto,
    required this.producto,
    required this.idComercio,
    required this.comercio,
    required this.motivo,
    required this.puntos,
  });
}
