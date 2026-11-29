/// Un incentivo que el colaborador ya canjeó (HU-26).
class Canje {
  final String id;
  final String nombre;
  final int puntos;
  final DateTime creadoEn;

  const Canje({
    required this.id,
    required this.nombre,
    required this.puntos,
    required this.creadoEn,
  });
}

/// Lo que devuelve la base al canjear: el canje creado y el saldo que queda.
class ResultadoCanje {
  final String idCanje;
  final int saldoNuevo;

  const ResultadoCanje({required this.idCanje, required this.saldoNuevo});
}
