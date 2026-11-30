import 'package:smartcart/features/orders/domain/entities/estado_orden.dart';
import 'package:smartcart/features/ubicacion/domain/entities/ubicacion.dart';

/// HU-22: una orden con entrega "Lista para recoger" que todavía no tiene
/// repartidor. Es lo que ve el repartidor en "Pedidos disponibles".
class SolicitudEntrega {
  final String idOrden;
  final int numero;
  final String comercio;
  final String direccionComercio;
  final String? direccionEntrega;

  /// Entre el comercio y el cliente; `null` si alguno no tiene ubicación.
  final double? distanciaM;

  /// Lo que gana el repartidor por el viaje (COP). La calcula la base.
  final int tarifa;
  final int productos;

  const SolicitudEntrega({
    required this.idOrden,
    required this.numero,
    required this.comercio,
    required this.direccionComercio,
    this.direccionEntrega,
    this.distanciaM,
    required this.tarifa,
    this.productos = 0,
  });
}

/// HU-22: la entrega que el repartidor aceptó y todavía no termina
/// (pantalla "Ruta en curso").
class EntregaEnCurso {
  final String idOrden;
  final int numero;

  /// "Lista para recoger" (va hacia el comercio) o "En camino" (va hacia el
  /// cliente).
  final EstadoOrden estado;
  final int total;
  final int productos;
  final int tarifa;
  final DateTime asignadaEn;
  final DateTime? recogidaEn;

  final String comercio;
  final String comercioDireccion;
  final String? comercioTelefono;
  final Ubicacion? comercioUbicacion;

  final String cliente;
  final String? clienteTelefono;
  final String? direccionEntrega;
  final Ubicacion? ubicacionEntrega;
  final double? distanciaM;

  const EntregaEnCurso({
    required this.idOrden,
    required this.numero,
    required this.estado,
    required this.total,
    this.productos = 0,
    required this.tarifa,
    required this.asignadaEn,
    this.recogidaEn,
    required this.comercio,
    required this.comercioDireccion,
    this.comercioTelefono,
    this.comercioUbicacion,
    required this.cliente,
    this.clienteTelefono,
    this.direccionEntrega,
    this.ubicacionEntrega,
    this.distanciaM,
  });

  /// Ya recogió el pedido y va hacia el cliente.
  bool get enCamino => estado == EstadoOrden.enCamino;
}

/// HU-22 · escenario 3: lo que muestra "¡Entrega completada!".
class EntregaFinalizada {
  final int numero;
  final int tarifa;
  final int total;

  /// Desde que aceptó la solicitud hasta que entregó.
  final int minutos;
  final String? direccionEntrega;
  final DateTime entregadaEn;

  /// Puntos Smart que ganó por esta entrega.
  final int puntos;

  const EntregaFinalizada({
    required this.numero,
    required this.tarifa,
    required this.total,
    required this.minutos,
    this.direccionEntrega,
    required this.entregadaEn,
    this.puntos = 0,
  });
}

/// HU-22: "Resumen de hoy" del Home del repartidor.
class ResumenRepartidor {
  final int entregas;
  final int ganancias;
  final double distanciaM;

  /// `null` si todavía no tiene calificaciones (HU-25).
  final double? calificacion;
  final int calificaciones;

  /// Propinas de los clientes hoy y total de Puntos Smart del repartidor.
  final int propinas;
  final int puntosSmart;

  const ResumenRepartidor({
    this.entregas = 0,
    this.ganancias = 0,
    this.distanciaM = 0,
    this.calificacion,
    this.calificaciones = 0,
    this.propinas = 0,
    this.puntosSmart = 0,
  });
}

/// HU-22: lo que necesita el Home del repartidor además de las solicitudes:
/// su resumen de hoy y la entrega que tiene en curso, si tiene una.
class PanelRepartidor {
  final ResumenRepartidor resumen;
  final EntregaEnCurso? enCurso;

  const PanelRepartidor({required this.resumen, this.enCurso});
}
