-- =====================================================================
-- SmartCart · Extras · Chat, propina y puntos del repartidor
-- Ejecutar en Supabase → SQL Editor, DESPUÉS de sprint3_hu22.sql (las
-- entregas), sprint3_hu23.sql (las órdenes del cliente) y sprint2_hu24.sql
-- (notificacion). Es idempotente: se puede ejecutar más de una vez.
--
-- IMPORTANTE: este script vuelve a crear confirmar_entrega() y
-- resumen_repartidor_hoy() con una columna más. Si algún día se vuelve a
-- ejecutar sprint3_hu22.sql, hay que ejecutar este script después.
--
-- Qué agrega:
--   1. Chat entre el repartidor y el cliente de una entrega:
--      mensaje_entrega, mensajes_entrega() y enviar_mensaje_entrega().
--      Solo lo ven quienes participan en la orden.
--   2. Propina: orden.propina y dejar_propina(). El cliente la deja una vez,
--      cuando la orden ya fue entregada; el repartidor recibe un aviso y la
--      ve en su resumen de hoy (propina_orden() la consulta).
--   3. Puntos Smart por entrega: 15 por cada entrega confirmada, en
--      perfil_repartidor.puntos_smart. confirmar_entrega() los devuelve y
--      resumen_repartidor_hoy() muestra el total.
--
-- Las pruebas están en pruebas_extras_repartidor.sql.
-- =====================================================================

alter table public.orden add column if not exists propina integer not null default 0;
alter table public.orden add column if not exists puntos_repartidor integer not null default 0;

alter table public.orden drop constraint if exists orden_propina_check;
alter table public.orden add constraint orden_propina_check
  check (propina >= 0 and propina <= 50000);

alter table public.perfil_repartidor
  add column if not exists puntos_smart integer not null default 0;


-- ---------------------------------------------------------------------
-- 1. Chat de la entrega
-- ---------------------------------------------------------------------
create table if not exists public.mensaje_entrega (
  id_mensaje bigint generated always as identity primary key,
  id_orden   uuid not null references public.orden (id_orden) on delete cascade,
  id_autor   uuid not null references public.usuario (id_usuario) on delete cascade,
  texto      text not null check (char_length(texto) between 1 and 300),
  creado_en  timestamptz not null default now()
);

create index if not exists mensaje_entrega_orden_idx
  on public.mensaje_entrega (id_orden, id_mensaje);

alter table public.mensaje_entrega enable row level security;
revoke all on public.mensaje_entrega from anon, authenticated;


create or replace function public.mensajes_entrega(
  p_id_orden uuid,
  p_limite   integer default 100
)
returns table (
  id_mensaje bigint,
  mio        boolean,
  autor      text,
  texto      text,
  creado_en  timestamptz
)
language plpgsql
stable
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or not exists (
    select 1 from public.orden o
     where o.id_orden = p_id_orden
       and o.id_repartidor is not null
       and auth.uid() in (o.id_cliente, o.id_repartidor)
  ) then
    raise exception 'No puedes ver este chat.' using errcode = '42501';
  end if;

  return query
  select t.id_mensaje, t.mio, t.autor, t.texto, t.creado_en
    from (
      select m.id_mensaje, (m.id_autor = auth.uid()) as mio,
             u.nombre::text as autor, m.texto::text as texto, m.creado_en
        from public.mensaje_entrega m
        join public.usuario u on u.id_usuario = m.id_autor
       where m.id_orden = p_id_orden
       order by m.id_mensaje desc
       limit least(greatest(p_limite, 1), 200)
    ) t
   order by t.id_mensaje;
end;
$$;

revoke all on function public.mensajes_entrega(uuid, integer) from public, anon;
grant execute on function public.mensajes_entrega(uuid, integer) to authenticated;


create or replace function public.enviar_mensaje_entrega(
  p_id_orden uuid,
  p_texto    text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  o       public.orden;
  v_texto text := btrim(coalesce(p_texto, ''));
  v_otro  uuid;
begin
  select * into o from public.orden x where x.id_orden = p_id_orden;
  if auth.uid() is null or o.id_orden is null or o.id_repartidor is null
     or auth.uid() not in (o.id_cliente, o.id_repartidor) then
    raise exception 'No puedes escribir en este chat.' using errcode = '42501';
  end if;
  if o.cerrada_en is not null then
    raise exception 'Esta entrega ya terminó.';
  end if;
  if char_length(v_texto) < 1 or char_length(v_texto) > 300 then
    raise exception 'Escribe un mensaje de máximo 300 caracteres.';
  end if;

  insert into public.mensaje_entrega (id_orden, id_autor, texto)
  values (p_id_orden, auth.uid(), v_texto);

  v_otro := case when auth.uid() = o.id_cliente then o.id_repartidor
                 else o.id_cliente end;
  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (v_otro,
          case when auth.uid() = o.id_cliente then 'Mensaje de tu cliente'
               else 'Mensaje de tu repartidor' end,
          left(v_texto, 120));
end;
$$;

revoke all on function public.enviar_mensaje_entrega(uuid, text) from public, anon;
grant execute on function public.enviar_mensaje_entrega(uuid, text) to authenticated;


-- ---------------------------------------------------------------------
-- 2. Propina del cliente
-- ---------------------------------------------------------------------
create or replace function public.dejar_propina(
  p_id_orden uuid,
  p_monto    integer
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  o public.orden;
begin
  select * into o from public.orden x where x.id_orden = p_id_orden;
  if auth.uid() is null or o.id_orden is null
     or o.id_cliente is distinct from auth.uid() then
    raise exception 'No encontramos esa orden.' using errcode = '42501';
  end if;
  if o.tipo_entrega <> 'entrega' or o.id_repartidor is null
     or o.estado <> 'entregada' then
    raise exception 'Puedes dejar propina cuando el repartidor te entregue el pedido.';
  end if;
  if o.propina > 0 then
    raise exception 'Ya dejaste propina en esta orden.';
  end if;
  if p_monto is null or p_monto < 500 or p_monto > 50000 then
    raise exception 'La propina va de $500 a $50.000.';
  end if;

  update public.orden set propina = p_monto where id_orden = p_id_orden;

  insert into public.notificacion (id_usuario, titulo, mensaje)
  values (o.id_repartidor, 'Recibiste una propina',
          'Tu cliente te dejó una propina de $' || p_monto || '.');
end;
$$;

revoke all on function public.dejar_propina(uuid, integer) from public, anon;
grant execute on function public.dejar_propina(uuid, integer) to authenticated;


create or replace function public.propina_orden(p_id_orden uuid)
returns integer
language sql
stable
security definer
set search_path = public
as $$
  select o.propina
    from public.orden o
   where o.id_orden = p_id_orden
     and auth.uid() in (o.id_cliente, o.id_repartidor);
$$;

revoke all on function public.propina_orden(uuid) from public, anon;
grant execute on function public.propina_orden(uuid) to authenticated;


-- ---------------------------------------------------------------------
-- 3. Puntos Smart por entrega y resumen del repartidor
-- ---------------------------------------------------------------------
drop function if exists public.confirmar_entrega(uuid, text);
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
  entregada_en      timestamptz,
  puntos            integer
)
language plpgsql
security definer
set search_path = public
as $$
declare
  c_puntos constant integer := 15;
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
     set estado = 'entregada', entregada_en = now(),
         puntos_repartidor = c_puntos
   where x.id_orden = p_id_orden;

  update public.perfil_repartidor r
     set puntos_smart = r.puntos_smart + c_puntos
   where r.id_usuario = auth.uid();

  return query
    select o.numero, o.tarifa_entrega, o.total,
           greatest(1, ceil(extract(epoch from now() - o.asignada_en) / 60))::integer,
           o.direccion_entrega, now(), c_puntos;
end;
$$;

revoke all on function public.confirmar_entrega(uuid, text) from public, anon;
grant execute on function public.confirmar_entrega(uuid, text) to authenticated;


drop function if exists public.resumen_repartidor_hoy();
create or replace function public.resumen_repartidor_hoy()
returns table (
  entregas          integer,
  ganancias         integer,
  distancia_m       double precision,
  calificacion      double precision,
  calificaciones    integer,
  propinas          integer,
  puntos_smart      integer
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
       from public.usuario u where u.id_usuario = auth.uid()),
    (select coalesce(sum(o.propina), 0)::integer from public.orden o
      where o.id_repartidor = auth.uid() and o.entregada_en is not null
        and (o.entregada_en at time zone 'America/Bogota')::date
            = (now() at time zone 'America/Bogota')::date),
    (select coalesce(r.puntos_smart, 0)::integer
       from public.perfil_repartidor r where r.id_usuario = auth.uid());
$$;

revoke all on function public.resumen_repartidor_hoy() from public, anon;
grant execute on function public.resumen_repartidor_hoy() to authenticated;
