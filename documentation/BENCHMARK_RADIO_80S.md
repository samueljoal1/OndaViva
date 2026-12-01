# Benchmark visual y funcional · ONDA VIVA

## Referentes observados

### Radio.co
Su documentación describe un dashboard que resume programación, actividad y estadísticas; su app móvil prioriza inicio, reproductor, estadísticas, calendario y ajustes. Referencias: https://help.radio.co/en/articles/8123831-studio-mobile-app-overview y https://www.radio.co/platform/manage.

**Aprendizaje aplicado:** resumen operativo visible, alertas prioritarias, navegación clara y adaptación móvil.

### RCS Zetta
Presenta un enfoque modular para automatización radial y acceso desde navegador; describe sincronización de cambios entre puestos de trabajo. Referencia: https://www.rcslatinamerica.com/zetta/.

**Aprendizaje aplicado:** separar módulos administrativos y mantener una fuente de datos centralizada.

### Rivendell
Organiza la operación en herramientas especializadas para biblioteca, captura, emisión, edición de logs, programación y administración. Referencia: https://opsguide.rivendellaudio.org/.

**Aprendizaje aplicado:** cada área operativa debe tener una función reconocible, sin saturar el panel principal.

## Dirección visual original de ONDA VIVA
- Base carbón/azul noche; coral de señal; ámbar de medidores; verde para estado correcto.
- Tipografía condensada de titulares y monoespaciada para lecturas técnicas.
- Medidores VU, waveform, placas metálicas, microdetalles de consola y fotografía de estudio.
- Interacciones discretas: hover, foco visible, feedback de estado y navegación táctil.
- No se imitan pantallas ni marcas de los referentes.

## Regla de diseño
Los efectos retro son una capa visual. Nunca reemplazan etiquetas, contraste, mensajes de error, confirmaciones, accesibilidad ni controles de negocio.

## Benchmark ampliado: cultura visual, hardware y experiencia juvenil

### 1. Hardware de broadcast de los años ochenta
- **Studio Sound, agosto de 1981:** la portada documenta una cabina vista desde la posición del operador, con mezcladora analógica naranja/amarilla, faders paralelos, perillas negras, botones iluminados, monitores CRT y VU meters de aguja. Referencia histórica: https://www.worldradiohistory.com/Archive-All-Audio/Archive-Studio-Sound/80s/Studio-Sound-1981-08.pdf
- **Broadcast Audio Corp. System 12 (catálogo 1981):** canales verticales repetidos, faders largos, medidores rectangulares y laterales de nogal. Referencia: https://www.worldradiohistory.com/Archive-Catalogs/Continental/Continental-Catalog-1981.pdf
- **Broadcast Electronics (catálogo 1982):** cabina con consola, rack de equipos, botones físicos, micrófono de brazo y VU meters. Referencia: https://www.steampoweredradio.com/pdf/broadcast%20electronics/be1982.pdf
- **Radio World / Gregg Laboratories Series 2000:** retrospectiva sobre consolas robustas de finales de los setenta y los ochenta, con faders Penny & Giles, interruptores MicroSwitch y medidores API. Referencia: https://www.radioworld.com/columns-and-views/roots-of-radio/when-hank-and-greg-built-a-broadcast-console

**Traducción visual para ONDA VIVA:** placas oscuras con bordes metálicos, canales repetidos, botones con relieve, luces rojas/ámbar/verdes, jerarquía de lectura técnica, medidores VU decorativos y textura de grano. No se simula que estos elementos controlen hardware real.

### 2. Software de automatización radial contemporáneo
- **RCS Zetta:** arquitectura modular, layouts personalizables, operación desde navegador y sincronización multiusuario. Referencia: https://www.rcslatinamerica.com/zetta/
- **Rivendell:** módulos especializados (biblioteca, captura, logs, emisión, administración) y controles grandes adecuados para operación táctil. Referencias: https://www.rivendellaudio.org/ y https://opsguide.rivendellaudio.org/
- **Radio.co:** patrón de dashboard para administración de emisora, programación y métricas. Referencias: https://www.radio.co/platform/manage y https://help.radio.co/en/articles/8123831-studio-mobile-app-overview

**Traducción funcional:** mantener los módulos diferenciados, mostrar alertas operativas primero, mantener controles táctiles grandes y preservar la consistencia entre dispositivos. Onda Viva no pretende automatizar ni emitir audio: administra presentadores, horarios y relevos.

### 3. Dirección gráfica adolescente / rock / mixtape
Se adopta una mezcla original de gráfica de flyers de conciertos, etiquetas de casete, rotulación de equipos, cuadernos escolares y cultura de fanzine: titulares condensados, etiquetas mono, acentos coral/ámbar, anotaciones, grano y bordes visibles. El calendario se presenta como hoja cuadriculada de cuaderno con marco denim, manteniendo contraste y lectura.

### 4. Liquid glass como material secundario
Se limita a capas flotantes, barras de estado, controles compactos y overlays. El cristal translúcido no se usa como fondo de tablas o formularios porque reduce legibilidad y contraste.

### 5. Sistema de diseño aplicado
- Carbón, hierro y marrón cálido como materiales base.
- Coral/rojo para acción principal; ámbar para atención; verde para estado resuelto; turquesa para programación.
- Botones físicos con relieve, borde, sombra de contacto y estado presionado.
- Paneles con microtextura, doble borde y sombras interiores.
- Fotografía real de estudio en portada; el resto de la interfaz usa texturas CSS ligeras para no sobrecargar la descarga móvil.
- Calendario mensual con franjas y relevos diferenciados por estado.
- Respeto a `prefers-reduced-motion`, foco visible y diseño responsive.

### 6. Fuentes y alcance
Este benchmark combina documentación de producto, manuales y catálogos históricos. Las decisiones visuales son una interpretación propia para ONDA VIVA, no una reproducción de marcas o pantallas propietarias.
