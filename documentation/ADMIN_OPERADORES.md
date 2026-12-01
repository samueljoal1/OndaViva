# Administración de operadores (coordinadora)

## Qué se añade
- Módulo **Operadores** visible solo para perfil `coordinator`.
- Formulario de alta con nombre, correo y contraseña inicial; validación de coincidencia y longitud mínima.
- El usuario nuevo se crea con rol `operator` y perfil activo. No hay control de elevación de rol en la UI.
- La creación usa una Supabase Edge Function. La clave secreta de API solo se utiliza en el servidor; nunca en el frontend ni Git.

## Instalar la función (una vez)
1. Instala Supabase CLI y autentícate (`supabase login`).
2. Desde la raíz del proyecto, vincula el proyecto con el ref correcto: `supabase link --project-ref <PROJECT_REF>`. Comprueba el ref antes de continuar.
3. La función prefiere las claves administradas que Supabase inyecta (`SUPABASE_PUBLISHABLE_KEYS` y `SUPABASE_SECRET_KEYS`) y conserva compatibilidad con los aliases legacy `SUPABASE_ANON_KEY` y `SUPABASE_SERVICE_ROLE_KEY`.
4. No agregues esas variables `SUPABASE_*` como secretos personalizados: Supabase reserva ese prefijo y administra esos valores. La función no necesita que copies las claves desde el Dashboard. Nunca pongas una clave secreta en `js/config.js`, en el frontend, en un archivo versionado ni en un mensaje.
5. Despliega: `supabase functions deploy create-operator`.
6. En Dashboard → Edge Functions, verifica que aparezca `create-operator`.
7. Prueba el alta con una sesión de coordinadora en un entorno autorizado y comprueba que una cuenta operadora reciba HTTP 403.

La función valida el JWT de la sesión y consulta el perfil activo directamente en Supabase antes de usar el cliente administrativo. El perfil nace con rol `operator` por el trigger `handle_new_user` y se refuerza el rol al finalizar la creación. En desarrollo local, sigue la guía actual de Supabase CLI para el entorno de Edge Functions y mantén cualquier archivo de secretos local fuera de Git.

## Recomendaciones
- Entrega contraseña inicial por un canal seguro, no por chat grupal.
- Considera activar un flujo de cambio de contraseña al primer inicio en una versión futura.
- Revisa logs de Edge Functions si un alta falla.
- No des permisos de coordinadora a través del frontend.
