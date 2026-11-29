-- =====================================================================
-- SmartCart · Cierre del Sprint 3 · Ofertas reales en el Home del cliente
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu18.sql (usa
-- ofertas_publicadas()) y sprint3_hu19.sql (usa la ubicación y el radio del
-- cliente). Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   ofertas_cerca(): las promociones vigentes de los comercios aprobados,
--   con el precio de la promoción y el normal, paginadas y, si se pide, de
--   una categoría. Si el cliente guardó su ubicación (HU-19), solo las de
--   comercios dentro de su radio, con la distancia; si no, todas.
--   Primero las de mayor descuento.
--
-- Reemplaza las tarjetas de ejemplo "Ofertas cerca de ti" del Home, la
-- pestaña "Ofertas" y el filtro de categorías del cliente. No crea tablas:
-- reutiliza los precios y las promociones de la HU-11 y la regla del mismo
-- producto de la HU-12.
-- Las pruebas están en pruebas_ofertas_home.sql.
-- =====================================================================

create or replace function public.ofertas_cerca(
  p_categoria      text    default null,
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  clave         text,
  id_producto   uuid,
  nombre        text,
  marca         text,
  categoria     text,
  foto_url      text,
  id_comercio   uuid,
  comercio      text,
  precio        integer,
  precio_normal integer,
  distancia_m   double precision
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
declare
  u public.ubicacion_cliente%rowtype;
begin
  if auth.uid() is null or not public.es_cliente() then
    raise exception 'Inicia sesión como cliente para ver las ofertas.';
  end if;

  select * into u from public.ubicacion_cliente x where x.id_usuario = auth.uid();

  return query
    select o.clave, o.id_producto, o.nombre::text, o.marca::text,
           o.categoria::text, o.foto_url::text, o.id_comercio,
           o.comercio::text, o.precio, o.precio_normal, d.metros
      from public.ofertas_publicadas() o
      join public.comercio c on c.id_comercio = o.id_comercio
      cross join lateral (
        select case
                 when u.id_usuario is null
                   or c.latitud is null or c.longitud is null then null
                 else public.distancia_metros(
                        u.latitud, u.longitud,
                        c.latitud::double precision, c.longitud::double precision)
               end as metros
      ) d
     where o.en_promocion
       and o.disponible
       and o.precio < o.precio_normal
       and (p_categoria is null or o.categoria = p_categoria)
       -- Con la ubicación guardada, solo lo que queda dentro del radio.
       and (u.id_usuario is null
            or (d.metros is not null and d.metros <= u.radio_m))
     order by (o.precio_normal - o.precio)::numeric / o.precio_normal desc,
              d.metros nulls last, o.nombre, o.id_producto
     limit least(greatest(coalesce(p_limite, 21), 1), 51)
    offset greatest(coalesce(p_desplazamiento, 0), 0);
end;
$$;

revoke all on function public.ofertas_cerca(text, integer, integer) from public, anon;
grant execute on function public.ofertas_cerca(text, integer, integer) to authenticated;
