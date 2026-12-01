# ONDA VIVA

Aplicación web para coordinar presentadores, programas, disponibilidad y relevos de una emisora. La interfaz es estática y multiusuario; Supabase proporciona autenticación, base de datos y autorización.

## Tecnologías y arquitectura

- HTML, CSS y JavaScript nativo; no usa React, TypeScript ni un empaquetador.
- Supabase Auth y PostgreSQL con políticas Row Level Security (RLS).
- Supabase JS v2 desde CDN.
- Una página pública (`index.html`), acceso (`login.html`), consola operativa (`app.html`) y directorio (`presenters.html`).
- La consola y el directorio consultan Supabase directamente desde el navegador. Los permisos se deben aplicar en RLS, no solo en la interfaz.
- La Edge Function `create-operator` crea cuentas mediante la API administrativa del servidor.

## Requisitos

- Navegador moderno con JavaScript habilitado.
- Un proyecto Supabase con el esquema, las políticas y las funciones de ONDA VIVA instalados.
- Un servidor web estático para desarrollo. No abras las páginas mediante `file://`.
- No se requieren Node.js, npm ni dependencias locales para ejecutar la aplicación.

## Ejecución local

En VS Code, abre la carpeta del proyecto y sirve `index.html` con Live Server. Como alternativa, si Python está instalado, ejecuta desde la raíz:

```powershell
python -m http.server 8000
```

Abre `http://localhost:8000/` en el navegador. Para autenticarse se necesita una cuenta creada en Supabase y un perfil activo.

## Configuración de Supabase

La aplicación estática carga `js/config.js` directamente en el navegador. Ese archivo define `window.ONDAVIVA_CONFIG.SUPABASE_URL` y `window.ONDAVIVA_CONFIG.SUPABASE_ANON_KEY`. Configura allí la URL del proyecto y únicamente su clave pública `publishable`/`anon`.

La URL y la clave pública son visibles para cualquier visitante de la web; esto es esperado. Protege los datos con RLS. Nunca pongas una contraseña, token privado ni `service_role` en `js/config.js`, HTML, JavaScript o archivos que se publiquen.

El proyecto no procesa archivos `.env`: no tiene servidor de build ni cargador de variables de entorno. Por ese motivo no se incluye un `.env.example` que sugiera una configuración que la app no podría leer. El `.gitignore` permite conservar un `.env.example` si se incorpora en el futuro un proceso real que lo utilice.

Antes de ejecutar SQL contra una base existente, lee [`supabase/README_MIGRACION.md`](supabase/README_MIGRACION.md). No ejecutes `schema.sql`, `functions.sql`, `policies.sql` o `seed.sql` en producción sin comparar primero el estado real. Las políticas del repositorio describen la intención, pero no prueban por sí solas las políticas instaladas en el proyecto remoto.

## Funcionalidades y roles

- Panel general y bitácora de relevos con filtros, calendario y alertas.
- Directorio de presentadores y administración de programas, franjas, jornadas y disponibilidad.
- Reportes y exportación CSV; copias JSON con restauración mediante `upsert`.
- Auditoría de cambios de relevos y administración de operadores.
- `operator`: consulta de la información permitida y creación de solicitudes de relevo, según RLS.
- `coordinator`: administración de catálogos, disponibilidad, relevos, auditoría y creación de operadores.

Los controles de la interfaz adaptan las opciones visibles por rol; las políticas de Supabase deben seguir siendo la autoridad para cada operación.

## Edge Function `create-operator`

El código está en `supabase/functions/create-operator/index.ts`. La función valida el token con Auth, consulta que el perfil exista, esté activo y tenga rol `coordinator`, y crea el perfil nuevo como `operator`.

Supabase Edge Functions inyecta las claves administradas `SUPABASE_PUBLISHABLE_KEYS` y `SUPABASE_SECRET_KEYS`; la función también conserva compatibilidad con sus aliases legacy. No copies una clave secreta al frontend ni configures manualmente variables reservadas con prefijo `SUPABASE_`. Consulta [`documentation/ADMIN_OPERADORES.md`](documentation/ADMIN_OPERADORES.md) para el despliegue.

## Estructura

```text
assets/                         Identidad gráfica
css/styles.css                  Estilos de la aplicación
css/responsive.css              Ajustes móviles, áreas seguras y controles táctiles
documentation/                  Guías de operación, QA y despliegue
js/app.js                       Módulos de la consola operativa
js/auth.js                      Inicio de sesión
js/config.js                    Configuración pública del cliente Supabase
js/dashboard.js                 Panel de indicadores
js/presenters.js                Directorio y CRUD de presentadores
js/supabase.js                  Inicialización del cliente Supabase
supabase/functions/             Edge Functions
supabase/*.sql                  Esquema, políticas, funciones y datos de prueba
```

## Pruebas y producción

No hay manifiesto npm, suites de pruebas, linter ni comando de build. Para el chequeo sintáctico disponible, usa Node.js desde PowerShell:

```powershell
Get-ChildItem .\js\*.js | ForEach-Object { node --check $_.FullName }
```

Para publicar el frontend, sirve la raíz del proyecto con GitHub Pages u otro hosting estático. Configura los redirect URLs de Auth para el dominio final y valida el inicio/cierre de sesión, el perfil activo y las operaciones con cuentas distintas de coordinación y operador. La validación final de RLS y de la Edge Function debe hacerse en Supabase con cuentas de prueba autorizadas; no se afirma que esas pruebas remotas se hayan ejecutado desde este repositorio.

## Documentación

- [`supabase/README_MIGRACION.md`](supabase/README_MIGRACION.md): revisión segura de una base de datos ya existente.
- [`documentation/ADMIN_OPERADORES.md`](documentation/ADMIN_OPERADORES.md): despliegue y comprobación de la Edge Function.
- [`documentation/DEPLOYMENT_GITHUB_PAGES.md`](documentation/DEPLOYMENT_GITHUB_PAGES.md): publicación estática.
- [`documentation/QA_CASOS_PRUEBA.md`](documentation/QA_CASOS_PRUEBA.md): matriz manual de QA.

## Mejoras de esta entrega

- Perfil con preferencias de tema y tamaño de letra por cuenta en el navegador, y cambio de contraseña.
- Exportación CSV desde la Bitácora de relevos.
- Archivado individual o masivo de presentadores para conservar el historial.
- Creación de programas con varias franjas semanales, incluyendo domingo.
- Descarga imprimible del calendario mensual a PDF mediante el diálogo de impresión del navegador.
- Validaciones adicionales en la interfaz y migración SQL para validaciones del lado del servidor.
- Guía paso a paso para crear cuentas coordinadora y operador, desplegar la función de alta de operadores y añadir más operadores.

Consulta `documentation/CONFIGURAR_CUENTAS_DEMO.md` antes de crear usuarios o aplicar migraciones.


### Actualización de diciembre de 2026
- Operadores: Edge Function con cabeceras CORS ampliadas y errores de conexión más claros. Desplegar con `supabase functions deploy create-operator`.
- Presentadores: orden alfabético, eliminación permanente individual y masiva mediante funciones SQL protegidas para coordinación. Ejecutar `supabase/migrations/20261201_presenter_permanent_delete.sql` antes de usar las opciones de eliminar.
- La eliminación permanente borra los relevos históricos relacionados, asignaciones, horarios y disponibilidades; realizar backup antes.
