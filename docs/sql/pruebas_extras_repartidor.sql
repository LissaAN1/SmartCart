-- =====================================================================
-- SmartCart · Extras · Prueba del chat, la propina y los puntos del repartidor
-- Ejecutar en Supabase → SQL Editor después de extras_repartidor.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita un comercio APROBADO y 3 usuarios que no sean dueños de un
-- comercio. Dentro de la transacción el script crea una orden con entrega
-- "En camino" para el primero (cliente) y el segundo (repartidor); el
-- tercero queda como persona ajena.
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

create function public.pruebas_falla(p_sql text, p_texto text, msg text) returns void
language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if sqlerrm like '%' || p_texto || '%' then
      perform public.pruebas_log('OK ' || msg);
      return;
    end if;
    raise exception 'FALLO % (error inesperado: %)', msg, sqlerrm;
  end;
  raise exception 'FALLO % (no falló)', msg;
end;
$$;

create function public.pruebas_valor(p_sql text) returns text
language plpgsql security definer as $$
declare
  v text;
begin
  execute p_sql into v;
  return v;
end;
$$;

do $$
declare
  v_comercio uuid;
  v_cliente  uuid;
  v_repart   uuid;
  v_ajeno    uuid;
  v_compra   uuid;
  v_orden    uuid;
begin
  select id_comercio into v_comercio from public.comercio
   where estado = 'aprobado' limit 1;
  select id_usuario into v_cliente from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario offset 0 limit 1;
  select id_usuario into v_repart from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario offset 1 limit 1;
  select id_usuario into v_ajeno from public.usuario
   where id_usuario not in (select id_usuario from public.comercio where id_usuario is not null)
   order by id_usuario offset 2 limit 1;
  if v_comercio is null or v_cliente is null or v_repart is null or v_ajeno is null then
    raise exception 'FALLO: falta un comercio aprobado o tres usuarios';
  end if;

  insert into public.perfil_repartidor (id_usuario, estado, disponible, puntos_smart)
  values (v_repart, 'aprobado', true, 0)
  on conflict (id_usuario) do update
    set estado = 'aprobado', disponible = true, puntos_smart = 0;

  insert into public.compra (id_cliente, total) values (v_cliente, 20000)
  returning id_compra into v_compra;
  insert into public.orden (id_compra, id_comercio, id_cliente, tipo_entrega,
                            direccion_entrega, total, tarifa_entrega)
  values (v_compra, v_comercio, v_cliente, 'entrega', 'Calle 1 # 2-3', 20000, 4200)
  returning id_orden into v_orden;

  update public.orden
     set estado = 'lista_para_recoger'
   where id_orden = v_orden;
  update public.orden
     set id_repartidor = v_repart, asignada_en = now(),
         estado = 'en_camino', recogida_repartidor_en = now()
   where id_orden = v_orden;
  insert into public.entrega_codigo (id_orden, codigo) values (v_orden, '4821')
  on conflict (id_orden) do update set codigo = '4821';

  perform set_config('pruebas.cliente', v_cliente::text, true);
  perform set_config('pruebas.repart', v_repart::text, true);
  perform set_config('pruebas.ajeno', v_ajeno::text, true);
  perform set_config('pruebas.orden', v_orden::text, true);
end $$;


-- ── Escenario A: chat entre el cliente y el repartidor ───────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.enviar_mensaje_entrega(v_orden, '  ¿Ya vienes? ');
  perform public.pruebas_ok((select count(*) from public.mensajes_entrega(v_orden)) = 1,
    'A1: el cliente envía un mensaje y lo ve');
  perform public.pruebas_ok((select m.texto from public.mensajes_entrega(v_orden) m) = '¿Ya vienes?',
    'A2: el mensaje se guarda sin espacios sobrantes');
  perform public.pruebas_ok((select m.mio from public.mensajes_entrega(v_orden) m),
    'A3: el autor ve el mensaje como suyo');

  perform public.pruebas_falla(
    format('select public.enviar_mensaje_entrega(%L, %L)', v_orden, '   '),
    'máximo 300 caracteres', 'A4: un mensaje vacío se rechaza');
  perform public.pruebas_falla(
    format('select public.enviar_mensaje_entrega(%L, %L)', v_orden, repeat('a', 301)),
    'máximo 300 caracteres', 'A5: un mensaje de más de 300 caracteres se rechaza');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.repart'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.pruebas_ok((select count(*) from public.mensajes_entrega(v_orden)) = 1,
    'A6: el repartidor ve el mensaje del cliente');
  perform public.pruebas_ok(not (select m.mio from public.mensajes_entrega(v_orden) m),
    'A7: el repartidor lo ve como ajeno');

  perform public.enviar_mensaje_entrega(v_orden, 'Voy a dos cuadras');
  perform public.pruebas_ok((select count(*) from public.mensajes_entrega(v_orden)) = 2,
    'A8: el repartidor responde');
  perform public.pruebas_ok((select m.texto from public.mensajes_entrega(v_orden) m
                              order by m.id_mensaje desc limit 1) = 'Voy a dos cuadras',
    'A9: los mensajes salen en orden');
end $$;

reset role;

do $$
begin
  perform public.pruebas_ok(exists (
    select 1 from public.notificacion n
     where n.id_usuario = current_setting('pruebas.repart')::uuid
       and n.titulo = 'Mensaje de tu cliente'),
    'A10: el repartidor recibe un aviso del mensaje del cliente');
  perform public.pruebas_ok(exists (
    select 1 from public.notificacion n
     where n.id_usuario = current_setting('pruebas.cliente')::uuid
       and n.titulo = 'Mensaje de tu repartidor'),
    'A11: el cliente recibe un aviso del mensaje del repartidor');
end $$;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.ajeno'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.pruebas_falla(
    format('select * from public.mensajes_entrega(%L)', v_orden),
    'No puedes ver este chat', 'A12: una persona ajena no lee el chat');
  perform public.pruebas_falla(
    format('select public.enviar_mensaje_entrega(%L, %L)', v_orden, 'Hola'),
    'No puedes escribir en este chat', 'A13: una persona ajena no escribe en el chat');
  perform public.pruebas_falla(
    'select count(*) from public.mensaje_entrega',
    'permission denied', 'A14: la tabla del chat no se lee directo');
end $$;

reset role;


-- ── Escenario B: puntos por entrega ──────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 2000)', current_setting('pruebas.orden')),
    'cuando el repartidor te entregue', 'B1: no hay propina antes de la entrega');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.repart'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.pruebas_falla(
    format('select * from public.confirmar_entrega(%L, %L)', v_orden, '0000'),
    'El código no coincide', 'B2: un código equivocado no entrega la orden');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_smart::text from public.perfil_repartidor where id_usuario = %L',
    current_setting('pruebas.repart'))) = '0',
    'B3: sin entrega no hay puntos');

  perform public.pruebas_ok((select c.puntos from public.confirmar_entrega(v_orden, '4821') c) = 15,
    'B4: confirmar la entrega devuelve 15 puntos');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_smart::text from public.perfil_repartidor where id_usuario = %L',
    current_setting('pruebas.repart'))) = '15',
    'B5: el repartidor suma 15 Puntos Smart');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_repartidor::text from public.orden where id_orden = %L', v_orden)) = '15',
    'B6: la orden guarda los puntos que dio');

  perform public.pruebas_falla(
    format('select * from public.confirmar_entrega(%L, %L)', v_orden, '4821'),
    'Primero confirma que recogiste', 'B7: no se pueden ganar los puntos dos veces');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_smart::text from public.perfil_repartidor where id_usuario = %L',
    current_setting('pruebas.repart'))) = '15',
    'B8: el saldo de puntos no cambió');
end $$;

reset role;


-- ── Escenario C: propina ─────────────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.ajeno'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 2000)', current_setting('pruebas.orden')),
    'No encontramos esa orden', 'C1: una persona ajena no deja propina');
  perform public.pruebas_ok(public.propina_orden(current_setting('pruebas.orden')::uuid) is null,
    'C2: una persona ajena no ve la propina');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 100)', v_orden),
    'de $500 a $50.000', 'C3: una propina menor a $500 se rechaza');
  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 60000)', v_orden),
    'de $500 a $50.000', 'C4: una propina mayor a $50.000 se rechaza');

  perform public.dejar_propina(v_orden, 2000);
  perform public.pruebas_ok(public.propina_orden(v_orden) = 2000,
    'C5: el cliente deja su propina y la ve');

  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 3000)', v_orden),
    'Ya dejaste propina', 'C6: la propina se deja una sola vez');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.repart'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(public.propina_orden(current_setting('pruebas.orden')::uuid) = 2000,
    'C7: el repartidor ve la propina de su orden');
  perform public.pruebas_ok((select r.propinas from public.resumen_repartidor_hoy() r) = 2000,
    'C8: el resumen de hoy suma la propina');
  perform public.pruebas_ok((select r.puntos_smart from public.resumen_repartidor_hoy() r) = 15,
    'C9: el resumen de hoy muestra los Puntos Smart');
  perform public.pruebas_ok(exists (
    select 1 from public.notificacion n
     where n.id_usuario = current_setting('pruebas.repart')::uuid
       and n.titulo = 'Recibiste una propina'),
    'C10: el repartidor recibe un aviso de la propina');
end $$;

reset role;


-- ── Escenario D: el chat se cierra con la orden ──────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.cliente'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.enviar_mensaje_entrega(v_orden, 'Gracias por todo');
  perform public.pruebas_ok((select count(*) from public.mensajes_entrega(v_orden)) = 3,
    'D1: entregada pero sin cerrar, todavía se puede escribir');

  perform public.confirmar_recepcion(v_orden);
  perform public.pruebas_falla(
    format('select public.enviar_mensaje_entrega(%L, %L)', v_orden, 'Hola otra vez'),
    'Esta entrega ya terminó', 'D2: con la orden cerrada ya no se escribe');
  perform public.pruebas_ok((select count(*) from public.mensajes_entrega(v_orden)) = 3,
    'D3: el historial del chat sigue visible');
end $$;

reset role;


-- ── Escenario E: sin sesión ──────────────────────────────────────────────
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
declare
  v_orden uuid := current_setting('pruebas.orden')::uuid;
begin
  perform public.pruebas_falla(
    format('select * from public.mensajes_entrega(%L)', v_orden),
    'permission denied', 'E1: sin sesión no se lee el chat');
  perform public.pruebas_falla(
    format('select public.dejar_propina(%L, 2000)', v_orden),
    'permission denied', 'E2: sin sesión no se deja propina');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
