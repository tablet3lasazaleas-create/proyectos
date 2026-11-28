-- Habilita lectura y cambios sin iniciar sesión para cualquier persona que
-- tenga acceso al proyecto y su enlace público. Ejecutar solo después de
-- confirmar que los registros completos pueden ser públicos y editables.
alter table public.truck_app_state enable row level security;

revoke all on public.truck_app_state from anon;
revoke all on public.truck_app_state from authenticated;
grant select, insert, update on public.truck_app_state to anon, authenticated;

drop policy if exists "Authorized app users can read shared truck state" on public.truck_app_state;
drop policy if exists "Authorized app users can insert shared truck state" on public.truck_app_state;
drop policy if exists "Authorized app users can update shared truck state" on public.truck_app_state;
drop policy if exists "Public link can read shared truck state" on public.truck_app_state;
drop policy if exists "Public link can insert shared truck state" on public.truck_app_state;
drop policy if exists "Public link can update shared truck state" on public.truck_app_state;

create policy "Public link can read shared truck state"
  on public.truck_app_state for select to anon, authenticated
  using (true);
create policy "Public link can insert shared truck state"
  on public.truck_app_state for insert to anon, authenticated
  with check (true);
create policy "Public link can update shared truck state"
  on public.truck_app_state for update to anon, authenticated
  using (true)
  with check (true);
