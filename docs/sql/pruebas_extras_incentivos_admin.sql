-- =====================================================================
-- SmartCart · Extras · Prueba de la configuración de incentivos
-- Ejecutar en Supabase → SQL Editor después de extras_incentivos_admin.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita al menos 2 usuarios. Dentro de la transacción el script le da el
-- rol administrador a uno y se lo quita al otro.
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
  set_config('pruebas.noadmin', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true);

do $$
declare
  v_rol int;
begin
  if '' in (current_setting('pruebas.admin'), current_setting('pruebas.noadmin')) then
    raise exception 'FALLO: faltan datos (2 usuarios)';
  end if;

  select id_rol into v_rol from public.rol where codigo = 'administrador';
  insert into public.usuario_rol (id_usuario, id_rol)
  select current_setting('pruebas.admin')::uuid, v_rol
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = current_setting('pruebas.admin')::uuid
        and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.noadmin')::uuid and id_rol = v_rol;
end $$;


-- ── Escenario A: crear y editar (admin) ──────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.admin'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_id uuid;
begin
  v_id := public.guardar_incentivo(null, '  Incentivo de prueba  ',
    'Una descripción.', 250, true);
  perform set_config('pruebas.inc', v_id::text, true);

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select nombre || '','' || costo_puntos || '','' || activo from public.incentivo where id_incentivo = %L',
    v_id)) = 'Incentivo de prueba,250,true',
    'A1: crear un incentivo lo guarda sin espacios sobrantes y disponible');

  perform public.guardar_incentivo(v_id, 'Incentivo de prueba',
    'Una descripción.', 300, false);

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select costo_puntos || '','' || activo from public.incentivo where id_incentivo = %L',
    v_id)) = '300,false',
    'A2: editar cambia el costo y lo puede desactivar');

  perform public.pruebas_ok(exists (
    select 1 from public.incentivos_admin(100, 0) i
     where i.id_incentivo = v_id and not i.activo),
    'A3: la lista del administrador incluye los incentivos desactivados');

  perform public.pruebas_ok(
    (select count(*) from public.incentivos_admin(1, 0)) = 1,
    'A4: la lista se pide por páginas');
end $$;


-- ── Escenario B: reglas ──────────────────────────────────────────────────
do $$
begin
  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''ab'', '''', 100, true)',
    'El nombre debe tener',
    'B1: un nombre de menos de 3 caracteres se rechaza');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''Incentivo válido'', '''', 0, true)',
    'El costo debe estar',
    'B2: un costo de 0 se rechaza');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''Incentivo válido'', '''', 100001, true)',
    'El costo debe estar',
    'B3: un costo mayor al máximo se rechaza');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''Incentivo de prueba'', '''', 100, true)',
    'Ya existe un incentivo',
    'B4: un nombre repetido se rechaza');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(gen_random_uuid(), ''Otro incentivo'', '''', 100, true)',
    'ya no existe',
    'B5: editar un incentivo que no existe se rechaza');
end $$;

reset role;


-- ── Escenario C: lo que ve el colaborador ────────────────────────────────
do $$
begin
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select count(*) from public.incentivo where id_incentivo = %L and not activo',
    current_setting('pruebas.inc'))) = '1',
    'C1: el incentivo desactivado sigue guardado (el historial de canjes no se pierde)');
end $$;


-- ── Escenario D: permisos ────────────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.noadmin'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.incentivos_admin(10, 0)',
    'Solo el administrador',
    'D1: quien no es administrador no ve la lista de gestión');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''Incentivo ajeno'', '''', 100, true)',
    'Solo el administrador',
    'D2: quien no es administrador no crea incentivos');

  perform public.pruebas_falla(
    format('select public.guardar_incentivo(%L::uuid, ''Cambio ajeno'', '''', 1, true)',
           current_setting('pruebas.inc')),
    'Solo el administrador',
    'D3: quien no es administrador no edita incentivos');
end $$;

reset role;

select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.incentivos_admin(10, 0)',
    'permission denied',
    'D4: sin sesión no se ve la lista de gestión');

  perform public.pruebas_falla(
    'select public.guardar_incentivo(null, ''Incentivo anon'', '''', 100, true)',
    'permission denied',
    'D5: sin sesión no se crean incentivos');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
