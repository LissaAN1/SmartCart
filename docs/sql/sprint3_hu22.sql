-- =====================================================================
-- SmartCart · Sprint 3 · HU-22 · Entregas con repartidor
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu23.sql (usa su
-- historial de estados y sus avisos al cliente).
-- Es idempotente: se puede ejecutar más de una vez.
--
-- Qué agrega:
--   1. En orden: las horas en que el repartidor aceptó,
--      recogió y entregó. El código de entrega va en su propia tabla
--      (entrega_codigo), que nadie lee directo: el repartidor ve la orden
--      y no debe ver el código.
--   2. El repartidor ve las órdenes que tiene asignadas (RLS), y con ellas
--      sus productos y su historial.
--   3. solicitudes_entrega(): las órdenes con entrega "Lista para recoger"
--      sin repartidor, paginadas, solo para un repartidor aprobado y
--      disponible.
--   4. aceptar_entrega(): una solicitud solo la acepta un repartidor; el
--      segundo recibe "Esta solicitud ya no está disponible".
--   5. entrega_en_curso(), confirmar_recogida_entrega() ("En camino") y
--      confirmar_entrega() ("Entregada", con el código que tiene el
--      cliente).
--   6. resumen_repartidor_hoy() y codigo_entrega() (el cliente ve el
--      código para dárselo al repartidor).
-- Cada cambio de estado lo registra y lo avisa al cliente el trigger de la
-- HU-23; aquí no se escriben avisos.
-- Las pruebas están en pruebas_hu22_politicas.sql.
--
-- Con la HU-21: el comercio lleva la orden hasta "Lista para recoger"; el
-- repartidor, de ahí a "En camino" y "Entregada". Son funciones distintas,
-- así que no se pisan.
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. Datos de la entrega en la orden
-- ---------------------------------------------------------------------
alter table public.orden add column if not exists tarifa_entrega  integer;
alter table public.orden add column if not exists asignada_en     timestamptz;
alter table public.orden add column if not exists recogida_repartidor_en timestamptz;
alter table public.orden add column if not exists entregada_en    timestamptz;

-- El código de 4 dígitos que el cliente le dice al repartidor al recibir.
-- Sin políticas: solo lo tocan las funciones de abajo.
create table if not exists public.entrega_codigo (
  id_orden uuid primary key references public.orden (id_orden) on delete cascade,
  codigo   text not null check (codigo ~ '^[0-9]{4}$')
);

alter table public.entrega_codigo enable row level security;
revoke all on public.entrega_codigo from anon, authenticated;

create index if not exists orden_repartidor_idx
  on public.orden (id_repartidor, asignada_en desc);

-- Las solicitudes abiertas: entregas listas y sin repartidor.
create index if not exists orden_solicitudes_idx
  on public.orden (actualizado_en)
  where tipo_entrega = 'entrega' and estado = 'lista_para_recoger'
    and id_repartidor is null;


-- ---------------------------------------------------------------------
-- 2. El repartidor ve sus órdenes
-- orden_item y orden_estado se ven si se ve la orden (HU-20 y HU-23), así
-- que esta política también le muestra los productos y el historial.
-- ---------------------------------------------------------------------
drop policy if exists orden_select_repartidor on public.orden;
create policy orden_select_repartidor on public.orden
  for select to authenticated
  using (id_repartidor = auth.uid());


-- ---------------------------------------------------------------------
-- 3. Ayudantes
-- ---------------------------------------------------------------------

-- ¿Quien llama es un repartidor aprobado y con la disponibilidad activa?
create or replace function public.es_repartidor_disponible()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.perfil_repartidor r
     where r.id_usuario = auth.uid()
       and r.estado = 'aprobado'
       and r.disponible);
$$;

revoke all on function public.es_repartidor_disponible() from public, anon;
grant execute on function public.es_repartidor_disponible() to authenticated;

-- El domicilio de cada orden (orden.tarifa_entrega) lo fija la HU-20 al
-- confirmar la compra con tarifa_entrega(), que está en
-- sprint3_hu20_hu25.sql: el cliente lo aceptó y lo paga al recibir, y es lo
-- que gana el repartidor. Aquí solo se lee.

-- Distancia en metros entre el comercio y el punto de entrega (o null).
create or replace function public.distancia_entrega(p_id_orden uuid)
returns double precision
language sql
stable
security definer
set search_path = public
as $$
  select case
    when c.latitud is null or c.longitud is null
      or o.latitud_entrega is null or o.longitud_entrega is null then null
    else public.distancia_metros(
      c.latitud::double precision, c.longitud::double precision,
      o.latitud_entrega, o.longitud_entrega)
  end
    from public.orden o
    join public.comercio c on c.id_comercio = o.id_comercio
   where o.id_orden = p_id_orden;
$$;

revoke all on function public.distancia_entrega(uuid) from public, anon;


-- ---------------------------------------------------------------------
-- 4. Solicitudes disponibles (paginadas)
-- Sin disponibilidad activa no devuelve nada: la app muestra
-- "Activa tu disponibilidad". p_limite = tamaño de página + 1.
-- ---------------------------------------------------------------------
create or replace function public.solicitudes_entrega(
  p_limite         integer default 21,
  p_desplazamiento integer default 0
)
returns table (
  id_orden           uuid,
  numero             bigint,
  comercio           text,
  comercio_direccion text,
  direccion_entrega  text,
  distancia_m        double precision,
  tarifa             integer,
  productos          integer,
  lista_en           timestamptz
)
language sql
stable
security definer
set search_path = public
as $$
  select o.id_orden,
         o.numero,
         c.nombre::text,
         concat_ws(', ', c.direccion, c.ciudad)::text,
         o.direccion_entrega,
         public.distancia_entrega(o.id_orden),
         -- Las órdenes anteriores al domicilio contraentrega no lo tienen
         -- guardado: se calcula igual que al comprar.
         coalesce(o.tarifa_entrega,
                  public.tarifa_entrega(public.distancia_entrega(o.id_orden))),
         (select coalesce(sum(i.cantidad), 0)::integer
            from public.orden_item i where i.id_orden = o.id_orden),
         o.actualizado_en
    from public.orden o
    join public.comercio c on c.id_comercio = o.id_comercio
   where public.es_repartidor_disponible()
     and o.tipo_entrega = 'entrega'
     and o.estado = 'lista_para_recoger'
     and o.id_repartidor is null
     and o.cerrada_en is null
   -- Primero las que llevan más tiempo esperando.
   order by o.actualizado_en, o.id_orden
   limit least(greatest(coalesce(p_limite, 21), 1), 51)
   offset greatest(coalesce(p_desplazamiento, 0), 0);
$$;

revoke all on function public.solicitudes_entrega(integer, integer) from public, anon;
grant execute on function public.solicitudes_entrega(integer, integer) to authenticated;


-- ---------------------------------------------------------------------
-- 5. Aceptar una solicitud (escenarios 1 y 2)
-- El UPDATE solo toma la orden si sigue sin repartidor: si dos aceptan a
-- la vez, la base deja pasar al primero y al segundo no le encuentra fila.
-- Un repartidor lleva una entrega a la vez.
-- ---------------------------------------------------------------------
create or replace function public.aceptar_entrega(p_id_orden uuid)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_distancia double precision;
begin
  if not exists (select 1 from public.perfil_repartidor r
                  where r.id_usuario = auth.uid() and r.estado = 'aprobado') then
    raise exception 'Solo un repartidor aprobado puede aceptar entregas.'
      using errcode = 'P0001';
  end if;
  if not public.es_repartidor_disponible() then
    raise exception 'Activa tu disponibilidad para aceptar pedidos.'
      using errcode = 'P0001';
  end if;
  if exists (select 1 from public.orden o
              where o.id_repartidor = auth.uid()
                and o.estado in ('lista_para_recoger', 'en_camino')
                and o.cerrada_en is null) then
    raise exception 'Ya tienes una entrega en curso. Termínala antes de aceptar otra.'
      using errcode = 'P0001';
  end if;

  v_distancia := public.distancia_entrega(p_id_orden);

  update public.orden
     set id_repartidor  = auth.uid(),
         asignada_en    = now(),
         -- Se conserva el domicilio que el cliente aceptó al comprar.
         tarifa_entrega = coalesce(tarifa_entrega,
                                   public.tarifa_entrega(v_distancia))
   where id_orden = p_id_orden
     and id_repartidor is null
     and tipo_entrega = 'entrega'
     and estado = 'lista_para_recoger'
     and cerrada_en is null;

  if not found then
    raise exception 'Esta solicitud ya no está disponible.'
      using errcode = 'P0001';
  end if;

  insert into public.entrega_codigo (id_orden, codigo)
  values (p_id_orden, lpad(floor(random() * 10000)::integer::text, 4, '0'))
  on conflict (id_orden) do update set codigo = excluded.codigo;
  return p_id_orden;
end;
$$;

revoke all on function public.aceptar_entrega(uuid) from public, anon;
grant execute on function public.aceptar_entrega(uuid) to authenticated;


-- ---------------------------------------------------------------------
-- 6. La entrega en curso del repartidor (pantalla "Ruta en curso")
-- Incluye lo necesario para llegar y llamar: dirección y teléfono del
-- comercio y del cliente. Solo de SU entrega.
-- ---------------------------------------------------------------------
create or replace function public.entrega_en_curso()
returns table (
  id_orden           uuid,
  numero             bigint,
  estado             text,
  total              integer,
  productos          integer,
  tarifa             integer,
  asignada_en        timestamptz,
  recogida_en        timestamptz,
  comercio           text,
  comercio_direccion text,
  comercio_telefono  text,
  comercio_latitud   double precision,
  comercio_longitud  double precision,
  cliente            text,
  cliente_telefono   text,
  direccion_entrega  text,
  latitud_entrega    double precision,
  longitud_entrega   double precision,
  distancia_m        double precision
)
language sql
stable
security definer
set search_path = public
as $$
  select o.id_orden, o.numero, o.estado, o.total,
         (select coalesce(sum(i.cantidad), 0)::integer
            from public.orden_item i where i.id_orden = o.id_orden),
         o.tarifa_entrega, o.asignada_en, o.recogida_repartidor_en,
         c.nombre::text,
         concat_ws(', ', c.direccion, c.ciudad)::text,
         c.telefono::text,
         c.latitud::double precision, c.longitud::double precision,
         u.nombre::text, u.telefono::text,
         o.direccion_entrega, o.latitud_entrega, o.longitud_entrega,
         public.distancia_entrega(o.id_orden)
    from public.orden o
    join public.comercio c on c.id_comercio = o.id_comercio
    join public.usuario u on u.id_usuario = o.id_cliente
   where o.id_repartidor = auth.uid()
     and o.estado in ('lista_para_recoger', 'en_camino')
     and o.cerrada_en is null
   order by o.asignada_en desc
   limit 1;
$$;

revoke all on function public.entrega_en_curso() from public, anon;
grant execute on function public.entrega_en_curso() to authenticated;


-- ---------------------------------------------------------------------
-- 7. Confirmar la recogida en el comercio: la orden pasa a "En camino"
-- ---------------------------------------------------------------------
create or replace function public.confirmar_recogida_entrega(p_id_orden uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.orden
     set estado = 'en_camino', recogida_repartidor_en = now()
   where id_orden = p_id_orden
     and id_repartidor = auth.uid()
     and estado = 'lista_para_recoger'
     and cerrada_en is null;

  if not found then
    raise exception 'Esta entrega no está lista para recogerse.'
      using errcode = 'P0001';
  end if;
end;
$$;

revoke all on function public.confirmar_recogida_entrega(uuid) from public, anon;
grant execute on function public.confirmar_recogida_entrega(uuid) to authenticated;


-- ---------------------------------------------------------------------
-- 8. Confirmar la entrega (escenario 3) con el código del cliente
-- La orden queda "Entregada"; el cliente la cierra al confirmar la
-- recepción (HU-23). Devuelve el resumen de la pantalla final.
-- ---------------------------------------------------------------------
create or replace function public.confirmar_entrega(
  p_id_orden uuid,
  p_codigo   text
)
returns table (
  numero            bigint,
  tarifa            integer,
  total             integer,
  minutos           integer,
  direccion_entrega text,
  entregada_en      timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
declare
  o public.orden;
begin
  select * into o from public.orden x
   where x.id_orden = p_id_orden and x.id_repartidor = auth.uid();
  if o.id_orden is null then
    raise exception 'No encontramos esa entrega.' using errcode = 'P0001';
  end if;
  if o.estado <> 'en_camino' or o.cerrada_en is not null then
    raise exception 'Primero confirma que recogiste el pedido.'
      using errcode = 'P0001';
  end if;
  if not exists (select 1 from public.entrega_codigo k
                  where k.id_orden = p_id_orden
                    and k.codigo = coalesce(trim(p_codigo), '')) then
    raise exception 'El código no coincide. Pídeselo de nuevo al cliente.'
      using errcode = 'P0001';
  end if;

  update public.orden x
     set estado = 'entregada', entregada_en = now()
   where x.id_orden = p_id_orden;

  return query
    select o.numero, o.tarifa_entrega, o.total,
           greatest(1, ceil(extract(epoch from now() - o.asignada_en) / 60))::integer,
           o.direccion_entrega, now();
end;
$$;

revoke all on function public.confirmar_entrega(uuid, text) from public, anon;
grant execute on function public.confirmar_entrega(uuid, text) to authenticated;


-- ---------------------------------------------------------------------
-- 9. Resumen de hoy del repartidor y código para el cliente
-- "Hoy" es el día en Colombia.
-- ---------------------------------------------------------------------
create or replace function public.resumen_repartidor_hoy()
returns table (
  entregas          integer,
  ganancias         integer,
  distancia_m       double precision,
  calificacion      double precision,
  calificaciones    integer
)
language sql
stable
security definer
set search_path = public
as $$
  select
    (select count(*)::integer from public.orden o
      where o.id_repartidor = auth.uid() and o.entregada_en is not null
        and (o.entregada_en at time zone 'America/Bogota')::date
            = (now() at time zone 'America/Bogota')::date),
    (select coalesce(sum(o.tarifa_entrega), 0)::integer from public.orden o
      where o.id_repartidor = auth.uid() and o.entregada_en is not null
        and (o.entregada_en at time zone 'America/Bogota')::date
            = (now() at time zone 'America/Bogota')::date),
    (select coalesce(sum(public.distancia_entrega(o.id_orden)), 0)
       from public.orden o
      where o.id_repartidor = auth.uid() and o.entregada_en is not null
        and (o.entregada_en at time zone 'America/Bogota')::date
            = (now() at time zone 'America/Bogota')::date),
    (select u.calificacion_promedio::double precision
       from public.usuario u where u.id_usuario = auth.uid()),
    (select coalesce(u.total_calificaciones, 0)::integer
       from public.usuario u where u.id_usuario = auth.uid());
$$;

revoke all on function public.resumen_repartidor_hoy() from public, anon;
grant execute on function public.resumen_repartidor_hoy() to authenticated;

-- El cliente ve el código mientras su orden tiene repartidor y no se ha
-- entregado; se lo dice al repartidor al recibir.
create or replace function public.codigo_entrega(p_id_orden uuid)
returns text
language sql
stable
security definer
set search_path = public
as $$
  select k.codigo
    from public.orden o
    join public.entrega_codigo k on k.id_orden = o.id_orden
   where o.id_orden = p_id_orden
     and o.id_cliente = auth.uid()
     and o.id_repartidor is not null
     and o.estado in ('lista_para_recoger', 'en_camino');
$$;

revoke all on function public.codigo_entrega(uuid) from public, anon;
grant execute on function public.codigo_entrega(uuid) to authenticated;
