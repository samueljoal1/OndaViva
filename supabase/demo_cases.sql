-- ONDA VIVA · Escenarios de demostración y control de calidad
-- Ejecutar DESPUÉS del esquema y de seed.sql. Seguro para reejecutar.
-- Requiere una cuenta activa con role='coordinator' en public.profiles.

-- 1) Cinco presentadores adicionales de prueba (el seed base ya incluye 34).
insert into public.presenters (code, full_name, is_active, can_cover_reliefs, notes)
values
 ('OVQA01','Demo · Andrea Solís',true,true,'Caso de prueba QA 01'),
 ('OVQA02','Demo · Bruno Cedeño',true,true,'Caso de prueba QA 02'),
 ('OVQA03','Demo · Carla Méndez',true,true,'Caso de prueba QA 03'),
 ('OVQA04','Demo · Diego Paredes',true,false,'Caso de prueba QA 04 · no cubre relevos'),
 ('OVQA05','Demo · Elena Viteri',false,true,'Caso de prueba QA 05 · inactiva')
on conflict (code) do update set full_name=excluded.full_name,is_active=excluded.is_active,
 can_cover_reliefs=excluded.can_cover_reliefs,notes=excluded.notes;

-- 2) Cinco franjas/instancias de programación adicionales.
insert into public.program_slots (program_id,day_of_week,start_time,end_time)
select p.id,v.dow,v.starts::time,v.ends::time
from (values
 ('Despierta Onda',1,'06:00','07:00'),
 ('Frecuencia Campus',2,'09:00','10:00'),
 ('Conexión en Vivo',3,'12:00','13:00'),
 ('Zona Indie',4,'15:00','16:00'),
 ('Última Frecuencia',5,'18:00','19:00')
) v(program_name,dow,starts,ends)
join public.programs p on p.name=v.program_name
where not exists(select 1 from public.program_slots s where s.program_id=p.id and s.day_of_week=v.dow and s.start_time=v.starts::time and s.end_time=v.ends::time);

-- 3) Cinco asignaciones de titulares.
insert into public.program_assignments(program_id,presenter_id,is_primary,valid_from)
select p.id,pr.id,true,current_date-30
from (values
 ('Despierta Onda','OVQA01'),('Frecuencia Campus','OVQA02'),
 ('Conexión en Vivo','OVQA03'),('Zona Indie','OV001'),('Última Frecuencia','OV002')
) v(program_name,code)
join public.programs p on p.name=v.program_name
join public.presenters pr on pr.code=v.code
where not exists(select 1 from public.program_assignments a where a.program_id=p.id and a.presenter_id=pr.id and a.is_primary=true);

-- 4) Cinco jornadas laborales recurrentes.
insert into public.work_schedules(presenter_id,day_of_week,start_time,end_time,is_active)
select p.id,v.dow,v.starts::time,v.ends::time,true
from (values
 ('OVQA01',1,'06:00','12:00'),('OVQA02',2,'08:00','14:00'),
 ('OVQA03',3,'10:00','16:00'),('OVQA04',4,'12:00','18:00'),('OVQA05',5,'14:00','20:00')
) v(code,dow,starts,ends)
join public.presenters p on p.code=v.code
where not exists(select 1 from public.work_schedules s where s.presenter_id=p.id and s.day_of_week=v.dow and s.start_time=v.starts::time and s.end_time=v.ends::time);

-- 5) Cinco casos de disponibilidad (incluye disponible/no disponible y fecha puntual).
insert into public.availability(presenter_id,available_date,day_of_week,start_time,end_time,is_available,notes)
select p.id,v.dt::date,v.dow,v.starts::time,v.ends::time,v.available,v.note
from (values
 ('OVQA01',null,1,'06:00','12:00',true,'QA: disponible en jornada'),
 ('OVQA02',null,2,'08:00','14:00',true,'QA: disponibilidad recurrente'),
 ('OVQA03',null,3,'10:00','16:00',false,'QA: no disponible ese día'),
 ('OVQA04',null,4,'12:00','18:00',true,'QA: disponible pero no habilitado para cubrir'),
 ('OVQA05',current_date+2,null,'08:00','12:00',true,'QA: excepción por fecha')
) v(code,dt,dow,starts,ends,available,note)
join public.presenters p on p.code=v.code
where not exists(select 1 from public.availability a where a.presenter_id=p.id and a.notes=v.note);

-- 6) Cinco relevos con estados distintos, fechas pasadas y futuras e historial persistente.
-- El coordinador que ejecuta el script queda como autor de los casos.
do $$
declare coord_id uuid;
begin
 select id into coord_id from public.profiles where role='coordinator' and is_active=true order by created_at limit 1;
 if coord_id is null then
   raise exception 'No existe un perfil coordinador activo. Crea/activa la cuenta coordinadora antes de ejecutar demo_cases.sql.';
 end if;
 insert into public.relief_records(relief_date,program_id,start_time,end_time,titular_presenter_id,relief_presenter_id,reason,other_reason,status,observations,created_by,updated_by)
 select v.dt::date,pg.id,v.starts::time,v.ends::time,tit.id,rel.id,v.reason,v.other_reason,v.status,v.note,coord_id,coord_id
 from (values
  (current_date-12,'Despierta Onda','07:00','09:00','OV001','OVQA01','illness',null,'covered','QA-DEMO-RELIEF-01 · relevo cubierto'),
  (current_date-8,'Frecuencia Campus','09:00','11:00','OV002','OVQA02','medical_appointment',null,'covered','QA-DEMO-RELIEF-02 · cita médica cubierta'),
  (current_date-3,'Conexión en Vivo','11:00','13:00','OV003',null,'permission',null,'uncovered','QA-DEMO-RELIEF-03 · sin cubrir'),
  (current_date+1,'Zona Indie','15:00','17:00','OV004',null,'emergency',null,'pending','QA-DEMO-RELIEF-04 · pendiente próximo día'),
  (current_date+3,'Última Frecuencia','17:00','19:00','OV005',null,'other','Actividad académica','pending','QA-DEMO-RELIEF-05 · motivo personalizado')
 ) v(dt,program_name,starts,ends,titular_code,relief_code,reason,other_reason,status,note)
 join public.programs pg on pg.name=v.program_name
 join public.presenters tit on tit.code=v.titular_code
 left join public.presenters rel on rel.code=v.relief_code
 where not exists(select 1 from public.relief_records r where r.observations=v.note);
end $$;

-- 7) Cinco eventos demostrativos de auditoría (bitácora histórica).
insert into public.audit_logs(actor_id,action,table_name,record_id,details)
select p.id,v.action,v.tbl,v.rec,jsonb_build_object('source','demo_cases.sql','scenario',v.scenario,'demo',true)
from public.profiles p
cross join (values
 ('DEMO_CREATE','presenters','OVQA01','Alta de presentador'),
 ('DEMO_UPDATE','programs','Despierta Onda','Edición de programa'),
 ('DEMO_ASSIGN','program_assignments','OVQA02','Asignación de titular'),
 ('DEMO_AVAILABILITY','availability','OVQA03','Registro de indisponibilidad'),
 ('DEMO_BACKUP','backup','QA-BACKUP-05','Prueba de generación de copia')
) v(action,tbl,rec,scenario)
where p.role='coordinator' and p.is_active=true
and not exists(select 1 from public.audit_logs a where a.details->>'scenario'=v.scenario and a.details->>'source'='demo_cases.sql');

-- Comprobación rápida: debe devolver al menos cinco filas por grupo de casos QA.
select 'presentadores QA' as conjunto,count(*) as registros from public.presenters where code like 'OVQA%'
union all select 'relevos QA',count(*) from public.relief_records where observations like 'QA-DEMO-%'
union all select 'auditoría demo',count(*) from public.audit_logs where details->>'source'='demo_cases.sql';
