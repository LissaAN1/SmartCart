abstract class PropinasRepository {
  Future<int> propina(String idOrden);

  Future<void> dejar(String idOrden, int monto);
}
