# Crear las cuentas de Onda Viva en Supabase

Este proyecto utiliza **Supabase Auth** y la tabla `public.profiles`. Las cuentas no se crean automáticamente al descargar el ZIP: deben crearse en el proyecto Supabase conectado en `js/config.js`.

## A. Crear la nueva coordinadora

1. Entra a [Supabase Dashboard](https://supabase.com/dashboard) y abre el proyecto de Onda Viva.
2. Ve a **Authentication → Users → Add user → Create new user**.
3. Crea la cuenta con el correo `coordinadora@ondaviva.com` y una contraseña inicial `OndaViva` (si Supabase exige una contraseña más larga, usa una más robusta y actualiza la credencial que entregarás).
4. Confirma el usuario y copia su **User UID**.
5. Abre **SQL Editor → New query** y ejecuta el bloque siguiente, reemplazando el texto UUID por el UID real, sin quitar las comillas:

```sql
insert into public.profiles (id, display_name, role, is_active)
values ('UUID_REAL_DE_LA_COORDINADORA', 'Coordinadora Onda Viva', 'coordinator', true)
on conflict (id) do update set
  display_name = excluded.display_name,
  role = 'coordinator',
  is_active = true;
```

Esto concede el rol desde un entorno administrativo, no desde el navegador. No asignes el rol coordinador mediante `user_metadata` ni desde el código del cliente.

## B. Crear el operador inicial

1. En **Authentication → Users → Add user → Create new user**, crea `operador@ondaviva.com`.
2. Usa la contraseña inicial `OndaViva` y confirma el usuario.
3. Copia su **User UID**.
4. En SQL Editor ejecuta, sustituyendo el UID:

```sql
insert into public.profiles (id, display_name, role, is_active)
values ('UUID_REAL_DEL_OPERADOR', 'Operador Onda Viva', 'operator', true)
on conflict (id) do update set
  display_name = excluded.display_name,
  role = 'operator',
  is_active = true;
```

## C. Crear otro operador adicional desde la aplicación

La pestaña **Operadores** permite que una coordinadora cree más cuentas de operador. Para habilitar esa función:

1. Despliega la Edge Function incluida en `supabase/functions/create-operator/` con Supabase CLI:

```bash
supabase functions deploy create-operator
```

2. Comprueba que la función tenga acceso a las variables de entorno administradas por Supabase (`SUPABASE_URL` y las claves administrativas del entorno de Edge Functions). **Nunca copies la `service_role`/secret key a `js/config.js`, HTML o JavaScript público.**
3. Inicia sesión con una cuenta coordinadora y abre **Operadores**.
4. Completa nombre, correo y contraseña inicial del nuevo operador.

La Edge Function comprueba la sesión y el rol `coordinator` antes de crear el usuario y asigna siempre el rol `operator`.

## D. Si necesitas crear una segunda coordinadora

Repite el procedimiento de la sección A con otro correo y UID. El SQL solo debe ejecutarlo una persona administradora del proyecto. No existe un botón de elevación de roles para operadores, intencionalmente.

## E. Aplicar las mejoras de validación

1. Realiza primero una copia de seguridad de la base de datos.
2. Abre `supabase/migrations/20261201_onda_viva_validations.sql`.
3. Revisa que las tablas y columnas coincidan con el esquema de tu proyecto.
4. Ejecuta la migración desde **SQL Editor** con una cuenta administradora.

La migración añade validaciones de servidor para fechas pasadas, relevos duplicados, choques de horario y el máximo semanal. También permite registrar el domingo en la parrilla semanal.

No vuelvas a ejecutar indiscriminadamente `schema.sql`, `functions.sql`, `policies.sql` ni `seed.sql`: son scripts de instalación inicial y podrían duplicar objetos o alterar datos existentes.

## F. Comprobación final

- Inicia sesión con cada cuenta por separado.
- Comprueba que la coordinadora ve **Operadores** y **Auditoría**.
- Comprueba que el operador no ve esos módulos y que las políticas RLS impiden operaciones administrativas aunque intente invocarlas directamente.
- Cambia ambas contraseñas iniciales antes de usar el sistema con datos reales.

**Seguridad:** `OndaViva` es una contraseña inicial de demostración, no una contraseña adecuada para producción. No reutilices estas credenciales en un sitio público.


## Actualización: operadores y eliminación permanente de presentadores

- Después de actualizar el proyecto, despliega la función para crear operadores: `supabase functions deploy create-operator`. El mensaje `Failed to fetch` suele indicar que la Edge Function no está desplegada o no es accesible; confirma que el proyecto Supabase vinculado sea el correcto y que la app tenga URL y clave pública correctas en `js/config.js`.
- Ejecuta en Supabase SQL Editor la migración `supabase/migrations/20261201_presenter_permanent_delete.sql`.
- En Presentadores, la eliminación individual y la opción ELIMINAR TODOS son permanentes. Para evitar referencias huérfanas, también eliminan los relevos históricos vinculados a esas personas, asignaciones, horarios y disponibilidades. Haz una copia de seguridad antes de usarlas.
- La lista de Presentadores y el selector de personas en Bitácora se ordenan alfabéticamente.
