# Manual del Project Generator 2.0.0-rc.3

Este manual sustituye las instrucciones del motor Default para este candidato. Los documentos históricos no son instrucciones vigentes. Las opciones 10 a 14 siguen disponibles sin certificación de esta entrega.

## Actualizar y probar en Windows

Si ya clonaste esta candidata, basta con ejecutar `git pull --ff-only` en ese clon. La rama conserva su nombre histórico `release/v2.0.0-rc.1`; `VERSION` indica la candidata real. Para comprobar Bagisto o Laravel después de una instalación incompleta, usa un nombre de prueba nuevo. Esta candidata no modifica las instalaciones parciales previas ni sustituye el sitio permanente.

En el clon oficial:

```powershell
git fetch origin
git switch --track origin/release/v2.0.0-rc.1
git pull --ff-only
.\INICIAR.bat
```

La segunda línea solo es necesaria la primera vez; si ya creaste esa rama local, usa `git switch release/v2.0.0-rc.1`. Si tienes archivos locales en edición, no fuerces el cambio. No uses para pruebas la carpeta de tu sitio permanente.

Abre Docker Desktop, selecciona **Crear nuevo entorno**, pon un nombre que no exista y conserva los valores sugeridos o modifícalos. Se verifica la disponibilidad del puerto antes de la creación; si ya se ocupó, escoge otro. Después elige WordPress, WooCommerce demo o JP Service Store / Bagisto. Las demos presuponen BD nueva, no una importación SQL. Bagisto selecciona PHP 8.3 cuando se elige «latest»; también permite 8.4 en esta candidata con comprobación de plataforma. No sustituye automáticamente una instalación antigua.

## Accesos, operación y soporte

- `INICIAR.bat` diagnostica al arrancar y ofrece reintentar o salir si Docker no responde. Al completar el formulario se valida el perfil antes del menú de proyectos. **WordPress es 3; WooCommerce con datos demo es 4.** El diagnóstico y la validación manual siguen disponibles por CLI.
- Registros locales en `logs/`, junto a `INICIAR.bat`. Cada intento identificado tiene su propio archivo, por ejemplo `laravel-cliente1-20261215-201457-Ab12Cd34.log`. Antes de elegir tecnología se usa el registro de sesión. El fallo indica la ruta absoluta; los registros antiguos se conservan donde estaban. Revisa el archivo antes de compartirlo.
- Los proyectos están en `03 Proyectos/generated/custom`. Las claves de muestra quedan en `ACCESOS-DEMO.local.txt` (WP/WC), y `bagisto-admin.credentials` para Bagisto. No los publiques.
- `./jp doctor` diagnostica; `./jp status` consulta; `./jp down` detiene un entorno sin borrar sus datos; `./jp verify wordpress` y `./jp verify woocommerce` validan HTTP en un entorno activo del tipo elegido. Ningún comando de limpieza global está disponible.
- La primera descarga tarda más. La imagen local de receta equivalente se comparte; WP-CLI y Composer reutilizan archivos en el volumen de descargas `jpef-package-cache-v2`. No contiene las bases ni los volúmenes de trabajo. Los proyectos siguen aislados.
- Bagisto y Laravel extraen los paquetes en el sistema de archivos Linux del contenedor, no en el montaje de Windows. Solo después de validar los archivos necesarios se copian al proyecto. Se conserva la caché de Composer; un reintento que detecta una app completa no vuelve a ejecutar Composer. Una carpeta incompleta no se sobrescribe.
- Los datos son totalmente ficticios. No configures pasarelas activas ni correo externo en una demo.

Consulta la [matriz y guía de pruebas](RELEASE-NOTES-2.0.0-rc.1.md). Las verificaciones de HTTP en Bagisto no certifican la interfaz ni su catálogo; siguen pendientes frontend, login real y demo comercial.

## Evidencia de esta candidata

- En Windows, la rc.2 instaló WordPress con imágenes y WooCommerce con demo; el segundo reutilizó el núcleo WordPress del primero. También verificó HTTP del catálogo, producto y recursos; no se verificó un pedido real.
- En la rc.3, `tests/woo-option4.sh` ejecuta el menú y los pasos de demo, HPOS, Redis, catálogo, carrito y comprobación del checkout con Docker, WP-CLI y HTTP simulados. No equivale a ejecutar WooCommerce real.
- `tests/composer-staging.sh` simula una descarga, un fallo de Composer y una instalación parcial; verifica la preparación en Linux y que solo se publique una instalación completa. Queda por medir el tiempo y verificar Bagisto, Laravel y WooCommerce en Windows con Docker Desktop.
