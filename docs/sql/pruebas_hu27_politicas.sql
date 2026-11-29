-- =====================================================================
-- SmartCart · HU-27 · Prueba de la moderación de reportes de precios
-- Ejecutar en Supabase → SQL Editor después de sprint3_hu27.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba. Simula sesiones
-- reales: rol `authenticated` + el id del usuario en request.jwt.claims.
--
-- Necesita en la base: un comercio APROBADO, una categoría y al menos 3
-- usuarios. Dentro de la transacción el script le da el rol administrador a
-- uno (y se lo quita a otro), le crea su perfil de colaborador a un tercero
-- con reputación 50, y crea un producto, cuatro reportes sospechosos de
-- colaborador y un reporte de precio incorrecto de un cliente.
-- =====================================================================

begin;

create function public.pruebas_log(msg text) returns void
language sql as $$
  select set_config(
    'pruebas.log',
    coalesce(current_setting('pruebas.log', true), '') || msg || E'\n',
    true);
$$;

-- Anota "OK" o se detiene con "FALLO".
create function public.pruebas_ok(cond boolean, msg text) returns void
language plpgsql as $$
begin
  if cond is not true then
    raise exception 'FALLO %', msg;
  end if;
  perform public.pruebas_log('OK ' || msg);
end;
$$;

-- Anota "OK" si la consulta falla con un mensaje que contiene [p_texto].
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

-- Lee un valor como dueño de la base, sin las políticas RLS: sirve para
-- comprobar el resultado mientras la sesión simulada es la del administrador.
create function public.pruebas_valor(p_sql text) returns text
language plpgsql security definer as $$
declare
  v text;
begin
  execute p_sql into v;
  return v;
end;
$$;

-- ── Preparación (como administrador de la base: RLS no aplica) ───────────
select
  set_config('pruebas.comercio', coalesce((
    select c.id_comercio::text from public.comercio c
     where c.estado = 'aprobado' limit 1), ''), true),
  set_config('pruebas.categoria', coalesce((
    select k.id_categoria::text from public.categoria k limit 1), ''), true),
  set_config('pruebas.admin', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.colab', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true),
  set_config('pruebas.noadmin', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 2), ''), true);

do $$
declare
  v_rol      int;
  v_producto uuid;
  v_n        integer;
begin
  if '' in (current_setting('pruebas.comercio'),
            current_setting('pruebas.categoria'),
            current_setting('pruebas.admin'),
            current_setting('pruebas.colab'),
            current_setting('pruebas.noadmin')) then
    raise exception 'FALLO: faltan datos (comercio aprobado, categoría o 3 usuarios)';
  end if;

  -- admin con el rol administrador; noadmin sin él.
  select id_rol into v_rol from public.rol where codigo = 'administrador';
  insert into public.usuario_rol (id_usuario, id_rol)
  select current_setting('pruebas.admin')::uuid, v_rol
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = current_setting('pruebas.admin')::uuid
        and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.noadmin')::uuid and id_rol = v_rol;

  -- El colaborador parte con reputación 50.
  insert into public.perfil_colaborador (id_usuario, puntos_saldo, nivel, reputacion)
  values (current_setting('pruebas.colab')::uuid, 0, 1, 50)
  on conflict (id_usuario) do update
    set puntos_saldo = 0, nivel = 1, reputacion = 50;

  -- Un producto sin precio.
  insert into public.producto (id_comercio, id_categoria, nombre, codigo_barras)
  values (current_setting('pruebas.comercio')::uuid,
          current_setting('pruebas.categoria')::uuid,
          'Producto de prueba HU-27', '7700000002701')
  returning id_producto into v_producto;
  perform set_config('pruebas.producto', v_producto::text, true);
  delete from public.precio_producto where id_producto = v_producto;

  -- Cuatro reportes de colaborador. Al insertarlos la revisión automática
  -- (HU-15) los rechaza por no tener foto; aquí se dejan como "pendientes de
  -- confirmación", que es lo que ve la bandeja.
  for v_n in 1..4 loop
    insert into public.reporte_precio
      (id_colaborador, id_comercio, id_producto, precio, foto_path,
       latitud, longitud, distancia_m)
    values (current_setting('pruebas.colab')::uuid,
            current_setting('pruebas.comercio')::uuid, v_producto, 9000,
            'prueba/hu27-' || v_n || '.jpg', 3.4519, -76.5320, 10);
  end loop;

  update public.reporte_precio
     set estado = 'pendiente', requiere_confirmacion = true,
         motivo = 'El precio es muy distinto al registrado.', es_falso = false
   where id_producto = v_producto;

  perform set_config('pruebas.r1', (select id_reporte::text from (
    select id_reporte, row_number() over (order by foto_path) n
      from public.reporte_precio where id_producto = v_producto) t where n = 1), true);
  perform set_config('pruebas.r2', (select id_reporte::text from (
    select id_reporte, row_number() over (order by foto_path) n
      from public.reporte_precio where id_producto = v_producto) t where n = 2), true);
  perform set_config('pruebas.r3', (select id_reporte::text from (
    select id_reporte, row_number() over (order by foto_path) n
      from public.reporte_precio where id_producto = v_producto) t where n = 3), true);
  perform set_config('pruebas.r4', (select id_reporte::text from (
    select id_reporte, row_number() over (order by foto_path) n
      from public.reporte_precio where id_producto = v_producto) t where n = 4), true);

  -- La revisión automática pudo restar reputación: se vuelve a dejar en 50.
  update public.perfil_colaborador set reputacion = 50
   where id_usuario = current_setting('pruebas.colab')::uuid;

  -- Un reporte de precio incorrecto de un cliente.
  insert into public.reporte_precio_incorrecto
    (id_usuario, id_producto, precio_reportado, fuente_reportada,
     precio_actualizado_en, motivo)
  values (current_setting('pruebas.noadmin')::uuid, v_producto, 4900,
          'comercio', now(), 'El precio de la góndola es otro.');
  perform set_config('pruebas.cliente', (
    select id_reporte::text from public.reporte_precio_incorrecto
     where id_producto = v_producto), true);
end $$;


-- ── Escenario A: la bandeja (admin) ──────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.admin'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(
    (select count(*) from public.reportes_a_moderar(100, 0) b
      where b.id_reporte in (current_setting('pruebas.r1')::uuid,
                             current_setting('pruebas.r2')::uuid,
                             current_setting('pruebas.r3')::uuid,
                             current_setting('pruebas.r4')::uuid)
        and b.tipo = 'colaborador') = 4,
    'A1: la bandeja trae los reportes sospechosos de colaboradores');

  perform public.pruebas_ok(exists (
    select 1 from public.reportes_a_moderar(100, 0) b
     where b.id_reporte = current_setting('pruebas.cliente')::uuid
       and b.tipo = 'cliente' and b.precio = 4900),
    'A2: la misma bandeja trae el reporte de precio incorrecto del cliente');

  perform public.pruebas_ok(
    (select count(*) from public.reportes_a_moderar(1, 0)) = 1
    and (select count(*) from public.reportes_a_moderar(1, 1)) = 1,
    'A3: la bandeja se pide por páginas (límite y desplazamiento)');
end $$;


-- ── Escenario B: rechazar (r1) ───────────────────────────────────────────
do $$
begin
  perform public.moderar_reporte(current_setting('pruebas.r1')::uuid,
    'rechazar', 'La foto no coincide con el producto.');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado || '',''  || es_falso || '','' || motivo from public.reporte_precio where id_reporte = %L',
    current_setting('pruebas.r1'))) = 'rechazado,true,La foto no coincide con el producto.',
    'B1 (escenario 1): rechazar deja el reporte rechazado con su motivo');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select reputacion::integer from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.colab'))) = '45',
    'B2: rechazar resta 5 de reputación al colaborador (50 → 45)');

  perform public.pruebas_ok(not exists (
    select 1 from public.reportes_a_moderar(100, 0) b
     where b.id_reporte = current_setting('pruebas.r1')::uuid),
    'B3: el reporte rechazado sale de la bandeja');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select count(*) from public.precio_producto where id_producto = %L',
    current_setting('pruebas.producto'))) = '0',
    'B4: rechazar no cambia el precio');
end $$;


-- ── Escenario C: sancionar (r2) ──────────────────────────────────────────
do $$
begin
  perform public.moderar_reporte(current_setting('pruebas.r2')::uuid,
    'sancionar', 'Envía reportes falsos de forma repetida.');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado || '','' || es_falso from public.reporte_precio where id_reporte = %L',
    current_setting('pruebas.r2'))) = 'rechazado,false',
    'C1: sancionar deja el reporte rechazado');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select reputacion::integer from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.colab'))) = '35',
    'C2: la sanción resta 10 de reputación (45 → 35)');
end $$;


-- ── Escenario D: validar (r3) ────────────────────────────────────────────
do $$
begin
  perform public.moderar_reporte(current_setting('pruebas.r3')::uuid, 'validar');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado from public.reporte_precio where id_reporte = %L',
    current_setting('pruebas.r3'))) = 'validado',
    'D1: validar deja el reporte validado');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select precio || '','' || fuente from public.precio_producto where id_producto = %L',
    current_setting('pruebas.producto'))) = '9000,colaborador',
    'D2: validar publica el precio con la fuente "colaborador" (Comunidad)');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select reputacion::integer from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.colab'))) = '36',
    'D3: validar sube 1 de reputación (35 → 36)');
end $$;


-- ── Escenario E: reglas de la moderación (r4 sigue pendiente) ────────────
do $$
begin
  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''rechazar'', null)',
           current_setting('pruebas.r4')),
    'Escribe el motivo',
    'E1: rechazar sin motivo se rechaza');

  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''sancionar'', ''corto'')',
           current_setting('pruebas.r4')),
    'Escribe el motivo',
    'E2: sancionar con un motivo de menos de 10 caracteres se rechaza');

  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''borrar'', null)',
           current_setting('pruebas.r4')),
    'Acción de moderación no válida',
    'E3: una acción desconocida se rechaza');

  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''validar'')',
           current_setting('pruebas.r1')),
    'ya no está pendiente',
    'E4: un reporte ya decidido no se puede moderar otra vez');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado from public.reporte_precio where id_reporte = %L',
    current_setting('pruebas.r4'))) = 'pendiente'
    and public.pruebas_valor(format(
    'select reputacion::integer from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.colab'))) = '36',
    'E5: las decisiones rechazadas no cambian el reporte ni la reputación');
end $$;


-- ── Escenario F: reporte de un cliente ───────────────────────────────────
do $$
begin
  perform public.revisar_reporte_incorrecto(current_setting('pruebas.cliente')::uuid);

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select estado from public.reporte_precio_incorrecto where id_reporte = %L',
    current_setting('pruebas.cliente'))) = 'resuelto',
    'F1: el reporte del cliente queda marcado como revisado');

  perform public.pruebas_ok(not exists (
    select 1 from public.reportes_a_moderar(100, 0) b
     where b.id_reporte = current_setting('pruebas.cliente')::uuid),
    'F2: el reporte revisado sale de la bandeja');

  perform public.pruebas_falla(
    format('select public.revisar_reporte_incorrecto(%L::uuid)',
           current_setting('pruebas.cliente')),
    'ya fue revisado',
    'F3: un reporte ya revisado no se puede revisar otra vez');
end $$;


-- ── Escenario G: sin reportes (escenario 2) ──────────────────────────────
do $$
begin
  perform public.moderar_reporte(current_setting('pruebas.r4')::uuid, 'validar');

  perform public.pruebas_ok(not exists (
    select 1 from public.reportes_a_moderar(100, 0) b
     where b.id_reporte in (current_setting('pruebas.r1')::uuid,
                            current_setting('pruebas.r2')::uuid,
                            current_setting('pruebas.r3')::uuid,
                            current_setting('pruebas.r4')::uuid,
                            current_setting('pruebas.cliente')::uuid)),
    'G1: sin reportes por revisar la bandeja queda vacía (la app muestra "No hay información disponible")');
end $$;

reset role;


-- ── Escenario H: permisos ────────────────────────────────────────────────
-- Una cuenta que no es administrador.
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.noadmin'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.reportes_a_moderar(10, 0)',
    'Solo el administrador',
    'H1: quien no es administrador no ve la bandeja');

  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''validar'')',
           current_setting('pruebas.r4')),
    'Solo el administrador',
    'H2: quien no es administrador no modera reportes');

  perform public.pruebas_falla(
    format('select public.revisar_reporte_incorrecto(%L::uuid)',
           current_setting('pruebas.cliente')),
    'Solo el administrador',
    'H3: quien no es administrador no marca reportes como revisados');
end $$;

reset role;

-- Sin sesión (anon).
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.reportes_a_moderar(10, 0)',
    'permission denied',
    'H4: sin sesión no se ve la bandeja');

  perform public.pruebas_falla(
    format('select public.moderar_reporte(%L::uuid, ''validar'')',
           current_setting('pruebas.r4')),
    'permission denied',
    'H5: sin sesión no se puede moderar');
end $$;

reset role;


-- ── Resultado ────────────────────────────────────────────────────────────
-- Una fila por prueba. Si alguna falló, la ejecución se detuvo antes con un
-- error "FALLO ...".
select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
