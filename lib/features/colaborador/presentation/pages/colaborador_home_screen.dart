// Home del COLABORADOR: puntos y nivel reales (HU-16), canje (HU-26) y los
// últimos reportes (HU-14 y HU-15).
import 'package:flutter/material.dart';
import '../../../../core/ui/roles/roles_ui.dart';
import '../widgets/colaborador_widgets.dart';
import 'package:smartcart/components/error_message.dart';
import 'package:smartcart/features/auth/domain/entities/collaborator_stats.dart';
import 'package:smartcart/features/puntos/domain/entities/resumen_puntos.dart';
import 'package:smartcart/features/puntos/domain/nivel_colaborador.dart';
import 'package:smartcart/features/reportes/domain/entities/mi_reporte.dart';
import 'package:smartcart/features/reportes/presentation/widgets/reporte_historial_item.dart';

class ColaboradorHomeScreen extends StatelessWidget {
  final ValueChanged<int>? onTab;
  final String nombre;

  /// HU-14: abre el flujo de reporte de precio. Sin él avisa "próximamente".
  final VoidCallback? onReportarPrecio;

  /// HU-14: los últimos reportes reales del colaborador (los más recientes
  /// primero), con sus estados. Los pendientes también se muestran.
  final List<MiReporte> reportes;
  final bool cargandoReportes;
  final String? errorReportes;
  final VoidCallback? onReintentarReportes;

  /// Abre el historial completo. Sin él avisa "próximamente".
  final VoidCallback? onVerHistorial;

  /// HU-16: puntos y nivel reales (de `perfil_colaborador`) y la pantalla con
  /// su historial. Sin ellos la tarjeta muestra el estado inicial.
  final CollaboratorStats stats;
  final VoidCallback? onVerPuntos;

  /// HU-16 y HU-26: el resumen leído de la base, con los puntos acumulados.
  /// El nivel y su progreso salen de los acumulados y no del saldo, porque
  /// canjear puntos baja el saldo pero no el nivel. Mientras no llega se
  /// usan [stats].
  final ResumenPuntos? resumen;

  /// HU-26: abre los incentivos que se canjean por puntos. Sin él avisa
  /// "próximamente".
  final VoidCallback? onCanjear;

  /// HU-21 y HU-23: la campana vuelve a revisar los avisos sin leer. Sin él
  /// avisa "próximamente".
  final VoidCallback? onAvisos;

  /// Abre las misiones: productos que necesitan un reporte de precio. Sin él
  /// avisa "próximamente".
  final VoidCallback? onVerMisiones;

  /// Cuántos reportes se muestran en el Home; el resto está en el historial.
  static const reportesEnHome = 3;

  const ColaboradorHomeScreen({
    super.key,
    this.onTab,
    required this.nombre,
    this.onReportarPrecio,
    this.reportes = const [],
    this.cargandoReportes = false,
    this.errorReportes,
    this.onReintentarReportes,
    this.onVerHistorial,
    this.stats = CollaboratorStats.initial,
    this.onVerPuntos,
    this.resumen,
    this.onCanjear,
    this.onAvisos,
    this.onVerMisiones,
  });

  @override
  Widget build(BuildContext context) {
    final r = resumen;
    final nivel = r?.nivel ?? NivelColaborador.desdeNumero(stats.level);
    final saldo = r?.saldo ?? stats.points;
    final progreso = r?.progreso ?? nivel.progreso(stats.points);
    return PantallaRol(
      tema: TemaRol.colaborador,
      navItems: navColaborador(),
      tabActiva: 0,
      onTab: onTab,
      barraSuperior: EncabezadoSaludo(
        nombre: nombre,
        acciones: [
          BotonCircular(
              icono: Icons.notifications_none,
              onTap: onAvisos ?? () => mostrarProximamente(context)),
        ],
      ),
      cuerpo: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        children: [
          // ══ PUNTOS ══
          // HU-16: puntos y nivel reales; tocar la tarjeta abre el historial.
          GestureDetector(
            onTap: onVerPuntos,
            child: TarjetaPuntos(
              puntos: saldo,
              nivel: 'Nivel ${nivel.nombre}',
              siguienteNivel: nivel.siguiente?.nombre ?? 'el nivel máximo',
              progreso: progreso,
              onCanjear: onCanjear ?? () => mostrarProximamente(context),
            ),
          ),
          const SizedBox(height: 16),

          // ══ ACCIONES RÁPIDAS ══
          Row(
            children: [
              Expanded(
                child: AccionRapida(
                  icono: Icons.photo_camera_outlined,
                  titulo: 'Reportar precio',
                  subtitulo: 'Foto + precio',
                  onTap: onReportarPrecio ?? () => mostrarProximamente(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AccionRapida(
                  icono: Icons.qr_code_scanner,
                  titulo: 'Escanear',
                  subtitulo: 'Código de barras',
                  onTap: onReportarPrecio ?? () => mostrarProximamente(context),
                ),
              ),
            ],
          ),

          // ══ MISIONES ══
          TituloSeccion(
            titulo: 'MISIONES',
            accion: 'Ver todas',
            onAccion: onVerMisiones ?? () => mostrarProximamente(context),
            padding: const EdgeInsets.only(top: 14, bottom: 8),
          ),
          GrupoMenu(
            items: [
              ItemMenu(
                icono: Icons.flag_outlined,
                titulo: 'Misiones para ti',
                subtitulo: 'Productos que necesitan un reporte de precio',
                onTap: onVerMisiones ?? () => mostrarProximamente(context),
              ),
            ],
          ),

          // ══ ÚLTIMOS REPORTES ══
          TituloSeccion(
            titulo: 'MIS ÚLTIMOS REPORTES',
            accion: 'Historial',
            onAccion: onVerHistorial ?? () => mostrarProximamente(context),
            padding: const EdgeInsets.only(top: 14, bottom: 8),
          ),
          if (reportes.isNotEmpty)
            GrupoMenu(
              items: [
                for (final r in reportes.take(reportesEnHome))
                  ReporteHistorialItem(reporte: r, onTap: onVerHistorial),
              ],
            )
          else if (cargandoReportes)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (errorReportes != null) ...[
            ErrorMessage(message: errorReportes!),
            TextButton(
              onPressed: onReintentarReportes,
              child: const Text('Reintentar'),
            ),
          ] else
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Aún no has enviado reportes. Toca "Reportar precio" para '
                'enviar el primero.',
              ),
            ),
          const SizedBox(height: 20),

          const AvisoDestacado(
            icono: Icons.info_outline,
            estilo: EstiloAviso.suave,
            descripcion: 'Ser colaborador requiere un compromiso con la '
                'veracidad de los datos. Reportes falsos pueden llevar a la '
                'suspensión de la cuenta.',
          ),
        ],
      ),
    );
  }
}