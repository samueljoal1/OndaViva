-- ONDA VIVA · Esquema relacional inicial
create extension if not exists pgcrypto;

create type public.app_role as enum ('coordinator', 'operator');
create type public.relief_status as enum ('pending', 'covered', 'uncovered');
create type public.relief_reason as enum ('illness', 'medical_appointment', 'permission', 'emergency', 'other');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  role public.app_role not null default 'operator',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.presenters (
  id uuid primary key default gen_random_uuid(),
  code text unique,
  full_name text not null,
  is_active boolean not null default true,
  can_cover_reliefs boolean not null default true,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.programs (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.program_assignments (
  id uuid primary key default gen_random_uuid(),
  program_id uuid not null references public.programs(id),
  presenter_id uuid not null references public.presenters(id),
  is_primary boolean not null default true,
  valid_from date,
  valid_until date,
  created_at timestamptz not null default now(),
  check (valid_until is null or valid_from is null or valid_until >= valid_from)
);

create table public.program_slots (
  id uuid primary key default gen_random_uuid(),
  program_id uuid not null references public.programs(id),
  day_of_week smallint not null check (day_of_week between 1 and 6),
  start_time time not null,
  end_time time not null,
  check (end_time > start_time)
);

create table public.work_schedules (
  id uuid primary key default gen_random_uuid(),
  presenter_id uuid not null references public.presenters(id),
  day_of_week smallint not null check (day_of_week between 1 and 7),
  start_time time not null,
  end_time time not null,
  is_active boolean not null default true,
  check (end_time > start_time)
);

create table public.availability (
  id uuid primary key default gen_random_uuid(),
  presenter_id uuid not null references public.presenters(id),
  available_date date,
  day_of_week smallint check (day_of_week between 1 and 7),
  start_time time,
  end_time time,
  is_available boolean not null,
  notes text,
  check (available_date is not null or day_of_week is not null),
  check ((start_time is null and end_time is null) or (start_time is not null and end_time is not null and end_time > start_time))
);

create table public.relief_records (
  id uuid primary key default gen_random_uuid(),
  relief_date date not null,
  program_id uuid not null references public.programs(id),
  start_time time,
  end_time time,
  titular_presenter_id uuid not null references public.presenters(id),
  relief_presenter_id uuid references public.presenters(id),
  reason public.relief_reason not null,
  other_reason text,
  status public.relief_status not null default 'pending',
  observations text,
  created_by uuid not null references public.profiles(id),
  updated_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((start_time is null and end_time is null) or (start_time is not null and end_time is not null and end_time > start_time)),
  check (titular_presenter_id <> relief_presenter_id),
  check ((reason = 'other' and nullif(trim(other_reason), '') is not null) or reason <> 'other'),
  check ((status = 'covered' and relief_presenter_id is not null) or status <> 'covered')
);

create index relief_records_date_idx on public.relief_records (relief_date desc);
create index relief_records_relief_presenter_date_idx on public.relief_records (relief_presenter_id, relief_date) where status = 'covered';
create index relief_records_program_date_idx on public.relief_records (program_id, relief_date desc);
create index work_schedules_presenter_day_idx on public.work_schedules (presenter_id, day_of_week) where is_active;
create index availability_presenter_date_idx on public.availability (presenter_id, available_date);

create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles(id),
  action text not null,
  table_name text not null,
  record_id text,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- Mantener updated_at en cambios.
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_updated_at before update on public.profiles
for each row execute function public.set_updated_at();
create trigger presenters_updated_at before update on public.presenters
for each row execute function public.set_updated_at();
create trigger programs_updated_at before update on public.programs
for each row execute function public.set_updated_at();
create trigger relief_records_updated_at before update on public.relief_records
for each row execute function public.set_updated_at();

-- Crear perfil básico al registrar una cuenta. El rol siempre nace como operator.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name, role)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''), 'operator');
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();
