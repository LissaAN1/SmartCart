import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartcart/core/domain/approval_status.dart';
import 'package:smartcart/core/domain/user_role.dart';
import 'package:smartcart/features/auth/domain/entities/app_user.dart';
import 'package:smartcart/features/auth/domain/entities/collaborator_stats.dart';
import 'package:smartcart/features/auth/domain/failures/auth_failure.dart';
import 'package:smartcart/features/colaborador/presentation/pages/colaborador_home_screen.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_bloc.dart';
import 'package:smartcart/features/comercio/presentation/bloc/comercio_event.dart';
import 'package:smartcart/features/home/presentation/pages/role_shell.dart';
import 'package:smartcart/features/notificaciones/domain/entities/notificacion.dart';
import 'package:smartcart/features/notificaciones/presentation/bloc/notificaciones_bloc.dart';
import 'package:smartcart/features/notificaciones/presentation/widgets/aviso_notificaciones.dart';
import 'package:smartcart/features/puntos/domain/entities/resumen_puntos.dart';
import 'package:smartcart/features/puntos/domain/nivel_colaborador.dart';
import 'package:smartcart/features/session/ui/bloc/session_bloc.dart';

import '../support/fakes.dart';
import '../support/pump_helpers.dart';

// Cierre del Sprint 3: las pestañas y la campana que todavía avisaban
// "no disponible" aunque su pantalla ya existía, y la tarjeta de puntos del
// colaborador después de un canje.

const _lista = Notificacion(
  id: 'n1',
  titulo: '¡Tu orden #12 está lista para recoger!',
  mensaje: 'Pasa por Minimercado La Esquina con el código SC-12.',
);

/// El `RolShell` de [rol] con los Blocs que le da el `AppRouter`: la sesión,
/// los avisos (HU-24) y, para el comercio, su establecimiento aprobado.
Future<TestEnv> _pumpShell(
  WidgetTester tester,
  UserRole rol, {
  List<Notificacion> avisos = const [],
}) async {
  setScreenSize(tester, 420, 1000);
  final env = TestEnv();
  env.auth.current = const AppUser(id: 'u1', email: 'ana@correo.com');
  env.comercios.stored = comercioConEstado(ApprovalStatus.aprobado);
  await tester.pumpWidget(
    MaterialApp(
      onGenerateRoute: stubRoutes,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<SessionBloc>(create: (_) => env.sessionBloc()),
          BlocProvider<NotificacionesBloc>(
            create: (_) => env.notificacionesBloc(),
          ),
          if (rol == UserRole.comercio)
            BlocProvider<ComercioBloc>(
              create: (_) => env.comercioBloc()..add(ComercioStarted()),
            ),
        ],
        child: AvisoNotificaciones(
          child: RolShell(rol: rol, profile: profileWith({rol})),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  // Los avisos llegan después de entrar (por ejemplo, el comercio cambió el
  // estado de la orden mientras la app estaba abierta).
  env.notificaciones.noLeidasList.addAll(avisos);
  return env;
}

void main() {
  group('Pestañas que ya tienen pantalla', () {
    testWidgets('HU-23: "Historial" del cliente abre Mis órdenes',
        (tester) async {
      await _pumpShell(tester, UserRole.cliente);

      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();

      expect(find.text('MIS ORDENES'), findsOneWidget);
      expect(find.text('Pantalla aún no disponible'), findsNothing);
    });

    testWidgets('HU-27: "Reportes" del administrador abre la moderación',
        (tester) async {
      await _pumpShell(tester, UserRole.administrador);

      await tester.tap(find.text('Reportes'));
      await tester.pumpAndSettle();

      expect(find.text('MODERACION'), findsOneWidget);
      expect(find.text('Pantalla aún no disponible'), findsNothing);
    });

    testWidgets('HU-15: "Comunidad" del comercio abre los reportes de la '
        'comunidad', (tester) async {
      await _pumpShell(tester, UserRole.comercio);

      await tester.tap(find.text('Comunidad'));
      await tester.pumpAndSettle();

      expect(find.text('REPORTES COMUNIDAD'), findsOneWidget);
      expect(find.text('Pantalla aún no disponible'), findsNothing);
    });
  });

  group('La campana del Home revisa los avisos', () {
    testWidgets('HU-23: el cliente ve el aviso sin salir de la app',
        (tester) async {
      final env =
          await _pumpShell(tester, UserRole.cliente, avisos: const [_lista]);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(find.byIcon(Icons.notifications_none));
      await tester.pumpAndSettle();

      expect(find.text(_lista.titulo), findsOneWidget);
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(env.notificaciones.marcadas, ['n1']);
    });

    testWidgets('HU-21: el comercio revisa sus avisos de órdenes nuevas',
        (tester) async {
      const nueva = Notificacion(
          id: 'n2', titulo: 'Nueva orden', mensaje: 'Orden #13 de Ana.');
      await _pumpShell(tester, UserRole.comercio, avisos: const [nueva]);

      await tester.tap(find.byTooltip('Avisos'));
      await tester.pumpAndSettle();

      expect(find.text('Nueva orden'), findsOneWidget);
    });

    testWidgets('sin avisos nuevos lo dice en vez de "próximamente"',
        (tester) async {
      await _pumpShell(tester, UserRole.colaborador);

      await tester.tap(find.byIcon(Icons.notifications_none));
      await tester.pumpAndSettle();

      expect(find.text(NotificacionesState.sinAvisos), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });

  group('NotificacionesBloc · revisión desde la campana', () {
    test('si no puede leer los avisos lo informa', () async {
      final env = TestEnv()..iniciarSesionCon({UserRole.cliente});
      env.notificaciones.getError = const AuthFailure('sin conexión');
      final bloc = env.notificacionesBloc();

      bloc.add(NotificacionesRevisadas());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.porMostrar, isEmpty);
      expect(bloc.state.resultadoRevision, NotificacionesState.errorRevision);
      expect(bloc.state.revisiones, 1);
      await bloc.close();
    });

    test('cada revisión sin avisos cuenta aparte', () async {
      final env = TestEnv()..iniciarSesionCon({UserRole.cliente});
      final bloc = env.notificacionesBloc();

      bloc.add(NotificacionesRevisadas());
      await Future<void>.delayed(Duration.zero);
      bloc.add(NotificacionesRevisadas());
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.revisiones, 2);
      expect(bloc.state.resultadoRevision, NotificacionesState.sinAvisos);
      await bloc.close();
    });
  });

  group('HU-16 y HU-26: Home del colaborador', () {
    Future<void> pumpHome(WidgetTester tester, {ResumenPuntos? resumen}) async {
      setScreenSize(tester, 420, 1400);
      await tester.pumpWidget(MaterialApp(
        home: ColaboradorHomeScreen(
          nombre: 'Catalina',
          stats: const CollaboratorStats(points: 50, level: 2, reputation: 6),
          resumen: resumen,
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('ya no muestra las misiones de ejemplo', (tester) async {
      await pumpHome(tester);

      expect(find.text('MISIONES CERCA DE TI'), findsNothing);
      expect(find.textContaining('Éxito Calle 80'), findsNothing);
    });

    testWidgets('después de canjear conserva el nivel y su progreso',
        (tester) async {
      // Ganó 150 puntos (Frecuente) y canjeó 100: le quedan 50.
      await pumpHome(
        tester,
        resumen: const ResumenPuntos(
          saldo: 50,
          acumulados: 150,
          nivel: NivelColaborador.frecuente,
          reputacion: 6,
        ),
      );

      expect(find.text('50'), findsOneWidget);
      expect(find.text('Nivel Frecuente'), findsOneWidget);
      // (150 − 100) / (500 − 100) = 12,5 %.
      expect(find.text('13% para Experto'), findsOneWidget);
    });

    testWidgets('sin el resumen usa el nivel guardado en el perfil',
        (tester) async {
      await pumpHome(tester);

      expect(find.text('Nivel Frecuente'), findsOneWidget);
      expect(find.textContaining('para Experto'), findsOneWidget);
    });
  });
}
