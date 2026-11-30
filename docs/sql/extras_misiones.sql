-- =====================================================================
-- SmartCart · Extras · Misiones del colaborador
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu15_hu16.sql.
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   misiones_colaborador(): los productos de comercios aprobados que más
--   necesitan un reporte, paginados. Una misión es un producto sin precio o
--   con un precio de hace más de 7 días. Su recompensa es la misma que da la
--   HU-16 al validar el reporte (puntos_para_reporte()): 10 puntos, +10 si el
--   producto no tiene precio y +5 si el precio está desactualizado.
--
-- No guarda nada: las misiones se calculan con los datos de cada momento y
-- desaparecen cuando alguien reporta el precio. Los puntos se ganan al
-- validarse el reporte, como siempre.
--
-- Las pruebas están en pruebas_extras_misiones.sql.
-- =====================================================================

create or replace function public.misiones_colaborador(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_producto uuid,
  producto    text,
  id_comercio uuid,
  comercio    text,
  motivo      text,
  puntos      integer
)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  c_dias constant integer := 7;
begin
  if auth.uid() is null or not public.es_colaborador() then
    raise exception 'Activa el modo Colaborador para ver las misiones.'
      using errcode = '42501';
  end if;

  return query
  select p.id_producto,
         p.nombre::text,
         c.id_comercio,
         c.nombre::text,
         (case when pp.id_producto is null then 'sin_precio'
               else 'desactualizado' end)::text,
         public.puntos_para_reporte(p.id_producto)
    from public.producto p
    join public.comercio c
      on c.id_comercio = p.id_comercio and c.estado = 'aprobado'
    left join public.precio_producto pp on pp.id_producto = p.id_producto
   where pp.id_producto is null
      or (current_date - pp.actualizado_en::date) > c_dias
   order by public.puntos_para_reporte(p.id_producto) desc,
            coalesce(pp.actualizado_en, p.creado_en),
            p.nombre
   limit p_limite offset p_desplazamiento;
end;
$$;

revoke all on function public.misiones_colaborador(integer, integer) from public, anon;
grant execute on function public.misiones_colaborador(integer, integer) to authenticated;
