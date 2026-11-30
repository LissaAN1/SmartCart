-- =====================================================================
-- SmartCart · Extras · Prueba de los ajustes de cuenta y del negocio
-- Ejecutar en Supabase → SQL Editor después de extras_ajustes.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita 2 usuarios que no sean dueños de un comercio. Dentro de la
-- transacción el script le crea un comercio aprobado al primero.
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

-- Usuarios sin comercio: así no hay que borrar uno que ya tenga órdenes.
select
  set_config('pruebas.uno', coalesce((
    select u.id_usuario::text from public.usuario u
     where not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.dos', coalesce((
    select u.id_usuario::text from public.usuario u
     where not exists (select 1 from public.comercio c where c.id_usuario = u.id_usuario)
     order by u.id_usuario limit 1 offset 1), ''), true);

do $$
begin
  if '' in (current_setting('pruebas.uno'), current_setting('pruebas.dos')) then
    raise exception 'FALLO: faltan datos (2 usuarios sin comercio)';
  end if;

  insert into public.comercio (id_usuario, nombre, direccion, ciudad,
                               hora_apertura, hora_cierre, tipo_servicio, estado)
  values (current_setting('pruebas.uno')::uuid, 'Tienda Prueba', 'Calle 1',
          'Cali', '08:00', '18:00', 'ambos', 'aprobado');
end $$;


-- ── Escenario A: datos personales ────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.uno'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.actualizar_mi_perfil('  Nombre Nuevo ', ' 3001112233 ');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select nombre || '','' || telefono from public.usuario where id_usuario = %L',
    current_setting('pruebas.uno'))) = 'Nombre Nuevo,3001112233',
    'A1: el perfil se guarda sin espacios sobrantes');

  perform public.actualizar_mi_perfil('Nombre Nuevo', '');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select (telefono is null)::text from public.usuario where id_usuario = %L',
    current_setting('pruebas.uno'))) = 'true',
    'A2: un teléfono vacío queda sin valor');

  perform public.pruebas_falla(
    'select public.actualizar_mi_perfil('' '', ''3001112233'')',
    'Escribe tu nombre completo', 'A3: el nombre es obligatorio');
  perform public.pruebas_falla(
    'select public.actualizar_mi_perfil(''Ana'', ''abc'')',
    'teléfono válido', 'A4: el teléfono tiene que parecer un número');
end $$;


-- ── Escenario B: datos del negocio ───────────────────────────────────────
do $$
begin
  perform public.actualizar_mi_comercio(' Tienda Nueva ', ' Calle 5 # 10-20 ', '07:30', '21:00');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select nombre || '','' || direccion || '','' || hora_apertura || '','' || hora_cierre || '','' || estado from public.comercio where id_usuario = %L',
    current_setting('pruebas.uno'))) = 'Tienda Nueva,Calle 5 # 10-20,07:30,21:00,aprobado',
    'B1: el negocio se guarda y el estado de aprobación no cambia');

  perform public.pruebas_falla(
    'select public.actualizar_mi_comercio(''ab'', ''Calle'', ''08:00'', ''18:00'')',
    'al menos 3 caracteres', 'B2: el nombre pide 3 caracteres');
  perform public.pruebas_falla(
    'select public.actualizar_mi_comercio(''Tienda'', '' '', ''08:00'', ''18:00'')',
    'Escribe la dirección', 'B3: la dirección es obligatoria');
  perform public.pruebas_falla(
    'select public.actualizar_mi_comercio(''Tienda'', ''Calle'', ''8am'', ''18:00'')',
    'formato HH:mm', 'B4: el horario usa HH:mm');
  perform public.pruebas_falla(
    'select public.actualizar_mi_comercio(''Tienda'', ''Calle'', ''18:00'', ''08:00'')',
    'después de la apertura', 'B5: el cierre es posterior a la apertura');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.dos'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select public.actualizar_mi_comercio(''Tienda'', ''Calle'', ''08:00'', ''18:00'')',
    'No tienes un comercio', 'B6: quien no tiene comercio no puede editarlo');
end $$;


-- ── Escenario C: avisos ──────────────────────────────────────────────────
do $$
begin
  perform public.pruebas_ok(public.mis_avisos_activos(),
    'C1: los avisos vienen activados por defecto');
  perform public.guardar_avisos_activos(false);
  perform public.pruebas_ok(not public.mis_avisos_activos(),
    'C2: la persona puede desactivar sus avisos');
end $$;

reset role;

do $$
declare
  v_antes int;
begin
  select count(*) into v_antes from public.notificacion
   where id_usuario = current_setting('pruebas.dos')::uuid;
  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (current_setting('pruebas.dos')::uuid, 'Prueba', 'Con avisos apagados');
  perform public.pruebas_ok((select count(*) from public.notificacion
    where id_usuario = current_setting('pruebas.dos')::uuid) = v_antes,
    'C3: con los avisos apagados no se crean notificaciones');

  update public.usuario set avisos_activos = true
   where id_usuario = current_setting('pruebas.dos')::uuid;
  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (current_setting('pruebas.dos')::uuid, 'Prueba', 'Con avisos activos');
  perform public.pruebas_ok((select count(*) from public.notificacion
    where id_usuario = current_setting('pruebas.dos')::uuid) = v_antes + 1,
    'C4: con los avisos activos sí se crean');
end $$;


-- ── Escenario D: sin sesión ──────────────────────────────────────────────
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select public.actualizar_mi_perfil(''Ana'', '''')',
    'permission denied', 'D1: sin sesión no se editan los datos');
  perform public.pruebas_falla(
    'select public.mis_avisos_activos()',
    'permission denied', 'D2: sin sesión no se consultan los avisos');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
