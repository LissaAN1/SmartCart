-- =====================================================================
-- SmartCart · Sprint 3 · HU-27 (moderación de reportes de precios)
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu15_hu16.sql (y de
-- sprint2_hu13.sql, que crea los reportes de precio incorrecto).
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega, todo solo para el administrador (es_administrador()):
--   1. reportes_a_moderar(): la bandeja, paginada. Junta los reportes
--      sospechosos de colaboradores (pendientes que esperan confirmación,
--      HU-15) y los reportes de precio incorrecto de los clientes (HU-13).
--   2. moderar_reporte(): valida, rechaza o sanciona un reporte de colaborador.
--   3. revisar_reporte_incorrecto(): marca como revisado un reporte de
--      precio incorrecto de un cliente.
--
-- Reputación del colaborador (HU-16):
--   · Validar ... el trigger de la HU-15 actualiza el precio, da los puntos y
--                 sube la reputación.
--   · Rechazar .. el reporte queda rechazado por falso: el trigger de la
--                 HU-15 resta 5 de reputación.
--   · Sancionar . el reporte queda rechazado y se resta 10 de reputación
--                 (ModeracionReglas.sancion en la app).
--
-- Las pruebas están en pruebas_hu27_politicas.sql.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. La bandeja
-- ---------------------------------------------------------------------
create or replace function public.reportes_a_moderar(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  tipo          text,
  id_reporte    uuid,
  producto      text,
  comercio      text,
  precio        bigint,
  precio_actual integer,
  motivo        text,
  creado_en     timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede moderar reportes.'
      using errcode = '42501';
  end if;

  return query
  select b.tipo, b.id_reporte, b.producto, b.comercio, b.precio,
         b.precio_actual, b.motivo, b.creado_en
    from (
      select 'colaborador'::text as tipo,
             r.id_reporte as id_reporte,
             coalesce(p.nombre, 'Producto eliminado')::text as producto,
             coalesce(c.nombre, 'Establecimiento')::text as comercio,
             r.precio as precio,
             pp.precio as precio_actual,
             r.motivo::text as motivo,
             r.creado_en as creado_en
        from public.reporte_precio r
        left join public.producto p on p.id_producto = r.id_producto
        left join public.comercio c on c.id_comercio = r.id_comercio
        left join public.precio_producto pp on pp.id_producto = r.id_producto
       where r.estado = 'pendiente' and r.requiere_confirmacion
      union all
      select 'cliente'::text,
             i.id_reporte,
             coalesce(p.nombre, 'Producto eliminado')::text,
             coalesce(c.nombre, 'Establecimiento')::text,
             i.precio_reportado::bigint,
             pp.precio,
             i.motivo::text,
             i.creado_en
        from public.reporte_precio_incorrecto i
        left join public.producto p on p.id_producto = i.id_producto
        left join public.comercio c on c.id_comercio = p.id_comercio
        left join public.precio_producto pp on pp.id_producto = i.id_producto
       where i.estado = 'pendiente'
    ) b
   order by b.creado_en desc, b.id_reporte
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.reportes_a_moderar(integer, integer) from public, anon;
grant execute on function public.reportes_a_moderar(integer, integer) to authenticated;


-- ---------------------------------------------------------------------
-- 2. Validar, rechazar o sancionar un reporte de colaborador
-- ---------------------------------------------------------------------
create or replace function public.moderar_reporte(
  p_id_reporte uuid,
  p_accion     text,
  p_motivo     text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  c_sancion constant numeric := 10;
  r         public.reporte_precio%rowtype;
  v_motivo  text := nullif(btrim(coalesce(p_motivo, ''), E' \t\r\n'), '');
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede moderar reportes.'
      using errcode = '42501';
  end if;
  if p_accion not in ('validar', 'rechazar', 'sancionar') then
    raise exception 'Acción de moderación no válida.' using errcode = '22023';
  end if;
  if p_accion <> 'validar'
     and (v_motivo is null or char_length(v_motivo) not between 10 and 300) then
    raise exception 'Escribe el motivo, entre 10 y 300 caracteres.';
  end if;

  select * into r from public.reporte_precio
   where id_reporte = p_id_reporte for update;
  if not found or r.estado <> 'pendiente' or not r.requiere_confirmacion then
    raise exception 'Este reporte ya no está pendiente de revisión.';
  end if;

  if p_accion = 'validar' then
    update public.reporte_precio
       set estado = 'validado', motivo = null,
           requiere_confirmacion = false, revisado_en = now()
     where id_reporte = p_id_reporte;
  elsif p_accion = 'rechazar' then
    update public.reporte_precio
       set estado = 'rechazado', motivo = v_motivo, es_falso = true,
           requiere_confirmacion = false, revisado_en = now()
     where id_reporte = p_id_reporte;
  else
    update public.reporte_precio
       set estado = 'rechazado', motivo = v_motivo, es_falso = false,
           requiere_confirmacion = false, revisado_en = now()
     where id_reporte = p_id_reporte;

    update public.perfil_colaborador pc
       set reputacion = greatest(0, pc.reputacion - c_sancion)
     where pc.id_usuario = r.id_colaborador;
  end if;
end;
$$;

revoke all on function public.moderar_reporte(uuid, text, text) from public, anon;
grant execute on function public.moderar_reporte(uuid, text, text) to authenticated;


-- ---------------------------------------------------------------------
-- 3. Marcar como revisado un reporte de precio incorrecto de un cliente
-- ---------------------------------------------------------------------
create or replace function public.revisar_reporte_incorrecto(p_id_reporte uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.es_administrador() then
    raise exception 'Solo el administrador puede moderar reportes.'
      using errcode = '42501';
  end if;

  update public.reporte_precio_incorrecto
     set estado = 'resuelto'
   where id_reporte = p_id_reporte and estado = 'pendiente';
  if not found then
    raise exception 'Este reporte ya fue revisado.';
  end if;
end;
$$;

revoke all on function public.revisar_reporte_incorrecto(uuid) from public, anon;
grant execute on function public.revisar_reporte_incorrecto(uuid) to authenticated;
