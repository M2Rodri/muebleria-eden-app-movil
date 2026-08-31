-- ============================================================================
-- SCRIPT MAESTRO DE MIGRACIÓN Y 5 REGISTROS DE VENTAS PARA MUEBLERÍA EDÉN
-- Proyecto: Diplomado - Mueblería Edén App Móvil
-- Ejecutar este script en: Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ============================================================================

-- 1. Asegurar extensión criptográfica
create extension if not exists pgcrypto;

-- 2. Asegurar existencia de la tabla registros_demo
create table if not exists public.registros_demo (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  titulo text not null,
  descripcion text not null default '',
  estado text not null default 'pendiente',
  created_at timestamptz not null default now()
);

-- 2b. Actualizar CHECK constraints de Sesión 1 para los nuevos estados de mueblería
--     El esquema original solo permitía ('pendiente','activo','cerrado').
--     Ahora necesitamos ('pendiente','en_camino','entregado').
do $$
begin
  -- Eliminar constraint de estado viejo (si existe)
  if exists (
    select 1 from information_schema.table_constraints
    where table_schema = 'public'
      and table_name = 'registros_demo'
      and constraint_name = 'registros_demo_estado_check'
  ) then
    alter table public.registros_demo drop constraint registros_demo_estado_check;
    raise notice 'CHECK constraint de estado anterior eliminado.';
  end if;

  -- Eliminar constraint de titulo viejo (si existe, para permitir nombres de clientes)
  if exists (
    select 1 from information_schema.table_constraints
    where table_schema = 'public'
      and table_name = 'registros_demo'
      and constraint_name = 'registros_demo_titulo_check'
  ) then
    alter table public.registros_demo drop constraint registros_demo_titulo_check;
    raise notice 'CHECK constraint de titulo anterior eliminado.';
  end if;
end $$;

-- Migrar filas existentes con estados viejos a los nuevos valores
update public.registros_demo set estado = 'pendiente'  where estado = 'activo';
update public.registros_demo set estado = 'entregado'  where estado = 'cerrado';

-- Crear nuevo constraint con los estados de la mueblería
alter table public.registros_demo
add constraint registros_demo_estado_check
check (estado in ('pendiente', 'en_camino', 'entregado'));

-- Actualizar el default de estado al nuevo valor por defecto
alter table public.registros_demo
alter column estado set default 'pendiente';

-- 3. Agregar columnas de negocio (Monto, Teléfono, Método de Pago, Descuento)
alter table public.registros_demo
add column if not exists monto double precision default 0.0;

alter table public.registros_demo
add column if not exists telefono text;

alter table public.registros_demo
add column if not exists metodo_pago text default 'Efectivo';

alter table public.registros_demo
add column if not exists descuento double precision default 0.0;

alter table public.registros_demo
add column if not exists precio_original double precision;

-- 4. Agregar columnas de contexto (GPS y Clima de Santa Cruz)
alter table public.registros_demo
add column if not exists latitude double precision;

alter table public.registros_demo
add column if not exists longitude double precision;

alter table public.registros_demo
add column if not exists temperature_c double precision;

alter table public.registros_demo
add column if not exists weather_code integer;

alter table public.registros_demo
add column if not exists weather_summary text;

alter table public.registros_demo
add column if not exists context_source text;

alter table public.registros_demo
add column if not exists context_captured_at timestamptz;

-- 5. Configurar Seguridad a Nivel de Fila (Row Level Security - RLS)
alter table public.registros_demo enable row level security;

drop policy if exists "registros_select_own" on public.registros_demo;
create policy "registros_select_own"
on public.registros_demo for select to authenticated
using (user_id = auth.uid());

drop policy if exists "registros_insert_own" on public.registros_demo;
create policy "registros_insert_own"
on public.registros_demo for insert to authenticated
with check (user_id = auth.uid());

drop policy if exists "registros_update_own" on public.registros_demo;
create policy "registros_update_own"
on public.registros_demo for update to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "registros_delete_own" on public.registros_demo;
create policy "registros_delete_own"
on public.registros_demo for delete to authenticated
using (user_id = auth.uid());

grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.registros_demo to authenticated;

-- 6. Recargar caché del esquema de PostgREST en Supabase
notify pgrst, 'reload schema';

-- ============================================================================
-- 7. INSERCIÓN DE 5 VENTAS DE MUEBLERÍA EDÉN PARA EL RESUMEN DE HOY
--    (3 Efectivo, 1 Transferencia, 1 QR Simple | 2 con descuento especial)
-- ============================================================================

do $$
declare
  target_user_id uuid;
begin
  -- Obtener el ID del primer usuario autenticado registrado en Supabase Auth
  select id into target_user_id from auth.users order by created_at desc limit 1;

  if target_user_id is not null then
    -- Limpiar registros demo previos del usuario para tener los 5 limpios
    delete from public.registros_demo where user_id = target_user_id;

    -- Venta 1: Carlos Méndez (Efectivo - Sin descuento - Entregado)
    insert into public.registros_demo (
      user_id, titulo, descripcion, estado, monto, precio_original, descuento,
      metodo_pago, telefono, latitude, longitude, temperature_c, weather_summary,
      context_source, created_at
    ) values (
      target_user_id,
      'Carlos Méndez',
      'Colchón Ortopédico 2 Plazas + Protector de colchón',
      'entregado',
      1850.0,
      1850.0,
      0.0,
      'Efectivo',
      '77812345',
      -17.7833,
      -63.1821,
      28.5,
      'Despejado (Santa Cruz Centro)',
      'gps_device',
      now() - interval '3 hours'
    );

    -- Venta 2: Rosa Vargas (Transferencia Bancaria - CON DESCUENTO 20% - En camino)
    insert into public.registros_demo (
      user_id, titulo, descripcion, estado, monto, precio_original, descuento,
      metodo_pago, telefono, latitude, longitude, temperature_c, weather_summary,
      context_source, created_at
    ) values (
      target_user_id,
      'Rosa Vargas',
      'Cama Box Spring King + 2 Almohadas Memory Foam',
      'en_camino',
      3100.0,
      3860.0,
      760.0,
      'Transferencia',
      '76543210',
      -17.7689,
      -63.1945,
      28.0,
      'Agradable (Equipetrol)',
      'gps_device',
      now() - interval '1 hour'
    );

    -- Venta 3: Luis Torrico (QR Simple - CON DESCUENTO 15% - Pendiente)
    insert into public.registros_demo (
      user_id, titulo, descripcion, estado, monto, precio_original, descuento,
      metodo_pago, telefono, latitude, longitude, temperature_c, weather_summary,
      context_source, created_at
    ) values (
      target_user_id,
      'Luis Torrico',
      'Cama Box 2 Plazas + Colchón Ortopédico 2 Plazas',
      'pendiente',
      3440.0,
      4050.0,
      610.0,
      'QR Simple',
      '71234567',
      -17.8245,
      -63.1420,
      29.0,
      'Cálido (Plan 3000)',
      'gps_device',
      now() - interval '20 minutes'
    );

    -- Venta 4: Ana Suárez (Efectivo - Sin descuento - Pendiente)
    insert into public.registros_demo (
      user_id, titulo, descripcion, estado, monto, precio_original, descuento,
      metodo_pago, telefono, latitude, longitude, temperature_c, weather_summary,
      context_source, created_at
    ) values (
      target_user_id,
      'Ana Suárez',
      'Juego de Sábanas 300 Hilos + Protector de Colchón',
      'pendiente',
      340.0,
      340.0,
      0.0,
      'Efectivo',
      '78965412',
      -17.7950,
      -63.1380,
      28.5,
      'Despejado (Villa 1ro de Mayo)',
      'gps_device',
      now() - interval '10 minutes'
    );

    -- Venta 5: Mario Pedraza (Efectivo - Sin descuento - Entregado)
    insert into public.registros_demo (
      user_id, titulo, descripcion, estado, monto, precio_original, descuento,
      metodo_pago, telefono, latitude, longitude, temperature_c, weather_summary,
      context_source, created_at
    ) values (
      target_user_id,
      'Mario Pedraza',
      'Colchón Semidoble Espuma HR',
      'entregado',
      950.0,
      950.0,
      0.0,
      'Efectivo',
      '79001122',
      -17.7812,
      -63.1795,
      27.8,
      'Despejado (Santa Cruz)',
      'gps_device',
      now() - interval '5 hours'
    );

    raise notice '5 ventas insertadas exitosamente para el usuario %', target_user_id;
  else
    raise notice 'No se encontraron usuarios en auth.users. Las columnas fueron creadas correctamente.';
  end if;
end $$;
