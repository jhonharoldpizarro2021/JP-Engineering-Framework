# Changelog

## Project Generator 2.0.0-rc.7

- Bagisto: comprobación del puerto antes de Composer, progreso de copia y diagnóstico con código de curl; portada y entrada de administración deben responder HTTP 200. La primera respuesta en frío puede tardar hasta 90 s.
- Laravel nuevo: respeta MariaDB, MySQL o PostgreSQL del perfil; inicia la BD antes de preparar la aplicación, migra y conserva la configuración en .env. Sin servicio externo usa SQLite. No convierte bases de proyectos existentes ni importa SQL en esta fase. La primera validación de portada admite hasta 90 s.
- Evidencia RC6 Windows: Laravel revs respondió HTTP 200 al tercer intento; copia >610 s. RC7: migraciones y portada comprobadas con Laravel y MariaDB reales bajo arnés Linux; pruebas de perfil MySQL/PostgreSQL y Docker simuladas. Bagisto real en Linux respondió portada/admin con demora inicial simulada de 32 s. Windows RC7 pendiente.
- No se cambia WordPress, WooCommerce ni la numeración actual del menú. El rendimiento de copia hacia Windows sigue pendiente de medir; no se modifica el sistema de almacenamiento.

## Project Generator 2.0.0-rc.6

- Laravel se prepara antes de abrir el puerto web, informa el tiempo transcurrido durante la copia y solo anuncia éxito tras recibir HTTP 200. Se reintenta una primera respuesta lenta sin ocultar errores HTTP persistentes. No cambia WordPress, WooCommerce ni Bagisto.
- Evidencia: instalación nueva de Composer y migración SQLite en Linux, con respuesta inicial demorada 7 segundos y HTTP 200 en esa misma ejecución. Pasaron las pruebas automatizadas; el recorrido con Docker Desktop en Windows sigue pendiente.

## Project Generator 2.0.0-rc.5

- Laravel: Composer mantiene la extracción en Linux, con límite de cuatro procesos y 900 segundos por proceso. Un fallo no publica archivos; la migración SQLite y la prueba HTTP siguen siendo obligatorias.
- WordPress y WooCommerce: el núcleo informa si reutilizó el ZIP local o lo descargó. Se conserva la salida original de WP-CLI en el log.
- El generador rechaza una segunda sesión para la misma cuenta del equipo, incluso desde otro clon con esta versión. No detiene aplicaciones abiertas.
- phpMyAdmin, pgAdmin y Redis Insight informan su estado por separado. Un fallo de una herramienta opcional no invalida ni reinicia el sitio.

Verificado: Laravel real con Composer, SQLite y HTTP 200 en Linux local (sin Docker; el arnés usa su propio usuario); regresiones automatizadas del menú y la opción 4. Los logs Windows de la rc.4 confirman WordPress y WooCommerce. Falta verificar la rc.5 completa en Docker Desktop para Windows.

## Project Generator 2.0.0-rc.4

- WooCommerce 4: alta por lote desde una tabla de cuentas predefinida y pedidos de catálogo asociados al cliente que inicia sesión. Se añaden una descarga disponible y un reembolso separado; se conserva un pedido invitado, el catálogo y la importación masiva.
- Se corrigieron tres fallos encontrados en pruebas reales con WooCommerce: el criterio de tienda nueva después de activar el plugin, la interferencia del asistente de Woo al activar Redis y la lectura desactualizada del pedido después de reembolsar. No se alteran tiendas existentes.
- Bagisto conserva la versión 2.3.19, prepara vistas en un volumen Linux por proyecto, reintenta la disponibilidad HTTP y registra automáticamente el diagnóstico de las dos rutas. Laravel conserva su SQLite inicial, valida la migración y comprueba HTTP tras iniciar.
- La administración permite inventariar y borrar únicamente un entorno de prueba comprobado y confirmado. No hay limpieza automática ni global.
- Pruebas de aplicación reales en Linux y pruebas del menú con Docker simulado. Docker Desktop Windows en esta candidata sigue sin verificar.

## Project Generator 2.0.0-rc.3

- Diagnóstico automático al abrir y perfil validado antes de elegir proyecto. Se retiran del submenú solo las entradas manuales 1/2; WooCommerce conserva el número 4.
- Un log por intento en `logs/` con tecnología, cliente y fecha; el error muestra la ruta. Los logs de sesión y los antiguos se conservan.
- Bagisto v2.3.19 y Laravel preparan Composer en Linux y comprueban los archivos antes de publicar al montaje local. No se sobrescriben proyectos incompletos; se conserva la caché de descargas.
- WordPress y WooCommerce ya pasaron instalación real en Windows en la rc.2. En la rc.3 pasó la regresión simulada de la opción 4 y el arnés de extracción de Composer; queda pendiente probar Docker Desktop real en esta candidata.

## Project Generator 2.0.0-rc.2

- Único ajuste funcional: preservar LF en el script de extensiones PHP al preparar el contexto Docker, incluso si el checkout de Windows entregó CRLF. No cambia el contenido funcional del script ni los instaladores de WP/WooCommerce.
- Evidencia: WP y WooCommerce en Windows fallaron antes de instalar, con `set: Illegal option -`. La conversión a CRLF reprodujo ese error con `/bin/sh`; el archivo generado normalizado ejecutó sin error con PHP simulado. Sigue pendiente la construcción real de las imágenes en Windows.
- Diagnóstico automático y ubicación de logs quedan para commits separados.

## Project Generator 2.0.0-rc.1

- Eliminación del motor Default y de sus comandos de instalación/verificación histórica, reset y limpieza global. Custom es la única ruta de generación; los entornos existentes no se migran ni borran.
- Reintento si Docker está apagado, vuelta al menú y registro local persistente.
- Reutilización de imágenes por identidad de bases y receta, con comprobación de referencias al vencer una hora; caché de descargas WP-CLI y Composer externa al proyecto.
- Validación HTTP de CSS/JS referenciados (estado y MIME); no exige JavaScript local si el tema no lo usa.
- Demos WordPress/WooCommerce con fotos locales, accesos por rol y nuevos escenarios de comercio. Proveedor de marketplace queda pendiente.
- Bagisto v2.3.19, PHP 8.3/8.4, calendar, Composer acotado, inicialización sin wipe sobre base local vacía.
- Opciones 10–14 conservadas y marcadas sin validar. Las pruebas automatizadas no certifican Windows/Docker.

## Project Generator 1.1.19-RC

- Flujo único de creación, valores editables, CLI unificada y prueba de regresión simulada. Ver `10 Documentacion/Project-Generator-v1.1.19-RC.md`.

# Project Generator 1.1.18-RC — refactorización parcial

Motor de generación común, extracción de módulos, comentarios Bash iniciales, estándar arquitectónico. Ver ADR-001 y registro de pruebas.

## [1.0.25] - 2026-12-03

### Added
- Comando `./jp doctor` / `./jp diagnose` para diagnosticar Docker CLI, contexto `desktop-linux`, Engine, Compose y shell Windows/WSL.
- Menú interactivo CLI con accesos a WordPress, WooCommerce demo, Bagisto, generación conjunta, estado y apagado seguro.
- Opción de diagnóstico desde `INICIAR.bat`.

### Preserved
- Se conserva como base la v1.0.24 derivada de v1.0.23; no se sustituye el ejecutable por el script de recuperación v1.0.20.
- Se mantienen el resolvedor estricto de Git Bash, el contexto Docker Desktop `desktop-linux`, la conversión de rutas MSYS y los destinos WordPress/WooCommerce/Bagisto.
- `down` conserva los datos; el diagnóstico no elimina contenedores, volúmenes ni distribuciones WSL.

### Validation
- Validación estática Bash/PHP/YAML/JSON, menú de salida, diagnóstico bloqueado esperado sin Docker, integridad ZIP y manifiesto SHA-256.
- Windows PowerShell/CMD y Docker Engine requieren prueba runtime en el equipo del usuario.

## [Project Generator 1.0.24] - 2026-12-03

### Added
- WooCommerce demo dataset with 1,000 products, 300 fictional customers and 1,000 fictional orders.
- Idempotent/resumable seed behavior for products, customers and orders.
- Guaranteed WooCommerce pages: Shop, Cart, Checkout and My Account.
- Three offline test payment methods: cash on delivery, bank transfer and cheque.
- Dedicated `./jp verify woocommerce` validation for HPOS tables, pages, payments and demo record counts.

### Fixed
- Host-path conversion now uses `cygpath` only when available and preserves native POSIX paths on Linux/macOS.
- HPOS activation now uses the official `wp wc hpos enable --for-new-shop` command instead of directly forcing the feature option.
- HPOS verification checks all four custom order tables, not only `wc_orders`.

### Validation
- Bash syntax, PHP syntax and Compose YAML parsing: PASS.
- Docker runtime, real WooCommerce install, order creation and Windows GUI launch: NOT RUN in this build environment; must be validated on Docker Desktop.

# Changelog

## [1.0.23] - 2026-12-01

### Fixed
- Git Bash se resuelve desde las rutas de Git for Windows; se rechaza el launcher WSL de System32.
- Se fija `desktop-linux` cuando el contexto de Docker Desktop está disponible.
- Se desactiva la conversión MSYS de rutas POSIX en `docker cp`, `docker exec` y WP-CLI.

### Added
- Lanzador `INICIAR.bat` con menú de WordPress, WooCommerce demo, Bagisto y WordPress + Bagisto.
- Generación de WooCommerce sobre la instancia WordPress existente, sin duplicar infraestructura.
- Seeder idempotente con 8 productos, 4 categorías, 3 clientes, 3 pedidos, cupón `JPEFDEMO10`, pago contra entrega y zona de envío Colombia.
- Activación y comprobación de HPOS (`wc_orders`) mediante opciones y funciones de WooCommerce.
- WooCommerce se instala fijando la versión 11.3.1 para evitar cambios silenciosos del proveedor.

### Preserved
- Se conserva el repositorio completo y la arquitectura del paquete v1.0.20 como base.
- Se mantienen los destinos `wordpress`, `service-store`, `all` y se agrega el alias `bagisto`.

### Validation
- ZIP, extracción limpia, sintaxis Bash y sintaxis PHP verificadas localmente.
- No se declara validación runtime de Docker, instalación real de WooCommerce/Bagisto ni creación real de pedidos en esta sesión.

---

# Changelog

## [Unreleased]

### Added

- Add automated pilot, idempotency and release verification commands.
- Add persistent idempotency sentinels for WordPress and JP Service Store.
- Add non-secret runtime fingerprints and verification reports.
- Add final visual evidence, approval record, runbook and closure documentation.

### Changed

- Disable Laravel debug output and Boost browser logging by default for the approved pilot.
- Set application log level to `info`.



### Added

- Add a declarative environment contract for canonical, MySQL, WordPress and
  Service Store variables.
- Add `./jp validate environment` for explicit preflight validation.

### Fixed

- Reject missing, empty, duplicate, unknown or incorrectly propagated
  environment variables before Docker starts.
- Generate runtime environment projections directly from the contract.
- Validate URL, port, email, boolean, Laravel key and database-prefix
  semantics.



### Fixed

- Propagate `ASSET_URL` from the canonical generator environment into the
  Service Store runtime environment consumed by Docker Compose.



### Fixed

- Preserve the public `:8082` port in Bagisto Shop asset URLs.
- Configure Laravel's application-level `asset_url` from canonical `ASSET_URL`.
- Send the public Host header from the internal container healthcheck.
- Prevent response-cache entries generated with the internal portless origin.
- Validate the Shop asset origin directly in the rendered homepage.
- Clear application cache after frontend bundle compilation.



### Fixed

- Apply a JavaScript-only manifest policy to the Laravel root Vite bundle.
- Continue requiring JavaScript and CSS for Bagisto Shop and Admin bundles.
- Reuse the same policies during build validation and HTTP healthchecks.
- Preserve file existence, non-empty asset and HTTP response validation.



### Fixed

- Build the Laravel root, Bagisto Shop and Bagisto Admin Vite projects independently.
- Validate the root, Shop and Admin manifests and every declared CSS/JavaScript asset.
- Add package-specific `node_modules` volumes for deterministic Shop and Admin builds.
- Clear Laravel caches after frontend compilation.
- Verify the public storage link and seeded pilot media.
- Replace the basic HTTP healthcheck with a storefront asset healthcheck.



### Fixed

- Normalize Laravel runtime volume ownership after Composer, npm and Artisan complete.
- Set `storage` and `bootstrap/cache` directories to group-inheriting mode `2775` and runtime files to `0664`.
- Verify real write access as Apache's `www-data` user before declaring JP Service Store ready.
- Create the complete Laravel runtime directory structure on every bootstrap.
- Install `util-linux` explicitly for deterministic non-root permission verification.



### Fixed

- Copy the complete Service Store bootstrap directory into the application image.
- Include `register-local-package.php`, `create-admin.php`, the overlay and future bootstrap assets under one Dockerfile contract.
- Prevent runtime failures caused by bootstrap files existing in the build context but not in the built image.



### Fixed

- Register the local `JPEF/ServiceStore` package without invoking `composer require` or the dependency solver.
- Add the package namespace to root PSR-4 autoloading and register its provider in `bootstrap/providers.php`.
- Regenerate only Composer autoload files and validate the package with `service-store:check`.
- Skip Bagisto post-create scripts until the canonical application environment exists.
- Stop automatic Service Store restart loops after a failed bootstrap.

### Security

- Preserve Composer's insecure-package blocking policy without automatic ignores.
- Mark Bagisto v2.3.19 as local-development-only until its reported dependency advisories are reviewed.



### Fixed

- Remove the unsupported `--format=plaintext` argument from `wp option get siteurl`.
- Use WP-CLI's default scalar output for the final WordPress database verification.
- Configure a writable HOME and cache directory for the non-root WP-CLI container.



### Fixed

- Pass the `wp` executable explicitly to every `wordpress:cli` one-off container.
- Prevent the image entrypoint from treating `config`, `core`, `language` or `option` as standalone executables.
- Centralize WP-CLI execution through the `wp_cli` wrapper.



### Fixed

- Remove `wp db check` as a WordPress readiness gate.
- Avoid relying on the external `mysqlcheck` binary in the WP-CLI container.
- Use `wp core is-installed` for idempotency and `wp core install` for setup.
- Verify the completed WordPress database connection with `wp option get siteurl`.
- Set the WP-CLI working directory explicitly to `/var/www/html`.
- Preserve visible WP-CLI errors instead of hiding them in a retry loop.



### Fixed

- Prevent Git Bash/MSYS2 from rewriting Linux container paths passed to `docker exec`.
- Verify WordPress files from a shell running inside the WordPress container.
- Detect an exited WordPress container before the readiness timeout.
- Confirm both WordPress core files and `wp-config.php` before running WP-CLI.



### Fixed

- Distinguish a missing environment key from a present key with an intentionally empty value.
- Allow the valid Laravel configuration `DB_PREFIX=` when deriving `service-store.env`.
- Preserve strict non-empty validation for credentials, resource names, ports and `APP_KEY`.



### Changed

- Generate the complete database contract before starting Docker.
- Provision both project databases through `/docker-entrypoint-initdb.d/`.
- Start MySQL before every application and enforce a `DATABASE_READY` gate.
- Verify databases using the actual WordPress and Service Store users.
- Derive service-specific environment files from one canonical runtime file.

### Removed

- Post-start administrative DDL through the MySQL root account.
- Root-based project database creation with `docker exec`.
- Any dependency on WordPress or Bagisto for database provisioning.



### Fixed

- Scope Docker containers, networks and volumes to a persistent Framework instance ID.
- Prevent a fresh candidate from reusing an initialized MySQL volume with unrelated credentials.
- Detect legacy Project Generator resources before generation.
- Add explicit cleanup for v1.0.0-v1.0.2 Docker resources.
- Validate required local ports before starting the ecosystem.



### Fixed

- Replace the unauthenticated MySQL ping gate with an authenticated `SELECT 1`.
- Use the official MySQL image's local root account through its Unix socket.
- Avoid assuming that `root@127.0.0.1` is available for administrative DDL.



### Fixed

- Force TCP for shared MySQL administrative provisioning.
- Add an explicit MySQL administrative readiness gate before database creation.
- Avoid dependency on the image's internal Unix socket during project generation.


### Added

- Project Generator MVP.
- Entry points `jp` and `jp.ps1`.
- WordPress project blueprint.
- JP Service Store project blueprint.
- Shared MySQL infrastructure.
- Isolated databases and users per project.
- Project Generator documentation, validation checklist and evidence.


## [1.0.0] - 2026-07-24

### Added

- Arquitectura documental por dominios.
- Estructura base de estándares.
- Plantilla profesional para nuevos estándares.
- Documentación raíz del repositorio.
- Paquete documental del Git Workflow Standard.
- Documento oficial de 21 capítulos identificado como `Git-Workflow-Standard.md`.
- Portada de navegación incorporada en `git-workflow/README.md`.
- Archivos de gobernanza, contribución y seguridad.

## [Project Generator 1.0.19] - 2026-07-28

### Added

- Complete Implementation Command Protocol v1.0.0.
- Framework-level `DECISIONS.md`, `METADATA.yaml` and `REVIEW.md`.
- EPIC-POST-MVP-001.
- Implementation Evidence Standard.
- Engineering Metrics & Time Tracking.
- Idea Governance.
- Sprint Closure Validation.
- Release Documentation Synchronization.
- Tool and Plugin Governance.
- Physical implementation report.

### Changed

- Synchronized Product Backlog and Roadmap.
- Updated Project Generator release metadata, inventory, source evidence,
  closure candidate and validation checklist.
- Bumped Project Generator package version from 1.0.18 to 1.0.19.

### Security

- Formalized minimum-access and secret-exclusion rules.
- Preserved protected-branch workflow and role boundaries.

### Pending

- `./jp verify release` in the user's Docker environment.
- Final Sprint closure after `result=PASSED`.

## [Project Generator 1.0.20] - 2026-07-28

### Added

- Mandatory initial and final GitHub validation.
- Repository synchronization state model.
- Conditional automatic branch, commit and Pull Request creation.
- Remote verification requirement for commits and Pull Requests.
- Explicit automatic-merge restrictions.

### Changed

- AI Collaboration Protocol upgraded to v1.1.0.
- Release metadata and repository traceability synchronized.

### Pending

- `./jp verify release` in the user's Docker environment.
- Automatic creation of `release/v1.0.20` after the runtime gate passes.

## Project Generator v1.0.26 (2026-12-09)

- Menú inicial y módulo de entornos personalizados. Véase docs/project-generator/RELEASE-1.0.26.md para alcance y limitaciones.

## 1.0.27 — WordPress/WooCommerce bootstrap correction
See VALIDACION-v1.0.27.md.

## Project Generator 1.0.28 — 2026-12-09
- Bootstrap WordPress/WooCommerce before publishing HTTP on new custom environments.
- Check index.php, WordPress installation and HTTP login response; retain data on failure.
- Run demo seed in a single temporary container; make Redis plugin installation repeatable.
- Align CLI version. Existing default generator unchanged.

## 1.1.0 — candidato parcial
Ver 10 Documentacion/Project Generator/CHANGELOG.md.

## Project Generator 1.1.1
- PHP custom build: detect loaded extensions before compilation.

## Project Generator 1.1.2
- Remove mandatory PHP release API lookup; use stable PHP 8 Docker alias and build --pull. See 10 Documentacion/Project Generator/INCIDENTE-v1.1.2.md.

## Project Generator 1.1.12 (experimental)
- Embedded bulk demo fixture; see 10 Documentacion/Project-Generator-v1.1.12.md.

## Project Generator 1.1.13 (experimental)
- Validate visible product through CRUD, individual product HTTP, checkout with cart cookie, and bulk counts; fix unset variables for WordPress-only validation.
- Select Storefront on initial WooCommerce setup; invalidate product transients after bulk import.
- Activation-time upstream notices remain unresolved; no Docker integration test available.

## Project Generator 1.1.14
- Normalize WordPress volume permissions after all installation steps; directories 755, public files 644, configuration and debug log 640. Verify access as nginx user before HTTP checks. Bulk fixture unchanged. Docker runtime not tested.

## Project Generator 1.1.15 RC
- Explicit public WooCommerce demo visibility, cache flush, catalog evidence and bounded HTTP diagnostics.
- Static and synthetic HTML tests only; Docker integration pending.

## Project Generator 1.1.16 RC
- Shared default/custom WooCommerce flow: commercial homepage, category demo JPEGs, product thumbnails, navigation, guarded starter-content cleanup and homepage HTTP assertion.
- Existing SQL fixture unchanged. Four illustrative category images, not unique product photographs. Docker end-to-end validation pending; classic generator unchanged.

## Project Generator 1.1.17
- Sidecars administrativos opcionales, acceso local y gestión independiente.

## Project Generator v1.1.20-RC
- Puerto disponible calculado antes del prompt; reservas de entornos detenidos y herramientas; revalidacion sin cambio silencioso. Modulo core/ports.sh y pruebas de regresion. Ver 10 Documentacion/Project-Generator-v1.1.20-RC.md.

## Registro histórico del repositorio oficial (1.2.0 y anteriores)

# Changelog

## [1.0.0] - 2026-07-24

### Added

- Arquitectura documental por dominios.
- Estructura base de estándares.
- Plantilla profesional para nuevos estándares.
- Documentación raíz del repositorio.
- Paquete documental del Git Workflow Standard.
- Documento oficial de 21 capítulos identificado como `Git-Workflow-Standard.md`.
- Portada de navegación incorporada en `git-workflow/README.md`.
- Archivos de gobernanza, contribución y seguridad.
