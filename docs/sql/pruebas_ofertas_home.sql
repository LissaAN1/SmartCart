-- =====================================================================
-- SmartCart · Cierre del Sprint 3 · Prueba de las ofertas del Home
-- Ejecutar en Supabase → SQL Editor después de sprint3_ofertas_home.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita en la base: un comercio APROBADO, las categorías Lácteos y Café
-- (sprint2_hu10.sql) y al menos 3 usuarios que no sean dueños de ese
-- comercio. Dentro de la transacción crea un segundo comercio lejano,
-- productos con y sin promoción y le da el rol cliente a un usuario.
-- =====================================================================

begin;

create function public.pruebas_log(msg text) returns void
language sql as $$
  select set_config(
    'pruebas.log',
    coalesce(current_setting('pruebas.log', true), '') || msg || E'\n',
    true);
$$;

create function public.pruebas_ok(cond boolean, msg text) returns void
language plpgsql as $$
begin
  if cond is not true then
    raise exception 'FALLO %', msg;
  end if;
  perform public.pruebas_log('OK ' || msg);
end;
$$;

create function public.pruebas_falla(sentencia text, esperado text, msg text)
returns void
language plpgsql as $$
begin
  begin
    execute sentencia;
  exception when others then
    if sqlerrm like '%' || esperado || '%' then
      perform public.pruebas_log('OK ' || msg || ' (' || sqlerrm || ')');
      return;
    end if;
    raise exception 'FALLO %: mensaje inesperado: %', msg, sqlerrm;
  end;
  raise exception 'FALLO %: no falló', msg;
end;
$$;

-- ── Preparación (como administrador de la base) ──────────────────────────
select
  set_config('pruebas.comercioA', coalesce((
    select c.id_comercio::text from public.comercio c
     where c.estado = 'aprobado' order by c.id_comercio limit 1), ''), true),
  set_config('pruebas.duenoA', coalesce((
    select c.id_usuario::text from public.comercio c
     where c.estado = 'aprobado' order by c.id_comercio limit 1), ''), true);

select
  set_config('pruebas.duenoB', coalesce((
    select u.id_usuario::text from public.usuario u
     where u.id_usuario::text <> current_setting('pruebas.duenoA')
       and not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1), ''), true);

select
  set_config('pruebas.cli', coalesce((
    select u.id_usuario::text from public.usuario u
     where u.id_usuario::text not in
           (current_setting('pruebas.duenoA'), current_setting('pruebas.duenoB'))
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.otro', coalesce((
    select u.id_usuario::text from public.usuario u
     where u.id_usuario::text not in
           (current_setting('pruebas.duenoA'), current_setting('pruebas.duenoB'))
     order by u.id_usuario limit 1 offset 1), ''), true);

do $$
declare
  v_a uuid := nullif(current_setting('pruebas.comercioA'), '')::uuid;
  v_lacteos uuid := (select id_categoria from public.categoria where nombre = 'Lácteos');
  v_cafe uuid := (select id_categoria from public.categoria where nombre = 'Café');
  v_hoy date := (now() at time zone 'America/Bogota')::date;
  v_rol int;
  v_b uuid;
  v_p uuid;
begin
  if v_a is null or v_lacteos is null or v_cafe is null
     or '' in (current_setting('pruebas.duenoB'), current_setting('pruebas.cli'),
               current_setting('pruebas.otro')) then
    raise exception 'FALLO: faltan datos (comercio aprobado, categorías o 3 usuarios)';
  end if;

  -- A queda en Cali; B, unos 16 km al norte.
  update public.comercio set latitud = 3.4516, longitud = -76.5320
   where id_comercio = v_a;
  insert into public.comercio
    (id_usuario, nombre, telefono, direccion, ciudad,
     hora_apertura, hora_cierre, tipo_servicio, estado, latitud, longitud)
  values (current_setting('pruebas.duenoB')::uuid, 'Comercio lejano de prueba',
          '+57 300 000 0000', 'Calle 1 # 1-1', 'Cali', '08:00', '18:00',
          'recogida', 'aprobado', 3.5956, -76.5320)
  returning id_comercio into v_b;

  -- Leche en A: 5000 con promoción 4000 (20 %).
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_a, v_lacteos, 'Leche oferta prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.leche', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 5000, true, 'comercio');
  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  values (v_p, 4000, v_hoy - 1, v_hoy + 1);

  -- Café en A: 10000 con promoción 7000 (30 %).
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_a, v_cafe, 'Café oferta prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.cafe', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 10000, true, 'comercio');
  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  values (v_p, 7000, v_hoy, v_hoy);

  -- Sin promoción.
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_a, v_lacteos, 'Queso sin oferta prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.sinpromo', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 3000, true, 'comercio');

  -- Promoción vencida.
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_a, v_lacteos, 'Yogur vencido prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.vencida', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 3000, true, 'comercio');
  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  values (v_p, 2000, v_hoy - 10, v_hoy - 1);

  -- Promoción vigente pero agotado.
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_a, v_lacteos, 'Kumis agotado prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.agotado', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 3000, false, 'comercio');
  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  values (v_p, 2000, v_hoy - 1, v_hoy + 1);

  -- En el comercio lejano: 6000 con promoción 5000.
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (v_b, v_lacteos, 'Mantequilla lejana prueba Home') returning id_producto into v_p;
  perform set_config('pruebas.lejana', v_p::text, true);
  insert into public.precio_producto (id_producto, precio, disponible, fuente)
  values (v_p, 6000, true, 'comercio');
  insert into public.promocion (id_producto, precio_promocional, fecha_inicio, fecha_fin)
  values (v_p, 5000, v_hoy - 1, v_hoy + 1);

  -- cli es cliente y arranca sin ubicación; otro NO es cliente.
  select id_rol into v_rol from public.rol where codigo = 'cliente';
  insert into public.usuario_rol (id_usuario, id_rol)
  select current_setting('pruebas.cli')::uuid, v_rol
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = current_setting('pruebas.cli')::uuid and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.otro')::uuid and id_rol = v_rol;
  delete from public.ubicacion_cliente
   where id_usuario = current_setting('pruebas.cli')::uuid;
end $$;


-- ── Como el cliente, sin ubicación guardada ──────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cli'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_ids uuid[] := array[
    current_setting('pruebas.leche')::uuid, current_setting('pruebas.cafe')::uuid,
    current_setting('pruebas.sinpromo')::uuid, current_setting('pruebas.vencida')::uuid,
    current_setting('pruebas.agotado')::uuid, current_setting('pruebas.lejana')::uuid];
  r record;
begin
  create temp table pruebas_ofertas on commit drop as
  select o.*, o.n as orden
    from public.ofertas_cerca(null, 51, 0) with ordinality
         as o(clave, id_producto, nombre, marca, categoria, foto_url,
              id_comercio, comercio, precio, precio_normal, distancia_m, n)
   where o.id_producto = any (v_ids);

  perform public.pruebas_ok(
    (select count(*) from pruebas_ofertas) = 3
    and exists (select 1 from pruebas_ofertas
                 where id_producto = current_setting('pruebas.lejana')::uuid),
    'O1: sin ubicación guardada salen las ofertas vigentes de todos los comercios');

  select * into r from pruebas_ofertas
   where id_producto = current_setting('pruebas.leche')::uuid;
  perform public.pruebas_ok(
    r.precio = 4000 and r.precio_normal = 5000 and r.categoria = 'Lácteos'
    and r.comercio is not null and r.clave is not null and r.distancia_m is null,
    'O2: cada oferta trae el precio de la promoción, el normal, la categoría y el comercio');

  perform public.pruebas_ok(
    not exists (select 1 from pruebas_ofertas
                 where id_producto in (current_setting('pruebas.sinpromo')::uuid,
                                       current_setting('pruebas.vencida')::uuid,
                                       current_setting('pruebas.agotado')::uuid)),
    'O3: no salen los productos sin promoción, con la promoción vencida ni agotados');

  perform public.pruebas_ok(
    (select orden from pruebas_ofertas where id_producto = current_setting('pruebas.cafe')::uuid)
    < (select orden from pruebas_ofertas where id_producto = current_setting('pruebas.leche')::uuid),
    'O4: primero la de mayor descuento (café 30 % antes que leche 20 %)');

  perform public.pruebas_ok(
    exists (select 1 from public.ofertas_cerca('Café', 51, 0)
             where id_producto = current_setting('pruebas.cafe')::uuid)
    and not exists (select 1 from public.ofertas_cerca('Café', 51, 0)
                     where categoria <> 'Café'),
    'O5: el filtro por categoría solo trae esa categoría');

  perform public.pruebas_ok(
    (select count(*) from public.ofertas_cerca(null, 1, 0)) = 1
    and (select id_producto from public.ofertas_cerca(null, 1, 0))
        is distinct from (select id_producto from public.ofertas_cerca(null, 1, 1)),
    'O6: las ofertas se piden por páginas (límite y desplazamiento)');

  -- Con la ubicación guardada junto al comercio A y un radio de 5 km.
  perform public.guardar_ubicacion_cliente(3.4520, -76.5320, 5000, 'Calle 9 # 9-9, Cali');
  perform public.pruebas_ok(
    exists (select 1 from public.ofertas_cerca(null, 51, 0)
             where id_producto = current_setting('pruebas.leche')::uuid
               and distancia_m < 100)
    and not exists (select 1 from public.ofertas_cerca(null, 51, 0)
                     where id_producto = current_setting('pruebas.lejana')::uuid),
    'O7: con la ubicación guardada solo salen las del radio, con su distancia');
end $$;

reset role;


-- ── Quien no es cliente y quien no tiene sesión ──────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.otro'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    $q$select * from public.ofertas_cerca()$q$,
    'Inicia sesión como cliente', 'O8: quien no es cliente no ve las ofertas');
end $$;

reset role;
select set_config('request.jwt.claims', '', true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    $q$select * from public.ofertas_cerca()$q$,
    'permission denied', 'O9: sin sesión no se ven las ofertas');
end $$;

reset role;


-- ── Resultado ────────────────────────────────────────────────────────────
select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
