-- =====================================================================
-- SmartCart · Sprint 3 · HU-26 (canje de puntos por incentivos)
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu15_hu16.sql.
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. incentivo: el catálogo de recompensas con su costo en puntos.
--   2. canje: el historial de canjes de cada colaborador.
--   3. incentivos_disponibles(), canjear_incentivo() y mis_canjes().
--
-- El canje descuenta del saldo (perfil_colaborador.puntos_saldo) y anota un
-- movimiento de puntos negativo de tipo 'canje'. El nivel no baja: se calcula
-- con los puntos acumulados por reportes validados.
--
-- Las pruebas están en pruebas_hu26_politicas.sql.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Incentivos
-- ---------------------------------------------------------------------
create table if not exists public.incentivo (
  id_incentivo uuid primary key default gen_random_uuid(),
  nombre       text not null,
  descripcion  text not null default '',
  costo_puntos integer not null,
  activo       boolean not null default true,
  creado_en    timestamptz not null default now()
);

alter table public.incentivo drop constraint if exists incentivo_costo_check;
alter table public.incentivo add constraint incentivo_costo_check
  check (costo_puntos > 0);

create unique index if not exists incentivo_nombre_uq on public.incentivo (nombre);

alter table public.incentivo enable row level security;

drop policy if exists incentivo_select_colaborador on public.incentivo;
create policy incentivo_select_colaborador on public.incentivo
  for select to authenticated
  using (activo and public.es_colaborador());

revoke insert, update, delete on public.incentivo from authenticated;

insert into public.incentivo (nombre, descripcion, costo_puntos) values
  ('Bono de $5.000', 'Bono de $5.000 para compras en comercios aliados.', 100),
  ('Bono de $10.000', 'Bono de $10.000 para compras en comercios aliados.', 200),
  ('Domicilio gratis', 'Un domicilio sin costo en tu próxima compra.', 150),
  ('Bono de $25.000', 'Bono de $25.000 para compras en comercios aliados.', 500)
on conflict (nombre) do nothing;


-- ---------------------------------------------------------------------
-- 2. Canjes
-- ---------------------------------------------------------------------
create table if not exists public.canje (
  id_canje        uuid primary key default gen_random_uuid(),
  id_usuario      uuid not null references public.usuario (id_usuario) on delete cascade,
  id_incentivo    uuid references public.incentivo (id_incentivo) on delete set null,
  nombre          text not null,
  puntos          integer not null,
  creado_en       timestamptz not null default now()
);

alter table public.canje drop constraint if exists canje_puntos_check;
alter table public.canje add constraint canje_puntos_check check (puntos > 0);

create index if not exists canje_usuario_idx
  on public.canje (id_usuario, creado_en desc);

alter table public.canje enable row level security;

drop policy if exists canje_select_own on public.canje;
create policy canje_select_own on public.canje
  for select to authenticated
  using (id_usuario = auth.uid());

drop policy if exists canje_select_admin on public.canje;
create policy canje_select_admin on public.canje
  for select to authenticated
  using (public.es_administrador());

revoke insert, update, delete on public.canje from authenticated;


-- ---------------------------------------------------------------------
-- 3. Funciones
-- ---------------------------------------------------------------------

-- Los incentivos activos, del más barato al más caro.
create or replace function public.incentivos_disponibles(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_incentivo uuid,
  nombre       text,
  descripcion  text,
  costo_puntos integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para ver los incentivos.';
  end if;

  return query
  select i.id_incentivo, i.nombre, i.descripcion, i.costo_puntos
    from public.incentivo i
   where i.activo
   order by i.costo_puntos, i.nombre
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.incentivos_disponibles(integer, integer) from public, anon;
grant execute on function public.incentivos_disponibles(integer, integer) to authenticated;


-- Canjea un incentivo. Bloquea la fila del colaborador mientras descuenta, así
-- dos canjes al mismo tiempo no pueden dejar el saldo en negativo.
create or replace function public.canjear_incentivo(p_id_incentivo uuid)
returns table (
  id_canje    uuid,
  puntos      integer,
  saldo_nuevo integer
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_incentivo public.incentivo%rowtype;
  v_saldo     integer;
  v_canje     uuid;
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para canjear puntos.';
  end if;

  select * into v_incentivo
    from public.incentivo i
   where i.id_incentivo = p_id_incentivo and i.activo;
  if not found then
    raise exception 'Este incentivo ya no está disponible.';
  end if;

  select pc.puntos_saldo into v_saldo
    from public.perfil_colaborador pc
   where pc.id_usuario = auth.uid()
   for update;
  if not found then
    raise exception 'Aún no tienes puntos para canjear.';
  end if;

  if v_saldo < v_incentivo.costo_puntos then
    raise exception 'Te faltan % puntos para canjear este incentivo.',
      v_incentivo.costo_puntos - v_saldo;
  end if;

  insert into public.canje (id_usuario, id_incentivo, nombre, puntos)
  values (auth.uid(), v_incentivo.id_incentivo, v_incentivo.nombre,
          v_incentivo.costo_puntos)
  returning canje.id_canje into v_canje;

  insert into public.movimiento_puntos (id_usuario, puntos, tipo, motivo)
  values (auth.uid(), -v_incentivo.costo_puntos, 'canje',
          'Canje: ' || v_incentivo.nombre);

  update public.perfil_colaborador pc
     set puntos_saldo = pc.puntos_saldo - v_incentivo.costo_puntos
   where pc.id_usuario = auth.uid();

  return query
  select v_canje, v_incentivo.costo_puntos, v_saldo - v_incentivo.costo_puntos;
end;
$$;

revoke all on function public.canjear_incentivo(uuid) from public, anon;
grant execute on function public.canjear_incentivo(uuid) to authenticated;


-- El historial de canjes del colaborador, del más reciente al más antiguo.
create or replace function public.mis_canjes(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_canje  uuid,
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
    raise exception 'Activa el modo Colaborador para ver tus canjes.';
  end if;

  return query
  select c.id_canje, c.nombre, c.puntos, c.creado_en
    from public.canje c
   where c.id_usuario = auth.uid()
   order by c.creado_en desc, c.id_canje
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.mis_canjes(integer, integer) from public, anon;
grant execute on function public.mis_canjes(integer, integer) to authenticated;
