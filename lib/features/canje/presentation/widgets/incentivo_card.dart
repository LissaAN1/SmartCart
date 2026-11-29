import 'package:flutter/material.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/features/canje/domain/canje_reglas.dart';
import 'package:smartcart/features/canje/domain/entities/incentivo.dart';

/// Un incentivo con su costo en puntos y el botón para canjearlo. Si el saldo
/// no alcanza, el botón queda deshabilitado y dice cuántos puntos faltan. Si
/// todavía no se conoce el saldo ([saldo] es `null`), el botón queda
/// deshabilitado.
class IncentivoCard extends StatelessWidget {
  final Incentivo incentivo;
  final int? saldo;
  final bool cargando;
  final VoidCallback? onCanjear;

  const IncentivoCard({
    super.key,
    required this.incentivo,
    required this.saldo,
    this.cargando = false,
    this.onCanjear,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    final saldoConocido = saldo;
    final faltan = saldoConocido == null
        ? 0
        : CanjeReglas.puntosQueFaltan(
            saldo: saldoConocido,
            costo: incentivo.costoPuntos,
          );
    return TarjetaSuave(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: t.suave,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.card_giftcard, color: t.primario),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(incentivo.nombre,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: t.texto)),
              ),
              const SizedBox(width: 8),
              Text('${incentivo.costoPuntos} pts',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: t.primario)),
            ],
          ),
          if (incentivo.descripcion.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(incentivo.descripcion,
                style: TextStyle(fontSize: 13, color: t.textoGris)),
          ],
          const SizedBox(height: 14),
          BotonPrimario(
            texto: faltan == 0 ? 'Canjear' : 'Te faltan $faltan pts',
            cargando: cargando,
            onTap: saldoConocido != null && faltan == 0 ? onCanjear : null,
          ),
        ],
      ),
    );
  }
}
