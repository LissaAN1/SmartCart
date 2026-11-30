-- =====================================================================
-- SmartCart · Extras · Configuración de incentivos por el administrador
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu26.sql.
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega, todo solo para el administrador (es_administrador()):
--   1. incentivos_admin(): todos los incentivos, también los desactivados,
--      paginados.
--   2. guardar_incentivo(): crea un incentivo (p_id nulo) o edita uno
--      existente, con su costo y si está disponible para canjear.
--
-- No se borran incentivos: los canjes ya hechos quedan en el historial. Para
-- retirar uno se desactiva.
--
-- Las pruebas están en pruebas_extras_incentivos_admin.sql.
-- =====================================================================

create or replace function public.incentivos_admin(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_incentivo uuid,
  nombre       text,
  descripcion  text,
  costo_puntos integer,
  activo       boolean
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede configurar los incentivos.'
      using errcode = '42501';
  end if;

  return query
  select i.id_incentivo, i.nombre, i.descripcion, i.costo_puntos, i.activo
    from public.incentivo i
   order by i.activo desc, i.costo_puntos, i.nombre
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.incentivos_admin(integer, integer) from public, anon;
grant execute on function public.incentivos_admin(integer, integer) to authenticated;


create or replace function public.guardar_incentivo(
  p_id          uuid,
  p_nombre      text,
  p_descripcion text,
  p_costo       integer,
  p_activo      boolean
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  c_costo_maximo constant integer := 100000;
  v_nombre       text := btrim(coalesce(p_nombre, ''));
  v_descripcion  text := btrim(coalesce(p_descripcion, ''));
  v_id           uuid;
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede configurar los incentivos.'
      using errcode = '42501';
  end if;

  if char_length(v_nombre) < 3 or char_length(v_nombre) > 60 then
    raise exception 'El nombre debe tener entre 3 y 60 caracteres.';
  end if;
  if char_length(v_descripcion) > 200 then
    raise exception 'La descripción no puede superar 200 caracteres.';
  end if;
  if p_costo is null or p_costo < 1 or p_costo > c_costo_maximo then
    raise exception 'El costo debe estar entre 1 y 100000 puntos.';
  end if;

  if p_id is null then
    insert into public.incentivo (nombre, descripcion, costo_puntos, activo)
    values (v_nombre, v_descripcion, p_costo, coalesce(p_activo, true))
    returning id_incentivo into v_id;
  else
    update public.incentivo
       set nombre = v_nombre,
           descripcion = v_descripcion,
           costo_puntos = p_costo,
           activo = coalesce(p_activo, true)
     where id_incentivo = p_id
    returning id_incentivo into v_id;

    if v_id is null then
      raise exception 'El incentivo ya no existe.';
    end if;
  end if;

  return v_id;
exception
  when unique_violation then
    raise exception 'Ya existe un incentivo con ese nombre.';
end;
$$;

revoke all on function public.guardar_incentivo(uuid, text, text, integer, boolean) from public, anon;
grant execute on function public.guardar_incentivo(uuid, text, text, integer, boolean) to authenticated;
