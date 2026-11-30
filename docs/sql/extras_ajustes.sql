-- =====================================================================
-- SmartCart · Extras · Ajustes de cuenta y del negocio
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint2_hu24.sql (la tabla
-- notificacion) y de sprint2_hu06_07_08.sql (usuario y comercio).
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. actualizar_mi_perfil(): la persona edita su nombre y su teléfono.
--   2. actualizar_mi_comercio(): el dueño edita el nombre, la dirección y el
--      horario de su comercio. No toca el estado de aprobación.
--   3. usuario.avisos_activos, mis_avisos_activos() y guardar_avisos_activos():
--      la persona activa o desactiva sus avisos. Un trigger descarta los avisos
--      nuevos de quien los desactivó (así tampoco se envía el push).
--
-- La contraseña se cambia con Supabase Auth, no con una función de esta base.
--
-- Las pruebas están en pruebas_extras_ajustes.sql.
-- =====================================================================

alter table public.usuario
  add column if not exists avisos_activos boolean not null default true;


create or replace function public.actualizar_mi_perfil(
  p_nombre   text,
  p_telefono text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nombre   text := btrim(coalesce(p_nombre, ''));
  v_telefono text := nullif(btrim(coalesce(p_telefono, '')), '');
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para continuar.' using errcode = '42501';
  end if;

  if v_nombre = '' then
    raise exception 'Escribe tu nombre completo.';
  end if;
  if v_telefono is not null
     and regexp_replace(v_telefono, '[\s\-()]', '', 'g') !~ '^\+?\d{7,15}$' then
    raise exception 'Escribe un teléfono válido, por ejemplo +57 300 000 0000.';
  end if;

  update public.usuario
     set nombre = v_nombre, telefono = v_telefono
   where id_usuario = auth.uid();
end;
$$;

revoke all on function public.actualizar_mi_perfil(text, text) from public, anon;
grant execute on function public.actualizar_mi_perfil(text, text) to authenticated;


create or replace function public.actualizar_mi_comercio(
  p_nombre        text,
  p_direccion     text,
  p_hora_apertura text,
  p_hora_cierre   text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_nombre    text := btrim(coalesce(p_nombre, ''));
  v_direccion text := btrim(coalesce(p_direccion, ''));
  v_apertura  text := btrim(coalesce(p_hora_apertura, ''));
  v_cierre    text := btrim(coalesce(p_hora_cierre, ''));
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para continuar.' using errcode = '42501';
  end if;
  if not exists (select 1 from public.comercio where id_usuario = auth.uid()) then
    raise exception 'No tienes un comercio registrado.' using errcode = '42501';
  end if;

  if char_length(v_nombre) < 3 then
    raise exception 'El nombre del comercio debe tener al menos 3 caracteres.';
  end if;
  if v_direccion = '' then
    raise exception 'Escribe la dirección.';
  end if;
  if v_apertura !~ '^([01]\d|2[0-3]):[0-5]\d$'
     or v_cierre !~ '^([01]\d|2[0-3]):[0-5]\d$' then
    raise exception 'Usa el formato HH:mm en el horario.';
  end if;
  if v_cierre <= v_apertura then
    raise exception 'El cierre debe ser después de la apertura.';
  end if;

  update public.comercio
     set nombre = v_nombre, direccion = v_direccion,
         hora_apertura = v_apertura, hora_cierre = v_cierre
   where id_usuario = auth.uid();
end;
$$;

revoke all on function public.actualizar_mi_comercio(text, text, text, text) from public, anon;
grant execute on function public.actualizar_mi_comercio(text, text, text, text) to authenticated;


create or replace function public.mis_avisos_activos()
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para continuar.' using errcode = '42501';
  end if;
  return (select u.avisos_activos from public.usuario u
           where u.id_usuario = auth.uid());
end;
$$;

revoke all on function public.mis_avisos_activos() from public, anon;
grant execute on function public.mis_avisos_activos() to authenticated;


create or replace function public.guardar_avisos_activos(p_activos boolean)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'Inicia sesión para continuar.' using errcode = '42501';
  end if;
  update public.usuario
     set avisos_activos = coalesce(p_activos, true)
   where id_usuario = auth.uid();
end;
$$;

revoke all on function public.guardar_avisos_activos(boolean) from public, anon;
grant execute on function public.guardar_avisos_activos(boolean) to authenticated;


create or replace function public.notificacion_respeta_preferencia()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists (
    select 1 from public.usuario u
     where u.id_usuario = new.id_usuario and not u.avisos_activos
  ) then
    return null;
  end if;
  return new;
end;
$$;

drop trigger if exists notificacion_respeta_preferencia on public.notificacion;
create trigger notificacion_respeta_preferencia
  before insert on public.notificacion
  for each row execute function public.notificacion_respeta_preferencia();
