import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/routes/app_navigation.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/ajustes/presentation/pages/ajustes_cuenta_page.dart';
import 'package:smartcart/features/orders/domain/entities/orden_comercio.dart';
import 'package:smartcart/features/orders/presentation/bloc/resumen_ordenes_bloc.dart';
import 'package:smartcart/features/admin/admin.dart';
import 'package:smartcart/features/auth/domain/entities/profile.dart';
import 'package:smartcart/features/cart/presentation/bloc/carrito_bloc.dart';
import 'package:smartcart/features/cliente/cliente.dart';
import 'package:smartcart/features/cliente/presentation/cliente_blocs.dart';
import 'package:smartcart/features/colaborador/colaborador.dart';
import 'package:smartcart/features/comercio/comercio.dart';
import 'package:smartcart/features/comercio/domain/entities/comercio.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_bloc.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_event.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_state.dart';
import 'package:smartcart/features/comercio/presentation/widgets/comercio_gate.dart';
import 'package:smartcart/core/pagination/paginated_bloc.dart';
import 'package:smartcart/features/reportes/domain/entities/mi_reporte.dart';
import 'package:smartcart/features/repartidor/presentation/bloc/disponibilidad_bloc.dart';
import 'package:smartcart/features/repartidor/repartidor.dart';
import 'package:smartcart/features/session/ui/bloc/session_bloc.dart';
import 'package:smartcart/features/auth/domain/entities/collaborator_stats.dart';
import 'package:smartcart/features/session/ui/bloc/session_event.dart';
import 'package:smartcart/features/session/ui/bloc/session_state.dart';
import 'package:smartcart/features/estadisticas/presentation/bloc/estadisticas_bloc.dart';
import 'package:smartcart/core/ui/aviso_ui.dart';
import 'package:smartcart/features/entregas/domain/entities/entrega.dart';
import 'package:smartcart/features/entregas/presentation/bloc/panel_repartidor_bloc.dart';
import 'package:smartcart/features/entregas/presentation/repartidor_blocs.dart';
import 'package:smartcart/features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'package:smartcart/features/puntos/domain/entities/resumen_puntos.dart';
import 'package:smartcart/features/busqueda/domain/usecases/get_detalle_producto_usecase.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/puntos/presentation/bloc/resumen_puntos_bloc.dart';

/// Aloja el Home y el Perfil del perfil con el que entró la persona y alterna
/// entre ellos según la pestaña tocada. Las demás pestañas no tienen pantalla
/// todavía. Recibe quién es la persona ya autenticada y se encarga de cerrar
/// la sesión.
///
/// Guarda su propia copia del perfil porque puede cambiar mientras está
/// abierto: al activar el modo Colaborador (HU-06) se agrega ese rol.
class RolShell extends StatefulWidget {
  final UserRole rol;
  final Profile profile;

  /// HU-14: crea la lista de los últimos reportes del colaborador para su
  /// Home. Sin ella (por ejemplo en las pruebas de navegación) el Home
  /// muestra el historial vacío.
  final PaginatedBloc<MiReporte> Function()? crearMisReportes;

  /// HU-17: crea el carrito y los favoritos del cliente. Sin él (por ejemplo
  /// en las pruebas de navegación) la pestaña del carrito avisa que la
  /// pantalla no está disponible.
  final ClienteBlocs Function()? crearCliente;

  /// HU-28: crea las estadísticas del panel del administrador. Sin él el
  /// panel muestra "No hay información disponible".
  final EstadisticasBloc Function()? crearEstadisticas;

  /// HU-22: crea el panel y los pedidos disponibles del repartidor. Sin él
  /// (por ejemplo en las pruebas de navegación) el Home muestra la lista
  /// vacía.
  final RepartidorBlocs Function()? crearRepartidor;
  /// HU-21: crea las cifras y las órdenes recientes del Home del comercio.
  final ResumenOrdenesBloc Function()? crearResumenOrdenes;

  /// HU-16 y HU-26: crea el resumen de puntos del colaborador (con los
  /// acumulados, de donde sale el nivel). Sin él la tarjeta usa los datos del
  /// perfil.
  final ResumenPuntosBloc Function()? crearResumenPuntos;

  /// Las ofertas reales del Home del cliente, de una categoría (`null` =
  /// todas). Sin él el Home dice que no hay ofertas.
  final PaginatedBloc<OfertaCercana> Function(String? categoria)? crearOfertas;

  const RolShell({
    super.key,
    required this.rol,
    required this.profile,
    this.crearMisReportes,
    this.crearCliente,
    this.crearEstadisticas,
    this.crearRepartidor,
    this.crearResumenOrdenes,
    this.crearResumenPuntos,
    this.crearOfertas,
  });

  @override
  State<RolShell> createState() => _RolShellState();
}

class _RolShellState extends State<RolShell> {
  bool _enPerfil = false;
  late Profile _profile = widget.profile;

  /// HU-14: últimos reportes del colaborador. Se crea y se cierra aquí, y se
  /// recarga al volver del flujo de reporte para que el nuevo aparezca.
  PaginatedBloc<MiReporte>? _misReportes;

  /// HU-17: el carrito y los favoritos del cliente. Se crean y se cierran
  /// aquí; las pantallas del cliente los reciben como argumento de la ruta.
  ClienteBlocs? _cliente;

  /// HU-28: las cifras del panel. Se vuelven a consultar cada vez que se
  /// abre el panel o se vuelve a él.
  EstadisticasBloc? _estadisticas;

  /// HU-22: el panel y los pedidos del repartidor. Se crean la primera vez
  /// que se muestra su Home (ya aprobado) y se cierran aquí.
  RepartidorBlocs? _repartidor;
  /// HU-21: el resumen de órdenes del comercio. Se vuelve a consultar cada
  /// vez que se abre su Home o se vuelve a él.
  ResumenOrdenesBloc? _resumenOrdenes;

  /// HU-16 y HU-26: puntos del colaborador; se releen junto con el perfil.
  ResumenPuntosBloc? _resumenPuntos;

  /// Las ofertas del Home del cliente y la categoría que las filtra.
  PaginatedBloc<OfertaCercana>? _ofertas;
  String? _categoriaOfertas;

  @override
  void initState() {
    super.initState();
    _misReportes = widget.crearMisReportes?.call()?..add(PaginatedStarted());
    _cliente = widget.crearCliente?.call()?..iniciar();
    _estadisticas = widget.crearEstadisticas?.call();
    _consultarEstadisticas();
    _resumenOrdenes = widget.crearResumenOrdenes?.call();
    _consultarOrdenes();
    _resumenPuntos = widget.crearResumenPuntos?.call()
      ?..add(ResumenPuntosStarted());
    _ofertas = widget.crearOfertas?.call(null)?..add(PaginatedStarted());
  }

  /// Al elegir otra categoría se piden de nuevo las ofertas.
  void _cambiarCategoria(String? categoria) {
    final crear = widget.crearOfertas;
    if (crear == null) return;
    final anterior = _ofertas;
    setState(() {
      _categoriaOfertas = categoria;
      _ofertas = crear(categoria)..add(PaginatedStarted());
    });
    anterior?.close();
  }

  void _recargarOfertas() => _ofertas?.add(PaginatedStarted());

  void _consultarOrdenes() =>
      _resumenOrdenes?.add(ResumenOrdenesSolicitado());

  void _consultarEstadisticas() =>
      _estadisticas?.add(EstadisticasSolicitadas());

  @override
  void dispose() {
    _misReportes?.close();
    _cliente?.cerrar();
    _estadisticas?.close();
    _repartidor?.cerrar();
    _resumenOrdenes?.close();
    _resumenPuntos?.close();
    _ofertas?.close();
    super.dispose();
  }

  RolTema get _tema => PerfilVisual.de(widget.rol).tema;

  String get _primerNombre {
    final partes = _profile.fullName.trim().split(RegExp(r'\s+'));
    return partes.first;
  }

  // Índice de la pestaña "Perfil" en la barra de cada rol.
  int get _tabPerfil => switch (_tema) {
        RolTema.cliente => 3,
        RolTema.colaborador => 2,
        RolTema.repartidor => 2,
        RolTema.comercio => 4,
        RolTema.admin => 3,
      };

  /// Pestaña "Aprobar" del administrador (HU-24).
  static const _tabAprobarAdmin = 1;

  /// Pestaña "Orden" del comercio (HU-21).
  static const _tabOrdenesComercio = 1;

  /// Pestaña "Catálogo" del comercio (HU-10).
  static const _tabCatalogoComercio = 2;

  /// Pestaña "Reportar Precio" del colaborador (HU-14).
  static const _tabReportarColaborador = 1;

  /// Pestaña "Carrito" del cliente (HU-17).
  static const _tabCarritoCliente = 1;

  /// Pestaña "Ruta" del repartidor (HU-22).
  static const _tabRutaRepartidor = 1;

  /// Pestaña "Reportes" del administrador (HU-27).
  static const _tabReportesAdmin = 2;

  /// Pestaña "Comunidad" del comercio (HU-15).
  static const _tabComunidadComercio = 3;

  /// Pestaña "Historial" del cliente (HU-20 y HU-23).
  static const _tabHistorialCliente = 4;

  /// Pestaña "Ofertas" del cliente.
  static const _tabOfertasCliente = 2;

  void _onTab(int i) {
    if (_tema == RolTema.admin && i == _tabAprobarAdmin) {
      _abrirAprobaciones();
      return;
    }
    if (_tema == RolTema.admin && i == _tabReportesAdmin) {
      _abrirModeracion();
      return;
    }
    if (_tema == RolTema.comercio && i == _tabComunidadComercio) {
      _abrirReportesComunidad();
      return;
    }
    if (_tema == RolTema.cliente && i == _tabHistorialCliente) {
      _abrirOrdenes();
      return;
    }
    if (_tema == RolTema.cliente && i == _tabOfertasCliente) {
      _abrirOfertas();
      return;
    }
    if (_tema == RolTema.comercio && i == _tabOrdenesComercio) {
      _abrirOrdenesComercio();
      return;
    }
    if (_tema == RolTema.comercio && i == _tabCatalogoComercio) {
      _abrirCatalogo();
      return;
    }
    if (_tema == RolTema.colaborador && i == _tabReportarColaborador) {
      _abrirReportePrecio();
      return;
    }
    if (_tema == RolTema.cliente &&
        i == _tabCarritoCliente &&
        _cliente != null) {
      _abrirCarrito();
      return;
    }
    if (_tema == RolTema.repartidor &&
        i == _tabRutaRepartidor &&
        widget.crearRepartidor != null) {
      _abrirRuta();
      return;
    }
    final perfil = i == _tabPerfil;
    if (!perfil && i != 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
            const SnackBar(content: Text('Pantalla aún no disponible')));
      return;
    }
    setState(() => _enPerfil = perfil);
    if (!perfil) {
      _consultarEstadisticas();
      _consultarOrdenes();
    }
  }

  /// HU-06: abre el onboarding y, si la persona activó el modo, se queda con
  /// el perfil actualizado (ya con el rol colaborador).
  Future<void> _activarColaborador() async {
    final actualizado = await Navigator.of(context)
        .pushNamed<Profile>(AppRoutes.colaboradorOnboarding);
    if (actualizado != null && mounted) {
      setState(() => _profile = actualizado);
    }
  }

  /// HU-24: lista de comercios y repartidores pendientes de aprobación. Al
  /// volver, las cifras del panel (HU-28) reflejan las decisiones.
  Future<void> _abrirAprobaciones() async {
    await Navigator.of(context).pushNamed(AppRoutes.adminSolicitudes);
    if (mounted) _consultarEstadisticas();
  }

  /// HU-27: bandeja de reportes de precios por moderar. Al volver, las cifras
  /// del panel (HU-28) reflejan las decisiones.
  Future<void> _abrirModeracion() async {
    await Navigator.of(context).pushNamed(AppRoutes.adminModeracion);
    if (mounted) _consultarEstadisticas();
  }

  Future<void> _abrirMisiones() async {
    await Navigator.of(context).pushNamed(AppRoutes.misiones);
    if (!mounted) return;
    _recargarMisReportes();
    _actualizarPerfil();
  }

  Future<void> _abrirAjustesCuenta(Profile p) async {
    await Navigator.of(context).pushNamed(
      AppRoutes.ajustesCuenta,
      arguments: AjustesCuentaArgs(profile: p, tema: _tema),
    );
    if (!mounted) return;
    _actualizarPerfil();
  }

  Future<void> _abrirAjustesNegocio(Comercio comercio) async {
    await Navigator.of(context)
        .pushNamed(AppRoutes.ajustesNegocio, arguments: comercio);
    if (!mounted) return;
    context.read<ComercioBloc>().add(ComercioStarted());
  }

  Future<void> _abrirReferir() async {
    await Navigator.of(context).pushNamed(AppRoutes.referir);
    if (!mounted) return;
    _actualizarPerfil();
  }

  Future<void> _abrirAyuda() async {
    await Navigator.of(context).pushNamed(AppRoutes.ayuda, arguments: _tema);
  }

  Future<void> _abrirQuejas() async {
    await Navigator.of(context).pushNamed(AppRoutes.quejas, arguments: _tema);
  }

  Future<void> _abrirQuejasAdmin() async {
    await Navigator.of(context).pushNamed(AppRoutes.adminQuejas);
  }

  Future<void> _abrirIncentivosAdmin() async {
    await Navigator.of(context).pushNamed(AppRoutes.adminIncentivos);
  }

  /// HU-21: la lista de órdenes del comercio; al volver se releen las
  /// cifras.
  Future<void> _abrirOrdenesComercio() async {
    await Navigator.of(context).pushNamed(AppRoutes.ordenesComercio);
    if (mounted) _consultarOrdenes();
  }

  /// HU-21: el detalle de una orden reciente.
  Future<void> _abrirOrdenComercio(OrdenComercio orden) async {
    await Navigator.of(context)
        .pushNamed(AppRoutes.ordenComercioDetalle, arguments: orden);
    if (mounted) _consultarOrdenes();
  }

  /// HU-17: el carrito, la exploración y los favoritos del cliente. Las
  /// pantallas reciben el carrito y los favoritos como argumento de la ruta.
  void _abrirCarrito() =>
      Navigator.of(context).pushNamed(AppRoutes.carrito, arguments: _cliente);

  void _abrirExplorar() =>
      Navigator.of(context).pushNamed(AppRoutes.explorar, arguments: _cliente);

  /// HU-13: la búsqueda (HU-12) también recibe el carrito y los favoritos, para
  /// que su detalle pueda agregar al carrito y guardar favoritos.
  void _abrirBusqueda(String texto) {
    final cliente = _cliente;
    Navigator.of(context).pushNamed(
      AppRoutes.busqueda,
      arguments: cliente == null ? texto : ConBlocsDelCliente(texto, cliente),
    );
  }

  /// HU-18: comparación del carrito completo.
  void _abrirComparacion() => Navigator.of(context)
      .pushNamed(AppRoutes.comparacion, arguments: _cliente);

  /// HU-20: las órdenes del cliente (y desde ahí, calificarlas, HU-25).
  void _abrirOrdenes() => Navigator.of(context).pushNamed(AppRoutes.misOrdenes);

  /// HU-22: "Ruta en curso". Al volver se recargan el panel y los pedidos
  /// (la entrega pudo terminar).
  Future<void> _abrirRuta() async {
    await Navigator.of(context).pushNamed(AppRoutes.rutaEntrega);
    if (mounted) _repartidor?.cargar();
  }

  /// Las ofertas reales, con el carrito y los favoritos del cliente.
  void _abrirOfertas() =>
      Navigator.of(context).pushNamed(AppRoutes.ofertas, arguments: _cliente);

  /// Una oferta del Home abre el detalle de precios del producto (HU-13).
  void _abrirOferta(OfertaCercana oferta) {
    final cliente = _cliente;
    final consulta = ConsultaPorClave(oferta.clave);
    Navigator.of(context).pushNamed(
      AppRoutes.busquedaDetalle,
      arguments:
          cliente == null ? consulta : ConBlocsDelCliente(consulta, cliente),
    );
  }

  /// "Agregar" de una oferta del Home (HU-17); el aviso lo muestra el
  /// listener del carrito del Home.
  void _agregarOferta(OfertaCercana oferta) =>
      _cliente?.carrito.add(CarritoProductoAgregado(oferta.idProducto));

  /// HU-19: ubicación, radio y comercios cercanos del cliente.
  void _abrirMapa() => Navigator.of(context).pushNamed(AppRoutes.mapaComercios);

  void _abrirFavoritos() =>
      Navigator.of(context).pushNamed(AppRoutes.favoritos, arguments: _cliente);

  /// HU-14: primer paso del reporte de precio. Al volver (con o sin reporte
  /// enviado) se recarga el historial: es barato y evita mostrar uno viejo.
  Future<void> _abrirReportePrecio() async {
    await Navigator.of(context).pushNamed(AppRoutes.reporteEstablecimiento);
    if (!mounted) return;
    _recargarMisReportes();
    // HU-15/16: el reporte se revisa al instante y pudo dar puntos.
    _actualizarPerfil();
  }

  void _recargarMisReportes() => _misReportes?.add(PaginatedStarted());

  /// HU-14: historial completo de reportes del colaborador.
  Future<void> _abrirMisReportes() async {
    await Navigator.of(context).pushNamed(AppRoutes.misReportes);
    if (mounted) _recargarMisReportes();
  }

  /// HU-16: puntos, nivel, reputación e historial. Al volver se relee el
  /// perfil: los puntos pudieron cambiar desde que se abrió la sesión.
  Future<void> _abrirMisPuntos() async {
    await Navigator.of(context).pushNamed(AppRoutes.misPuntos);
    if (mounted) _actualizarPerfil();
  }

  /// HU-26: incentivos que se canjean por puntos. Al volver se relee el
  /// perfil: el saldo pudo bajar.
  Future<void> _abrirIncentivos() async {
    await Navigator.of(context).pushNamed(AppRoutes.incentivos);
    if (mounted) _actualizarPerfil();
  }

  /// HU-15: reportes de otras personas que esperan confirmación.
  Future<void> _abrirPorConfirmar() async {
    await Navigator.of(context).pushNamed(AppRoutes.reportesPorConfirmar);
    if (mounted) _recargarMisReportes();
  }

  /// HU-15: el comercio confirma o corrige los reportes de la comunidad.
  void _abrirReportesComunidad() =>
      Navigator.of(context).pushNamed(AppRoutes.reportesComunidad);

  /// Vuelve a leer el perfil (puntos, nivel y reputación del colaborador).
  void _actualizarPerfil() {
    context.read<SessionBloc>().add(ProfileRefreshRequested());
    _resumenPuntos?.add(ResumenPuntosStarted());
  }

  /// HU-21 y HU-23: la campana del Home vuelve a buscar los avisos sin leer;
  /// el diálogo de la HU-24 los muestra. En las pruebas que arman el
  /// `RolShell` sin ese Bloc, la campana avisa "próximamente".
  void _revisarAvisos() {
    try {
      context.read<NotificacionesBloc>().add(NotificacionesRevisadas());
    } catch (_) {
      mostrarProximamente(context);
    }
  }

  /// HU-10: lista de productos del comercio.
  void _abrirCatalogo() => Navigator.of(context).pushNamed(AppRoutes.catalogo);

  /// HU-10: formulario para agregar un producto nuevo. Al volver no hace
  /// falta recargar nada aquí: el catálogo se carga al abrirse.
  void _nuevoProducto() =>
      Navigator.of(context).pushNamed(AppRoutes.catalogoProducto);

  void _salir() => context.read<SessionBloc>().add(SignOutRequested());

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == SessionStatus.unauthenticated) {
          context.goInicio();
        } else if (state.status == SessionStatus.authenticated &&
            state.profile != null) {
          // Perfil releído con "Actualizar estado" (por ejemplo, el
          // administrador ya aprobó al repartidor).
          setState(() => _profile = state.profile!);
        } else if (state.status == SessionStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
                content: Text(
                    state.errorMessage ?? 'No pudimos cerrar la sesión.')));
        }
      },
      child: switch (_tema) {
        RolTema.comercio =>
          ComercioGate(onCerrarSesion: _salir, child: _pantalla()),
        // HU-08: un repartidor sin aprobar solo ve el estado de su registro;
        // ni el Home ni el Perfil (ni la barra para llegar a ellos).
        RolTema.repartidor when _estadoRepartidor != ApprovalStatus.aprobado =>
          _estadoRegistroRepartidor(),
        _ => _pantalla(),
      },
    );
  }

  /// Sin dato se asume pendiente: es lo más restrictivo (HU-08).
  ApprovalStatus get _estadoRepartidor =>
      _profile.courierStatus ?? ApprovalStatus.pendiente;

  Widget _estadoRegistroRepartidor() {
    final actualizando = context.select<SessionBloc, bool>(
      (bloc) => bloc.state.status == SessionStatus.loading,
    );
    return RepartidorEstadoPage(
      estado: _estadoRepartidor,
      nombre: _profile.fullName,
      correo: _profile.email,
      telefono: _profile.phone,
      motivoRechazo: _profile.courierRejectionReason,
      actualizando: actualizando,
      onActualizar: () =>
          context.read<SessionBloc>().add(ProfileRefreshRequested()),
      onCerrarSesion: _salir,
    );
  }

  Widget _pantalla() {
    final p = _profile;
    return switch ((_tema, _enPerfil)) {
      (RolTema.cliente, false) => _conAvisosDelCarrito(
          _conCarrito((itemsCarrito) => _conOfertas((ofertas) =>
              ClienteHomeScreen(
                onTab: _onTab,
                nombre: _primerNombre,
                itemsCarrito: itemsCarrito,
                onAbrirExplorar: _cliente == null ? null : _abrirExplorar,
                onBuscar: _cliente == null ? null : _abrirBusqueda,
                onAbrirMapa: _cliente == null ? null : _abrirMapa,
                onComparar: _cliente == null ? null : _abrirComparacion,
                onAvisos: _revisarAvisos,
                ofertas: ofertas.items,
                cargandoOfertas: _ofertas != null &&
                    (ofertas.status == PaginatedStatus.initial ||
                        ofertas.status == PaginatedStatus.loading),
                errorOfertas: ofertas.status == PaginatedStatus.failure
                    ? ofertas.errorMessage
                    : null,
                onReintentarOfertas: _recargarOfertas,
                categoria: _categoriaOfertas,
                onCategoria: widget.crearOfertas == null
                    ? null
                    : _cambiarCategoria,
                onVerOfertas: _cliente == null ? null : _abrirOfertas,
                onAbrirOferta: _abrirOferta,
                onAgregarOferta: _cliente == null ? null : _agregarOferta,
              )))),
      (RolTema.cliente, true) => _conCarrito((itemsCarrito) =>
          ClientePerfilScreen(
              onTab: _onTab,
              onCerrarSesion: _salir,
              profile: p,
              onActivarColaborador: _activarColaborador,
              itemsCarrito: itemsCarrito,
              onAbrirFavoritos: _cliente == null ? null : _abrirFavoritos,
              onAbrirOrdenes: _abrirOrdenes,
              onAbrirUbicacion: _cliente == null ? null : _abrirMapa,
              onAbrirAjustes: () => _abrirAjustesCuenta(p),
              onAbrirAyuda: _abrirAyuda,
              onAbrirQuejas: _abrirQuejas)),
      (RolTema.colaborador, false) => _conMisReportes(),
      (RolTema.colaborador, true) => ColaboradorPerfilScreen(
          onTab: _onTab,
          onCerrarSesion: _salir,
          profile: p,
          onVerPuntos: _abrirMisPuntos,
          onVerHistorial: _abrirMisReportes,
          onPorConfirmar: _abrirPorConfirmar,
          onAbrirAjustes: () => _abrirAjustesCuenta(p),
          onAbrirReferir: _abrirReferir,
          onAbrirAyuda: _abrirAyuda,
          onAbrirQuejas: _abrirQuejas),
      // Aquí solo llega un repartidor aprobado (ver `build`).
      (RolTema.repartidor, false) => _conDisponibilidad(_panelRepartidor),
      (RolTema.repartidor, true) => RepartidorPerfilScreen(
          onTab: _onTab,
          onCerrarSesion: _salir,
          profile: p,
          onAbrirAyuda: _abrirAyuda,
          onAbrirQuejas: _abrirQuejas),
      (RolTema.comercio, false) => _conComercioHome(),
      (RolTema.comercio, true) => _conComercio((c) => ComercioPerfilScreen(
          onTab: _onTab,
          onCerrarSesion: _salir,
          profile: p,
          comercio: c,
          onReportesComunidad: _abrirReportesComunidad,
          onAbrirAjustes: () => _abrirAjustesNegocio(c),
          onAbrirAyuda: _abrirAyuda,
          onAbrirQuejas: _abrirQuejas)),
      (RolTema.admin, false) => _conEstadisticas(p.fullName),
      (RolTema.admin, true) =>
        AdminPerfilScreen(
          onTab: _onTab,
          onCerrarSesion: _salir,
          onAbrirAyuda: _abrirAyuda,
          profile: p,
        ),
    };
  }

  /// Panel del administrador con las cifras reales (HU-28).
  Widget _conEstadisticas(String nombre) {
    Widget panel(EstadisticasState? estado) => AdminHomeScreen(
          onTab: _onTab,
          nombre: nombre,
          onAbrirAprobaciones: _abrirAprobaciones,
          onAbrirModeracion: _abrirModeracion,
          onAbrirIncentivos: _abrirIncentivosAdmin,
          onAbrirQuejas: _abrirQuejasAdmin,
          estadisticas: estado,
          onReintentar: _consultarEstadisticas,
        );

    final bloc = _estadisticas;
    if (bloc == null) return panel(null);
    return BlocBuilder<EstadisticasBloc, EstadisticasState>(
      bloc: bloc,
      builder: (context, estado) => panel(estado),
    );
  }

  /// Home del repartidor con su disponibilidad real (la guarda
  /// `DisponibilidadBloc`); si falla el guardado avisa y conserva el valor.
  Widget _conDisponibilidad(
    Widget Function(bool disponible, ValueChanged<bool>? cambiar) builder,
  ) {
    return BlocConsumer<DisponibilidadBloc, DisponibilidadState>(
      listenWhen: (previous, current) =>
          current.errorMessage != null &&
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
      },
      builder: (context, state) => builder(
        state.disponible,
        state.guardando
            ? null
            : (v) => context
                .read<DisponibilidadBloc>()
                .add(DisponibilidadCambiada(v)),
      ),
    );
  }

  /// HU-22: el Home del repartidor con su resumen, la entrega en curso y los
  /// pedidos disponibles. Aceptar uno abre la ruta; si ya no estaba
  /// disponible, la lista se recarga.
  Widget _panelRepartidor(bool disponible, ValueChanged<bool>? cambiar) {
    var blocs = _repartidor;
    if (blocs == null && widget.crearRepartidor != null) {
      blocs = _repartidor = widget.crearRepartidor!()..cargar();
    }
    if (blocs == null) {
      return RepartidorHomeScreen(
          onTab: _onTab, enLinea: disponible, onCambioDisponible: cambiar);
    }
    final r = blocs;
    return BlocProvider<PaginatedBloc<SolicitudEntrega>>.value(
      value: r.solicitudes,
      child: MultiBlocListener(
        listeners: [
          // Al activar o desactivar la disponibilidad cambian los pedidos.
          BlocListener<DisponibilidadBloc, DisponibilidadState>(
            listenWhen: (antes, ahora) => antes.disponible != ahora.disponible,
            listener: (context, state) => r.cargar(),
          ),
          BlocListener<PanelRepartidorBloc, PanelRepartidorState>(
            bloc: r.panel,
            listenWhen: (antes, ahora) =>
                ahora.aviso != null && antes.aviso?.id != ahora.aviso?.id,
            listener: (context, state) {
              if (esPantallaActual(context)) mostrarAviso(context, state.aviso!);
            },
          ),
          BlocListener<PanelRepartidorBloc, PanelRepartidorState>(
            bloc: r.panel,
            listenWhen: (antes, ahora) => antes.recargas != ahora.recargas,
            listener: (context, state) => r.solicitudes.add(PaginatedStarted()),
          ),
          BlocListener<PanelRepartidorBloc, PanelRepartidorState>(
            bloc: r.panel,
            listenWhen: (antes, ahora) =>
                antes.rutasAbiertas != ahora.rutasAbiertas,
            listener: (context, state) => _abrirRuta(),
          ),
        ],
        child: BlocBuilder<PanelRepartidorBloc, PanelRepartidorState>(
          bloc: r.panel,
          builder: (context, state) => RepartidorHomeScreen(
            onTab: _onTab,
            enLinea: disponible,
            onCambioDisponible: cambiar,
            resumen: state.resumen,
            enCurso: state.enCurso,
            onAbrirRuta: _abrirRuta,
            conSolicitudes: true,
            aceptando: state.aceptando,
            onAceptar: (s) => r.panel.add(SolicitudAceptada(s)),
          ),
        ),
      ),
    );
  }

  /// HU-17: el Home muestra el aviso del carrito al agregar una oferta.
  Widget _conAvisosDelCarrito(Widget home) {
    final cliente = _cliente;
    if (cliente == null) return home;
    return BlocListener<CarritoBloc, CarritoState>(
      bloc: cliente.carrito,
      listenWhen: (antes, ahora) =>
          ahora.aviso != null && ahora.aviso!.id != antes.aviso?.id,
      listener: (context, state) {
        if (esPantallaActual(context)) mostrarAviso(context, state.aviso!);
      },
      child: home,
    );
  }

  /// Las ofertas del Home (o una lista vacía si no hay quién las consulte).
  Widget _conOfertas(Widget Function(PaginatedState<OfertaCercana>) builder) {
    final bloc = _ofertas;
    if (bloc == null) return builder(PaginatedState<OfertaCercana>());
    return BlocBuilder<PaginatedBloc<OfertaCercana>,
        PaginatedState<OfertaCercana>>(
      bloc: bloc,
      builder: (context, estado) => builder(estado),
    );
  }

  /// Pantalla del cliente con el número de productos del carrito (HU-17) en
  /// la barra de pestañas. Se redibuja solo cuando ese número cambia.
  Widget _conCarrito(Widget Function(int itemsCarrito) builder) {
    final cliente = _cliente;
    if (cliente == null) return builder(0);
    return BlocBuilder<CarritoBloc, CarritoState>(
      bloc: cliente.carrito,
      buildWhen: (anterior, actual) => anterior.productos != actual.productos,
      builder: (context, state) => builder(state.productos),
    );
  }

  /// Home del colaborador con sus últimos reportes reales (HU-14), incluidos
  /// los pendientes.
  Widget _conMisReportes() {
    Widget home(PaginatedState<MiReporte> estado) {
      final cargando = estado.status == PaginatedStatus.initial ||
          estado.status == PaginatedStatus.loading;
      return _conResumenPuntos((resumen) => ColaboradorHomeScreen(
        onTab: _onTab,
        nombre: _primerNombre,
        onReportarPrecio: _abrirReportePrecio,
        reportes: estado.items,
        cargandoReportes: _misReportes != null && cargando,
        errorReportes: estado.status == PaginatedStatus.failure
            ? estado.errorMessage
            : null,
        onReintentarReportes: _recargarMisReportes,
        onVerHistorial: _misReportes == null ? null : _abrirMisReportes,
        stats: _profile.collaborator ?? CollaboratorStats.initial,
        onVerPuntos: _abrirMisPuntos,
        resumen: resumen,
        onCanjear: _abrirIncentivos,
        onAvisos: _revisarAvisos,
        onVerMisiones: _abrirMisiones,
      ));
    }

    final bloc = _misReportes;
    if (bloc == null) return home(PaginatedState<MiReporte>());
    return BlocBuilder<PaginatedBloc<MiReporte>, PaginatedState<MiReporte>>(
      bloc: bloc,
      builder: (context, estado) => home(estado),
    );
  }

  /// HU-16 y HU-26: entrega al Home del colaborador el resumen de puntos
  /// leído de la base (o `null` mientras no hay uno).
  Widget _conResumenPuntos(Widget Function(ResumenPuntos?) builder) {
    final bloc = _resumenPuntos;
    if (bloc == null) return builder(null);
    return BlocBuilder<ResumenPuntosBloc, ResumenPuntosState>(
      bloc: bloc,
      builder: (context, estado) => builder(estado.resumen),
    );
  }

  /// Home del comercio aprobado. Además de los accesos, avisa si falta la
  /// ubicación del comercio y deja guardarla (HU-14).
  Widget _conComercioHome() {
    return BlocBuilder<ComercioBloc, ComercioState>(
      builder: (context, state) {
        final comercio = state.comercio;
        if (comercio == null) return const SizedBox.shrink();
        return _conResumenOrdenes(
          (ordenes) => ComercioHomeScreen(
            onTab: _onTab,
            nombreComercio: comercio.nombre,
            onAbrirCatalogo: _abrirCatalogo,
            onNuevoProducto: _nuevoProducto,
            sinUbicacion: !comercio.tieneUbicacion,
            ubicando: state.status == ComercioStatus.locating,
            errorUbicacion: state.status == ComercioStatus.locationFailed
                ? state.errorMessage
                : null,
            onFijarUbicacion: () => context
                .read<ComercioBloc>()
                .add(ComercioUbicacionSolicitada()),
            ordenes: ordenes,
            onReintentarOrdenes: _consultarOrdenes,
            onVerOrdenes: _abrirOrdenesComercio,
            onAbrirOrden: _abrirOrdenComercio,
            onAvisos: _revisarAvisos,
          ),
        );
      },
    );
  }

  /// HU-21: entrega el resumen de órdenes al Home del comercio.
  Widget _conResumenOrdenes(Widget Function(ResumenOrdenesState?) builder) {
    final bloc = _resumenOrdenes;
    if (bloc == null) return builder(null);
    return BlocBuilder<ResumenOrdenesBloc, ResumenOrdenesState>(
      bloc: bloc,
      builder: (context, estado) => builder(estado),
    );
  }

  /// Pantalla del comercio aprobado con sus datos reales. `ComercioGate` ya
  /// garantiza que existe; si por algún motivo no, no se muestra nada.
  Widget _conComercio(Widget Function(Comercio comercio) builder) {
    return BlocBuilder<ComercioBloc, ComercioState>(
      builder: (context, state) {
        final comercio = state.comercio;
        return comercio == null ? const SizedBox.shrink() : builder(comercio);
      },
    );
  }
}
