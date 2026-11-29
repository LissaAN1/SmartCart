/// Una promoción vigente de un comercio aprobado, como la devuelve
/// `ofertas_cerca()` (docs/sql/sprint3_ofertas_home.sql). Es lo que se ve en
/// "Ofertas cerca de ti" del Home del cliente y en la pantalla "Ofertas".
class OfertaCercana {
  /// La clave del producto de la HU-12 (código de barras o nombre y marca):
  /// con ella se abre su detalle de precios (HU-13).
  final String clave;
  final String idProducto;
  final String nombre;
  final String? marca;
  final String categoria;
  final String? fotoUrl;
  final String idComercio;
  final String comercio;

  /// Precio de la promoción, en pesos (COP).
  final int precio;

  /// Precio sin la promoción.
  final int precioNormal;

  /// Distancia en metros desde la ubicación guardada del cliente (HU-19);
  /// `null` si no la ha guardado o si el comercio no tiene ubicación.
  final double? distanciaM;

  const OfertaCercana({
    required this.clave,
    required this.idProducto,
    required this.nombre,
    required this.categoria,
    required this.idComercio,
    required this.comercio,
    required this.precio,
    required this.precioNormal,
    this.marca,
    this.fotoUrl,
    this.distanciaM,
  });

  /// Cuánto se ahorra, en porcentaje redondeado ("-20%"). 0 si el precio
  /// normal no es mayor (no debería pasar: la base solo trae descuentos).
  int get descuentoPorcentaje => precioNormal <= 0 || precio >= precioNormal
      ? 0
      : ((precioNormal - precio) * 100 / precioNormal).round();
}

/// Las categorías del catálogo (sprint2_hu10.sql), en el orden del Home. Los
/// nombres deben coincidir con la tabla `categoria` porque filtran las
/// ofertas.
abstract final class CategoriasOferta {
  static const todas = [
    'Super',
    'Frutas',
    'Lácteos',
    'Aseo',
    'Café',
    'Panadería',
  ];
}
