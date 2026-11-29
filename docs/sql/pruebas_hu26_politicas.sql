-- =====================================================================
-- SmartCart · HU-26 · Prueba del canje de puntos por incentivos
-- Ejecutar en Supabase → SQL Editor después de sprint3_hu26.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba. Simula sesiones
-- reales: rol `authenticated` + el id del usuario en request.jwt.claims.
--
-- Necesita en la base al menos 3 usuarios. Dentro de la transacción el script
-- le da el rol colaborador a dos de ellos (y se lo quita al tercero), les
-- crea su perfil de colaborador con puntos de partida y agrega dos
-- incentivos de prueba.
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

-- ── Preparación (como administrador de la base: RLS no aplica) ───────────
select
  set_config('pruebas.colab1', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.colab2', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true),
  set_config('pruebas.nocolab', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 2), ''), true);

do $$
declare
  v_rol int;
  v_u   text;
begin
  if '' in (current_setting('pruebas.colab1'),
            current_setting('pruebas.colab2'),
            current_setting('pruebas.nocolab')) then
    raise exception 'FALLO: faltan datos (3 usuarios)';
  end if;

  select id_rol into v_rol from public.rol where codigo = 'colaborador';
  insert into public.usuario_rol (id_usuario, id_rol)
  select u::uuid, v_rol
    from unnest(array[current_setting('pruebas.colab1'), current_setting('pruebas.colab2')]) u
   where not exists (
     select 1 from public.usuario_rol ur
      where ur.id_usuario = u::uuid and ur.id_rol = v_rol);
  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.nocolab')::uuid and id_rol = v_rol;

  -- colab1 parte con 250 puntos de saldo; colab2 con 40.
  foreach v_u in array array[current_setting('pruebas.colab1'), current_setting('pruebas.colab2')] loop
    insert into public.perfil_colaborador (id_usuario, puntos_saldo, nivel, reputacion)
    values (v_u::uuid,
            case when v_u = current_setting('pruebas.colab1') then 250 else 40 end,
            1, 50)
    on conflict (id_usuario) do update
      set puntos_saldo = case when v_u = current_setting('pruebas.colab1') then 250 else 40 end,
          nivel = 1, reputacion = 50;
    delete from public.movimiento_puntos where id_usuario = v_u::uuid;
    delete from public.canje where id_usuario = v_u::uuid;
  end loop;

  -- Dos incentivos de prueba, uno barato y uno caro.
  insert into public.incentivo (nombre, descripcion, costo_puntos) values
    ('Prueba HU-26 barato', 'Incentivo de prueba', 100),
    ('Prueba HU-26 caro', 'Incentivo de prueba', 1000);
  perform set_config('pruebas.barato', (
    select id_incentivo::text from public.incentivo
     where nombre = 'Prueba HU-26 barato'), true);
  perform set_config('pruebas.caro', (
    select id_incentivo::text from public.incentivo
     where nombre = 'Prueba HU-26 caro'), true);
end $$;


-- ── Escenario A: la lista de incentivos (colab1) ─────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab1'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_primero text;
  v_n       integer;
begin
  select count(*) into v_n from public.incentivos_disponibles(100, 0);
  perform public.pruebas_ok(v_n >= 2,
    'A1: el colaborador ve la lista de incentivos con su costo');

  select nombre into v_primero from public.incentivos_disponibles(1, 0);
  perform public.pruebas_ok(v_primero is not null,
    'A2: la lista se pide por páginas (límite y desplazamiento)');

  perform public.pruebas_ok(
    (select count(*) from public.incentivos_disponibles(1, 1)) = 1,
    'A3: la segunda página trae un incentivo más');
end $$;

reset role;

-- Un incentivo desactivado no aparece.
update public.incentivo set activo = false where nombre = 'Prueba HU-26 caro';

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab1'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(not exists (
    select 1 from public.incentivos_disponibles(100, 0)
     where nombre = 'Prueba HU-26 caro'),
    'A4: un incentivo desactivado no aparece en la lista');
end $$;

reset role;
update public.incentivo set activo = true where nombre = 'Prueba HU-26 caro';


-- ── Escenario B: canje exitoso (colab1, 250 puntos) ──────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab1'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  r record;
begin
  -- B1 (escenario 1): con puntos suficientes el canje descuenta el costo.
  select * into r from public.canjear_incentivo(current_setting('pruebas.barato')::uuid);
  perform public.pruebas_ok(r.puntos = 100 and r.saldo_nuevo = 150,
    'B1: canjear un incentivo de 100 puntos con 250 deja el saldo en 150');

  perform public.pruebas_ok(
    (select puntos_saldo from public.resumen_puntos()) = 150,
    'B2: el saldo de resumen_puntos() baja a 150');

  perform public.pruebas_ok(exists (
    select 1 from public.mis_movimientos_puntos(10, 0)
     where tipo = 'canje' and puntos = -100),
    'B3: el canje queda en el historial de puntos como un movimiento de -100');

  perform public.pruebas_ok(exists (
    select 1 from public.mis_canjes(10, 0)
     where nombre = 'Prueba HU-26 barato' and puntos = 100),
    'B4: el canje aparece en el historial de canjes');

  -- B5: el nivel no baja porque se calcula con los puntos acumulados.
  perform public.pruebas_ok(
    (select nivel from public.resumen_puntos()) = 1
    and (select puntos_acumulados from public.resumen_puntos()) = 0,
    'B5: canjear no cambia los puntos acumulados ni el nivel');
end $$;


-- ── Escenario C: saldo insuficiente (colab1, 150 puntos) ─────────────────
do $$
begin
  -- C1 (escenario 2): el incentivo de 1000 puntos se rechaza y dice cuántos
  -- puntos faltan.
  perform public.pruebas_falla(
    format('select * from public.canjear_incentivo(%L::uuid)',
           current_setting('pruebas.caro')),
    'Te faltan 850 puntos',
    'C1: con saldo insuficiente se rechaza e indica cuántos puntos faltan');

  perform public.pruebas_ok(
    (select puntos_saldo from public.resumen_puntos()) = 150,
    'C2: el canje rechazado no cambia el saldo');

  perform public.pruebas_ok(
    (select count(*) from public.mis_canjes(10, 0)) = 1,
    'C3: el canje rechazado no queda en el historial');
end $$;

reset role;

update public.perfil_colaborador set puntos_saldo = 100
 where id_usuario = current_setting('pruebas.colab1')::uuid;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab1'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  r record;
begin
  select * into r from public.canjear_incentivo(current_setting('pruebas.barato')::uuid);
  perform public.pruebas_ok(r.saldo_nuevo = 0,
    'C4: con el saldo exacto el canje se permite y deja 0');

  perform public.pruebas_falla(
    format('select * from public.canjear_incentivo(%L::uuid)',
           current_setting('pruebas.barato')),
    'Te faltan 100 puntos',
    'C5: con saldo 0 ya no se puede volver a canjear');
end $$;

reset role;


-- ── Escenario D: permisos ────────────────────────────────────────────────
-- Cada colaborador ve solo sus canjes (colab2).
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.colab2'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok(
    (select count(*) from public.mis_canjes(10, 0)) = 0,
    'D1: un colaborador no ve los canjes de otro');

  perform public.pruebas_ok(
    (select count(*) from public.canje) = 0,
    'D2: la tabla canje solo deja leer los canjes propios');

  perform public.pruebas_falla(
    format('select * from public.canjear_incentivo(%L::uuid)',
           current_setting('pruebas.barato')),
    'Te faltan 60 puntos',
    'D3: colab2 con 40 puntos no alcanza un incentivo de 100');

  perform public.pruebas_falla(
    $q$insert into public.canje (id_usuario, nombre, puntos)
       values (auth.uid(), 'trampa', 1)$q$,
    'permission denied',
    'D4: nadie inserta un canje directo en la tabla');

  -- D5: un colaborador no se sube el saldo a mano (se rechaza o no cambia).
  begin
    update public.perfil_colaborador set puntos_saldo = 99999
     where id_usuario = auth.uid();
  exception when others then
    null;
  end;
  perform public.pruebas_ok(
    (select puntos_saldo from public.resumen_puntos()) = 40,
    'D5: nadie se sube el saldo a mano');
end $$;

reset role;

-- Sin el rol colaborador (nocolab).
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.nocolab'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select * from public.incentivos_disponibles(10, 0)',
    'Activa el modo Colaborador',
    'D6: quien no es colaborador no ve los incentivos');

  perform public.pruebas_falla(
    format('select * from public.canjear_incentivo(%L::uuid)',
           current_setting('pruebas.barato')),
    'Activa el modo Colaborador',
    'D7: quien no es colaborador no puede canjear');

  perform public.pruebas_falla(
    'select * from public.mis_canjes(10, 0)',
    'Activa el modo Colaborador',
    'D8: quien no es colaborador no ve canjes');
end $$;

reset role;

-- Sin sesión (anon).
select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    format('select * from public.canjear_incentivo(%L::uuid)',
           current_setting('pruebas.barato')),
    'permission denied',
    'D9: sin sesión no se puede canjear');
end $$;

reset role;


-- ── Resultado ────────────────────────────────────────────────────────────
-- Una fila por prueba. Si alguna falló, la ejecución se detuvo antes con un
-- error "FALLO ...".
select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
