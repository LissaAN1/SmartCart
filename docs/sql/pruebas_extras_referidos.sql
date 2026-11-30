-- =====================================================================
-- SmartCart · Extras · Prueba de referir a un amigo
-- Ejecutar en Supabase → SQL Editor después de extras_referidos.sql.
--
-- Corre todo dentro de una transacción que termina en ROLLBACK: no deja
-- datos cambiados. Cada prueba anota "OK ..." o se detiene con "FALLO ...".
-- Al final devuelve una tabla con una fila por prueba.
--
-- Necesita 3 usuarios. Dentro de la transacción el script les da el rol
-- colaborador a los dos primeros, les crea su perfil de colaborador y deja
-- al tercero sin ese rol.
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
  set_config('pruebas.invita', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 0), ''), true),
  set_config('pruebas.amigo', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 1), ''), true),
  set_config('pruebas.ajeno', coalesce((
    select u.id_usuario::text from public.usuario u
     order by u.id_usuario limit 1 offset 2), ''), true);

do $$
declare
  v_rol int;
  v_id  uuid;
begin
  if '' in (current_setting('pruebas.invita'), current_setting('pruebas.amigo'),
            current_setting('pruebas.ajeno')) then
    raise exception 'FALLO: faltan datos (3 usuarios)';
  end if;

  select id_rol into v_rol from public.rol where codigo = 'colaborador';

  foreach v_id in array array[current_setting('pruebas.invita')::uuid,
                              current_setting('pruebas.amigo')::uuid] loop
    insert into public.usuario_rol (id_usuario, id_rol)
    select v_id, v_rol
     where not exists (
       select 1 from public.usuario_rol ur
        where ur.id_usuario = v_id and ur.id_rol = v_rol);
    insert into public.perfil_colaborador (id_usuario, puntos_saldo, nivel, reputacion)
    values (v_id, 0, 1, 50)
    on conflict (id_usuario) do update set puntos_saldo = 0;
  end loop;

  delete from public.usuario_rol
   where id_usuario = current_setting('pruebas.ajeno')::uuid and id_rol = v_rol;
  delete from public.referido
   where id_referido in (current_setting('pruebas.invita')::uuid,
                         current_setting('pruebas.amigo')::uuid,
                         current_setting('pruebas.ajeno')::uuid);
  update public.usuario set codigo_referido = null
   where id_usuario in (current_setting('pruebas.invita')::uuid,
                        current_setting('pruebas.amigo')::uuid);
end $$;


-- ── Escenario A: el código ───────────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.invita'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
declare
  v_codigo text;
begin
  v_codigo := public.mi_codigo_referido();
  perform set_config('pruebas.codigo', v_codigo, true);

  perform public.pruebas_ok(v_codigo ~ '^SC[A-Z0-9]{6}$',
    'A1: el código tiene el formato SC y 6 letras o números');
  perform public.pruebas_ok(public.mi_codigo_referido() = v_codigo,
    'A2: pedir el código otra vez devuelve el mismo');
end $$;

reset role;


-- ── Escenario B: usar el código ──────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.amigo'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select public.usar_codigo_referido(''abc'')',
    'formato SC1234AB', 'B1: un código con mal formato se rechaza');
  perform public.pruebas_falla(
    'select public.usar_codigo_referido(''SCZZZZZZ'')',
    'No encontramos ese código', 'B2: un código que no existe se rechaza');

  perform public.usar_codigo_referido('  ' || lower(current_setting('pruebas.codigo')) || ' ');

  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_saldo::text from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.amigo'))) = '10',
    'B3: el amigo gana 10 puntos');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select puntos_saldo::text from public.perfil_colaborador where id_usuario = %L',
    current_setting('pruebas.invita'))) = '25',
    'B4: quien invita gana 25 puntos');
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select count(*)::text from public.movimiento_puntos where tipo = ''referido'' and id_usuario in (%L, %L)',
    current_setting('pruebas.invita'), current_setting('pruebas.amigo'))) = '2',
    'B5: cada uno queda con su movimiento de puntos');
  -- Se lee con pruebas_valor (security definer): quien usa el código es el
  -- amigo, y la política de notificacion solo le deja ver sus propios avisos.
  perform public.pruebas_ok(public.pruebas_valor(format(
    'select count(*)::text from public.notificacion where id_usuario = %L and titulo = ''Un amigo usó tu código''',
    current_setting('pruebas.invita'))) = '1',
    'B6: quien invita recibe un aviso');

  perform public.pruebas_falla(
    format('select public.usar_codigo_referido(%L)', current_setting('pruebas.codigo')),
    'Ya usaste el código', 'B7: un amigo solo puede usar un código');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.invita'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    format('select public.usar_codigo_referido(%L)', current_setting('pruebas.codigo')),
    'tu propio código', 'B8: nadie puede usar su propio código');
end $$;


-- ── Escenario C: ver a los invitados ─────────────────────────────────────
do $$
begin
  perform public.pruebas_ok((select count(*) from public.mis_referidos(10, 0)) = 1,
    'C1: quien invita ve a su amigo');
  perform public.pruebas_ok((select r.puntos from public.mis_referidos(10, 0) r) = 25,
    'C2: ve los puntos que le dio');
end $$;

reset role;

select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.amigo'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_ok((select count(*) from public.mis_referidos(10, 0)) = 0,
    'C3: el amigo no ve invitados que no son suyos');
end $$;

reset role;


-- ── Escenario D: permisos ────────────────────────────────────────────────
select set_config('request.jwt.claims',
  json_build_object('sub', current_setting('pruebas.ajeno'), 'role', 'authenticated')::text, true);
set local role authenticated;

do $$
begin
  perform public.pruebas_falla(
    'select public.mi_codigo_referido()',
    'Activa el modo Colaborador', 'D1: quien no es colaborador no tiene código');
  perform public.pruebas_falla(
    'select public.usar_codigo_referido(''SC1234AB'')',
    'Activa el modo Colaborador', 'D2: quien no es colaborador no usa códigos');
  perform public.pruebas_falla(
    'select * from public.mis_referidos(10, 0)',
    'Activa el modo Colaborador', 'D3: quien no es colaborador no ve invitados');
end $$;

reset role;

select set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
set local role anon;

do $$
begin
  perform public.pruebas_falla(
    'select public.mi_codigo_referido()',
    'permission denied', 'D4: sin sesión no hay código');
end $$;

reset role;


select unnest(
  string_to_array(trim(both E'\n' from current_setting('pruebas.log', true)), E'\n')
) as resultado;

rollback;
