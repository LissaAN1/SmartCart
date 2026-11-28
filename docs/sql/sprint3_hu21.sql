-- =====================================================================
-- SmartCart · Sprint 3 · HU-21 · Gestión de órdenes del comercio
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint2_hu24.sql y
-- sprint3_hu20_hu25.sql (usa notificacion y orden).
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. orden.actualizado_en pasa a ser la fecha del último cambio de estado:
--      "Ventas hoy" cuenta las órdenes completadas ese día.
--   2. Avisos en `notificacion`: al comercio por cada orden nueva y al
--      cliente por cada cambio de estado o rechazo. Son triggers, así que
--      valen también para los cambios que haga el repartidor (HU-22).
--   3. cambiar_estado_orden(): única forma de que el comercio cambie el
--      estado; no deja saltar estados.
--   4. ordenes_de_mi_comercio() y resumen_ordenes_comercio(): la lista
--      paginada y las cifras del Home.
-- Las pruebas están en pruebas_hu21_ordenes.sql.
--
-- ESTADOS (la app repite estas reglas en TransicionesOrden; si cambias una,
-- cámbiala en los dos lados):
--   generada → aceptada → en_preparacion → lista_para_recoger → recogida
--   · generada puede pasar a rechazada.
--   · Con entrega, el comercio llega hasta lista_para_recoger; en_camino y
--     entregada son del repartidor (HU-22).
--
-- Los mensajes de las funciones salen en español (SQLSTATE P0001; 42501 si
-- no hay permiso).
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Fecha del último cambio de estado
-- ---------------------------------------------------------------------
create or replace function public.orden_marcar_cambio()
returns trigger
language plpgsql
as $$
begin
  if new.estado is distinct from old.estado then
    new.actualizado_en := now();
  end if;
  return new;
end;
$$;

drop trigger if exists orden_marcar_cambio on public.orden;
create trigger orden_marcar_cambio
  before update of estado on public.orden
  for each row execute function public.orden_marcar_cambio();


-- ---------------------------------------------------------------------
-- 2. Avisos
-- security definer: la política de notificacion solo deja insertar al
-- administrador.
-- ---------------------------------------------------------------------
create or replace function public.orden_avisar_comercio()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.notificacion (id_usuario, titulo, mensaje)
  select c.id_usuario,
         'Nueva orden',
         format('Tienes la orden #%s por $ %s (%s). Revísala en la pestaña Orden.',
                new.numero,
                replace(to_char(new.total, 'FM999,999,999'), ',', '.'),
                case new.tipo_entrega
                  when 'entrega' then 'con entrega'
                  else 'para recoger' end)
    from public.comercio c
   where c.id_comercio = new.id_comercio
     and c.id_usuario is not null;
  return null;
end;
$$;

revoke all on function public.orden_avisar_comercio() from public, anon, authenticated;

drop trigger if exists orden_avisar_comercio on public.orden;
create trigger orden_avisar_comercio
  after insert on public.orden
  for each row execute function public.orden_avisar_comercio();


create or replace function public.orden_avisar_cliente()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_comercio text;
  v_titulo   text;
  v_mensaje  text;
begin
  select coalesce(c.nombre::text, 'El comercio') into v_comercio
    from public.comercio c where c.id_comercio = new.id_comercio;

  case new.estado
    when 'aceptada' then
      v_titulo := 'Orden aceptada';
      v_mensaje := format('%s aceptó tu orden #%s.', v_comercio, new.numero);
    when 'en_preparacion' then
      v_titulo := 'Orden en preparación';
      v_mensaje := format('%s está preparando tu orden #%s.', v_comercio, new.numero);
    when 'lista_para_recoger' then
      if new.tipo_entrega = 'recogida' then
        v_titulo := 'Tu orden está lista';
        v_mensaje := format('Tu orden #%s está lista para recoger en %s.',
                            new.numero, v_comercio);
      else
        v_titulo := 'Tu orden está lista';
        v_mensaje := format('Tu orden #%s de %s está lista para que la recoja el repartidor.',
                            new.numero, v_comercio);
      end if;
    when 'en_camino' then
      v_titulo := 'Orden en camino';
      v_mensaje := format('Tu orden #%s de %s va en camino.', new.numero, v_comercio);
    when 'recogida' then
      v_titulo := 'Orden recogida';
      v_mensaje := format('Registramos que recogiste tu orden #%s en %s.',
                          new.numero, v_comercio);
    when 'entregada' then
      v_titulo := 'Orden entregada';
      v_mensaje := format('Tu orden #%s de %s fue entregada.', new.numero, v_comercio);
    when 'rechazada' then
      v_titulo := 'Orden rechazada';
      v_mensaje := format('%s no pudo atender tu orden #%s.', v_comercio, new.numero);
    else
      return null;
  end case;

  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (new.id_cliente, v_titulo, v_mensaje);
  return null;
end;
$$;

revoke all on function public.orden_avisar_cliente() from public, anon, authenticated;

drop trigger if exists orden_avisar_cliente on public.orden;
create trigger orden_avisar_cliente
  after update of estado on public.orden
  for each row
  when (old.estado is distinct from new.estado)
  execute function public.orden_avisar_cliente();


-- ---------------------------------------------------------------------
-- 3. Cambiar el estado de una orden
-- ---------------------------------------------------------------------

-- Interna: el comercio aprobado de quien llama; falla si no tiene.
create or replace function public.mi_comercio_para_ordenes()
returns uuid
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_comercio uuid;
begin
  select c.id_comercio into v_comercio
    from public.comercio c
   where c.id_usuario = auth.uid() and c.estado = 'aprobado';
  if v_comercio is null then
    raise exception 'Solo un comercio aprobado puede gestionar órdenes.'
      using errcode = '42501';
  end if;
  return v_comercio;
end;
$$;

revoke all on function public.mi_comercio_para_ordenes() from public, anon, authenticated;


create or replace function public.cambiar_estado_orden(
  p_id_orden uuid,
  p_estado   text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_comercio  uuid := public.mi_comercio_para_ordenes();
  o           public.orden%rowtype;
  v_siguiente text;
begin
  -- Bloqueamos la fila: dos toques seguidos no avanzan dos veces.
  select * into o from public.orden
   where id_orden = p_id_orden and id_comercio = v_comercio
     for update;
  if not found then
    raise exception 'Esa orden no es de tu comercio.' using errcode = '42501';
  end if;

  v_siguiente := case o.estado
    when 'generada' then 'aceptada'
    when 'aceptada' then 'en_preparacion'
    when 'en_preparacion' then 'lista_para_recoger'
    when 'lista_para_recoger' then
      case when o.tipo_entrega = 'recogida' then 'recogida' end
  end;

  if p_estado = 'rechazada' then
    if o.estado <> 'generada' then
      raise exception 'Solo puedes rechazar una orden recién generada.';
    end if;
  elsif p_estado is null or p_estado is distinct from v_siguiente then
    raise exception 'Ese cambio de estado no está permitido. Actualiza la lista de órdenes.';
  end if;

  update public.orden set estado = p_estado where id_orden = p_id_orden;
end;
$$;

revoke all on function public.cambiar_estado_orden(uuid, text) from public, anon;
grant execute on function public.cambiar_estado_orden(uuid, text) to authenticated;


-- ---------------------------------------------------------------------
-- 4. Lista paginada y cifras del Home
-- limite = tamaño de página + 1, como el resto de listas.
-- ---------------------------------------------------------------------
create or replace function public.ordenes_de_mi_comercio(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_orden     uuid,
  numero       bigint,
  cliente      text,
  estado       text,
  tipo_entrega text,
  total        integer,
  creado_en    timestamptz,
  productos    jsonb
)
language plpgsql
stable
security definer
set search_path = public
as $$
#variable_conflict use_column
declare
  v_comercio uuid := public.mi_comercio_para_ordenes();
begin
  return query
  select o.id_orden,
         o.numero,
         coalesce(u.nombre::text, ''),
         o.estado,
         o.tipo_entrega,
         o.total,
         o.creado_en,
         (select coalesce(jsonb_agg(jsonb_build_object(
                   'nombre', i.nombre, 'marca', i.marca,
                   'cantidad', i.cantidad,
                   'precio_unitario', i.precio_unitario)
                   order by i.nombre, i.id_item), '[]'::jsonb)
            from public.orden_item i
           where i.id_orden = o.id_orden)
    from public.orden o
    left join public.usuario u on u.id_usuario = o.id_cliente
   where o.id_comercio = v_comercio
   order by o.creado_en desc, o.numero desc
   limit greatest(coalesce(p_limite, 21), 1)
  offset greatest(coalesce(p_desplazamiento, 0), 0);
end;
$$;

revoke all on function public.ordenes_de_mi_comercio(integer, integer) from public, anon;
grant execute on function public.ordenes_de_mi_comercio(integer, integer) to authenticated;


-- "Ventas hoy": total de las órdenes completadas (recogida o entregada) hoy
-- en Colombia. "Pedidos activos": las que aún no terminan.
create or replace function public.resumen_ordenes_comercio()
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
  v_comercio uuid := public.mi_comercio_para_ordenes();
  v_hoy      date := (now() at time zone 'America/Bogota')::date;
begin
  return (
    select jsonb_build_object(
             'ventas_hoy', coalesce(sum(o.total) filter (
               where o.estado in ('recogida', 'entregada')
                 and (o.actualizado_en at time zone 'America/Bogota')::date = v_hoy
             ), 0),
             'pedidos_activos', count(*) filter (
               where o.estado not in ('recogida', 'entregada', 'rechazada')))
      from public.orden o
     where o.id_comercio = v_comercio);
end;
$$;

revoke all on function public.resumen_ordenes_comercio() from public, anon;
grant execute on function public.resumen_ordenes_comercio() to authenticated;
