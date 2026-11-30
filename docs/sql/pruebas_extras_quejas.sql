-- =====================================================================
-- SmartCart · Extras · Prueba de las quejas y reclamos
-- Ejecutar en Supabase → SQL Editor después de extras_quejas.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita al menos 3 usuarios. Dentro de la transacción el script le da el
-- rol administrador a uno y se lo quita a los otros dos.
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

select
  set_config('pruebas.admin', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.autor', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true),
  set_config('pruebas.otro', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 2), ''), true);

do $$
declare
  v_rol int;
begin
  if '' in (current_setting('pruebas.admin'), current_setting('pruebas.autor'),
            current_setting('pruebas.otro')) then
    raise exception 'FALLO: faltan datos (3 usuarios)';
  end if;

  select id_rol into v_rol from public.rol where codigo = 'administrador';
  insert into public.usuario_rol (id_usuario, id_rol)
  select current_setting('pruebas.admin')::uuid, v_rol
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = current_setting('pruebas.admin')::uuid
        and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario in (current_setting('pruebas.autor')::uuid,
                        current_setting('pruebas.otro')::uuid)
     and id_rol = v_rol;
end $$;


-- ── Escenario A: enviar y ver las propias (autor) ────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.autor'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_id uuid;
begin
  v_id := public.crear_queja('  Demora en la entrega  ', 'El pedido llegó una hora tarde.');
  perform set_config('pruebas.queja', v_id::text, true);

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select asunto || '','' || estado from public.queja where id_queja = %L', v_id))
    = 'Demora en la entrega,abierta',
    'A1: enviar una queja la guarda abierta y sin espacios sobrantes');

  perform public.pruebas_ok(exists (
    select 1 from public.mis_quejas(10, 0) q where q.id_queja = v_id),
    'A2: el autor ve su queja en mis_quejas');

  perform public.pruebas_ok(
    (select count(*) from public.queja where id_usuario = current_setting('pruebas.autor')::uuid) >= 1,
    'A3: la política deja al autor leer sus quejas');

  perform public.pruebas_falla(
    'select public.crear_queja(''ab'', ''El pedido llegó una hora tarde.'')',
    'El asunto debe tener',
    'A4: un asunto de menos de 3 caracteres se rechaza');

  perform public.pruebas_falla(
    'select public.crear_queja(''Demora'', ''corta'')',
    'La descripción debe tener',
    'A5: una descripción de menos de 10 caracteres se rechaza');

  perform public.pruebas_falla(
    'select * from public.quejas_admin(10, 0)',
    'Solo el administrador',
    'A6: el autor no ve la bandeja del administrador');

  perform public.pruebas_falla(
    format('select public.gestionar_queja(%L::uuid, ''en_revision'')', v_id),
    'Solo el administrador',
    'A7: el autor no puede gestionar su propia queja');
end $$;

reset role;


-- ── Escenario B: otro usuario no ve las quejas ajenas ────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.otro'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(not exists (
    select 1 from public.mis_quejas(100, 0) q
     where q.id_queja = current_setting('pruebas.queja')::uuid),
    'B1: otro usuario no ve la queja en mis_quejas');

  perform public.pruebas_ok(not exists (
    select 1 from public.queja q
     where q.id_queja = current_setting('pruebas.queja')::uuid),
    'B2: otro usuario no puede leer la tabla queja ajena');
end $$;

reset role;


-- ── Escenario C: el administrador gestiona ───────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.admin'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_id uuid := current_setting('pruebas.queja')::uuid;
begin
  perform public.pruebas_ok(exists (
    select 1 from public.quejas_admin(100, 0) q
     where q.id_queja = v_id and q.estado = 'abierta' and q.autor <> ''),
    'C1: la bandeja del administrador trae la queja con su autor');

  perform public.gestionar_queja(v_id, 'en_revision');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado from public.queja where id_queja = %L', v_id)) = 'en_revision',
    'C2: el administrador la pone en revisión');

  perform public.pruebas_falla(
    format('select public.gestionar_queja(%L::uuid, ''en_revision'')', v_id),
    'ya está en revisión',
    'C3: no se puede poner en revisión dos veces');

  perform public.pruebas_falla(
    format('select public.gestionar_queja(%L::uuid, ''resuelta'', ''corta'')', v_id),
    'La respuesta debe tener',
    'C4: resolver con una respuesta corta se rechaza');

  perform public.pruebas_falla(
    format('select public.gestionar_queja(%L::uuid, ''borrar'')', v_id),
    'Estado de queja no válido',
    'C5: un estado desconocido se rechaza');

  perform public.gestionar_queja(v_id, 'resuelta', 'Ya hablamos con el repartidor.');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado || '','' || respuesta from public.queja where id_queja = %L', v_id))
    = 'resuelta,Ya hablamos con el repartidor.',
    'C6: resolver guarda la respuesta');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select count(*) from public.notificacion where id_usuario = %L and titulo = ''Respondimos tu queja''',
    current_setting('pruebas.autor'))) = '1',
    'C7: el autor recibe un aviso con la respuesta');

  perform public.pruebas_falla(
    format('select public.gestionar_queja(%L::uuid, ''resuelta'', ''Otra respuesta distinta.'')', v_id),
    'ya fue resuelta',
    'C8: una queja resuelta no se vuelve a gestionar');

  perform public.pruebas_falla(
    'select public.gestionar_queja(gen_random_uuid(), ''en_revision'')',
    'ya no existe',
    'C9: gestionar una queja que no existe se rechaza');
end $$;

reset role;


-- ── Escenario D: sin sesión ──────────────────────────────────────────────
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select public.crear_queja(''Demora'', ''El pedido llegó una hora tarde.'')',
    'permission denied',
    'D1: sin sesión no se envían quejas');

  perform public.pruebas_falla(
    'select * from public.mis_quejas(10, 0)',
    'permission denied',
    'D2: sin sesión no se ven quejas');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
