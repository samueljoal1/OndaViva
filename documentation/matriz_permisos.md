# Matriz inicial de permisos

| Acción | Coordinadora | Usuario operativo |
|---|---:|---:|
| Consultar información compartida | Sí | Sí |
| Crear registros de relevo | Sí | Sí |
| Modificar relevos | Sí | No |
| Eliminar relevos | Sí | No |
| Administrar presentadores | Sí | No |
| Administrar programas | Sí | No |
| Editar horarios y disponibilidad | Sí | No |
| Consultar auditoría | Sí | No |
| Administrar perfiles/roles | Sí | No |

## Notas
- Los roles se almacenan en `profiles` y se verifican en PostgreSQL.
- El alta de una cuenta genera un perfil `operator` por defecto.
- La promoción a `coordinator` debe realizarla una persona autorizada desde un entorno administrativo seguro; nunca desde el navegador público.
- Esta matriz es la política mínima inicial de implementación. Se puede ampliar mediante autorización expresa.
