-- Ejecutar una vez en Supabase para habilitar Ajustes de asesores.
-- Conserva los registros de entrega y devolución existentes.
create table if not exists public.tablet_advisors (
  id text primary key,
  name text not null,
  sort_order integer not null default 0,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  constraint tablet_advisors_name_length check (length(trim(name)) between 2 and 80)
);

insert into public.tablet_advisors(id,name,sort_order) values
  ('0','Delmy Ramos',0),('1','Jenniffer Hernandez',1),('2','Lesly Hernández',2),
  ('3','Maybeli Gallardo',3),('4','Eunice Cruz',4),('5','Jacqueline Galindo',5),
  ('6','Amarilis Recinos',6),('7','Claudia Hernandez',7),('8','Evelyn Lemus',8),
  ('9','Mishell Argueta',9),('10','Vanessa Santiago',10),('11','Marisabel Hernandez',11),
  ('12','Rosemary Osorio',12),('13','Deisy Garcia',13),('14','Omely Garcia',14),
  ('15','Eilly Yanes',15),('16','Jasson Jacinto',16),('17','Victor Rodriguez',17),
  ('18','David Valle',18),('19','Juan Jacinto',19)
on conflict (id) do nothing;

create unique index if not exists tablet_advisors_active_name_idx
  on public.tablet_advisors (lower(name)) where active;
alter table public.tablet_advisors enable row level security;
drop policy if exists "Anyone with app link can read tablet advisors" on public.tablet_advisors;
create policy "Anyone with app link can read tablet advisors"
  on public.tablet_advisors for select to anon, authenticated using (active);
revoke all on public.tablet_advisors from anon, authenticated;
grant select on public.tablet_advisors to anon, authenticated;

create or replace function public.add_tablet_advisor(p_name text)
returns public.tablet_advisors
language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_row public.tablet_advisors;
begin
  if length(trim(coalesce(p_name,''))) < 2 or length(trim(p_name)) > 80 then
    raise exception 'El nombre debe tener entre 2 y 80 caracteres.';
  end if;
  if exists(select 1 from public.tablet_advisors where active and lower(name)=lower(trim(p_name))) then
    raise exception 'Ya existe un asesor con ese nombre.';
  end if;
  insert into public.tablet_advisors(id,name,sort_order)
    values('adv_'||gen_random_uuid()::text,trim(p_name),coalesce((select max(sort_order)+1 from public.tablet_advisors),0))
    returning * into v_row;
  return v_row;
end;
$$;

create or replace function public.update_tablet_advisor(p_advisor_id text,p_name text)
returns public.tablet_advisors
language plpgsql security definer set search_path = public, pg_temp
as $$
declare v_row public.tablet_advisors;
begin
  if length(trim(coalesce(p_name,''))) < 2 or length(trim(p_name)) > 80 then
    raise exception 'El nombre debe tener entre 2 y 80 caracteres.';
  end if;
  if exists(select 1 from public.tablet_advisors where active and id<>p_advisor_id and lower(name)=lower(trim(p_name))) then
    raise exception 'Ya existe otro asesor con ese nombre.';
  end if;
  update public.tablet_advisors set name=trim(p_name) where id=p_advisor_id and active returning * into v_row;
  if not found then raise exception 'No se encontró ese asesor activo.'; end if;
  return v_row;
end;
$$;

create or replace function public.remove_tablet_advisor(p_advisor_id text)
returns boolean
language plpgsql security definer set search_path = public, pg_temp
as $$
begin
  if exists(select 1 from public.tablet_assignments where advisor_id=p_advisor_id and returned_at is null) then
    raise exception 'Primero registra la devolución de la tablet de este asesor.';
  end if;
  update public.tablet_advisors set active=false where id=p_advisor_id and active;
  if not found then raise exception 'No se encontró ese asesor activo.'; end if;
  return true;
end;
$$;

drop function if exists public.register_tablet_delivery(text,text,integer);
create or replace function public.register_tablet_delivery(p_advisor_id text,p_actor text,p_tablet_number integer)
returns public.tablet_assignments
language plpgsql security definer set search_path = public, pg_temp
as $$
declare
  v_date date := (now() at time zone 'America/Guatemala')::date;
  v_name text;
  v_row public.tablet_assignments;
begin
  perform pg_advisory_xact_lock(hashtextextended('nexo-tablet-assignment',0));
  if length(trim(coalesce(p_actor,''))) < 2 or length(trim(p_actor)) > 60 then
    raise exception 'Escribe el nombre de quien registra.';
  end if;
  select name into v_name from public.tablet_advisors where id=p_advisor_id and active;
  if not found then raise exception 'Asesor no válido o inactivo.'; end if;
  if p_tablet_number not between 1 and 5 then raise exception 'Selecciona una tablet válida del 1 al 5.'; end if;
  if exists(select 1 from public.tablet_assignments where work_date=v_date and advisor_id=p_advisor_id) then
    raise exception 'Este asesor ya tiene un registro de tablet para hoy.';
  end if;
  if exists(select 1 from public.tablet_assignments where tablet_number=p_tablet_number and returned_at is null) then
    raise exception 'La tablet % ya está entregada. Selecciona otra disponible.',p_tablet_number;
  end if;
  insert into public.tablet_assignments(advisor_id,advisor_name,tablet_number,work_date,delivered_by)
    values(p_advisor_id,v_name,p_tablet_number,v_date,trim(p_actor)) returning * into v_row;
  return v_row;
end;
$$;

revoke all on function public.add_tablet_advisor(text) from public,anon,authenticated;
revoke all on function public.update_tablet_advisor(text,text) from public,anon,authenticated;
revoke all on function public.remove_tablet_advisor(text) from public,anon,authenticated;
revoke all on function public.register_tablet_delivery(text,text,integer) from public,anon,authenticated;
grant execute on function public.add_tablet_advisor(text) to anon,authenticated;
grant execute on function public.update_tablet_advisor(text,text) to anon,authenticated;
grant execute on function public.remove_tablet_advisor(text) to anon,authenticated;
grant execute on function public.register_tablet_delivery(text,text,integer) to anon,authenticated;
notify pgrst,'reload schema';
