# Evidencia de implementación

## Estado

Candidato de revisión local.

## Validaciones estáticas ejecutadas

- Estructura obligatoria.
- Sintaxis Bash.
- Carga YAML de los archivos Compose.
- Carga JSON de Dev Containers y Composer package.
- Ausencia de proyectos instalados en `03 Proyectos/generated`.
- Ausencia de `.git` en el entregable.
- Ausencia de archivos `.env` reales en el entregable.
- Integridad del ZIP final.
- Manifiesto SHA-256.

## Validación pendiente

No fue posible ejecutar Docker dentro del entorno de generación del artefacto.

La aceptación final requiere ejecutar:

`.\jp.ps1 generate all`

o:

`./jp generate all`

en el equipo local con Docker Desktop.

## Gate de cierre

Evidencia funcional de:

- WordPress;
- Bagisto;
- Bagisto Admin;
- bases de datos separadas;
- instancia MySQL única;
- convivencia simultánea;
- reinicio no destructivo.


## Prueba local 001

Resultado parcial recibido:

- Guardia de Docker Desktop: aprobada.
- Infraestructura compartida: creada.
- MySQL: healthy.
- Aprovisionamiento de `jpef_wordpress`: falló por conexión implícita mediante
  socket Unix.

Corrección aplicada en v1.0.1:

- conexión administrativa MySQL mediante TCP;
- espera adicional antes del DDL;
- diagnóstico explícito con logs en caso de timeout.

Estado posterior a la corrección:

`REVIEW — RETEST REQUIRED`


## Prueba local 002

Versión: `v1.0.1`

Resultado:

- infraestructura compartida: aprobada;
- MySQL healthy: confirmado;
- aprovisionamiento administrativo: falló;
- error: acceso denegado para `root@127.0.0.1`.

Hallazgo:

`mysqladmin ping` no validaba que la cuenta pudiera ejecutar consultas. La cuenta
root no debía utilizarse por TCP bajo esa identidad de host.

Corrección v1.0.2:

- gate mediante `SELECT 1` autenticado;
- administración mediante socket Unix después de disponibilidad real;
- mismo canal autenticado para DDL.

Estado:

`REVIEW — RETEST REQUIRED`


## Revisión preventiva posterior al log completo

El log completo de MySQL confirmó que el volumen `jpef_mysql_data` no era nuevo.
La ausencia de la secuencia de inicialización demuestra que la imagen reutilizó
un directorio de datos existente.

Esto significa que v1.0.2 no garantizaba superar el error: la nueva contraseña de
su archivo `.env` no podía modificar la contraseña persistida en el volumen
anterior.

Corrección v1.0.3:

- recursos Docker aislados por instancia;
- identificador persistente en runtime;
- volúmenes ligados a la instancia;
- detección de infraestructura legacy;
- comando `./jp cleanup legacy`;
- comprobación de puertos;
- gate MySQL mediante `SELECT 1` autenticado.

Estado:

`REVIEW — RETEST REQUIRED`


## Implementación v1.0.4

Se reemplazó el aprovisionamiento administrativo posterior al arranque por el
flujo oficial de `/docker-entrypoint-initdb.d/`.

Cambios:

- configuración canónica antes de Docker;
- SQL inicial generado antes del arranque;
- MySQL como único servicio inicial;
- verificación con usuarios de proyecto;
- gate `DATABASE_READY`;
- aplicaciones iniciadas después del gate;
- ningún Compose de proyecto declara MySQL;
- root no se utiliza después del arranque;
- credenciales de apps separadas de la contraseña root;
- reinicios no destructivos.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 005

Versión: `v1.0.4`

El proceso se detuvo antes de iniciar Docker porque `DB_PREFIX=` fue interpretado
como una variable ausente.

Corrección v1.0.5:

- separación entre clave obligatoria y valor obligatorio;
- `require_env_key` admite valores vacíos explícitos;
- credenciales, nombres, puertos y APP_KEY continúan exigiendo contenido;
- `DB_PREFIX=` se deriva correctamente hacia `service-store.env`.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 006

Versión: `v1.0.5`

Aprobado:

- inicialización aislada de MySQL;
- bases y usuarios;
- gate `DATABASE_READY`;
- servicios auxiliares;
- inicio de WordPress;
- copia de archivos WordPress;
- generación reportada de `wp-config.php`;
- Apache activo.

Fallo:

La verificación externa de `/var/www/html/wp-config.php` devolvió falso al
ejecutarse desde Git Bash sobre Windows.

Corrección v1.0.6:

- desactivación explícita de conversión MSYS para `docker exec`;
- ejecución de la prueba de archivos dentro de `sh`;
- validación de `version.php` y `wp-config.php`;
- detección temprana de contenedor detenido;
- diagnóstico más preciso.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 007

Versión: `v1.0.6`

Aprobado:

- infraestructura database-first;
- initdb;
- bases y usuarios;
- `DATABASE_READY`;
- preparación de WordPress;
- `wp-config.php`;
- Apache;
- validación de archivos desde Git Bash.

Fallo:

El readiness loop utilizaba `wp db check`, que depende del ejecutable externo
`mysqlcheck`. Ese comando no era equivalente a probar la conexión PHP real de
WordPress y ocultaba el diagnóstico durante los reintentos.

Corrección v1.0.7:

- eliminación de `wp db check`;
- configuración WP-CLI validada desde `wp-config.php`;
- instalación mediante `wp core install`;
- idempotencia mediante `wp core is-installed`;
- verificación final mediante `wp option get siteurl`;
- directorio de trabajo WP-CLI explícito;
- errores visibles.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 008

Versión: `v1.0.7`

Aprobado:

- capa MySQL completa;
- `DATABASE_READY`;
- servicios auxiliares;
- preparación de WordPress;
- verificación de `wp-config.php`.

Fallo:

El entrypoint de `wordpress:cli` intentó ejecutar `config` como programa porque
`docker compose run` sustituyó el CMD predeterminado y el generador no incluyó
explícitamente el binario `wp`.

Corrección v1.0.8:

- wrapper central `wp_cli`;
- todas las operaciones incluyen el ejecutable `wp`;
- se cubren configuración, instalación, idempotencia, idioma y verificación
  final;
- se conserva el entrypoint oficial de la imagen.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 009

Versión: `v1.0.8`

Aprobado:

- infraestructura MySQL;
- `DATABASE_READY`;
- WordPress preparado;
- WP-CLI operativo;
- WordPress instalado;
- tablas creadas;
- idioma `es_CO` instalado y activado.

Fallo:

La verificación final utilizó el valor no admitido
`--format=plaintext` en `wp option get siteurl`.

Corrección v1.0.9:

- eliminación del formato inválido;
- verificación mediante salida predeterminada;
- HOME y cache WP-CLI configurados en `/tmp`;
- eliminación preventiva de la advertencia de permisos del cache.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 010

Versión: `v1.0.9`

Aprobado:

- MySQL;
- initdb;
- bases y usuarios;
- `DATABASE_READY`;
- WordPress;
- materialización inicial de Bagisto v2.3.19 desde lock.

Fallo:

`composer require jpef/service-store:@dev --with-all-dependencies` activó una
nueva resolución de dependencias. Composer bloqueó las versiones candidatas por
advisories y revirtió `composer.json` y `composer.lock`.

Corrección v1.0.10:

- eliminación de `composer require`;
- registro local PSR-4;
- registro manual del Service Provider;
- `composer dump-autoload` sin update;
- validación `service-store:check`;
- sin excepciones a la política de seguridad;
- sin restart loop;
- `--no-scripts` durante create-project;
- gate de producción separado por advisories.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 011

Versión: `v1.0.10`

Aprobado:

- materialización de Bagisto;
- instalación desde lock;
- overlay;
- `.env` canónico;
- eliminación de `composer require`;
- ausencia de `composer update`;
- ausencia de restart loop.

Fallo:

El Dockerfile no copiaba
`docker/bootstrap/register-local-package.php` dentro de
`/opt/jpef-bootstrap/`.

Corrección v1.0.11:

- copia completa de `docker/bootstrap/`;
- contrato único para scripts y overlay;
- validación preventiva del contenido de bootstrap.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 012

Versión: `v1.0.11`

Aprobado:

- Laravel 11 y Bagisto responden por HTTP;
- conexión MySQL funcional;
- consultas de canales, locales y monedas correctas;
- ruta `shop.home.index` resuelta.

Fallo:

Apache, ejecutado como `www-data`, no podía escribir en archivos creados como
root bajo `storage` y `bootstrap/cache`.

Corrección v1.0.12:

- normalización final de propietarios y modos;
- directorios setgid `2775`;
- archivos `0664`;
- verificación real de escritura como `www-data`;
- ejecución en cada arranque;
- `util-linux` incluido explícitamente.

Estado:

`REVIEW — RETEST REQUIRED`


## Prueba local 013

Versión: `v1.0.12`

Aprobado:

- runtime completo;
- WordPress;
- Bagisto Shop y Admin;
- login administrativo;
- permisos;
- contenedores healthy.

Fallo:

El storefront Shop se mostró con CSS y media incompletos porque solo se había
compilado el bundle Vite raíz.

Corrección v1.0.13:

- build raíz;
- build Shop;
- build Admin;
- manifests independientes;
- verificación de archivos;
- verificación HTTP desde healthcheck;
- storage y media piloto;
- volúmenes node_modules separados.

Estado:

`REVIEW — PILOT VISUAL RETEST REQUIRED`


## Prueba local 014

Versión: `v1.0.13`

Aprobado:

- Bagisto;
- storage y media piloto;
- npm raíz;
- build Vite raíz;
- manifest y JavaScript raíz.

Fallo:

El validador exigía CSS al bundle raíz aunque ese proyecto no generaba un CSS
independiente.

Corrección v1.0.14:

- política JavaScript para raíz;
- política JavaScript y CSS para Shop;
- política JavaScript y CSS para Admin;
- políticas iguales durante build y healthcheck.

Estado:

`REVIEW — PILOT VISUAL RETEST REQUIRED`


## Prueba local 015

Versión: `v1.0.14`

Aprobado:

- builds Vite raíz, Shop y Admin generados;
- manifests y nombres de assets presentes.

Fallo:

La portada emitió URLs absolutas `http://localhost/...` sin el puerto público
`8082`. El navegador rechazó CSS y JavaScript y Vue produjo errores en cascada.

Corrección v1.0.15:

- `ASSET_URL` canónico;
- `app.asset_url` en la configuración de aplicación;
- healthcheck con encabezado Host público;
- validación del origen en el HTML;
- rechazo de URLs sin puerto;
- limpieza de cache después del build.

Estado:

`REVIEW — PUBLIC ASSET ORIGIN RETEST REQUIRED`


## Prueba local 016

Versión: `v1.0.15`

Fallo:

`ASSET_URL` existía en la configuración canónica, pero no era copiada al
archivo runtime `service-store.env`. El entrypoint detuvo correctamente el
contenedor al detectar la variable ausente.

Corrección v1.0.16:

- se añadió `ASSET_URL` a `service_store_keys`;
- se validó su propagación al runtime del contenedor;
- se preservó la corrección del origen público con puerto `8082`.

Estado:

`REVIEW — PUBLIC ASSET ORIGIN RETEST REQUIRED`


## Mejora preventiva v1.0.17

La corrección de `ASSET_URL` fue generalizada mediante un contrato declarativo
de variables.

El generador ahora falla antes de Docker cuando detecta:

- clave faltante;
- valor requerido vacío;
- clave duplicada;
- variable desconocida;
- proyección incompleta;
- valor alterado durante la proyección;
- puerto, URL, correo, booleano o clave Laravel inválidos.

`DB_PREFIX` queda registrado explícitamente como la única variable permitida
vacía en el contrato actual.

Estado:

`REVIEW — ENVIRONMENT CONTRACT RETEST REQUIRED`


## Aprobación visual final y consolidación v1.0.18

El CEO aprobó el MVP después de verificar Storefront y Admin con imágenes,
estilos, JavaScript y lazy loading funcionales.

La v1.0.18 incorpora evidencia física, defaults sin herramientas de depuración
visibles y verificaciones automatizadas de piloto, idempotencia y release.

Estado: `MVP APPROVED — READY_FOR_FINAL_RUNTIME_VALIDATION`.

## Complete Implementation Protocol — v1.0.19

### Fuente verificada

- GitHub: `jhonharoldpizarro2021/JP-Engineering-Framework`;
- rama: `main`;
- commit: `719a468b3aca1ae8ca0dde4994c411c25f8157df`;
- ZIP de trabajo: `JP-Engineering-Framework-Project-Generator-MVP-v1.0.18-Consolidated-Release-Candidate.zip`;
- SHA-256: `91f2a67dabaa072f8128ac113e675b24bd3802041dd3ec859347169d9c1f818c`.

### Implementado

- estándar de colaboración con IA;
- decisiones y metadata;
- evidencia, métricas, ideas, cierre, release y herramientas;
- EPIC-POST-MVP-001;
- backlog y roadmap;
- release notes;
- informe físico;
- manifests.

### Pruebas

Las validaciones estáticas del candidato v1.0.19 se ejecutaron realmente.

La prueba Docker `./jp verify release` no se ejecutó en este entorno porque
Docker no está disponible. Permanece:

`MANUAL TEST REQUIRED`

## Repository sync automation — v1.0.20

### Verificado

- GitHub HEAD `719a468b3aca1ae8ca0dde4994c411c25f8157df`;
- versión GitHub `1.0.0`;
- ZIP v1.0.19 y SHA-256;
- documentación de automatización;
- validaciones estáticas.

### Pendiente

- `./jp verify release`;
- creación automática de rama y commits;
- apertura de Pull Request;
- verificación remota del nuevo SHA.


## Implementación v1.0.24 — WooCommerce demo y validación

### Cambios realizados sobre la fuente v1.0.23

- `tools/project-generator/bin/jp`: conversión portable de rutas host; HPOS mediante WP-CLI oficial; validación específica WooCommerce.
- `tools/project-generator/woocommerce-demo-seed.php`: catálogo de 1.000 productos, 300 clientes y 1.000 pedidos ficticios; páginas WooCommerce; pagos offline de prueba; ejecución reanudable.
- `tools/project-generator/VERSION`: actualizado a 1.0.24.
- `CHANGELOG.md` y `RELEASE-NOTES-1.0.24.md`: registro de cambios y límites de validación.

### Pruebas ejecutadas

- `bash -n tools/project-generator/bin/jp`: PASS.
- `php -l tools/project-generator/woocommerce-demo-seed.php`: PASS.
- Parseo YAML de Compose shared, WordPress y Service Store: PASS.
- Integridad del ZIP fuente: PASS.

### Pendiente de runtime

Docker CLI no está instalado en el entorno de construcción. El test de runtime debe ejecutarse en Windows con Docker Desktop. Hasta entonces, HPOS, instalación de WooCommerce, creación de registros y checkout conservan estado `RUNTIME TEST REQUIRED`.
