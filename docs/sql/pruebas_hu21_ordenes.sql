-- =====================================================================
-- SmartCart · HU-21 · Prueba de la gestión de órdenes del comercio
-- Ejecutar en Supabase → SQL Editor después de sprint3_hu23.sql y
-- sprint3_hu21.sql (los avisos al cliente, G1 y G2, son los de la HU-23).
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba. Simula sesiones
-- reales: rol `authenticated` + el id del usuario en request.jwt.claims.
--
-- Necesita en la base al menos 3 usuarios sin comercio. Dentro de la
-- transacción crea dos comercios aprobados (A y B), una compra de un
-- cliente y cuatro órdenes.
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

-- Comprueba que una llamada falle con un mensaje que contiene [esperado].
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

-- Cambia el estado y comprueba que quedó.
create function public.pruebas_pasar(p_orden uuid, p_estado text)
returns void
language plpgsql as $$
begin
  perform public.cambiar_estado_orden(p_orden, p_estado);
  if (select estado from public.orden where id_orden = p_orden)
     is distinct from p_estado then
    raise exception 'FALLO: la orden no quedó en %', p_estado;
  end if;
end;
$$;

-- ── Preparación (como administrador de la base: RLS no aplica) ───────────
select
  set_config('pruebas.duenoA', coalesce((
    select u.id_usuario::text from public.usuario u
     where not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.duenoB', coalesce((
    select u.id_usuario::text from public.usuario u
     where not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1 offset 1), ''), true),
  set_config('pruebas.cli', coalesce((
    select u.id_usuario::text from public.usuario u
     where not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1 offset 2), ''), true);

do $$
declare
  v_a uuid; v_b uuid; v_compra uuid; v_o uuid;
  v_antes_a int; v_antes_b int;
  v_cli uuid;
begin
  if '' in (current_setting('pruebas.duenoA'), current_setting('pruebas.duenoB'),
            current_setting('pruebas.cli')) then
    raise exception 'FALLO: faltan datos (3 usuarios sin comercio)';
  end if;
  v_cli := current_setting('pruebas.cli')::uuid;

  insert into public.comercio
    (id_usuario, nombre, telefono, direccion, ciudad,
     hora_apertura, hora_cierre, tipo_servicio, estado)
  values (current_setting('pruebas.duenoA')::uuid, 'Comercio A HU-21',
          '+57 300 000 0000', 'Calle A', 'Cali', '08:00', '18:00',
          'ambos', 'aprobado')
  returning id_comercio into v_a;
  insert into public.comercio
    (id_usuario, nombre, telefono, direccion, ciudad,
     hora_apertura, hora_cierre, tipo_servicio, estado)
  values (current_setting('pruebas.duenoB')::uuid, 'Comercio B HU-21',
          '+57 300 000 0000', 'Calle B', 'Cali', '08:00', '18:00',
          'recogida', 'aprobado')
  returning id_comercio into v_b;

  select count(*) into v_antes_a from public.notificacion
   where id_usuario = current_setting('pruebas.duenoA')::uuid and titulo = 'Nueva orden';
  select count(*) into v_antes_b from public.notificacion
   where id_usuario = current_setting('pruebas.duenoB')::uuid and titulo = 'Nueva orden';
  perform set_config('pruebas.avisos_cli',
    (select count(*) from public.notificacion where id_usuario = v_cli)::text, true);

  insert into public.compra (id_cliente, total) values (v_cli, 100000)
  returning id_compra into v_compra;

  -- o1 recogida, o2 entrega y o3 recogida son de A; o4 es de B.
  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega, total, creado_en)
  values (v_compra, v_a, v_cli, 'recogida', 10000, now() - interval '3 minutes')
  returning id_orden into v_o;
  perform set_config('pruebas.o1', v_o::text, true);
  insert into public.orden_item (id_orden, nombre, cantidad, precio_unitario) values
    (v_o, 'Arroz HU-21', 2, 3000), (v_o, 'Leche HU-21', 1, 4000);
  -- Una fecha vieja para comprobar que el cambio de estado la actualiza.
  update public.orden set actualizado_en = now() - interval '5 days' where id_orden = v_o;

  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega,
                            direccion_entrega, total, creado_en)
  values (v_compra, v_a, v_cli, 'entrega', 'Calle 9 # 9-9', 20000, now() - interval '2 minutes')
  returning id_orden into v_o;
  perform set_config('pruebas.o2', v_o::text, true);

  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega, total, creado_en)
  values (v_compra, v_a, v_cli, 'recogida', 30000, now() - interval '1 minute')
  returning id_orden into v_o;
  perform set_config('pruebas.o3', v_o::text, true);

  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega, total)
  values (v_compra, v_b, v_cli, 'recogida', 40000)
  returning id_orden into v_o;
  perform set_config('pruebas.o4', v_o::text, true);

  perform public.pruebas_ok(
    (select count(*) from public.notificacion
      where id_usuario = current_setting('pruebas.duenoA')::uuid
        and titulo = 'Nueva orden') = v_antes_a + 3
    and (select count(*) from public.notificacion
      where id_usuario = current_setting('pruebas.duenoB')::uuid
        and titulo = 'Nueva orden') = v_antes_b + 1,
    'A1: cada orden nueva avisa a su comercio');
end $$;


-- ── Comercio A ───────────────────────────────────────────────────────────
select set_config('request.jwt.claims', json_build_object(
  'sub', current_setting('pruebas.duenoA'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  o1 uuid := current_setting('pruebas.o1')::uuid;
  o2 uuid := current_setting('pruebas.o2')::uuid;
  o3 uuid := current_setting('pruebas.o3')::uuid;
  o4 uuid := current_setting('pruebas.o4')::uuid;
  r record;
begin
  perform public.pruebas_ok(
    (select count(*) from public.ordenes_de_mi_comercio()) = 3
    and not exists (select 1 from public.ordenes_de_mi_comercio() x where x.id_orden = o4),
    'A2 (escenario 4): el comercio solo ve sus 3 órdenes');

  select * into r from public.ordenes_de_mi_comercio() x where x.id_orden = o1;
  perform public.pruebas_ok(
    jsonb_array_length(r.productos) = 2 and r.estado = 'generada' and r.total = 10000,
    'A3: cada orden trae sus productos, estado y total');

  perform public.pruebas_ok(
    (select count(*) from public.ordenes_de_mi_comercio(1, 0)) = 1
    and (select id_orden from public.ordenes_de_mi_comercio(1, 0)) = o3
    and (select count(*) from public.ordenes_de_mi_comercio(1, 2)) = 1
    and (select count(*) from public.ordenes_de_mi_comercio(1, 3)) = 0,
    'A4: la lista va por páginas, de la más reciente a la más antigua');

  -- Escenario 3: no se salta ningún estado.
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o1, 'lista_para_recoger'),
    'no está permitido', 'B1 (escenario 3): de generada no se pasa a lista para recoger');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o1, 'en_preparacion'),
    'no está permitido', 'B2: de generada no se pasa a en preparación');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o1, 'recogida'),
    'no está permitido', 'B3: de generada no se pasa a recogida');

  -- Escenario 1: el camino completo de una recogida.
  perform public.pruebas_pasar(o1, 'aceptada');
  perform public.pruebas_pasar(o1, 'en_preparacion');
  perform public.pruebas_pasar(o1, 'lista_para_recoger');
  perform public.pruebas_pasar(o1, 'recogida');
  perform public.pruebas_ok(
    (select actualizado_en from public.orden where id_orden = o1) = now(),
    'C1 (escenario 1): la recogida avanza estado por estado y guarda la fecha del cambio');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o1, 'rechazada'),
    'recién generada', 'C2: una orden completada no se rechaza');

  -- Con entrega, el comercio llega hasta lista para recoger.
  perform public.pruebas_pasar(o2, 'aceptada');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o2, 'rechazada'),
    'recién generada', 'C3: una orden aceptada ya no se rechaza');
  perform public.pruebas_pasar(o2, 'en_preparacion');
  perform public.pruebas_pasar(o2, 'lista_para_recoger');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o2, 'recogida'),
    'no está permitido', 'C4: el comercio no marca recogida una orden con entrega');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o2, 'en_camino'),
    'no está permitido', 'C5: "En camino" es del repartidor');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o2, 'entregada'),
    'no está permitido', 'C6: "Entregada" es del repartidor');

  -- Escenario 2: rechazar.
  perform public.pruebas_pasar(o3, 'rechazada');
  perform public.pruebas_log('OK D1 (escenario 2): se rechaza una orden recién generada');
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o3, 'aceptada'),
    'no está permitido', 'D2: una orden rechazada no avanza');

  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o4, 'aceptada'),
    'no es de tu comercio', 'E1: no se cambia la orden de otro comercio');

  perform public.pruebas_falla(
    format('update public.orden set estado = %L where id_orden = %L', 'entregada', o2),
    'permission denied', 'E2: el comercio no escribe la tabla directo');

  perform public.pruebas_ok(
    (public.resumen_ordenes_comercio() ->> 'ventas_hoy')::int = 10000
    and (public.resumen_ordenes_comercio() ->> 'pedidos_activos')::int = 1,
    'F1: ventas de hoy 10000 y 1 pedido activo (la rechazada no cuenta)');
end $$;

reset role;
do $$
declare
  v_cli uuid := current_setting('pruebas.cli')::uuid;
begin
  -- 4 cambios de o1, 3 de o2 y 1 de o3, un solo aviso por cambio.
  perform public.pruebas_ok(
    (select count(*) from public.notificacion where id_usuario = v_cli)
      = current_setting('pruebas.avisos_cli')::int + 8,
    'G1: cada cambio de estado avisa al cliente una sola vez');
  perform public.pruebas_ok(
    exists (select 1 from public.notificacion
             where id_usuario = v_cli and titulo like 'Orden #% rechazada'
               and mensaje like '%Comercio A HU-21%'),
    'G2: el rechazo avisa al cliente con el comercio');
end $$;

-- Una venta completada otro día no suma en "Ventas hoy".
update public.orden set actualizado_en = now() - interval '2 days'
 where id_orden = current_setting('pruebas.o1')::uuid;

set local role authenticated;
do $$
begin
  perform public.pruebas_ok(
    (public.resumen_ordenes_comercio() ->> 'ventas_hoy')::int = 0,
    'F2: lo completado otro día no cuenta en las ventas de hoy');
end $$;


-- ── Comercio B ───────────────────────────────────────────────────────────
reset role;
select set_config('request.jwt.claims', json_build_object(
  'sub', current_setting('pruebas.duenoB'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(
    (select count(*) from public.ordenes_de_mi_comercio()) = 1
    and (public.resumen_ordenes_comercio() ->> 'pedidos_activos')::int = 1,
    'H1: el otro comercio solo ve y cuenta lo suyo');
end $$;


-- ── Sin comercio y sin sesión ────────────────────────────────────────────
reset role;
select set_config('request.jwt.claims', json_build_object(
  'sub', current_setting('pruebas.cli'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  o4 uuid := current_setting('pruebas.o4')::uuid;
begin
  perform public.pruebas_falla(
    format('select public.cambiar_estado_orden(%L, %L)', o4, 'aceptada'),
    'comercio aprobado', 'I1: un cliente no cambia el estado de una orden');
  perform public.pruebas_falla(
    'select * from public.ordenes_de_mi_comercio()',
    'comercio aprobado', 'I2: un cliente no lista órdenes de comercio');
  perform public.pruebas_falla(
    'select public.resumen_ordenes_comercio()',
    'comercio aprobado', 'I3: un cliente no ve las cifras de un comercio');
end $$;

reset role;
set local role anon;

do $$
begin
  begin
    perform public.resumen_ordenes_comercio();
    raise exception 'FALLO J1: una sesión anónima vio las cifras';
  exception when insufficient_privilege then
    null;
  end;
  perform public.pruebas_log('OK J1: sin sesión no se consulta');
end $$;


-- ── Resultado ────────────────────────────────────────────────────────────
reset role;
select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
