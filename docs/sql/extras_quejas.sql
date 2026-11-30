-- =====================================================================
-- SmartCart · Extras · Quejas y reclamos
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint2_hu24.sql (la tabla
-- notificacion y es_administrador()).
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. queja: lo que un usuario envía a la plataforma, con su estado
--      (abierta, en_revision, resuelta) y la respuesta del administrador.
--   2. crear_queja() y mis_quejas(): cualquier usuario con sesión envía sus
--      quejas y ve el estado de cada una.
--   3. quejas_admin() y gestionar_queja(): solo el administrador ve todas,
--      las pone en revisión o las resuelve con una respuesta. Al resolver,
--      el autor recibe una notificación.
--
-- Las pruebas están en pruebas_extras_quejas.sql.
-- =====================================================================

create table if not exists public.queja (
  id_queja      uuid primary key default gen_random_uuid(),
  id_usuario    uuid not null references public.usuario (id_usuario) on delete cascade,
  asunto        text not null,
  descripcion   text not null,
  estado        text not null default 'abierta',
  respuesta     text,
  respondida_en timestamptz,
  creado_en     timestamptz not null default now()
);

alter table public.queja drop constraint if exists queja_estado_check;
alter table public.queja add constraint queja_estado_check
  check (estado in ('abierta', 'en_revision', 'resuelta'));

alter table public.queja drop constraint if exists queja_respuesta_check;
alter table public.queja add constraint queja_respuesta_check
  check (estado <> 'resuelta' or (respuesta is not null and btrim(respuesta) <> ''));

create index if not exists queja_usuario_idx on public.queja (id_usuario, creado_en desc);
create index if not exists queja_estado_idx on public.queja (estado, creado_en);

alter table public.queja enable row level security;

drop policy if exists queja_select_own on public.queja;
create policy queja_select_own on public.queja
  for select to authenticated
  using (id_usuario = auth.uid());

revoke insert, update, delete on public.queja from authenticated;


create or replace function public.crear_queja(
  p_asunto      text,
  p_descripcion text
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_asunto      text := btrim(coalesce(p_asunto, ''));
  v_descripcion text := btrim(coalesce(p_descripcion, ''));
  v_id          uuid;
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para enviar una queja.'
      using errcode = '42501';
  end if;

  if char_length(v_asunto) < 3 or char_length(v_asunto) > 80 then
    raise exception 'El asunto debe tener entre 3 y 80 caracteres.';
  end if;
  if char_length(v_descripcion) < 10 or char_length(v_descripcion) > 500 then
    raise exception 'La descripción debe tener entre 10 y 500 caracteres.';
  end if;

  insert into public.queja (id_usuario, asunto, descripcion)
  values (auth.uid(), v_asunto, v_descripcion)
  returning id_queja into v_id;

  return v_id;
end;
$$;

revoke all on function public.crear_queja(text, text) from public, anon;
grant execute on function public.crear_queja(text, text) to authenticated;


create or replace function public.mis_quejas(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_queja    uuid,
  asunto      text,
  descripcion text,
  estado      text,
  respuesta   text,
  autor       text,
  creado_en   timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para ver tus quejas.'
      using errcode = '42501';
  end if;

  return query
  select q.id_queja, q.asunto, q.descripcion, q.estado, q.respuesta,
         ''::text, q.creado_en
    from public.queja q
   where q.id_usuario = auth.uid()
   order by q.creado_en desc
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.mis_quejas(integer, integer) from public, anon;
grant execute on function public.mis_quejas(integer, integer) to authenticated;


create or replace function public.quejas_admin(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_queja    uuid,
  asunto      text,
  descripcion text,
  estado      text,
  respuesta   text,
  autor       text,
  creado_en   timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede gestionar las quejas.'
      using errcode = '42501';
  end if;

  return query
  select q.id_queja, q.asunto, q.descripcion, q.estado, q.respuesta,
         coalesce(u.nombre, 'Usuario')::text, q.creado_en
    from public.queja q
    left join public.usuario u on u.id_usuario = q.id_usuario
   order by (q.estado = 'resuelta'), q.creado_en
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.quejas_admin(integer, integer) from public, anon;
grant execute on function public.quejas_admin(integer, integer) to authenticated;


create or replace function public.gestionar_queja(
  p_id_queja  uuid,
  p_estado    text,
  p_respuesta text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_respuesta text := btrim(coalesce(p_respuesta, ''));
  v_queja     public.queja%rowtype;
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede gestionar las quejas.'
      using errcode = '42501';
  end if;

  if p_estado not in ('en_revision', 'resuelta') then
    raise exception 'Estado de queja no válido.';
  end if;

  select * into v_queja from public.queja where id_queja = p_id_queja for update;
  if not found then
    raise exception 'La queja ya no existe.';
  end if;
  if v_queja.estado = 'resuelta' then
    raise exception 'Esta queja ya fue resuelta.';
  end if;

  if p_estado = 'en_revision' then
    if v_queja.estado = 'en_revision' then
      raise exception 'Esta queja ya está en revisión.';
    end if;
    update public.queja set estado = 'en_revision' where id_queja = p_id_queja;
    return;
  end if;

  if char_length(v_respuesta) < 10 or char_length(v_respuesta) > 500 then
    raise exception 'La respuesta debe tener entre 10 y 500 caracteres.';
  end if;

  update public.queja
     set estado = 'resuelta', respuesta = v_respuesta, respondida_en = now()
   where id_queja = p_id_queja;

  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (v_queja.id_usuario, 'Respondimos tu queja',
          'Tu queja "' || v_queja.asunto || '" fue resuelta: ' || v_respuesta);
end;
$$;

revoke all on function public.gestionar_queja(uuid, text, text) from public, anon;
grant execute on function public.gestionar_queja(uuid, text, text) to authenticated;
