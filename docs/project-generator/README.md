# Manual del Project Generator 2.0.0-rc.7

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

- Solo se permite una sesión del generador por cuenta local, ya sea desde Git Bash o `INICIAR.bat`, también entre clones con esta versión. Cerrar normalmente libera el bloqueo. Si quedó tras un cierre forzado, confirma que **no hay ningún proceso del generador en curso** antes de quitar el directorio vacío que indica el mensaje. Los sitios Docker activos se conservan.
- Si aceptas iniciar las herramientas gráficas, cada interfaz informa su estado y solo se anuncia lista tras responder por HTTP. Si se omitió o falló, puedes volver a intentar desde **Administrar entorno existente → tools-up** sin reinstalar el sitio.

- `INICIAR.bat` diagnostica al arrancar y ofrece reintentar o salir si Docker no responde. Al completar el formulario se valida el perfil antes del menú de proyectos. **WordPress es 3; WooCommerce con datos demo es 4.** El diagnóstico y la validación manual siguen disponibles por CLI.
- Registros locales en `logs/`, junto a `INICIAR.bat`. Cada intento identificado tiene su propio archivo, por ejemplo `laravel-cliente1-20261215-201457-Ab12Cd34.log`. Antes de elegir tecnología se usa el registro de sesión. El fallo indica la ruta absoluta; los registros antiguos se conservan donde estaban. Revisa el archivo antes de compartirlo.
- Los proyectos están en `03 Proyectos/generated/custom`. Las claves de muestra quedan en `ACCESOS-DEMO.local.txt` (WP/WC), y `bagisto-admin.credentials` para Bagisto. No los publiques.
- `./jp doctor` diagnostica; `./jp status` consulta; `./jp down` detiene un entorno sin borrar sus datos; `./jp verify wordpress` y `./jp verify woocommerce` validan HTTP en un entorno activo del tipo elegido. Ningún comando de limpieza global está disponible.
- La primera descarga tarda más. La imagen local de receta equivalente se comparte; WP-CLI y Composer reutilizan archivos en el volumen de descargas `jpef-package-cache-v2`. No contiene las bases ni los volúmenes de trabajo. Los proyectos siguen aislados. La consola distingue reutilización del ZIP de WordPress y descarga por Internet; el log conserva el texto original de WP-CLI.
- Bagisto y Laravel extraen los paquetes en el sistema de archivos Linux del contenedor, no en el montaje de Windows. Laravel limita Composer a cuatro procesos y 900 segundos por proceso. Solo después de validar los archivos necesarios se copian al proyecto. Se conserva la caché de Composer; un reintento que detecta una app completa no vuelve a ejecutar Composer. Una carpeta incompleta no se sobrescribe.
- Los datos son totalmente ficticios. No configures pasarelas activas ni correo externo en una demo.

Consulta la [matriz y guía de pruebas](RELEASE-NOTES-2.0.0-rc.1.md). Las verificaciones de HTTP en Bagisto no certifican la interfaz ni su catálogo; siguen pendientes frontend, login real y demo comercial.

## Validación de esta candidata

- RC7, Bagisto (opción 5): una comprobación temprana del puerto, tiempos de copia/preparación y código real de curl distinguen el fallo de conectividad. La portada y el acceso de administración deben responder HTTP 200.
- RC7, Laravel (opción 10): en un proyecto nuevo con BD vacía se respeta el motor seleccionado, se espera la conexión y se ejecutan las migraciones antes de publicar el sitio. Sin servicio externo se usa SQLite. Composer puede preparar inicialmente SQLite, pero la migración efectiva final es la del motor elegido, y la copia temporal de SQLite se descarta al usar una BD externa. No se actualiza la conexión de entornos existentes ni se importa una BD anterior.
- Comprobado en Linux: MariaDB real con Laravel y sus tablas iniciales (migrations, users, cache, jobs, sessions), HTTP 200; arnés con paquete Composer previamente preparado. MySQL y PostgreSQL: estructura/configuración simulada, no instalaciones reales. Bagisto: portada y administración HTTP 200 en Linux con demora simulada. Windows RC7 pendiente.
- RC6, prueba de Jhon en Windows: Laravel HTTP 200 después de dos timeouts, phpMyAdmin listo, copia superior a 610 s. El cuello de botella de copiar a una carpeta Windows sigue pendiente de medir y optimizar ([recomendaciones Docker WSL](https://docs.docker.com/desktop/features/wsl/best-practices/)); no se cambia el diseño de almacenamiento ni se promete un tiempo menor.


- RC6: Laravel prepara y publica sus archivos antes de iniciar el servidor, informa la copia y confirma el HTTP 200 en la misma ejecución. Prueba real de Composer, SQLite y HTTP en un arnés Linux, con 7 segundos de demora en la primera respuesta. Pendiente el recorrido con Docker Desktop en Windows. No cambia el menú ni los instaladores de WordPress, WooCommerce y Bagisto.

- RC5: instalación nueva de Laravel con Composer real en Linux, migración de SQLite y portada HTTP 200. El arnés local no ejecuta Docker ni cambia el propietario de los archivos. Regresiones de caché, bloqueo de sesión y herramientas gráficas verificadas mediante pruebas automatizadas.
- RC4 en Windows: logs de WordPress y WooCommerce confirman respuesta HTTP y reutilización del ZIP de WordPress. No sustituyen la prueba de RC5 en Windows.

Pruebas de aplicación de la RC4 en Linux:

- En Linux, con PHP 8.4 y MariaDB locales, WordPress 7.2 y WooCommerce 11.3.2 levantaron con Storefront, HPOS y Redis. Se inició sesión con la cuenta demo: tiene seis pedidos propios, una descarga disponible y un reembolso separado. El invitado no usa esa cuenta.
- En Linux, Bagisto v2.3.19 inicializó base y administrador y respondió en portada y pantalla de acceso. Laravel 13 levantó en HTTP con su base SQLite migrada. La prueba de Bagisto usó PHP y MariaDB locales, no Docker Desktop.
- El menú y la preparación de recursos se ejercitaron con un Docker simulado. Se verificó el archivo de entrega SHA-256. **La ejecución completa de esta candidata en Windows con Docker Desktop no está certificada.**

Los accesos están en `ACCESOS-DEMO.local.txt`; en WooCommerce, entra con `jpef_prueba_customer` a **Mi cuenta**. La tienda que ya tenías instalada no se migra automáticamente. Para ver los nuevos datos demo, usa un nombre nuevo.

## Limpiar un entorno de prueba

En **Administrar entorno existente**, `listar-pruebas` solo muestra candidatos. `borrar-prueba` muestra qué se va a eliminar y exige escribir `BORRAR PRUEBA NOMBRE`. Si Docker no puede vincular el proyecto al clon actual, no borra. Conserva las imágenes, la caché compartida, los logs y el sitio protegido `jhonpizarro`. Nunca borra nada al clonar ni al arrancar.
