-- =====================================================================
-- SmartCart · Alternativa a la carga por CSV para la demostración
-- Crea en Supabase los productos de productos_comercio_b.csv (El Gringo) y
-- productos_comercio_c.csv (La Sazón De La Negra), con las mismas filas que
-- cargaría la app (HU-10). Úsalo solo si la carga desde el teléfono no
-- funcionó. Se puede repetir: no duplica un producto que ya exista con el
-- mismo nombre en ese comercio.
-- Después hay que ejecutar precios_comparacion.sql.
-- Si los comercios tienen otro nombre, cambiarlo en las dos líneas
-- "where nombre = ...".
-- =====================================================================

-- productos_comercio_b.csv → El Gringo
insert into public.producto (id_comercio, id_categoria, nombre, marca, codigo_barras)
select c.id_comercio, k.id_categoria, x.nombre, x.marca, x.codigo_barras
  from (values
  ('Arroz blanco 500 g', 'Diana', '7701000000011', 'Super'),
  ('Arroz integral 500 g', 'Roa', null, 'Super'),
  ('Aceite de girasol 1 L', 'Premier', '7702000000003', 'Super'),
  ('Azúcar blanca 1 kg', 'Manuelita', null, 'Super'),
  ('Sal refinada 500 g', 'Refisal', null, 'Super'),
  ('Pasta espagueti 250 g', 'Doria', '7702000000006', 'Super'),
  ('Atún en agua 160 g', 'Van Camps', '7702000000009', 'Super'),
  ('Salsa de tomate 400 g', 'Fruco', null, 'Super'),
  ('Banano por libra', null, null, 'Frutas'),
  ('Manzana roja por libra', null, '7702000000012', 'Frutas'),
  ('Mango tommy por unidad', null, null, 'Frutas'),
  ('Piña oro miel', null, null, 'Frutas'),
  ('Naranja por libra', null, '7702000000015', 'Frutas'),
  ('Limón tahití por libra', null, null, 'Frutas'),
  ('Leche entera 1 L', 'Alpina', null, 'Lácteos'),
  ('Leche deslactosada 1 L', 'Colanta', null, 'Lácteos'),
  ('Yogur fresa 1 L', 'Alpina', '7702000000021', 'Lácteos'),
  ('Queso campesino 500 g', 'Colanta', null, 'Lácteos'),
  ('Mantequilla 250 g', 'Alpina', null, 'Lácteos'),
  ('Jabón de loza 500 g', 'Axión', null, 'Aseo'),
  ('Detergente en polvo 1 kg', 'Fab', null, 'Aseo'),
  ('Cloro 1 L', 'Límpido', null, 'Aseo'),
  ('Crema dental 100 g', 'Colgate', '7702000000030', 'Aseo'),
  ('Café molido 500 g', 'Juan Valdez', null, 'Café'),
  ('Café instantáneo 170 g', 'Nescafé', null, 'Café'),
  ('Chocolate en barra 500 g', 'Corona', '7702000000033', 'Café'),
  ('Pan tajado integral 450 g', 'Bimbo', '7702000000036', 'Panadería'),
  ('Pan de bono x 6', null, null, 'Panadería'),
  ('Galletas de soda 300 g', 'Saltín Noel', '7702000000039', 'Panadería'),
  ('Ponqué de vainilla 250 g', 'Ramo', null, 'Panadería'),
  ('Arepa de maíz x 5', 'Doria', '7702000000042', 'Panadería'),
  ('Tostadas integrales 200 g', 'Bimbo', null, 'Panadería')
       ) as x(nombre, marca, codigo_barras, categoria)
  join public.categoria k on k.nombre = x.categoria
  cross join (select id_comercio from public.comercio
               where nombre = 'El Gringo' and estado = 'aprobado') c
 where not exists (select 1 from public.producto p
                    where p.id_comercio = c.id_comercio and p.nombre = x.nombre);

-- productos_comercio_c.csv → La Sazón De La Negra
insert into public.producto (id_comercio, id_categoria, nombre, marca, codigo_barras)
select c.id_comercio, k.id_categoria, x.nombre, x.marca, x.codigo_barras
  from (values
  ('Aceite de girasol 1 L', 'Premier', '7702000000003', 'Super'),
  ('Azúcar blanca 1 kg', 'Manuelita', null, 'Super'),
  ('Sal refinada 500 g', 'Refisal', null, 'Super'),
  ('Lentejas 500 g', 'Fruco', null, 'Super'),
  ('Frijol cargamanto 500 g', 'Roa', null, 'Super'),
  ('Banano por libra', null, null, 'Frutas'),
  ('Manzana roja por libra', null, '7702000000012', 'Frutas'),
  ('Naranja por libra', null, '7702000000015', 'Frutas'),
  ('Fresa bandeja 500 g', null, null, 'Frutas'),
  ('Aguacate hass por unidad', null, '7702000000018', 'Frutas'),
  ('Leche entera 1 L', 'Alpina', null, 'Lácteos'),
  ('Leche deslactosada 1 L', 'Colanta', null, 'Lácteos'),
  ('Mantequilla 250 g', 'Alpina', null, 'Lácteos'),
  ('Kumis 200 ml', 'Alquería', '7702000000024', 'Lácteos'),
  ('Jabón de loza 500 g', 'Axión', null, 'Aseo'),
  ('Detergente en polvo 1 kg', 'Fab', null, 'Aseo'),
  ('Papel higiénico x 4', 'Familia', '7702000000027', 'Aseo'),
  ('Cloro 1 L', 'Límpido', null, 'Aseo'),
  ('Suavizante 1 L', 'Suavitel', null, 'Aseo'),
  ('Crema dental 100 g', 'Colgate', '7702000000030', 'Aseo'),
  ('Aromática de manzanilla x 20', 'Hindú', null, 'Café'),
  ('Panela cuadrada', null, null, 'Café'),
  ('Pan tajado integral 450 g', 'Bimbo', '7702000000036', 'Panadería'),
  ('Pan de bono x 6', null, null, 'Panadería'),
  ('Croissant de mantequilla', null, null, 'Panadería'),
  ('Almojábana por unidad', null, null, 'Panadería'),
  ('Arepa de maíz x 5', 'Doria', '7702000000042', 'Panadería'),
  ('Pan baguette', null, null, 'Panadería'),
  ('Mogolla por unidad', null, '7702000000045', 'Panadería')
       ) as x(nombre, marca, codigo_barras, categoria)
  join public.categoria k on k.nombre = x.categoria
  cross join (select id_comercio from public.comercio
               where nombre = 'La Sazón De La Negra' and estado = 'aprobado') c
 where not exists (select 1 from public.producto p
                    where p.id_comercio = c.id_comercio and p.nombre = x.nombre);

-- Comprobación: El Gringo 32 y La Sazón De La Negra 29.
select c.nombre, count(p.id_producto) as productos
  from public.comercio c
  left join public.producto p on p.id_comercio = c.id_comercio
 where c.nombre in ('El Gringo', 'La Sazón De La Negra')
 group by c.nombre
 order by c.nombre;
