/// Nombres de tablas de Supabase usadas en el Sprint 1.
class SupabaseTables {
  const SupabaseTables._();

  static const usuario = 'usuario';
  static const rol = 'rol';
  static const usuarioRol = 'usuario_rol';
  static const perfilColaborador = 'perfil_colaborador';
  static const comercio = 'comercio';
  static const perfilRepartidor = 'perfil_repartidor';
  static const notificacion = 'notificacion';
  static const producto = 'producto';
  static const categoria = 'categoria';
  static const establecimientoSugerido = 'establecimiento_sugerido';

  // HU-11. Ver docs/sql/sprint2_hu11.sql
  static const precioProducto = 'precio_producto';
  static const historialPrecio = 'historial_precio';
  static const promocion = 'promocion';

  // HU-17. Ver docs/sql/sprint2_hu17.sql
  static const carritoItem = 'carrito_item';
  static const favoritoProducto = 'favorito_producto';
  static const favoritoComercio = 'favorito_comercio';

  // HU-13. Ver docs/sql/sprint2_hu13.sql
  static const reportePrecioIncorrecto = 'reporte_precio_incorrecto';

  // HU-19. Ver docs/sql/sprint3_hu19.sql
  static const ubicacionCliente = 'ubicacion_cliente';

  // HU-20 y HU-23. Ver docs/sql/sprint3_hu20_hu25.sql y sprint3_hu23.sql
  static const ordenItem = 'orden_item';
  static const ordenEstado = 'orden_estado';
}

/// Funciones (RPC) de la base. Ver docs/sql/sprint2_hu24.sql.
class SupabaseFunctions {
  const SupabaseFunctions._();

  /// HU-14: guarda el comercio de la cuenta con su latitud y longitud.
  static const fijarUbicacionComercio = 'fijar_ubicacion_comercio';

  /// HU-14: comercios aprobados con ubicación, de menor a mayor distancia.
  static const comerciosCercanos = 'comercios_cercanos';

  /// HU-19: guarda la ubicación y el radio del cliente, y los comercios
  /// aprobados dentro de ese radio. Ver docs/sql/sprint3_hu19.sql.
  static const guardarUbicacionCliente = 'guardar_ubicacion_cliente';
  static const comerciosEnRadio = 'comercios_en_radio';

  /// HU-18: cada producto del carrito con las ofertas del mismo producto en
  /// comercios aprobados. Ver docs/sql/sprint3_hu18.sql.
  static const ofertasDelCarrito = 'ofertas_del_carrito';

  /// HU-28: las cifras del panel del administrador, solo para él.
  /// Ver docs/sql/sprint3_hu28.sql.
  static const estadisticasPanel = 'estadisticas_panel';

  /// HU-21: las órdenes del comercio, el cambio de estado y las cifras de su
  /// Home. Ver docs/sql/sprint3_hu21.sql.
  static const ordenesDeMiComercio = 'ordenes_de_mi_comercio';
  static const cambiarEstadoOrden = 'cambiar_estado_orden';
  static const resumenOrdenesComercio = 'resumen_ordenes_comercio';

  /// HU-14: guarda un reporte de precio pendiente si el colaborador está en
  /// el establecimiento.
  static const enviarReportePrecio = 'enviar_reporte_precio';

  /// HU-17: suma un producto al carrito (o su cantidad, si ya está) y
  /// devuelve la cantidad que queda.
  static const agregarAlCarrito = 'agregar_al_carrito';

  /// HU-17: el carrito del cliente, con los datos del producto y del comercio.
  static const miCarrito = 'mi_carrito';

  /// HU-17: favoritos del cliente, del más reciente al más antiguo.
  static const misFavoritosProductos = 'mis_favoritos_productos';
  static const misFavoritosComercios = 'mis_favoritos_comercios';

  /// HU-17: productos y comercios aprobados para que el cliente los explore.
  static const explorarProductos = 'explorar_productos';
  static const explorarComercios = 'explorar_comercios';

  /// HU-08: el repartidor aprobado cambia su disponibilidad (en línea o no).
  /// Ver docs/sql/perfiles_reales.sql.
  static const cambiarDisponibilidad = 'cambiar_disponibilidad';

  /// HU-13: guarda un reporte pendiente del precio vigente de un producto.
  /// Devuelve `registrado` o `ya_reportado`.
  static const reportarPrecioIncorrecto = 'reportar_precio_incorrecto';

  /// HU-14: los reportes del colaborador con sesión iniciada, del más
  /// reciente al más antiguo y de cualquier estado.
  static const misReportes = 'mis_reportes';

  /// HU-15: reportes de otros colaboradores que esperan una confirmación, los
  /// de mi comercio que espera confirmar o corregir, y las tres acciones.
  /// Ver docs/sql/sprint3_hu15_hu16.sql.
  static const reportesPorConfirmar = 'reportes_por_confirmar';
  static const reportesDeMiComercio = 'reportes_de_mi_comercio';
  static const confirmarReporteColaborador = 'confirmar_reporte_colaborador';
  static const confirmarReporteComercio = 'confirmar_reporte_comercio';
  static const corregirReporteComercio = 'corregir_reporte_comercio';

  /// HU-16: puntos, nivel y reputación del colaborador, y su historial de
  /// puntos del más reciente al más antiguo.
  static const resumenPuntos = 'resumen_puntos';
  static const misMovimientosPuntos = 'mis_movimientos_puntos';

  /// HU-26: los incentivos que se pueden canjear, el canje y el historial de
  /// canjes del colaborador. Ver docs/sql/sprint3_hu26.sql.
  static const incentivosDisponibles = 'incentivos_disponibles';
  static const canjearIncentivo = 'canjear_incentivo';
  static const misCanjes = 'mis_canjes';

  /// Ofertas reales del Home y de la pestaña "Ofertas" del cliente. Ver
  /// docs/sql/sprint3_ofertas_home.sql.
  static const ofertasCerca = 'ofertas_cerca';

  /// HU-27: la bandeja de reportes disputados o sospechosos del administrador
  /// y sus acciones. Ver docs/sql/sprint3_hu27.sql.
  static const reportesAModerar = 'reportes_a_moderar';
  static const moderarReporte = 'moderar_reporte';
  static const revisarReporteIncorrecto = 'revisar_reporte_incorrecto';

  /// El administrador configura los incentivos canjeables. Ver
  /// docs/sql/extras_incentivos_admin.sql.
  static const incentivosAdmin = 'incentivos_admin';
  static const guardarIncentivo = 'guardar_incentivo';

  /// Quejas y reclamos. Ver docs/sql/extras_quejas.sql.
  static const crearQueja = 'crear_queja';
  static const misQuejas = 'mis_quejas';
  static const quejasAdmin = 'quejas_admin';
  static const gestionarQueja = 'gestionar_queja';

  /// Misiones del colaborador. Ver docs/sql/extras_misiones.sql.
  static const misionesColaborador = 'misiones_colaborador';

  /// Ajustes de cuenta y del negocio. Ver docs/sql/extras_ajustes.sql.
  static const actualizarMiPerfil = 'actualizar_mi_perfil';
  static const actualizarMiComercio = 'actualizar_mi_comercio';
  static const misAvisosActivos = 'mis_avisos_activos';
  static const guardarAvisosActivos = 'guardar_avisos_activos';

  /// Referir a un amigo. Ver docs/sql/extras_referidos.sql.
  static const miCodigoReferido = 'mi_codigo_referido';
  static const usarCodigoReferido = 'usar_codigo_referido';
  static const misReferidos = 'mis_referidos';

  /// Chat, propina y puntos del repartidor. Ver docs/sql/extras_repartidor.sql.
  static const mensajesEntrega = 'mensajes_entrega';
  static const enviarMensajeEntrega = 'enviar_mensaje_entrega';
  static const dejarPropina = 'dejar_propina';
  static const propinaOrden = 'propina_orden';

  /// HU-20: la vista previa de la compra (cada producto con su comercio y el
  /// precio de hoy), la confirmación (una orden por comercio) y las órdenes
  /// del cliente. Ver docs/sql/sprint3_hu20_hu25.sql.
  static const previsualizarCompra = 'previsualizar_compra';
  static const confirmarCompra = 'confirmar_compra';
  static const misOrdenes = 'mis_ordenes';

  /// HU-23: órdenes "En curso" o del "Historial", cuántas hay en curso, el
  /// detalle de una orden y la confirmación de la recogida o la recepción.
  /// Ver docs/sql/sprint3_hu23.sql.
  static const ordenesCliente = 'ordenes_cliente';
  static const ordenesEnCurso = 'ordenes_en_curso';
  static const detalleOrden = 'detalle_orden';
  static const confirmarRecepcion = 'confirmar_recepcion';

  /// HU-23: token de Firebase del teléfono para las notificaciones push.
  static const registrarDispositivo = 'registrar_dispositivo';
  static const quitarDispositivo = 'quitar_dispositivo';

  /// HU-22: las solicitudes de entrega, aceptarlas, la entrega en curso,
  /// recogerla y entregarla, el resumen de hoy del repartidor y el código
  /// que ve el cliente. Ver docs/sql/sprint3_hu22.sql.
  static const solicitudesEntrega = 'solicitudes_entrega';
  static const aceptarEntrega = 'aceptar_entrega';
  static const entregaEnCurso = 'entrega_en_curso';
  static const confirmarRecogidaEntrega = 'confirmar_recogida_entrega';
  static const confirmarEntrega = 'confirmar_entrega';
  static const resumenRepartidorHoy = 'resumen_repartidor_hoy';
  static const codigoEntrega = 'codigo_entrega';

  /// HU-25: califica al comercio o al repartidor de una orden completada y
  /// devuelve su promedio y su total de calificaciones.
  static const calificarOrden = 'calificar_orden';

  /// HU-24: aprueba o rechaza una solicitud y notifica al solicitante en una
  /// sola transacción.
  static const decidirSolicitud = 'decidir_solicitud';

  /// HU-11: total de productos, valor del stock y productos con stock bajo
  /// de un comercio. Ver docs/sql/sprint2_hu11.sql.
  static const resumenCatalogo = 'resumen_catalogo';

  /// HU-12: búsqueda del cliente con rango de precios y establecimientos.
  /// Ver docs/sql/sprint2_hu12.sql.
  static const buscarProductos = 'buscar_productos';

  /// HU-12: un producto con el precio de cada establecimiento.
  static const preciosDeProducto = 'precios_de_producto';
}

/// Buckets de Supabase Storage. Ver docs/sql/sprint2_hu11.sql y
/// docs/sql/sprint2_hu14.sql.
class SupabaseBuckets {
  const SupabaseBuckets._();

  /// HU-11: fotos de productos, en la carpeta `<id_comercio>/`.
  static const productos = 'productos';

  /// HU-14: fotos de las etiquetas de precio, en `<id_usuario>/<archivo>`.
  static const reportes = 'reportes';
}

/// Columnas que usa la autenticación. Las confirmamos contra
/// `information_schema.columns` del proyecto de Supabase (octubre de 2026).
class SupabaseColumns {
  const SupabaseColumns._();

  // usuario
  static const usuarioId = 'id_usuario';
  static const usuarioNombre = 'nombre';
  static const usuarioCorreo = 'correo';
  static const usuarioTelefono = 'telefono';
  static const usuarioDescripcion = 'descripcion';
  static const usuarioCalificacion = 'calificacion_promedio';
  static const usuarioTotalCalificaciones = 'total_calificaciones';
  static const usuarioFechaRegistro = 'fecha_registro';

  // rol
  static const rolId = 'id_rol';
  static const rolCodigo = 'codigo';

  // usuario_rol
  static const usuarioRolUsuario = 'id_usuario';
  static const usuarioRolRol = 'id_rol';

  // perfil_colaborador: las políticas exigen estos valores iniciales
  static const colaboradorUsuario = 'id_usuario';
  static const colaboradorPuntos = 'puntos_saldo';
  static const colaboradorNivel = 'nivel';
  static const colaboradorReputacion = 'reputacion';

  // perfil_repartidor (HU-08): la crea el registro con estado 'pendiente'
  static const repartidorUsuario = 'id_usuario';
  static const repartidorEstado = 'estado';
  static const repartidorDisponible = 'disponible';
  static const repartidorCreadoEn = 'creado_en';
  static const repartidorMotivoRechazo = 'motivo_rechazo';

  // comercio (HU-07). Ver docs/sql/sprint2_hu06_07_08.sql
  static const comercioId = 'id_comercio';
  static const comercioUsuario = 'id_usuario';
  static const comercioNombre = 'nombre';
  static const comercioTelefono = 'telefono';
  static const comercioDireccion = 'direccion';
  static const comercioCiudad = 'ciudad';
  static const comercioHoraApertura = 'hora_apertura';
  static const comercioHoraCierre = 'hora_cierre';
  static const comercioServicio = 'tipo_servicio';
  static const comercioEstado = 'estado';
  static const comercioMotivoRechazo = 'motivo_rechazo';
  static const comercioCreadoEn = 'creado_en';

  // notificacion (HU-24). Ver docs/sql/sprint2_hu24.sql
  static const notificacionId = 'id_notificacion';
  static const notificacionUsuario = 'id_usuario';
  static const notificacionTitulo = 'titulo';
  static const notificacionMensaje = 'mensaje';
  static const notificacionLeida = 'leida';
  static const notificacionCreadoEn = 'creado_en';

  // producto (HU-10). Ver docs/sql/sprint2_hu10.sql
  static const productoId = 'id_producto';
  static const productoComercio = 'id_comercio';
  static const productoCategoria = 'id_categoria';
  static const productoNombre = 'nombre';
  static const productoMarca = 'marca';
  static const productoCodigoBarras = 'codigo_barras';
  static const productoCreadoEn = 'creado_en';
  static const productoStock = 'stock';
  static const productoFotoUrl = 'foto_url';

  // resumen_catalogo() (HU-11)
  static const resumenTotal = 'total_productos';
  static const resumenValorStock = 'valor_stock';
  static const resumenBajoStock = 'bajo_stock';

  // buscar_productos() y precios_de_producto() (HU-12)
  static const busquedaClave = 'clave';
  static const busquedaNombre = 'nombre';
  static const busquedaMarca = 'marca';
  static const busquedaCodigo = 'codigo_barras';
  static const busquedaCategoria = 'categoria';
  static const busquedaFoto = 'foto_url';
  static const busquedaPrecioMin = 'precio_min';
  static const busquedaPrecioMax = 'precio_max';
  static const busquedaEstablecimientos = 'establecimientos';
  static const ofertaProducto = 'id_producto';
  static const ofertaComercio = 'comercio';
  static const ofertaDireccion = 'direccion';
  static const ofertaCiudad = 'ciudad';
  static const ofertaPrecio = 'precio';
  static const ofertaPrecioNormal = 'precio_normal';
  static const ofertaEnPromocion = 'en_promocion';
  static const ofertaDisponible = 'disponible';
  static const ofertaFuente = 'fuente';
  static const ofertaActualizadoEn = 'actualizado_en';

  // Columnas propias de ofertas_del_carrito (HU-18); las demás son las de
  // precios_de_producto y comercios_cercanos.
  static const ofertaCarritoLinea = 'id_linea';
  static const ofertaCarritoComercio = 'id_comercio';
  static const ofertaCalificacion = 'calificacion';
  static const ofertaTotalCalificaciones = 'total_calificaciones';

  // Claves del JSON que devuelve estadisticas_panel (HU-28)
  static const estadisticaUsuariosPorRol = 'usuarios_por_rol';
  static const estadisticaComerciosPorEstado = 'comercios_por_estado';
  static const estadisticaRepartidoresAprobados = 'repartidores_aprobados';
  static const estadisticaRepartidoresEnLinea = 'repartidores_en_linea';
  static const estadisticaSolicitudesComercio = 'solicitudes_comercio';
  static const estadisticaSolicitudesRepartidor = 'solicitudes_repartidor';
  static const estadisticaReportesPendientes = 'reportes_precio_pendientes';
  static const estadisticaOrdenes = 'ordenes';
  static const estadisticaOrdenesHoy = 'hoy';
  static const estadisticaOrdenesPorEstado = 'por_estado';

  // categoria (HU-10)
  static const categoriaId = 'id_categoria';
  static const categoriaNombre = 'nombre';

  // comercio: ubicación (HU-14). Ver docs/sql/sprint2_hu14.sql
  static const comercioLatitud = 'latitud';
  static const comercioLongitud = 'longitud';

  // Columnas que devuelven comercios_cercanos (HU-14) y comercios_en_radio
  // (HU-19)
  static const cercanoDistancia = 'distancia_m';

  // ubicacion_cliente (HU-19)
  static const ubicacionClienteLatitud = 'latitud';
  static const ubicacionClienteLongitud = 'longitud';
  static const ubicacionClienteDireccion = 'direccion';
  static const ubicacionClienteRadio = 'radio_m';

  // Columnas que devuelve mis_reportes (HU-14)
  static const misReporteId = 'id_reporte';
  static const misReporteProducto = 'producto';
  static const misReporteComercio = 'comercio';
  static const misReportePrecio = 'precio';
  static const misReportePromocion = 'precio_promocional';
  static const misReporteAgotado = 'agotado';
  static const misReporteEstado = 'estado';
  static const misReporteCreadoEn = 'creado_en';
  // ...y desde la HU-15
  static const misReporteMotivo = 'motivo';
  static const misReporteRequiereConfirmacion = 'requiere_confirmacion';

  // Columnas que devuelven reportes_por_confirmar y reportes_de_mi_comercio
  // (HU-15). El id, el producto, el comercio, el precio, la fecha y el motivo
  // se llaman como en mis_reportes.
  static const porConfirmarPrecioActual = 'precio_actual';

  // Columnas que devuelven resumen_puntos y mis_movimientos_puntos (HU-16)
  static const resumenSaldo = 'puntos_saldo';
  static const resumenAcumulados = 'puntos_acumulados';
  static const resumenNivel = 'nivel';
  static const resumenReputacion = 'reputacion';
  static const movimientoId = 'id_movimiento';
  static const movimientoPuntos = 'puntos';
  static const movimientoTipo = 'tipo';
  static const movimientoMotivo = 'motivo';
  static const movimientoCreadoEn = 'creado_en';

  // Columnas que devuelve ofertas_cerca (ofertas del Home del cliente)
  static const ofertaHomeClave = 'clave';
  static const ofertaHomeProducto = 'id_producto';
  static const ofertaHomeNombre = 'nombre';
  static const ofertaHomeMarca = 'marca';
  static const ofertaHomeCategoria = 'categoria';
  static const ofertaHomeFoto = 'foto_url';
  static const ofertaHomeComercioId = 'id_comercio';
  static const ofertaHomeComercio = 'comercio';
  static const ofertaHomePrecio = 'precio';
  static const ofertaHomePrecioNormal = 'precio_normal';
  static const ofertaHomeDistancia = 'distancia_m';

  // Columnas que devuelven incentivos_disponibles, canjear_incentivo y
  // mis_canjes (HU-26)
  static const incentivoId = 'id_incentivo';
  static const incentivoNombre = 'nombre';
  static const incentivoDescripcion = 'descripcion';
  static const incentivoCosto = 'costo_puntos';
  static const incentivoActivo = 'activo';

  // Columnas que devuelven mis_quejas y quejas_admin
  static const quejaId = 'id_queja';
  static const quejaAsunto = 'asunto';
  static const quejaDescripcion = 'descripcion';
  static const quejaEstado = 'estado';
  static const quejaRespuesta = 'respuesta';
  static const quejaAutor = 'autor';
  static const quejaCreadoEn = 'creado_en';

  // Columnas que devuelve misiones_colaborador
  static const misionIdProducto = 'id_producto';
  static const misionProducto = 'producto';
  static const misionIdComercio = 'id_comercio';
  static const misionComercio = 'comercio';
  static const misionMotivo = 'motivo';
  static const misionPuntos = 'puntos';

  // Columnas que devuelve mis_referidos
  static const referidoNombre = 'nombre';
  static const referidoPuntos = 'puntos';
  static const referidoCreadoEn = 'creado_en';
  static const canjeId = 'id_canje';
  static const canjeNombre = 'nombre';
  static const canjePuntos = 'puntos';
  static const canjeSaldoNuevo = 'saldo_nuevo';
  static const canjeCreadoEn = 'creado_en';

  // Columnas que devuelve reportes_a_moderar (HU-27)
  static const moderacionTipo = 'tipo';
  static const moderacionId = 'id_reporte';
  static const moderacionProducto = 'producto';
  static const moderacionComercio = 'comercio';
  static const moderacionPrecio = 'precio';
  static const moderacionPrecioActual = 'precio_actual';
  static const moderacionMotivo = 'motivo';
  static const moderacionCreadoEn = 'creado_en';

  // Columnas que devuelve previsualizar_compra (HU-20)
  static const lineaProducto = 'id_producto';
  static const lineaNombre = 'nombre';
  static const lineaMarca = 'marca';
  static const lineaCantidad = 'cantidad';
  static const lineaComercioId = 'id_comercio';
  static const lineaComercio = 'comercio';
  static const lineaServicio = 'tipo_servicio';
  static const lineaPrecio = 'precio';
  static const lineaDisponible = 'disponible';
  /// Domicilio contraentrega si el cliente pide entrega (null si el
  /// comercio no la ofrece o el cliente no ha guardado su ubicación).
  static const lineaDomicilio = 'domicilio';

  // Columnas que devuelve confirmar_compra (HU-20)
  static const compraOrdenId = 'id_orden';
  static const compraOrdenNumero = 'numero';
  static const compraComercioId = 'id_comercio';
  static const compraComercio = 'comercio';
  static const compraTipoEntrega = 'tipo_entrega';
  static const compraTotal = 'total';
  static const compraDomicilio = 'domicilio';

  // Columnas que devuelve mis_ordenes (HU-20 y HU-25)
  static const ordenId = 'id_orden';
  static const ordenNumero = 'numero';
  static const ordenComercio = 'comercio';
  static const ordenEstado = 'estado';
  static const ordenTipoEntrega = 'tipo_entrega';
  static const ordenTotal = 'total';
  static const ordenCreadoEn = 'creado_en';
  static const ordenTieneRepartidor = 'tiene_repartidor';
  static const ordenCalificadaComercio = 'calificada_comercio';
  static const ordenCalificadaRepartidor = 'calificada_repartidor';
  /// Lo devuelven ordenes_cliente y detalle_orden (HU-23).
  static const ordenDomicilio = 'domicilio';

  // Columnas propias de ordenes_de_mi_comercio y claves de
  // resumen_ordenes_comercio (HU-21).
  static const ordenCliente = 'cliente';
  static const ordenProductos = 'productos';
  static const ordenPrecioUnitario = 'precio_unitario';
  static const resumenVentasHoy = 'ventas_hoy';
  static const resumenPedidosActivos = 'pedidos_activos';

  // Columnas extra de ordenes_cliente y detalle_orden (HU-23).
  static const ordenActualizadoEn = 'actualizado_en';
  static const ordenCerradaEn = 'cerrada_en';
  static const ordenDireccionEntrega = 'direccion_entrega';
  static const ordenComercioDireccion = 'comercio_direccion';
  static const ordenComercioCiudad = 'comercio_ciudad';
  static const ordenComercioLatitud = 'comercio_latitud';
  static const ordenComercioLongitud = 'comercio_longitud';

  // Columnas de las funciones de entregas (HU-22)
  static const entregaComercio = 'comercio';
  static const entregaComercioDireccion = 'comercio_direccion';
  static const entregaComercioTelefono = 'comercio_telefono';
  static const entregaDistancia = 'distancia_m';
  static const entregaTarifa = 'tarifa';
  static const entregaAsignadaEn = 'asignada_en';
  static const entregaRecogidaEn = 'recogida_en';
  static const entregaCliente = 'cliente';
  static const entregaClienteTelefono = 'cliente_telefono';
  static const entregaLatitud = 'latitud_entrega';
  static const entregaLongitud = 'longitud_entrega';
  static const entregaMinutos = 'minutos';
  static const entregaEntregadaEn = 'entregada_en';
  static const resumenEntregas = 'entregas';
  static const resumenGanancias = 'ganancias';
  static const resumenCalificacion = 'calificacion';
  static const resumenCalificaciones = 'calificaciones';
  static const resumenPropinas = 'propinas';
  static const resumenPuntosSmart = 'puntos_smart';
  static const entregaPuntos = 'puntos';

  // Columnas que devuelve mensajes_entrega
  static const mensajeId = 'id_mensaje';
  static const mensajeMio = 'mio';
  static const mensajeAutor = 'autor';
  static const mensajeTexto = 'texto';
  static const mensajeCreadoEn = 'creado_en';

  // orden_item (HU-20) y orden_estado (HU-23).
  static const itemOrden = 'id_orden';
  static const itemNombre = 'nombre';
  static const itemMarca = 'marca';
  static const itemCantidad = 'cantidad';
  static const itemPrecioUnitario = 'precio_unitario';
  static const ordenEstadoOrden = 'id_orden';
  static const ordenEstadoEstado = 'estado';
  static const ordenEstadoCreadoEn = 'creado_en';

  // Columnas que devuelve calificar_orden (HU-25)
  static const calificacionPromedio = 'promedio';
  static const calificacionTotal = 'total';

  // carrito_item y favoritos (HU-17)
  static const carritoUsuario = 'id_usuario';
  static const carritoProducto = 'id_producto';
  static const carritoCantidad = 'cantidad';
  static const favoritoUsuario = 'id_usuario';
  static const favoritoProductoId = 'id_producto';
  static const favoritoComercioId = 'id_comercio';

  // Columnas que devuelven las funciones de HU-17 (producto con comercio)
  static const filaCategoria = 'categoria';
  static const filaComercio = 'comercio';
  static const filaCantidad = 'cantidad';

  // establecimiento_sugerido (HU-14)
  static const sugeridoColaborador = 'id_colaborador';
  static const sugeridoNombre = 'nombre';
  static const sugeridoDireccion = 'direccion';
  static const sugeridoCiudad = 'ciudad';
  static const sugeridoLatitud = 'latitud';
  static const sugeridoLongitud = 'longitud';

  // precio_producto (HU-11). Ver docs/sql/sprint2_hu11.sql
  static const precioProducto = 'id_producto';
  static const precioValor = 'precio';
  static const precioDisponible = 'disponible';
  static const precioFuente = 'fuente';
  static const precioActualizadoEn = 'actualizado_en';

  // historial_precio (HU-11): lo escribe un trigger, la app solo lo lee
  static const historialId = 'id_historial';
  static const historialProducto = 'id_producto';
  static const historialPrecio = 'precio';
  static const historialDisponible = 'disponible';
  static const historialFuente = 'fuente';
  static const historialRegistradoEn = 'registrado_en';

  // promocion (HU-11): una por producto
  static const promocionId = 'id_promocion';
  static const promocionProducto = 'id_producto';
  static const promocionPrecio = 'precio_promocional';
  static const promocionInicio = 'fecha_inicio';
  static const promocionFin = 'fecha_fin';
  static const promocionActualizadoEn = 'actualizado_en';
}
