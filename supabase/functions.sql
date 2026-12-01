-- ONDA VIVA · Reglas transaccionales y funciones de autorización

create or replace function public.current_app_role()
returns public.app_role
language sql stable security definer set search_path = ''
as $$
  select role from public.profiles
  where id = auth.uid() and is_active = true
  limit 1;
$$;

create or replace function public.is_coordinator()
returns boolean
language sql stable security definer set search_path = ''
as $$
  select coalesce(public.current_app_role() = 'coordinator', false);
$$;

-- Protege el máximo de tres relevos cubiertos por semana.
-- El advisory lock serializa confirmaciones del mismo presentador y semana.
create or replace function public.enforce_weekly_relief_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_week_start date;
  v_count integer;
  v_lock_key bigint;
begin
  if new.status <> 'covered' or new.relief_presenter_id is null then
    return new;
  end if;

  if new.start_time is null or new.end_time is null or new.end_time <= new.start_time then
    raise exception 'Para confirmar un relevo se requiere un horario válido.'
      using errcode = '23514';
  end if;

  if new.relief_presenter_id = new.titular_presenter_id then
    raise exception 'El titular y el presentador de relevo deben ser personas diferentes.'
      using errcode = '23514';
  end if;

  v_week_start := date_trunc('week', new.relief_date)::date;
  v_lock_key := hashtextextended(new.relief_presenter_id::text || ':' || v_week_start::text, 0);
  perform pg_advisory_xact_lock(v_lock_key);

  select count(*) into v_count
  from public.relief_records r
  where r.relief_presenter_id = new.relief_presenter_id
    and r.status = 'covered'
    and r.relief_date >= v_week_start
    and r.relief_date < v_week_start + 7
    and r.id <> new.id;

  if v_count >= 3 then
    raise exception 'Límite semanal alcanzado: esta persona ya tiene tres relevos cubiertos entre lunes y domingo.'
      using errcode = '23514';
  end if;

  -- No permitir solapamientos entre relevos cubiertos del mismo presentador.
  if exists (
    select 1
    from public.relief_records r
    where r.relief_presenter_id = new.relief_presenter_id
      and r.status = 'covered'
      and r.relief_date = new.relief_date
      and r.id <> new.id
      and r.start_time < new.end_time
      and new.start_time < r.end_time
  ) then
    raise exception 'Conflicto de horario: el presentador ya tiene un relevo que se superpone.'
      using errcode = '23P01';
  end if;

  return new;
end;
$$;

create trigger relief_weekly_limit_guard
before insert or update of status, relief_presenter_id, relief_date, start_time, end_time
on public.relief_records
for each row execute function public.enforce_weekly_relief_limit();

-- Registrar auditoría de inserciones, modificaciones y eliminaciones de relevos.
create or replace function public.audit_relief_record()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_id text;
  v_details jsonb;
begin
  if tg_op = 'DELETE' then
    v_id := old.id::text;
    v_details := to_jsonb(old);
  elsif tg_op = 'UPDATE' then
    v_id := new.id::text;
    v_details := jsonb_build_object('before', to_jsonb(old), 'after', to_jsonb(new));
  else
    v_id := new.id::text;
    v_details := to_jsonb(new);
  end if;

  insert into public.audit_logs(actor_id, action, table_name, record_id, details)
  values (auth.uid(), tg_op, 'relief_records', v_id, coalesce(v_details, '{}'::jsonb));

  if tg_op = 'DELETE' then return old; else return new; end if;
end;
$$;

create trigger relief_records_audit
after insert or update or delete on public.relief_records
for each row execute function public.audit_relief_record();
