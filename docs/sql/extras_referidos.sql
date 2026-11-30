-- =====================================================================
-- SmartCart · Extras · Referir a un amigo
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu15_hu16.sql
-- (movimiento_puntos y perfil_colaborador) y de sprint2_hu24.sql
-- (notificacion). Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. usuario.codigo_referido: el código que el colaborador comparte.
--   2. La tabla referido: quién invitó a quién (cada persona se invita una
--      sola vez) y cuántos puntos dio.
--   3. mi_codigo_referido(): crea (la primera vez) y devuelve el código.
--   4. usar_codigo_referido(): el amigo escribe el código; el colaborador que
--      invita gana 25 puntos y el amigo gana 10.
--   5. mis_referidos(): los amigos que usaron mi código, paginados.
--
-- Los puntos de referidos suman al saldo (se pueden canjear) pero no al
-- nivel, que solo cuenta los reportes validados.
--
-- Las pruebas están en pruebas_extras_referidos.sql.
-- =====================================================================

alter table public.usuario
  add column if not exists codigo_referido text;

create unique index if not exists usuario_codigo_referido_uq
  on public.usuario (codigo_referido) where codigo_referido is not null;


alter table public.movimiento_puntos drop constraint if exists movimiento_puntos_tipo_check;
alter table public.movimiento_puntos add constraint movimiento_puntos_tipo_check
  check (tipo in ('reporte_validado', 'canje', 'ajuste', 'referido'));


create table if not exists public.referido (
  id_referido  uuid primary key references public.usuario (id_usuario) on delete cascade,
  id_referidor uuid not null references public.usuario (id_usuario) on delete cascade,
  puntos       integer not null,
  creado_en    timestamptz not null default now()
);

create index if not exists referido_referidor_idx
  on public.referido (id_referidor, creado_en desc);

alter table public.referido enable row level security;

drop policy if exists referido_select_referidor on public.referido;
create policy referido_select_referidor on public.referido
  for select to authenticated
  using (id_referidor = auth.uid());

revoke insert, update, delete on public.referido from authenticated;


create or replace function public.mi_codigo_referido()
returns text
language plpgsql
security definer
set search_path = public
as $$
declare
  v_codigo text;
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para invitar amigos.'
      using errcode = '42501';
  end if;

  select u.codigo_referido into v_codigo
    from public.usuario u where u.id_usuario = auth.uid();
  if v_codigo is not null then
    return v_codigo;
  end if;

  loop
    v_codigo := 'SC' || upper(substr(md5(random()::text || clock_timestamp()::text), 1, 6));
    exit when not exists (
      select 1 from public.usuario u where u.codigo_referido = v_codigo);
  end loop;

  update public.usuario set codigo_referido = v_codigo
   where id_usuario = auth.uid();
  return v_codigo;
end;
$$;

revoke all on function public.mi_codigo_referido() from public, anon;
grant execute on function public.mi_codigo_referido() to authenticated;


create or replace function public.usar_codigo_referido(p_codigo text)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  c_referidor constant integer := 25;
  c_amigo     constant integer := 10;
  v_codigo    text := upper(btrim(coalesce(p_codigo, '')));
  v_referidor uuid;
  v_nombre    text;
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para usar un código.'
      using errcode = '42501';
  end if;

  if v_codigo !~ '^SC[A-Z0-9]{6}$' then
    raise exception 'El código tiene el formato SC1234AB.';
  end if;

  select u.id_usuario into v_referidor
    from public.usuario u where u.codigo_referido = v_codigo;
  if v_referidor is null then
    raise exception 'No encontramos ese código.';
  end if;
  if v_referidor = auth.uid() then
    raise exception 'No puedes usar tu propio código.';
  end if;
  if exists (select 1 from public.referido r where r.id_referido = auth.uid()) then
    raise exception 'Ya usaste el código de un amigo.';
  end if;

  insert into public.referido (id_referido, id_referidor, puntos)
  values (auth.uid(), v_referidor, c_referidor);

  insert into public.movimiento_puntos (id_usuario, puntos, tipo, motivo)
  values (v_referidor, c_referidor, 'referido', 'Un amigo usó tu código'),
         (auth.uid(), c_amigo, 'referido', 'Usaste el código de un amigo');

  update public.perfil_colaborador
     set puntos_saldo = puntos_saldo + c_referidor
   where id_usuario = v_referidor;
  update public.perfil_colaborador
     set puntos_saldo = puntos_saldo + c_amigo
   where id_usuario = auth.uid();

  select u.nombre into v_nombre from public.usuario u where u.id_usuario = auth.uid();
  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (v_referidor, 'Un amigo usó tu código',
          coalesce(v_nombre, 'Un amigo') || ' usó tu código. Ganaste '
          || c_referidor || ' puntos.');
end;
$$;

revoke all on function public.usar_codigo_referido(text) from public, anon;
grant execute on function public.usar_codigo_referido(text) to authenticated;


create or replace function public.mis_referidos(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  nombre    text,
  puntos    integer,
  creado_en timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para ver tus invitados.'
      using errcode = '42501';
  end if;

  return query
  select u.nombre::text, r.puntos, r.creado_en
    from public.referido r
    join public.usuario u on u.id_usuario = r.id_referido
   where r.id_referidor = auth.uid()
   order by r.creado_en desc, u.nombre
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.mis_referidos(integer, integer) from public, anon;
grant execute on function public.mis_referidos(integer, integer) to authenticated;
