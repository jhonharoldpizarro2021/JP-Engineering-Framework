# Manual del Project Generator 2.0.0-rc.2

Este manual sustituye las instrucciones del motor Default para este candidato. Los documentos históricos no son instrucciones vigentes. Las opciones 10 a 14 siguen disponibles sin certificación de esta entrega.

## Actualizar y probar en Windows

Si ya clonaste esta candidata, basta con ejecutar `git pull --ff-only` en ese clon. La rama conserva su nombre histórico `release/v2.0.0-rc.1`; `VERSION` indica la candidata real. Para la primera prueba de la rc.2, crea entornos nuevos: los proyectos generados por la rc.1 guardan su copia anterior del script.

En el clon oficial:

```powershell
git fetch origin
git switch --track origin/release/v2.0.0-rc.1
git pull --ff-only
.INICIAR.bat
```

La segunda línea solo es necesaria la primera vez; si ya creaste esa rama local, usa `git switch release/v2.0.0-rc.1`. Si tienes archivos locales en edición, no fuerces el cambio. No uses para pruebas la carpeta de tu sitio permanente.

Abre Docker Desktop, selecciona **Crear nuevo entorno**, pon un nombre que no exista y conserva los valores sugeridos o modifícalos. Se verifica la disponibilidad del puerto antes de la creación; si ya se ocupó, escoge otro. Después elige WordPress, WooCommerce demo o JP Service Store / Bagisto. Las demos presuponen BD nueva, no una importación SQL. Bagisto selecciona PHP 8.3 cuando se elige «latest»; también permite 8.4 en esta candidata con comprobación de plataforma. No sustituye automáticamente una instalación antigua.

## Accesos, operación y soporte

- `INICIAR.bat` abre el menú. Si Docker no responde, puedes abrirlo y reintentar; después de un fallo vuelve al menú. Si no hay terminal interactiva, aborta sin bucle.
- Registros en `runtime/project-generator/logs`. El programa imprime la ruta y duración. Conserva el primer error; no compartas el log sin revisarlo.
- Los proyectos están en `03 Proyectos/generated/custom`. Las claves de muestra quedan en `ACCESOS-DEMO.local.txt` (WP/WC), y `bagisto-admin.credentials` para Bagisto. No los publiques.
- `./jp doctor` diagnostica; `./jp status` consulta; `./jp down` detiene un entorno sin borrar sus datos; `./jp verify wordpress` y `./jp verify woocommerce` validan HTTP en un entorno activo del tipo elegido. Ningún comando de limpieza global está disponible.
- La primera descarga tarda más. La imagen local de receta equivalente se comparte; WP-CLI y Composer reutilizan archivos en el volumen de descargas `jpef-package-cache-v2`. No contiene las bases ni los volúmenes de trabajo. Los proyectos siguen aislados.
- Los datos son totalmente ficticios. No configures pasarelas activas ni correo externo en una demo.

Consulta la [matriz y guía de pruebas](RELEASE-NOTES-2.0.0-rc.1.md). Las verificaciones de HTTP en Bagisto no certifican la interfaz ni su catálogo; siguen pendientes frontend, login real y demo comercial.
