import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/routes/app_navigation.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/features/auth/domain/entities/profile.dart';

/// Fija el tamaño lógico de la ventana de prueba (devicePixelRatio = 1).
void setScreenSize(WidgetTester tester, double width, double height) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// Rutas de apoyo: marcan en pantalla a dónde se navegó, con sus argumentos.
Route<dynamic>? stubRoutes(RouteSettings settings) {
  final args = settings.arguments;
  final label = switch (settings.name) {
    AppRoutes.home when args is HomeArguments => 'HOME ${args.role.name}',
    AppRoutes.login => 'LOGIN $args',
    AppRoutes.register => 'REGISTER $args',
    AppRoutes.colaboradorOnboarding => 'ONBOARDING COLABORADOR',
    AppRoutes.adminSolicitudes => 'SOLICITUDES',
    AppRoutes.catalogo => 'CATALOGO',
    AppRoutes.ordenesComercio => 'ORDENES',
    AppRoutes.ordenComercioDetalle => 'DETALLE ORDEN',
    AppRoutes.reporteEstablecimiento => 'REPORTE',
    AppRoutes.misReportes => 'MIS REPORTES',
    AppRoutes.misPuntos => 'MIS PUNTOS',
    AppRoutes.reportesPorConfirmar => 'POR CONFIRMAR',
    AppRoutes.reportesComunidad => 'REPORTES COMUNIDAD',
    AppRoutes.adminModeracion => 'MODERACION',
    AppRoutes.ofertas => 'OFERTAS',
    AppRoutes.busquedaDetalle => 'DETALLE PRODUCTO',
    AppRoutes.carrito => 'CARRITO',
    AppRoutes.favoritos => 'FAVORITOS',
    AppRoutes.explorar => 'EXPLORAR',
    AppRoutes.confirmarCompra => 'CONFIRMAR COMPRA',
    AppRoutes.misOrdenes => 'MIS ORDENES',
    AppRoutes.busqueda => 'BUSQUEDA',
    AppRoutes.mapaComercios => 'MAPA',
    AppRoutes.comparacion => 'COMPARACION',
    AppRoutes.comparacionDetalle => 'DETALLE ALTERNATIVA',
    AppRoutes.catalogoProducto => 'PRODUCTO NUEVO',
    AppRoutes.profileSelection => 'SELECTION',
    AppRoutes.onboarding => 'INICIO',
    _ => null,
  };
  if (label == null) return null;
  if (settings.name == AppRoutes.colaboradorOnboarding) {
    return MaterialPageRoute<Profile>(
      settings: settings,
      builder: (_) => Scaffold(body: Text(label)),
    );
  }
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => Scaffold(body: Text(label)),
  );
}