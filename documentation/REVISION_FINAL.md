# Revisión integral de ONDA VIVA — entrega de noviembre 2026

## Cambios aplicados en este paquete
- Estilo consolidado alrededor de carbón, crema, coral y cobre, con botones de consola y detalles retro.
- Logo vectorial angular: micrófono de cápsula vintage, rejilla, soporte y ondas laterales; SVG escalable.
- Favicon SVG instalado en las páginas públicas y de aplicación.
- Módulo de altas de operadores para coordinadora; cuenta nueva siempre nace `operator`.
- Edge Function `create-operator` para usar la API administrativa solo en servidor y verificar perfil/rol del llamante.
- Ajustes responsive para navegación inferior, formularios, encabezados, calendario, tablas con scroll, modal, métricas y filtros.
- Focus visible para teclado y mejoras de legibilidad de texto secundario.

## Revisión funcional según documentos del proyecto
Se contrastó el código y los documentos `QA_CASOS_PRUEBA.md`, `matriz_permisos.md` y `DEPLOYMENT_GITHUB_PAGES.md`.

### Funciones documentadas en el código
- Panel general con indicadores, actividad reciente y relevos próximos.
- Bitácora: creación, consulta, filtrado, sugerencias, confirmación; edición/eliminación por coordinación.
- Presentadores: consulta, creación/edición, activar/desactivar y estadísticas por presentador.
- Programas: gestión de programas, franjas y asignaciones.
- Horarios/disponibilidad: jornadas recurrentes, excepciones y agenda calendario.
- Reportes: resumen, gráficas, exportación CSV, equilibrio semanal de carga y listado de programas activos sin titular vigente.
- Informe mensual de relevos imprimible/guardable como PDF desde el corte mensual.
- Copias: JSON y restauración/upsert.
- Auditoría: consulta para coordinadora.
- Roles de coordinadora y operador.

### Revisión de requisitos del Web Challenge
- **Nivel 1:** formulario con validaciones, límite semanal aplicado también en base de datos, bitácora por fecha descendente, confirmaciones para sugerencias/eliminaciones, persistencia en Supabase, métricas individuales, acción para vaciar la bitácora y diseño responsive.
- **Nivel 2:** búsqueda y filtros, resumen mensual, alertas de pendientes para hoy/mañana, administración de presentadores y programas, y exportación CSV.
- **Nivel 3:** detección de cruces y jornadas, copias JSON con restauración, comparación semanal de carga, informe mensual imprimible/guardable como PDF y gráficas.
- Las listas de presentadores de los formularios se ordenan alfabéticamente en español. Las sugerencias cuentan asignaciones pendientes y cubiertas, evitan duplicar la carga del relevo editado y desempatan por nombre.

## Pendiente de validar en instancia Supabase real
No se ejecutaron pruebas de integración contra Supabase, ni se simularon cuentas reales en el navegador. La revisión de código no equivale a QA funcional. Antes de entregar/publicar:
1. Desplegar Edge Function `create-operator` y configurar el secreto administrativo en Supabase.
2. Probar alta con coordinadora, login con operador, rechazo de operador (403), duplicado de correo y contraseña incorrecta.
3. Seguir todos los casos `QA_CASOS_PRUEBA.md`, incluyendo RLS, límite de tres relevos/semana, solapamientos y backup/restore.
4. Comprobar vistas en Chrome/Edge móvil o emulación a 360, 390, 768 y 1280 px; probar orientación y scroll de tablas.
5. Revisar contraste en cada estado, especialmente texto secundario, estados/pills, formularios y tema claro/oscuro.
6. Confirmar que Supabase Redirect URLs incluya URL de Pages.

## Observaciones de seguridad
- El archivo `js/config.js` contiene URL y clave pública publishable/anon, permitidas en frontend. No debe contener `service_role`.
- RLS es el control de seguridad real para las tablas; ocultar botones no basta.
- La Edge Function usa `SUPABASE_SERVICE_ROLE_KEY` como secreto del entorno y nunca lo devuelve al cliente.
- Se recomienda mecanismo de cambio de contraseña al primer ingreso, que no se implementa en este paquete.
- Los backups JSON no contienen usuarios/credenciales Auth ni configuración Supabase: conservar backup nativo adicional.

## Estado de pruebas de esta entrega
- Sintaxis JavaScript: comprobación local con Node `--check` (app.js, auth.js, dashboard.js y presenters.js), sin errores.
- Revisión estática de documentación, permisos y rutas: realizada.
- Pruebas remotas Supabase: pendientes.
- Prueba visual automatizada de navegador: pendiente (no se ejecutó navegador automatizado en este entorno).
