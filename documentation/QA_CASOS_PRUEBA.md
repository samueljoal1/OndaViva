# ONDA VIVA · Matriz de casos de prueba de demostración

## Carga de datos

1. Ejecutar `supabase/seed.sql` únicamente si el catálogo inicial todavía no existe.
2. Confirmar que existe un perfil activo con rol `coordinator`.
3. Ejecutar `supabase/demo_cases.sql` una vez. El script es reejecutable: identifica los casos por códigos/notas y evita duplicarlos.
4. Iniciar sesión como coordinadora y actualizar cada módulo.

El conjunto demo añade cinco presentadores QA, cinco franjas adicionales, cinco asignaciones, cinco jornadas, cinco disponibilidades, cinco relevos y cinco eventos de auditoría. El seed base ya proporciona 34 presentadores, cinco programas y 25 franjas iniciales.

## Casos mínimos por módulo

### Presentadores

| Caso | Registro | Resultado esperado |
|---|---|---|
| P-01 | OVQA01 · Andrea Solís | Activa y puede cubrir |
| P-02 | OVQA02 · Bruno Cedeño | Activo y puede cubrir |
| P-03 | OVQA03 · Carla Méndez | Activa y puede cubrir |
| P-04 | OVQA04 · Diego Paredes | Activo, no puede cubrir |
| P-05 | OVQA05 · Elena Viteri | Inactiva; se conserva en el directorio |

### Programas y franjas

| Caso | Programa | Resultado esperado |
|---|---|---|
| PR-01 | Despierta Onda | Franja adicional lunes 06:00–07:00 |
| PR-02 | Frecuencia Campus | Franja adicional martes 09:00–10:00 |
| PR-03 | Conexión en Vivo | Franja adicional miércoles 12:00–13:00 |
| PR-04 | Zona Indie | Franja adicional jueves 15:00–16:00 |
| PR-05 | Última Frecuencia | Franja adicional viernes 18:00–19:00 |

### Asignaciones y horarios laborales

| Caso | Presentador | Día / horario |
|---|---|---|
| H-01 | OVQA01 | Lunes 06:00–12:00 |
| H-02 | OVQA02 | Martes 08:00–14:00 |
| H-03 | OVQA03 | Miércoles 10:00–16:00 |
| H-04 | OVQA04 | Jueves 12:00–18:00 |
| H-05 | OVQA05 | Viernes 14:00–20:00 (registro de persona inactiva) |

Las asignaciones de titulares se crean para cinco programas y quedan vigentes desde 30 días antes de la ejecución.

### Disponibilidad

| Caso | Presentador | Resultado esperado |
|---|---|---|
| D-01 | OVQA01 | Disponible lunes 06:00–12:00 |
| D-02 | OVQA02 | Disponible martes 08:00–14:00 |
| D-03 | OVQA03 | No disponible miércoles 10:00–16:00 |
| D-04 | OVQA04 | Disponible, pero no habilitado para cubrir |
| D-05 | OVQA05 | Excepción por fecha, dentro de dos días |

### Relevos e historial operativo

| Caso | Fecha relativa | Estado | Escenario |
|---|---:|---|---|
| R-01 | Hace 12 días | Cubierto | Enfermedad; OVQA01 cubre |
| R-02 | Hace 8 días | Cubierto | Cita médica; OVQA02 cubre |
| R-03 | Hace 3 días | Sin cubrir | Permiso; sin sustituto |
| R-04 | Mañana | Pendiente | Emergencia; requiere asignación |
| R-05 | En 3 días | Pendiente | Motivo personalizado |

Los cinco eventos se guardan en `relief_records`; los cinco eventos de trazabilidad se registran en `audit_logs`. La interfaz de auditoría muestra los más recientes primero.

### Copias de seguridad: cinco pruebas

| Caso | Acción | Resultado esperado |
|---|---|---|
| B-01 | Descargar copia JSON | Archivo válido con nombre `onda-viva-backup-AAAA-MM-DD.json` |
| B-02 | Abrir el JSON | Contiene las siete tablas de la aplicación y metadatos de versión/fecha |
| B-03 | Restaurar el mismo JSON | Upsert por ID; no duplica registros |
| B-04 | Restaurar un JSON con `app` incorrecto | La aplicación rechaza el archivo y muestra error |
| B-05 | Restaurar una copia después de descargar una nueva | Los registros restaurados se fusionan; los existentes no se borran automáticamente |

**Importante:** la copia JSON descargada desde el panel es una exportación lógica de las siete tablas indicadas. No incluye usuarios/contraseñas de Supabase Auth, configuración del proyecto ni archivos almacenados fuera de esas tablas. Para recuperación integral también debe mantenerse el respaldo nativo de Supabase.

## Validaciones manuales adicionales

- Intentar asignar un cuarto relevo cubierto al mismo presentador en la misma semana: debe rechazarse en servidor/base de datos.
- Intentar asignar un presentador inactivo o con `can_cover_reliefs=false`: no debe aparecer como candidato elegible.
- Probar dos relevos simultáneos para una misma persona: debe detectarse el conflicto.
- Probar coordinadora y operador en sesiones distintas: el operador no debe poder crear/editar catálogos ni consultar auditoría si RLS lo prohíbe.
- Cambiar entre modo oscuro y claro; la preferencia debe persistir al navegar y recargar.
- Revisar Presentadores en escritorio y móvil: la tabla debe quedar dentro de un contenedor de ancho limitado, con desplazamiento horizontal cuando sea necesario.

> Estos casos son datos de demostración, no resultados de pruebas automatizadas contra el proyecto Supabase real. La validación final requiere ejecutar el SQL y probar con las cuentas reales.
