# Datos de ejemplo

| Archivo | Para qué sirve |
|---|---|
| `productos_validos.csv` | 45 productos de las seis categorías, sin errores (HU-10). Es el catálogo del **comercio A** en la demostración de la comparación |
| `productos_con_errores.csv` | Filas válidas y con errores, para probar los mensajes de la carga (HU-10) |
| `productos_comercio_b.csv` | 32 de los mismos productos para el **comercio B**. No tiene papel higiénico |
| `productos_comercio_c.csv` | 29 de los mismos productos para el **comercio C**. No tiene arroz blanco ni café molido |
| `cargar_productos_b_c.sql` | Alternativa a la carga por CSV desde el teléfono: crea en Supabase los productos de B (El Gringo) y C (La Sazón De La Negra) con las mismas filas de los CSV |
| `precios_comparacion.sql` | Pone los precios de los tres comercios, tres promociones para las ofertas del Home y, de forma opcional, calificaciones de demostración |

Los tres CSV de productos usan exactamente las mismas filas: el mismo código de barras o el mismo nombre y marca. Así la app reconoce que son el mismo producto en los tres comercios (regla de la HU-12). El formato es `nombre;marca;codigo_barras;categoria` y **no lleva precios**: la carga por CSV crea los productos, y los precios se ponen en Editar Producto (HU-11) o, para la demostración, con `precios_comparacion.sql`.

## Preparar la comparación entre tres comercios

1. Tener tres comercios **aprobados** y **con ubicación** (HU-07, HU-24 y el aviso "Falta la ubicación de tu comercio" del Home). Para probar la entrega, que al menos uno ofrezca **entrega** o **ambos**.
2. Con la cuenta de cada comercio: **Catálogo → ícono de subir archivo** y cargar su CSV:
   - comercio A → `productos_validos.csv`;
   - comercio B → `productos_comercio_b.csv`;
   - comercio C → `productos_comercio_c.csv`.
3. En `precios_comparacion.sql`, cambiar `La Paila`, `COMERCIO B` y `COMERCIO C` por los nombres reales de los comercios. Aparecen en tres lugares del script: arriba, en las calificaciones y en la comprobación.
4. Ejecutar todo el script en Supabase → SQL Editor. La tabla final debe mostrar 45, 32 y 29 productos con precio.

## El carrito de demostración

Como **cliente**, agregar al carrito estos cinco productos **del comercio A**, una unidad de cada uno: Búsqueda → producto → botón de carrito en la fila del comercio A.

| Producto | A | B | C |
|---|---|---|---|
| Arroz blanco 500 g | $ 3.200 | $ 2.900 | — |
| Aceite de girasol 1 L | $ 14.500 | $ 13.900 | $ 12.800 |
| Leche entera 1 L | $ 4.600 | $ 4.200 | $ 4.400 |
| Café molido 500 g | $ 21.000 | $ 18.500 | — |
| Papel higiénico x 4 | $ 8.700 | — | $ 8.900 |

El carrito actual cuesta **$ 52.000**. Con las calificaciones de demostración (A 4.8, B 2.0 y C 4.5), **Comparar carrito** debe mostrar:

| Criterio | Qué elige | Total | Ahorro | Comercios |
|---|---|---|---|---|
| **Mayor ahorro** | Cada producto donde es más barato: arroz, leche y café en B; aceite en C; papel en A | $ 47.100 | $ 4.900 | 3 |
| **Calidad/precio** | Evita a B por su calificación baja aunque sea más barato: arroz, café y papel en A; aceite y leche en C | $ 50.100 | $ 1.900 | 2 |
| **Comodidad** | Todo en A, el único que tiene los cinco | $ 52.000 | $ 0 | 1 |

Calidad/precio usa la fórmula de `ComparacionReglas`: precio × (1 + 0,20 × (5 − calificación) / 4). Sin el bloque opcional de calificaciones, todos los comercios cuentan como neutros y Calidad/precio da lo mismo que Mayor ahorro.

**Otros escenarios con los mismos datos:**
- **Distancia máxima:** con la ubicación del cliente guardada (HU-19), elegir **1 km** o **2 km**: los comercios más lejanos salen de las alternativas.
- **Producto sin disponibilidad:** agregar también **Fresa bandeja 500 g**, que solo tienen A y C, y marcarla **Agotado** en los dos (Editar Producto, HU-11). La comparación avisa "No encontramos disponible: Fresa bandeja 500 g" y calcula el resto.
- **Ofertas del Home:** el script deja en promoción Yogur fresa 1 L (A), Chocolate en barra 500 g (B) y Detergente en polvo 1 kg (C), vigentes por dos semanas.
- **Compra (HU-20):** desde **Ver detalle → Elegir esta alternativa** de Mayor ahorro se generan tres órdenes, una por comercio.
