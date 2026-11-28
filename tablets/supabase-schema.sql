-- Control público de entrega de tablets.
-- Quien pueda abrir el enlace podrá consultar los movimientos y registrar entregas/devoluciones.
create table if not exists public.tablet_assignments (
  id uuid primary key default gen_random_uuid(),
  advisor_id text not null,
  advisor_name text not null,
  tablet_number integer not null check (tablet_number between 1 and 5),
  work_date date not null,
  delivered_at timestamptz not null default now(),
  delivered_by text not null,
  returned_at timestamptz,
  returned_by text,
  constraint tablet_assignments_return_pair check ((returned_at is null) = (returned_by is null)),
  constraint tablet_assignments_one_advisor_per_day unique (work_date, advisor_id)
);

create index if not exists tablet_assignments_open_tablets_idx
  on public.tablet_assignments (tablet_number) where returned_at is null;
create index if not exists tablet_assignments_work_date_idx
  on public.tablet_assignments (work_date desc, delivered_at desc);

alter table public.tablet_assignments enable row level security;
drop policy if exists "Anyone with app link can read tablet log" on public.tablet_assignments;
create policy "Anyone with app link can read tablet log"
  on public.tablet_assignments for select to anon, authenticated using (true);
revoke all on public.tablet_assignments from anon, authenticated;
grant select on public.tablet_assignments to anon, authenticated;

drop function if exists public.register_tablet_delivery(text,text);

create or replace function public.register_tablet_delivery(p_advisor_id text, p_actor text, p_tablet_number integer)
returns public.tablet_assignments
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_names text[] := array[
    'Delmy Ramos','Jenniffer Hernandez','Lesly Hernández','Maybeli Gallardo','Eunice Cruz',
    'Jacqueline Galindo','Amarilis Recinos','Claudia Hernandez','Evelyn Lemus','Mishell Argueta',
    'Vanessa Santiago','Marisabel Hernandez','Rosemary Osorio','Deisy Garcia','Omely Garcia',
    'Eilly Yanes','Jasson Jacinto','Victor Rodriguez','David Valle','Juan Jacinto'
  ];
  v_date date := (now() at time zone 'America/Guatemala')::date;
  v_tablet integer;
  v_row public.tablet_assignments;
  v_idx integer;
begin
  perform pg_advisory_xact_lock(hashtextextended('nexo-tablet-assignment', 0));
  if length(trim(coalesce(p_actor,''))) < 2 or length(trim(p_actor)) > 60 then
    raise exception 'Escribe el nombre de quien registra.';
  end if;
  if p_advisor_id !~ '^(0|[1-9]|1[0-9])$' then raise exception 'Asesor no válido.'; end if;
  v_idx := p_advisor_id::integer + 1;
  if v_idx < 1 or v_idx > array_length(v_names,1) then raise exception 'Asesor no válido.'; end if;
  if p_tablet_number not between 1 and 5 then raise exception 'Selecciona una tablet válida del 1 al 5.'; end if;
  if exists(select 1 from public.tablet_assignments where work_date=v_date and advisor_id=p_advisor_id) then
    raise exception 'Este asesor ya tiene un registro de tablet para hoy.';
  end if;
  if exists(select 1 from public.tablet_assignments where tablet_number=p_tablet_number and returned_at is null) then
    raise exception 'La tablet % ya está entregada. Selecciona otra disponible.',p_tablet_number;
  end if;
  v_tablet := p_tablet_number;
  insert into public.tablet_assignments(advisor_id,advisor_name,tablet_number,work_date,delivered_by)
    values(p_advisor_id,v_names[v_idx],v_tablet,v_date,trim(p_actor)) returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.register_tablet_return(p_assignment_id uuid, p_actor text)
returns public.tablet_assignments
language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_row public.tablet_assignments;
begin
  perform pg_advisory_xact_lock(hashtextextended('nexo-tablet-assignment', 0));
  if length(trim(coalesce(p_actor,''))) < 2 or length(trim(p_actor)) > 60 then
    raise exception 'Escribe el nombre de quien registra.';
  end if;
  select * into v_row from public.tablet_assignments where id=p_assignment_id for update;
  if not found then raise exception 'No se encontró esa entrega.'; end if;
  if v_row.returned_at is not null then raise exception 'Esa tablet ya aparece devuelta.'; end if;
  update public.tablet_assignments set returned_at=now(),returned_by=trim(p_actor)
    where id=p_assignment_id returning * into v_row;
  return v_row;
end;
$$;

revoke all on function public.register_tablet_return(uuid,text) from public, anon, authenticated;
revoke all on function public.register_tablet_delivery(text,text,integer) from public, anon, authenticated;
grant execute on function public.register_tablet_delivery(text,text,integer) to anon, authenticated;
grant execute on function public.register_tablet_return(uuid,text) to anon, authenticated;
notify pgrst, 'reload schema';
