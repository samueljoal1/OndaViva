# Publicación de ONDA VIVA en GitHub Pages

## Arquitectura
GitHub aloja el código estático (HTML, CSS y JavaScript). Supabase continúa siendo el backend: autenticación, PostgreSQL y políticas RLS. GitHub Pages no ejecuta SQL ni sustituye a Supabase.

## Antes de publicar
1. Comprueba `js/config.js`: solo debe contener la URL del proyecto y la clave pública `anon`/publishable.
2. Nunca incluyas `service_role`, contraseñas, tokens privados ni secretos en el repositorio.
3. Verifica que las políticas RLS estén activas y que cada tabla sensible tenga permisos apropiados.
4. Prueba `index.html`, `login.html` y `app.html` en local.

## Crear y subir el repositorio
1. En GitHub, crea un repositorio nuevo llamado `onda-viva`.
2. En VS Code, abre la carpeta raíz del proyecto.
3. Inicializa Git y realiza el primer commit:

```bash
git init
git add .
git commit -m "Primera versión de ONDA VIVA"
git branch -M main
git remote add origin https://github.com/USUARIO/onda-viva.git
git push -u origin main
```

Sustituye `USUARIO` por tu usuario real de GitHub.

## Activar GitHub Pages
1. Abre el repositorio en GitHub.
2. Entra en **Settings → Pages**.
3. En **Build and deployment**, selecciona **Deploy from a branch**.
4. Selecciona `main` y la carpeta `/ (root)`; guarda.
5. Espera la publicación. La dirección será `https://USUARIO.github.io/onda-viva/`.

## Comprobación después de publicar
- Abre la URL pública desde un computador y un celular.
- Verifica que la portada `index.html` se muestre primero.
- Inicia sesión y comprueba lectura/escritura autorizada en Supabase.
- Prueba recarga, navegación, formularios, filtros, exportaciones y copias.
- Comprueba que no existan errores 404 en CSS/JS y que la consola no muestre errores.
- Revisa los permisos de coordinadora y operador con cuentas distintas.

## Limitaciones y seguridad
- GitHub Pages sirve archivos estáticos; no es un servidor backend.
- Supabase debe permanecer activo y accesible desde el navegador.
- La clave publishable/anon es visible por diseño; la seguridad depende de RLS y de las funciones SQL seguras.
- No subir `service_role` al frontend ni al repositorio.
- Si se cambia el nombre del repositorio o se publica bajo una subruta, revisar las rutas relativas de los recursos.
- La publicación es opcional según el documento del reto, pero mejora la experiencia de uso y permite probar desde otros dispositivos.

## Guía paso a paso desde VS Code (Windows)

### A. Preparar Git y GitHub
1. Crea/inicia sesión en https://github.com/.
2. Descarga e instala Git desde https://git-scm.com/downloads si `git --version` no funciona en la terminal.
3. En GitHub, pulsa **New repository**.
4. Nombre: `onda-viva`. Elige **Public** si quieres que cualquiera pueda ver el repositorio; el código cliente será público de todos modos al publicarlo en Pages. No marques la opción de inicializar con README si ya tienes uno local.
5. Copia la URL HTTPS del repositorio.

### B. Abrir la carpeta correcta
1. Descomprime el ZIP.
2. En VS Code elige **File → Open Folder** y abre la carpeta `onda-viva` que contiene `index.html`, `app.html`, `css/`, `js/` y `supabase/`.
3. Abre **Terminal → New Terminal**.
4. Comprueba que estás en la carpeta correcta con `dir` (Windows) o `ls` (macOS/Linux). Debes ver `index.html`.

### C. Subir el proyecto por primera vez
Ejecuta estos comandos, uno por uno, sustituyendo la URL de ejemplo por la URL HTTPS que copiaste:

```bash
git init
git add .
git status
git commit -m "ONDA VIVA: consola retro juvenil"
git branch -M main
git remote add origin https://github.com/TU-USUARIO/onda-viva.git
git push -u origin main
```

Si Git solicita identidad por primera vez:

```bash
git config --global user.name "Tu nombre"
git config --global user.email "tu-correo@example.com"
```

Si `remote origin already exists`, usa `git remote set-url origin https://github.com/TU-USUARIO/onda-viva.git` y repite `git push -u origin main`.

### D. Activar Pages
1. Entra al repositorio en GitHub.
2. Abre **Settings → Pages**.
3. En **Build and deployment**, elige **Deploy from a branch**.
4. Branch: `main`; folder: `/ (root)`; pulsa **Save**.
5. Espera a que aparezca el enlace de Pages. Normalmente será `https://TU-USUARIO.github.io/onda-viva/`.
6. Abre el enlace y comprueba portada, login y acceso autenticado.

### E. Actualizar la web después de modificar archivos
Cada vez que cambies el proyecto en VS Code:

```bash
git add .
git commit -m "Describe el cambio realizado"
git push
```

### F. Configuración Supabase y seguridad
- En Supabase, agrega el dominio `TU-USUARIO.github.io` a los redirect URLs permitidos de Authentication si tu flujo de autenticación lo requiere.
- Verifica que `js/config.js` use solamente la URL del proyecto y la clave publishable/anon.
- La clave pública de Supabase es visible desde el navegador; protege los datos mediante RLS. Nunca publiques `service_role`, contraseñas ni tokens privados.
- GitHub Pages no es backend: PostgreSQL, autenticación y permisos siguen en Supabase.

### G. Solución de errores frecuentes
- **404:** verifica que `index.html` esté en la raíz publicada y que Pages use `main / (root)`.
- **CSS o JS no carga:** usa rutas relativas (`css/styles.css`, `js/app.js`) y revisa mayúsculas/minúsculas.
- **Login no redirige:** revisa las URL de redirección permitidas en Supabase y la URL pública real.
- **No hay datos:** comprueba URL/clave pública, conexión y políticas RLS; no cambies a `service_role`.
- **Push rechazado:** si creaste el repositorio remoto con archivos iniciales, primero integra esos cambios con `git pull --rebase origin main` y luego vuelve a hacer push.


## Función adicional: creación segura de operadores

Para habilitar el módulo de alta de operadores, desplegar la Edge Function descrita en `ADMIN_OPERADORES.md`. GitHub Pages sirve el frontend estático; la creación segura de cuentas requiere Supabase.
