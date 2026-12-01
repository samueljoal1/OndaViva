# Adición: logo y gráficas estadísticas

Esta mejora se aplicó sobre la versión `onda-viva-solo-adiciones.zip`, manteniendo los recursos y estilos previos. Solo se modificaron el logo SVG, el módulo de reportes (`js/app.js`) y se añadieron estilos al final de `css/styles.css`.

## Logo
Se reemplazó el icono anterior por una marca vectorial de micrófono retro de líneas geométricas, rejilla, soporte y detalles angulares, en los colores existentes de ONDA VIVA. No utiliza ni copia un vector comercial de Depositphotos.

## Pestañas de reportes
El módulo Estadísticas y reportes conserva las tarjetas de métricas y la exportación CSV, y añade pestañas:
- **Estado:** gráfico circular de estado, porcentaje cubierto y resumen.
- **Tendencia:** barras comparativas de registros y cubiertos de los últimos seis meses, y horas cubiertas.
- **Equipo:** lista de ranking de presentadores con cobertura, horas y titularidades.
- **Motivos:** barras proporcionales por motivo registrado.

Las gráficas se generan con datos de la base de datos en cada render del módulo; no se incluyen datos de ejemplo. En caso de ausencia de registros, las vistas muestran ceros/estado vacío.
