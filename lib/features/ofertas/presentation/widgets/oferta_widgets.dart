import 'package:flutter/material.dart';
import 'package:smartcart/core/routes/app_routes.dart';
import 'package:smartcart/core/ui/roles/roles_ui.dart';
import 'package:smartcart/core/utils/format_helpers.dart';
import 'package:smartcart/features/busqueda/domain/usecases/get_detalle_producto_usecase.dart';
import 'package:smartcart/features/cliente/presentation/cliente_blocs.dart';
import 'package:smartcart/features/ofertas/domain/entities/oferta_cercana.dart';
import 'package:smartcart/features/ubicacion/presentation/formato_distancia.dart';

/// Abre el detalle de precios del producto de la oferta (HU-13), con el
/// carrito y los favoritos del cliente si se tienen, igual que la búsqueda.
void abrirDetalleOferta(
  BuildContext context,
  OfertaCercana oferta,
  ClienteBlocs? cliente,
) {
  final consulta = ConsultaPorClave(oferta.clave);
  Navigator.of(context).pushNamed(
    AppRoutes.busquedaDetalle,
    arguments:
        cliente == null ? consulta : ConBlocsDelCliente(consulta, cliente),
  );
}

/// "Comercio · 1,2 km": dónde está la oferta.
String lugarDeOferta(OfertaCercana oferta) {
  final metros = oferta.distanciaM;
  return metros == null
      ? oferta.comercio
      : '${oferta.comercio} · ${formatoDistancia(metros)}';
}

/// Una oferta en la lista de la pantalla "Ofertas".
class OfertaTile extends StatelessWidget {
  final OfertaCercana oferta;
  final VoidCallback? onTap;

  /// Sin él (sin carrito, por ejemplo en las pruebas) no se muestra el
  /// botón de agregar.
  final VoidCallback? onAgregar;

  const OfertaTile({
    super.key,
    required this.oferta,
    this.onTap,
    this.onAgregar,
  });

  @override
  Widget build(BuildContext context) {
    final t = TemaRol.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TarjetaSuave(
        radio: 18,
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            ImagenPlaceholder(
              url: oferta.fotoUrl,
              ancho: 64,
              alto: 64,
              icono: Icons.local_offer_outlined,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    oferta.nombre,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: t.texto,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lugarDeOferta(oferta),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: t.textoGris),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formatoCop(oferta.precio),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: t.primario,
                        ),
                      ),
                      Text(
                        formatoCop(oferta.precioNormal),
                        style: TextStyle(
                          fontSize: 12.5,
                          color: t.textoGris,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      Text(
                        '-${oferta.descuentoPorcentaje}%',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: ColoresEstado.verde,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (onAgregar != null)
              IconButton(
                tooltip: 'Agregar al carrito',
                icon: Icon(Icons.add_shopping_cart, color: t.primario),
                onPressed: onAgregar,
              ),
          ],
        ),
      ),
    );
  }
}
