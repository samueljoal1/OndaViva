-- ONDA VIVA · Row Level Security
alter table public.profiles enable row level security;
alter table public.presenters enable row level security;
alter table public.programs enable row level security;
alter table public.program_assignments enable row level security;
alter table public.program_slots enable row level security;
alter table public.work_schedules enable row level security;
alter table public.availability enable row level security;
alter table public.relief_records enable row level security;
alter table public.audit_logs enable row level security;

-- Perfiles: cada usuario consulta su perfil; coordinación consulta y administra todos.
create policy "profiles_select_self_or_coordinator" on public.profiles
for select to authenticated
using (id = auth.uid() or public.is_coordinator());

create policy "profiles_update_coordinator" on public.profiles
for update to authenticated
using (public.is_coordinator())
with check (public.is_coordinator());

-- Datos compartidos: usuarios autenticados pueden consultar.
create policy "presenters_select_authenticated" on public.presenters
for select to authenticated using (true);
create policy "programs_select_authenticated" on public.programs
for select to authenticated using (true);
create policy "assignments_select_authenticated" on public.program_assignments
for select to authenticated using (true);
create policy "slots_select_authenticated" on public.program_slots
for select to authenticated using (true);
create policy "schedules_select_authenticated" on public.work_schedules
for select to authenticated using (true);
create policy "availability_select_authenticated" on public.availability
for select to authenticated using (true);
create policy "reliefs_select_authenticated" on public.relief_records
for select to authenticated using (true);

-- Coordinación administra catálogos y configuración laboral.
create policy "presenters_coordinator_all" on public.presenters
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "programs_coordinator_all" on public.programs
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "assignments_coordinator_all" on public.program_assignments
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "slots_coordinator_all" on public.program_slots
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "schedules_coordinator_all" on public.work_schedules
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());
create policy "availability_coordinator_all" on public.availability
for all to authenticated using (public.is_coordinator()) with check (public.is_coordinator());

-- Operadores y coordinación pueden crear relevos. Solo coordinación puede editar/eliminar.
create policy "reliefs_insert_authenticated" on public.relief_records
for insert to authenticated
with check (
  created_by = auth.uid()
  and exists (select 1 from public.profiles p where p.id = auth.uid() and p.is_active = true)
);

create policy "reliefs_update_coordinator" on public.relief_records
for update to authenticated
using (public.is_coordinator())
with check (public.is_coordinator());

create policy "reliefs_delete_coordinator" on public.relief_records
for delete to authenticated
using (public.is_coordinator());

create policy "audit_select_coordinator" on public.audit_logs
for select to authenticated using (public.is_coordinator());

-- No se concede escritura directa a audit_logs desde el cliente.
