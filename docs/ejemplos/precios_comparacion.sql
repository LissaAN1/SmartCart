-- =====================================================================
-- SmartCart · Datos de demostración para la comparación del carrito
-- (HU-18), la compra (HU-20) y las ofertas del Home.
--
-- La carga por CSV (HU-10) crea los productos pero no les pone precio.
-- Este script les pone el precio a los productos de tres comercios ya
-- cargados con los CSV de docs/ejemplos:
--   Comercio A → productos_validos.csv      (los 45 productos)
--   Comercio B → productos_comercio_b.csv   (32: no tiene papel higiénico)
--   Comercio C → productos_comercio_c.csv   (29: no tiene arroz blanco ni
--                                            café molido)
--
-- CÓMO USARLO
--   1. Cargar cada CSV en el catálogo de su comercio (HU-10).
--   2. Cambiar abajo los nombres de los tres comercios (tal como aparecen en
--      su Home o en select nombre from public.comercio).
--   3. Ejecutar todo el script en Supabase → SQL Editor. Se puede repetir:
--      vuelve a dejar los mismos precios.
--
-- Son datos de prueba: los precios quedan con la fuente "Comercio" y la
-- fecha de hoy, como si el comercio los hubiera puesto en Editar Producto.
-- =====================================================================

do $$
declare
  -- ▼▼▼ Cambiar por los nombres reales de los tres comercios ▼▼▼
  v_nombre_a text := 'La Paila';
  v_nombre_b text := 'El Gringo';
  v_nombre_c text := 'La Sazón De La Negra';
  -- ▲▲▲

  v_a uuid;
  v_b uuid;
  v_c uuid;
  v_hoy date := (now() at time zone 'America/Bogota')::date;
  v_disponibles text;
begin
  select id_comercio into v_a from public.comercio where nombre = v_nombre_a and estado = 'aprobado';
  select id_comercio into v_b from public.comercio where nombre = v_nombre_b and estado = 'aprobado';
  select id_comercio into v_c from public.comercio where nombre = v_nombre_c and estado = 'aprobado';
  if v_a is null or v_b is null or v_c is null then
    select string_agg(nombre, ', ' order by nombre) into v_disponibles
      from public.comercio where estado = 'aprobado';
    raise exception 'No encontramos un comercio aprobado con alguno de los nombres. Comercios aprobados: %',
      v_disponibles;
  end if;

  -- Precio base de cada producto (el del comercio A). B es en general un
  -- 4 % más barato y C un 4 % más caro; los productos del carrito de
  -- demostración tienen precios propios (más abajo).
  create temp table demo_precios (nombre text primary key, precio integer) on commit drop;
  insert into demo_precios values
    ('Arroz blanco 500 g', 3200), ('Arroz integral 500 g', 4800),
    ('Aceite de girasol 1 L', 14500), ('Azúcar blanca 1 kg', 4500),
    ('Sal refinada 500 g', 1600), ('Pasta espagueti 250 g', 2600),
    ('Lentejas 500 g', 4200), ('Frijol cargamanto 500 g', 7900),
    ('Atún en agua 160 g', 6500), ('Salsa de tomate 400 g', 5400),
    ('Banano por libra', 1300), ('Manzana roja por libra', 3800),
    ('Mango tommy por unidad', 2500), ('Piña oro miel', 7500),
    ('Naranja por libra', 2200), ('Limón tahití por libra', 2900),
    ('Fresa bandeja 500 g', 7500), ('Aguacate hass por unidad', 3500),
    ('Leche entera 1 L', 4600), ('Leche deslactosada 1 L', 5200),
    ('Yogur fresa 1 L', 9000), ('Queso campesino 500 g', 11500),
    ('Mantequilla 250 g', 8900), ('Kumis 200 ml', 2300),
    ('Jabón de loza 500 g', 6800), ('Detergente en polvo 1 kg', 15000),
    ('Papel higiénico x 4', 8700), ('Cloro 1 L', 4300),
    ('Suavizante 1 L', 11900), ('Crema dental 100 g', 6200),
    ('Café molido 500 g', 21000), ('Café instantáneo 170 g', 17800),
    ('Chocolate en barra 500 g', 12000), ('Aromática de manzanilla x 20', 3900),
    ('Panela cuadrada', 3600), ('Pan tajado integral 450 g', 8200),
    ('Pan de bono x 6', 7200), ('Croissant de mantequilla', 3500),
    ('Galletas de soda 300 g', 6900), ('Ponqué de vainilla 250 g', 7400),
    ('Almojábana por unidad', 1800), ('Arepa de maíz x 5', 4900),
    ('Tostadas integrales 200 g', 6300), ('Pan baguette', 4500),
    ('Mogolla por unidad', 700);

  -- Precios propios del carrito de demostración (ver docs/ejemplos/README.md):
  -- con ellos cada criterio da una alternativa distinta.
  create temp table demo_carrito (comercio text, nombre text, precio integer) on commit drop;
  insert into demo_carrito values
    ('A', 'Arroz blanco 500 g', 3200),    ('B', 'Arroz blanco 500 g', 2900),
    ('A', 'Aceite de girasol 1 L', 14500), ('B', 'Aceite de girasol 1 L', 13900),
    ('C', 'Aceite de girasol 1 L', 12800),
    ('A', 'Leche entera 1 L', 4600),       ('B', 'Leche entera 1 L', 4200),
    ('C', 'Leche entera 1 L', 4400),
    ('A', 'Café molido 500 g', 21000),     ('B', 'Café molido 500 g', 18500),
    ('A', 'Papel higiénico x 4', 8700),    ('C', 'Papel higiénico x 4', 8900);

  -- Un precio por producto de cada comercio (disponible). Si ya tenía uno,
  -- se reemplaza; los triggers de la HU-11 anotan el historial.
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  select p.id_producto,
         coalesce(
           dc.precio,
           case k.letra
             when 'A' then dp.precio
             when 'B' then (round(dp.precio * 0.96 / 100.0) * 100)::integer
             else (round(dp.precio * 1.04 / 100.0) * 100)::integer
           end),
         true, 'comercio'
    from (values ('A', v_a), ('B', v_b), ('C', v_c)) as k(letra, id_comercio)
    join public.producto p on p.id_comercio = k.id_comercio
    join demo_precios dp on dp.nombre = p.nombre
    left join demo_carrito dc on dc.comercio = k.letra and dc.nombre = p.nombre
  on conflict (id_producto) do update
     set precio = excluded.precio, disponible = true, fuente = 'comercio';

  -- Los productos del carrito no llevan promoción (cambiaría su precio
  -- vigente). Estas tres son para ver las ofertas del Home.
  delete from public.promocion pr
   using public.producto p
   where pr.id_producto = p.id_producto
     and p.id_comercio in (v_a, v_b, v_c)
     and p.nombre in (select nombre from demo_carrito);

  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  select p.id_producto, x.promo, v_hoy - 1, v_hoy + 14
    from (values (v_a, 'Yogur fresa 1 L', 7200),
                 (v_b, 'Chocolate en barra 500 g', 8000),
                 (v_c, 'Detergente en polvo 1 kg', 12500)) as x(id_comercio, nombre, promo)
    join public.producto p on p.id_comercio = x.id_comercio and p.nombre = x.nombre
  on conflict (id_producto) do update
     set precio_promocional = excluded.precio_promocional,
         fecha_inicio = excluded.fecha_inicio, fecha_fin = excluded.fecha_fin;
end $$;


-- ── OPCIONAL: calificaciones de demostración (criterio Calidad/precio) ──
-- Sin calificaciones, todos los comercios cuentan como neutros y
-- Calidad/precio da lo mismo que Mayor ahorro. Lo real es calificar órdenes
-- completadas (HU-25); esto solo deja un promedio para la demostración:
-- A 4.8, B 2.0 y C 4.5. Cambiar los nombres igual que arriba.
update public.usuario u
   set calificacion_promedio = x.promedio, total_calificaciones = x.total
  from (values ('La Paila', 4.8, 5), ('El Gringo', 2.0, 4), ('La Sazón De La Negra', 4.5, 6))
         as x(nombre, promedio, total)
  join public.comercio c on c.nombre = x.nombre and c.estado = 'aprobado'
 where u.id_usuario = c.id_usuario;


-- ── Comprobación ─────────────────────────────────────────────────────────
-- Cada comercio debe tener sus productos con precio, ubicación (para la
-- distancia y el mapa) y, para probar la entrega, servicio "entrega" o
-- "ambos". Cambiar los nombres igual que arriba.
select c.nombre,
       count(pp.id_producto) as productos_con_precio,
       (c.latitud is not null) as tiene_ubicacion,
       c.tipo_servicio,
       u.calificacion_promedio
  from public.comercio c
  join public.usuario u on u.id_usuario = c.id_usuario
  left join public.producto p on p.id_comercio = c.id_comercio
  left join public.precio_producto pp on pp.id_producto = p.id_producto
 where c.nombre in ('La Paila', 'El Gringo', 'La Sazón De La Negra')
 group by c.nombre, c.latitud, c.tipo_servicio, u.calificacion_promedio
 order by c.nombre;
