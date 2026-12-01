-- Eliminación permanente de presentadores y sus registros dependientes.
-- Solo coordinación activa puede ejecutar estas funciones.
create or replace function public.delete_presenter_permanently(p_presenter_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'coordinator' and is_active = true
  ) then
    raise exception 'Solo una coordinadora activa puede eliminar presentadores.' using errcode = '42501';
  end if;
  if not exists (select 1 from public.presenters where id = p_presenter_id) then
    raise exception 'El presentador ya no existe.';
  end if;

  delete from public.relief_records
   where titular_presenter_id = p_presenter_id
      or relief_presenter_id = p_presenter_id;
  delete from public.program_assignments where presenter_id = p_presenter_id;
  delete from public.work_schedules where presenter_id = p_presenter_id;
  delete from public.availability where presenter_id = p_presenter_id;
  delete from public.presenters where id = p_presenter_id;
end;
$$;

create or replace function public.delete_all_presenters_permanently()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare deleted_count integer;
begin
  if not exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'coordinator' and is_active = true
  ) then
    raise exception 'Solo una coordinadora activa puede eliminar presentadores.' using errcode = '42501';
  end if;
  delete from public.relief_records
   where titular_presenter_id in (select id from public.presenters)
      or relief_presenter_id in (select id from public.presenters);
  delete from public.program_assignments where presenter_id in (select id from public.presenters);
  delete from public.work_schedules where presenter_id in (select id from public.presenters);
  delete from public.availability where presenter_id in (select id from public.presenters);
  delete from public.presenters;
  get diagnostics deleted_count = row_count;
  return deleted_count;
end;
$$;

revoke all on function public.delete_presenter_permanently(uuid) from public;
revoke all on function public.delete_all_presenters_permanently() from public;
grant execute on function public.delete_presenter_permanently(uuid) to authenticated;
grant execute on function public.delete_all_presenters_permanently() to authenticated;
