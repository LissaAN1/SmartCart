-- =====================================================================
-- SmartCart · HU-22 · Prueba de las entregas con repartidor
-- Ejecutar en Supabase → SQL Editor después de sprint3_hu22.sql.
--
-- Igual que las pruebas anteriores: corre dentro de una transacción que
-- termina en ROLLBACK (no deja datos), anota "OK ..." o se detiene con
-- "FALLO ...", y al final devuelve una fila por prueba.
--
-- Necesita: un comercio APROBADO y tres usuarios que no sean dueños de un
-- comercio (el cliente y dos repartidores). A los repartidores los aprueba
-- y los pone disponibles aquí dentro; el ROLLBACK lo deshace.
-- =====================================================================

begin;

create function public.pruebas_log(msg text) returns void
language sql as $$
  select set_config(
    'pruebas.log',
    coalesce(current_setting('pruebas.log', true), '') || msg || E'\n',
    true);
$$;

-- Datos de prueba, como administrador de la base (sin RLS ni auth.uid()).
do $$
declare
  v_comercio uuid;
  v_cliente uuid;
  v_r1 uuid;
  v_r2 uuid;
  v_compra uuid;
  v_orden uuid;
  v_otra uuid;
begin
  select id_comercio into v_comercio from public.comercio
   where estado = 'aprobado' limit 1;
  select id_usuario into v_cliente from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario limit 1;
  select id_usuario into v_r1 from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario offset 1 limit 1;
  select id_usuario into v_r2 from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario offset 2 limit 1;
  if v_comercio is null or v_cliente is null or v_r1 is null or v_r2 is null then
    perform public.pruebas_log('SALTADA: falta un comercio aprobado o tres usuarios');
    return;
  end if;
  perform set_config('pruebas.cliente', v_cliente::text, true);
  perform set_config('pruebas.r1', v_r1::text, true);
  perform set_config('pruebas.r2', v_r2::text, true);

  insert into public.perfil_repartidor (id_usuario, estado, disponible)
  values (v_r1, 'aprobado', true), (v_r2, 'aprobado', true)
  on conflict (id_usuario) do update set estado = 'aprobado', disponible = true;

  insert into public.compra (id_cliente, total) values (v_cliente, 30000)
  returning id_compra into v_compra;

  -- Dos entregas listas para recoger (como las dejaría la HU-21).
  -- La primera ya trae el domicilio que el cliente aceptó al comprar (HU-20);
  -- la segunda es como las anteriores al domicilio contraentrega.
  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega,
                            direccion_entrega, total, tarifa_entrega)
  values (v_compra, v_comercio, v_cliente, 'entrega', 'Calle 1 # 2-3', 20000, 4200)
  returning id_orden into v_orden;
  insert into public.orden_item (id_orden, nombre, cantidad, precio_unitario)
  values (v_orden, 'Arroz de prueba', 2, 10000);
  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega,
                            direccion_entrega, total)
  values (v_compra, v_comercio, v_cliente, 'entrega', 'Calle 4 # 5-6', 10000)
  returning id_orden into v_otra;
  update public.orden set estado = 'lista_para_recoger'
   where id_orden in (v_orden, v_otra);

  perform set_config('pruebas.orden', v_orden::text, true);
  perform set_config('pruebas.otra', v_otra::text, true);
  perform public.pruebas_log('OK A1: datos de prueba listos');
end $$;


-- ── Como el repartidor 1: acepta ─────────────────────────────────────────
select set_config(
  'request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.r1', true), 'role', 'authenticated')::text,
  true);
set local role authenticated;

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
  v_otra uuid := nullif(current_setting('pruebas.otra', true), '')::uuid;
  v_rows int;
begin
  if v_orden is null then return; end if;

  select count(*) into v_rows from public.solicitudes_entrega()
   where id_orden in (v_orden, v_otra);
  if v_rows <> 2 then
    raise exception 'FALLO B1: el repartidor disponible ve % de las 2 solicitudes', v_rows;
  end if;
  perform public.pruebas_log('OK B1: el repartidor disponible ve las solicitudes');

  -- Sin disponibilidad no ve ni acepta solicitudes.
  perform public.cambiar_disponibilidad(false);
  select count(*) into v_rows from public.solicitudes_entrega();
  if v_rows <> 0 then
    raise exception 'FALLO B2: sin disponibilidad todavía ve solicitudes';
  end if;
  begin
    perform public.aceptar_entrega(v_orden);
    raise exception 'FALLO B2: aceptó sin estar disponible';
  exception when raise_exception then
    if sqlerrm like 'FALLO%' then raise; end if;
  end;
  perform public.cambiar_disponibilidad(true);
  perform public.pruebas_log('OK B2: sin disponibilidad no ve ni acepta solicitudes');

  -- El repartidor ve el domicilio que pagará el cliente; la orden antigua,
  -- uno calculado con la misma fórmula.
  if (select tarifa from public.solicitudes_entrega() where id_orden = v_orden) <> 4200
     or (select tarifa from public.solicitudes_entrega() where id_orden = v_otra) < 3000 then
    raise exception 'FALLO B2b: la solicitud no muestra el domicilio de la orden';
  end if;
  perform public.pruebas_log('OK B2b: la solicitud muestra el domicilio que el cliente aceptó al comprar');

  -- Escenario 1: acepta y la orden queda a su nombre.
  perform public.aceptar_entrega(v_orden);
  select count(*) into v_rows from public.orden
   where id_orden = v_orden and id_repartidor = auth.uid();
  if v_rows <> 1 then
    raise exception 'FALLO B3: la orden aceptada no quedó asignada (o no la ve)';
  end if;
  select count(*) into v_rows from public.entrega_en_curso() where id_orden = v_orden;
  if v_rows <> 1 then
    raise exception 'FALLO B3: la entrega aceptada no aparece en curso';
  end if;
  perform public.pruebas_log('OK B3: aceptar asigna la orden y la deja en curso');

  if (select tarifa from public.entrega_en_curso() where id_orden = v_orden) <> 4200 then
    raise exception 'FALLO B3b: aceptar cambió el domicilio acordado con el cliente';
  end if;
  perform public.pruebas_log('OK B3b: aceptar no cambia el domicilio acordado con el cliente');

  -- El código no se lee directo.
  begin
    perform * from public.entrega_codigo;
    raise exception 'FALLO B4: el repartidor leyó el código de entrega';
  exception when insufficient_privilege then
    perform public.pruebas_log('OK B4: el repartidor no puede leer el código');
  end;

  -- Una entrega a la vez.
  begin
    perform public.aceptar_entrega(v_otra);
    raise exception 'FALLO B5: aceptó una segunda entrega';
  exception when raise_exception then
    if sqlerrm like 'FALLO%' then raise; end if;
    perform public.pruebas_log('OK B5: no acepta otra con una entrega en curso');
  end;

  -- No entrega sin recoger.
  begin
    perform * from public.confirmar_entrega(v_orden, '0000');
    raise exception 'FALLO B6: entregó sin recoger';
  exception when raise_exception then
    if sqlerrm like 'FALLO%' then raise; end if;
    perform public.pruebas_log('OK B6: no se entrega sin recoger primero');
  end;

  perform public.confirmar_recogida_entrega(v_orden);
  if (select estado from public.orden where id_orden = v_orden) <> 'en_camino' then
    raise exception 'FALLO B7: recoger no la pasó a "En camino"';
  end if;
  perform public.pruebas_log('OK B7: al recoger, la orden pasa a "En camino"');
end $$;


-- ── Como el cliente: ve el código ────────────────────────────────────────
reset role;
select set_config(
  'request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente', true), 'role', 'authenticated')::text,
  true);
set local role authenticated;

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
  v_codigo text;
begin
  if v_orden is null then return; end if;
  v_codigo := public.codigo_entrega(v_orden);
  if v_codigo is null or v_codigo !~ '^[0-9]{4}$' then
    raise exception 'FALLO C1: el cliente no ve el código de 4 dígitos';
  end if;
  perform set_config('pruebas.codigo', v_codigo, true);
  perform public.pruebas_log('OK C1: el cliente ve el código para el repartidor');
end $$;


-- ── Como el repartidor 1: entrega ────────────────────────────────────────
reset role;
select set_config(
  'request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.r1', true), 'role', 'authenticated')::text,
  true);
set local role authenticated;

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
  v_codigo text := current_setting('pruebas.codigo', true);
  v_malo text;
  v_minutos int;
  v_entregas int;
begin
  if v_orden is null then return; end if;

  v_malo := lpad(((v_codigo::int + 1) % 10000)::text, 4, '0');
  begin
    perform * from public.confirmar_entrega(v_orden, v_malo);
    raise exception 'FALLO D1: entregó con un código equivocado';
  exception when raise_exception then
    if sqlerrm like 'FALLO%' then raise; end if;
    perform public.pruebas_log('OK D1: con un código equivocado no se entrega');
  end;

  -- Escenario 3: con el código correcto queda entregada.
  select minutos into v_minutos from public.confirmar_entrega(v_orden, v_codigo);
  if v_minutos is null or v_minutos < 1
     or (select estado from public.orden where id_orden = v_orden) <> 'entregada' then
    raise exception 'FALLO D2: la orden no quedó entregada';
  end if;
  perform public.pruebas_log('OK D2: con el código correcto la orden queda entregada');

  select entregas into v_entregas from public.resumen_repartidor_hoy();
  if v_entregas < 1 then
    raise exception 'FALLO D3: el resumen de hoy no cuenta la entrega';
  end if;
  if exists (select 1 from public.entrega_en_curso()) then
    raise exception 'FALLO D3: la entrega sigue en curso';
  end if;
  perform public.pruebas_log('OK D3: el resumen de hoy la cuenta y ya no está en curso');
end $$;


-- ── Como el repartidor 2: llegó tarde ────────────────────────────────────
reset role;
select set_config(
  'request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.r2', true), 'role', 'authenticated')::text,
  true);
set local role authenticated;

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
  v_otra uuid := nullif(current_setting('pruebas.otra', true), '')::uuid;
  v_rows int;
begin
  if v_orden is null then return; end if;

  select count(*) into v_rows from public.solicitudes_entrega() where id_orden = v_orden;
  if v_rows <> 0 then
    raise exception 'FALLO E1: la solicitud tomada sigue en la lista';
  end if;

  -- Escenario 2: la solicitud ya la tomó otro repartidor.
  begin
    perform public.aceptar_entrega(v_orden);
    raise exception 'FALLO E1: aceptó una solicitud ya tomada';
  exception when raise_exception then
    if sqlerrm like 'FALLO%' then raise; end if;
    if sqlerrm not like '%ya no está disponible%' then
      raise exception 'FALLO E1: mensaje inesperado: %', sqlerrm;
    end if;
    perform public.pruebas_log('OK E1: una solicitud tomada "ya no está disponible"');
  end;

  select count(*) into v_rows from public.orden where id_orden = v_orden;
  if v_rows <> 0 then
    raise exception 'FALLO E2: otro repartidor ve la orden ajena';
  end if;
  perform public.pruebas_log('OK E2: otro repartidor no ve la orden ajena');

  -- La otra sigue libre y este sí la puede tomar.
  perform public.aceptar_entrega(v_otra);
  perform public.pruebas_log('OK E3: la siguiente solicitud la toma otro repartidor');
end $$;


-- ── Como el cliente: confirma la recepción (HU-23) ───────────────────────
reset role;
select set_config(
  'request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente', true), 'role', 'authenticated')::text,
  true);
set local role authenticated;

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
begin
  if v_orden is null then return; end if;
  if public.codigo_entrega(v_orden) is not null then
    raise exception 'FALLO F1: el código sigue visible después de entregar';
  end if;
  perform public.confirmar_recepcion(v_orden);
  perform public.pruebas_log('OK F1: entregada, el cliente confirma la recepción');
end $$;


-- ── Avisos al cliente (como administrador de la base) ────────────────────
reset role;
select set_config('request.jwt.claims', '', true);

do $$
declare
  v_orden uuid := nullif(current_setting('pruebas.orden', true), '')::uuid;
  v_numero bigint;
  v_rows int;
begin
  if v_orden is null then return; end if;
  select numero into v_numero from public.orden where id_orden = v_orden;
  select count(*) into v_rows from public.notificacion
   where id_usuario = current_setting('pruebas.cliente')::uuid
     and (titulo like '%#' || v_numero || ' va en camino%'
          or titulo like '%#' || v_numero || ' fue entregada%');
  if v_rows <> 2 then
    raise exception 'FALLO G1: el cliente recibió % de los 2 avisos', v_rows;
  end if;
  perform public.pruebas_log('OK G1: el cliente recibe "En camino" y "Entregada"');
end $$;


-- ── Sin sesión ───────────────────────────────────────────────────────────
set local role anon;

do $$
begin
  begin
    perform * from public.solicitudes_entrega();
    raise exception 'FALLO H1: una sesión anónima vio solicitudes';
  exception when insufficient_privilege then
    perform public.pruebas_log('OK H1: sin sesión no se ven solicitudes');
  end;
end $$;


-- ── Resultado ────────────────────────────────────────────────────────────
reset role;
select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
