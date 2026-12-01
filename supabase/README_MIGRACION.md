# Migración segura de ONDA VIVA

Tu proyecto Supabase ya tiene el esquema inicial, las políticas y la cuenta coordinadora configurados. **No vuelvas a ejecutar `schema.sql`, `functions.sql`, `policies.sql` ni `seed.sql` completos** sin comparar el estado real.

## Comprobación previa
En SQL Editor puedes consultar:

```sql
select table_name from information_schema.tables
where table_schema='public' order by table_name;

select routine_name from information_schema.routines
where routine_schema='public' order by routine_name;

select tablename, rowsecurity from pg_tables
where schemaname='public' order by tablename;
```

La aplicación espera las tablas `profiles`, `presenters`, `programs`, `program_assignments`, `program_slots`, `work_schedules`, `availability`, `relief_records` y `audit_logs`, con las columnas declaradas en `schema.sql`.

## Protección crítica
La función `enforce_weekly_relief_limit()` debe estar instalada y el trigger `relief_weekly_limit_guard` activo. Compruébalo:

```sql
select tgname, tgenabled from pg_trigger
where tgrelid='public.relief_records'::regclass and not tgisinternal;
```

Si no existe, compara y aplica únicamente el bloque correspondiente de `functions.sql`; no dupliques triggers.

## Importante sobre RLS
La política `reliefs_insert_authenticated` permite crear registros a usuarios autenticados activos. Las políticas actuales de `reliefs_update_coordinator` y `reliefs_delete_coordinator` reservan la edición/eliminación para coordinación. La aplicación respeta ese esquema.

La importación de copias realiza `upsert` desde el navegador y, por tanto, solo funcionará en las tablas donde el rol tenga permisos RLS de inserción/actualización. Se recomienda realizar restauraciones desde una sesión coordinadora y probar primero en una copia de la base de datos. Si la política impide restaurar tablas históricas, debe prepararse una función RPC de restauración con validación de coordinadora; no habilites escritura pública para resolverlo.
