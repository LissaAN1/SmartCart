import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/orders/domain/entities/tipo_entrega.dart';

/// Un producto de una orden, con el precio con el que se confirmó.
class ProductoOrden {
  final String nombre;
  final String? marca;
  final int cantidad;
  final int precioUnitario;

  const ProductoOrden({
    required this.nombre,
    required this.cantidad,
    required this.precioUnitario,
    this.marca,
  });

  int get subtotal => precioUnitario * cantidad;
}

/// Una orden vista por el comercio que la atiende (HU-21).
class OrdenComercio {
  final String id;

  /// Número corto para nombrarla ("Orden #1043").
  final int numero;

  /// Nombre de quien compra, para entregarle su pedido.
  final String cliente;
  final EstadoOrden estado;
  final TipoEntrega tipoEntrega;

  /// Total en pesos (COP).
  final int total;
  final DateTime creadoEn;
  final List<ProductoOrden> productos;

  const OrdenComercio({
    required this.id,
    required this.numero,
    required this.cliente,
    required this.estado,
    required this.tipoEntrega,
    required this.total,
    required this.creadoEn,
    this.productos = const [],
  });

  int get unidades => productos.fold(0, (suma, p) => suma + p.cantidad);

  OrdenComercio conEstado(EstadoOrden nuevo) => OrdenComercio(
        id: id,
        numero: numero,
        cliente: cliente,
        estado: nuevo,
        tipoEntrega: tipoEntrega,
        total: total,
        creadoEn: creadoEn,
        productos: productos,
      );
}

/// Las cifras del Home del comercio.
class TotalesOrdenes {
  /// Total de las órdenes completadas hoy (recogida o entregada).
  final int ventasHoy;

  /// Órdenes que aún no terminan.
  final int pedidosActivos;

  const TotalesOrdenes({this.ventasHoy = 0, this.pedidosActivos = 0});
}

/// Lo que muestra el Home del comercio: las cifras y sus órdenes recientes.
class ResumenOrdenesComercio {
  final TotalesOrdenes totales;
  final List<OrdenComercio> recientes;

  const ResumenOrdenesComercio({
    this.totales = const TotalesOrdenes(),
    this.recientes = const [],
  });
}
