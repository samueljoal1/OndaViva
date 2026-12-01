-- ONDA VIVA · Validaciones de negocio en servidor
-- Revisar el esquema y realizar backup antes de aplicar.
-- Esta migración no elimina datos ni tablas.

-- La parrilla semanal debe permitir también el domingo (1=lunes ... 7=domingo).
do $$
begin
  if exists (
    select 1 from pg_constraint
    where conrelid = 'public.program_slots'::regclass
      and conname = 'program_slots_day_of_week_check'
  ) then
    alter table public.program_slots drop constraint program_slots_day_of_week_check;
  end if;
  alter table public.program_slots
    add constraint program_slots_day_of_week_check check (day_of_week between 1 and 7);
end $$;

create or replace function public.validate_onda_viva_relief()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_role public.app_role;
  v_week_start date;
  v_week_end date;
  v_count integer;
begin
  select role into v_role
  from public.profiles
  where id = auth.uid() and is_active = true;

  if v_role is null then
    raise exception 'Tu cuenta no está activa o no tiene un rol válido.';
  end if;

  if new.relief_date < current_date and v_role <> 'coordinator' then
    raise exception 'Solo la coordinadora puede autorizar registros con fecha pasada.';
  end if;

  if new.titular_presenter_id = new.relief_presenter_id then
    raise exception 'El titular y el presentador de relevo deben ser personas diferentes.';
  end if;

  if new.start_time is not null and new.end_time is not null and new.end_time <= new.start_time then
    raise exception 'La hora de finalización debe ser posterior al inicio.';
  end if;

  if exists (
    select 1 from public.relief_records r
    where r.id is distinct from new.id
      and r.relief_date = new.relief_date
      and r.program_id = new.program_id
      and r.status <> 'uncovered'
      and r.start_time < new.end_time
      and new.start_time < r.end_time
  ) then
    raise exception 'Ya existe un relevo para este programa, fecha y horario.';
  end if;

  if new.status <> 'uncovered' and new.relief_presenter_id is not null then
    v_week_start := date_trunc('week', new.relief_date::timestamp)::date;
    v_week_end := v_week_start + 7;
    perform pg_advisory_xact_lock(hashtextextended(new.relief_presenter_id::text || ':' || v_week_start::text, 0));

    select count(*) into v_count
    from public.relief_records r
    where r.id is distinct from new.id
      and r.status <> 'uncovered'
      and r.relief_presenter_id = new.relief_presenter_id
      and r.relief_date >= v_week_start
      and r.relief_date < v_week_end;

    if v_count >= 3 then
      raise exception 'El presentador ya tiene tres relevos asignados esta semana. El máximo permitido es 3.';
    end if;

    if new.start_time is not null and new.end_time is not null and exists (
      select 1 from public.relief_records r
      where r.id is distinct from new.id
        and r.status <> 'uncovered'
        and r.relief_date = new.relief_date
        and r.relief_presenter_id = new.relief_presenter_id
        and r.start_time < new.end_time
        and new.start_time < r.end_time
    ) then
      raise exception 'El presentador ya tiene otro relevo que se cruza con este horario.';
    end if;

    if new.start_time is not null and new.end_time is not null and exists (
      select 1 from public.work_schedules ws
      where ws.presenter_id = new.relief_presenter_id
        and ws.is_active = true
        and ws.day_of_week = extract(isodow from new.relief_date)::integer
        and ws.start_time < new.end_time
        and new.start_time < ws.end_time
    ) then
      raise exception 'El presentador tiene una jornada laboral que se cruza con este horario.';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function public.validate_onda_viva_relief() from public;

drop trigger if exists trg_validate_onda_viva_relief on public.relief_records;
create trigger trg_validate_onda_viva_relief
before insert or update on public.relief_records
for each row execute function public.validate_onda_viva_relief();
