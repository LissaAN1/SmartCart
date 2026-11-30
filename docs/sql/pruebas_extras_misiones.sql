-- =====================================================================
-- SmartCart · Extras · Prueba de las misiones del colaborador
-- Ejecutar en Supabase → SQL Editor después de extras_misiones.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita un comercio APROBADO, una categoría y al menos 2 usuarios. Dentro
-- de la transacción el script le da el rol colaborador a uno (y se lo quita
-- al otro) y crea tres productos: uno sin precio, uno con precio de hace 10
-- días y uno con precio de hoy.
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

select
  set_config('pruebas.comercio', coalesce((
    select c.id_comercio::text from public.comercio c
     where c.estado = 'aprobado' limit 1), ''), true),
  set_config('pruebas.categoria', coalesce((
    select k.id_categoria::text from public.categoria k limit 1), ''), true),
  set_config('pruebas.colab', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.otro', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true);

do $$
declare
  v_rol  int;
  v_sin  uuid;
  v_viejo uuid;
  v_hoy  uuid;
begin
  if '' in (current_setting('pruebas.comercio'), current_setting('pruebas.categoria'),
            current_setting('pruebas.colab'), current_setting('pruebas.otro')) then
    raise exception 'FALLO: faltan datos (comercio aprobado, categoría o 2 usuarios)';
  end if;

  select id_rol into v_rol from public.rol where codigo = 'colaborador';
  insert into public.usuario_rol (id_usuario, id_rol)
  select current_setting('pruebas.colab')::uuid, v_rol
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = current_setting('pruebas.colab')::uuid
        and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.otro')::uuid and id_rol = v_rol;

  insert into public.producto (id_comercio, id_categoria, nombre)
  values (current_setting('pruebas.comercio')::uuid,
          current_setting('pruebas.categoria')::uuid, 'Mision sin precio')
  returning id_producto into v_sin;
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (current_setting('pruebas.comercio')::uuid,
          current_setting('pruebas.categoria')::uuid, 'Mision con precio viejo')
  returning id_producto into v_viejo;
  insert into public.producto (id_comercio, id_categoria, nombre)
  values (current_setting('pruebas.comercio')::uuid,
          current_setting('pruebas.categoria')::uuid, 'Mision con precio de hoy')
  returning id_producto into v_hoy;

  delete from public.precio_producto where id_producto = v_sin;
  -- El trigger precio_producto_fecha fija actualizado_en = now() en cada
  -- cambio: se apaga solo para dejar un precio de hace 10 días.
  alter table public.precio_producto disable trigger precio_producto_fecha;
  insert into public.precio_producto (id_producto, precio, actualizado_en)
  values (v_viejo, 5000, now() - interval '10 days'),
         (v_hoy, 5000, now());
  alter table public.precio_producto enable trigger precio_producto_fecha;

  perform set_config('pruebas.sin', v_sin::text, true);
  perform set_config('pruebas.viejo', v_viejo::text, true);
  perform set_config('pruebas.hoy', v_hoy::text, true);
end $$;


-- ── Escenario A: lo que ve el colaborador ────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(exists (
    select 1 from public.misiones_colaborador(1000, 0) m
     where m.id_producto = current_setting('pruebas.sin')::uuid
       and m.motivo = 'sin_precio' and m.puntos = 20),
    'A1: un producto sin precio es una misión de 20 puntos');

  perform public.pruebas_ok(exists (
    select 1 from public.misiones_colaborador(1000, 0) m
     where m.id_producto = current_setting('pruebas.viejo')::uuid
       and m.motivo = 'desactualizado' and m.puntos = 15),
    'A2: un precio de hace más de 7 días es una misión de 15 puntos');

  perform public.pruebas_ok(not exists (
    select 1 from public.misiones_colaborador(1000, 0) m
     where m.id_producto = current_setting('pruebas.hoy')::uuid),
    'A3: un producto con precio de hoy no es misión');

  perform public.pruebas_ok(
    (select m.puntos from public.misiones_colaborador(1, 0) m) >=
    (select m.puntos from public.misiones_colaborador(1, 1) m),
    'A4: la lista va de la mayor recompensa a la menor y se pide por páginas');

  perform public.pruebas_ok(exists (
    select 1 from public.misiones_colaborador(1000, 0) m
     where m.id_producto = current_setting('pruebas.sin')::uuid
       and m.comercio <> ''),
    'A5: cada misión trae el nombre del comercio');
end $$;

reset role;


-- ── Escenario B: permisos ────────────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.otro'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.misiones_colaborador(10, 0)',
    'Activa el modo Colaborador',
    'B1: quien no es colaborador no ve las misiones');
end $$;

reset role;

select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.misiones_colaborador(10, 0)',
    'permission denied',
    'B2: sin sesión no se ven las misiones');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
