# Checklist de validación local

## Instalación limpia

- [ ] El ZIP se descomprimió correctamente.
- [ ] Docker Desktop estaba activo.
- [ ] Solo se ejecutó el entry point del Framework.
- [ ] No se instaló PHP local.
- [ ] No se instaló Composer local.
- [ ] No se instaló Node.js local.
- [ ] No se instaló MySQL local.

## Infraestructura compartida

- [ ] Existe un solo contenedor MySQL.
- [ ] MySQL se reporta healthy.
- [ ] phpMyAdmin abre en el puerto 8081.
- [ ] Mailpit abre en el puerto 8025.
- [ ] Existe la red `jpef_shared_network`.

## WordPress

- [ ] Se generó `03 Proyectos/generated/jhonpizarro`.
- [ ] WordPress abre en el puerto 8080.
- [ ] La instalación está en español de Colombia.
- [ ] Existe la base `jpef_wordpress`.
- [ ] Existe un usuario independiente de base de datos.
- [ ] Las credenciales están en `.env`.
- [ ] Reiniciar no reinstala WordPress.

## JP Service Store

- [ ] Se generó `03 Proyectos/generated/jp-service-store`.
- [ ] Bagisto v2.3.19 fue materializado.
- [ ] Laravel corresponde a 11.x.
- [ ] PHP corresponde a 8.2.x.
- [ ] La tienda abre en el puerto 8082.
- [ ] Bagisto Admin abre.
- [ ] Existe la base `jpef_service_store`.
- [ ] Existe un usuario independiente de base de datos.
- [ ] `JPEF/ServiceStore` está cargado.
- [ ] Reiniciar no ejecuta una reinstalación destructiva.
- [ ] No se modificó `vendor`.

## Convivencia

- [ ] WordPress y JP Service Store funcionan simultáneamente.
- [ ] No existen colisiones de puertos.
- [ ] No existen colisiones de contenedores.
- [ ] No existen colisiones de volúmenes.
- [ ] Ambos proyectos utilizan una sola instancia MySQL.

## Entrega

- [ ] La fuente final no contiene proyectos instalados.
- [ ] `03 Proyectos/generated` estaba vacío en el ZIP.
- [ ] No existen archivos `.env` reales.
- [ ] No existen secretos de los proyectos de referencia.
- [ ] El manifiesto SHA-256 fue validado.


## MySQL administrative readiness

- [ ] El healthcheck ejecuta una consulta autenticada real.
- [ ] El generador no utiliza `mysqladmin ping` como prueba de autenticación.
- [ ] El aprovisionamiento no depende de `root@127.0.0.1`.
- [ ] `jpef_wordpress` se crea correctamente.
- [ ] El usuario `jpef_wordpress` puede conectarse desde la red compartida.


## Aislamiento por instancia

- [ ] Se generó `JPEF_INSTANCE_ID`.
- [ ] El contenedor MySQL incluye el identificador.
- [ ] El volumen MySQL incluye el identificador.
- [ ] La red compartida incluye el identificador.
- [ ] WordPress y JP Service Store utilizan la misma red de la instancia.
- [ ] No se reutilizó `jpef_mysql_data`.
- [ ] El log de una instalación limpia muestra la inicialización de MySQL.
- [ ] Una segunda ejecución reutiliza únicamente los recursos de la misma instancia.


## Secuenciación v1.0.4

- [ ] La configuración canónica se creó antes de Docker.
- [ ] El SQL initdb se creó antes de Docker.
- [ ] Solo MySQL inició en la primera etapa.
- [ ] El log muestra la ejecución de initdb en un volumen nuevo.
- [ ] WordPress DB fue verificada con `jpef_wordpress`.
- [ ] Service Store DB fue verificada con `jpef_service_store`.
- [ ] Se mostró `DATABASE_READY`.
- [ ] phpMyAdmin y Mailpit iniciaron después del gate.
- [ ] WordPress inició después del gate.
- [ ] JP Service Store inició después del gate.
- [ ] No se ejecutó DDL post-start con root.
- [ ] Ningún Compose de proyecto contiene un servicio MySQL.
- [ ] Una segunda ejecución no modifica bases ni credenciales.


## Variables con valor vacío

- [ ] `DB_PREFIX=` existe en la configuración canónica.
- [ ] `DB_PREFIX=` se copia a `service-store.env`.
- [ ] Un valor vacío válido no se interpreta como clave ausente.
- [ ] Credenciales y nombres críticos continúan rechazando valores vacíos.


## WordPress en Git Bash

- [ ] El log oficial muestra que WordPress fue copiado.
- [ ] El log oficial muestra la generación de `wp-config.php`.
- [ ] El generador muestra `Archivos y configuración de WordPress verificados`.
- [ ] La comprobación no convierte `/var/www/html` en una ruta Windows.
- [ ] WP-CLI logra ejecutar `db check`.
- [ ] WordPress completa `core install`.


## Instalación WP-CLI v1.0.7

- [ ] El generador no ejecuta `wp db check`.
- [ ] WP-CLI carga `DB_HOST` desde `wp-config.php`.
- [ ] WP-CLI carga `DB_NAME` desde `wp-config.php`.
- [ ] `wp core install` crea las tablas y el usuario administrador.
- [ ] `wp core is-installed` confirma la instalación.
- [ ] `wp option get siteurl` confirma acceso funcional a la base.
- [ ] La segunda ejecución informa que WordPress ya estaba instalado.
- [ ] La segunda ejecución no modifica la base.


## Ejecutable WP-CLI v1.0.8

- [ ] Todas las operaciones del servicio `wp-cli` incluyen el ejecutable `wp`.
- [ ] `wp config get DB_HOST` funciona.
- [ ] `wp config get DB_NAME` funciona.
- [ ] `wp core is-installed` funciona.
- [ ] `wp core install` funciona.
- [ ] `wp option get siteurl` funciona.
- [ ] No aparece `exec: config: not found`.
- [ ] No aparece `exec: core: not found`.
- [ ] No aparece `exec: language: not found`.
- [ ] No aparece `exec: option: not found`.


## Verificación final WordPress v1.0.9

- [ ] `wp core install` termina correctamente.
- [ ] `es_CO` queda instalado y activado.
- [ ] `wp option get siteurl` termina sin parámetros de formato inválidos.
- [ ] Aparece `Instalación y acceso WordPress verificados`.
- [ ] No aparece la advertencia de `/.wp-cli/cache`.
- [ ] El generador continúa con JP Service Store.


## Registro local de JP Service Store v1.0.10

- [ ] No se ejecuta `composer require`.
- [ ] No se ejecuta `composer update`.
- [ ] No se desactiva `audit.block-insecure`.
- [ ] No se ignoran advisory IDs.
- [ ] El namespace `JPEF\ServiceStore\` existe en el autoload raíz.
- [ ] `ServiceStoreServiceProvider` aparece en `bootstrap/providers.php`.
- [ ] `composer dump-autoload` termina correctamente.
- [ ] `php artisan service-store:check` termina correctamente.
- [ ] El contenedor no entra en restart loop ante un fallo.
- [ ] Bagisto continúa con frontend, base de datos e instalación.
- [ ] El riesgo de advisories queda documentado y producción bloqueada.


## Bootstrap image contract v1.0.11

- [ ] El Dockerfile copia `docker/bootstrap/` completo.
- [ ] La imagen contiene `/opt/jpef-bootstrap/register-local-package.php`.
- [ ] La imagen contiene `/opt/jpef-bootstrap/create-admin.php`.
- [ ] La imagen contiene `/opt/jpef-bootstrap/overlay/`.
- [ ] El registro local continúa sin `composer require`.
- [ ] `php artisan service-store:check` se ejecuta.
- [ ] El flujo continúa hacia assets, base de datos e instalación de Bagisto.


## Permisos Laravel v1.0.12

- [ ] `storage` pertenece a `www-data:www-data`.
- [ ] `bootstrap/cache` pertenece a `www-data:www-data`.
- [ ] Los directorios runtime usan `2775`.
- [ ] Los archivos runtime usan `0664`.
- [ ] `www-data` puede escribir en `storage/logs`.
- [ ] `www-data` puede escribir en `storage/framework/cache`.
- [ ] `www-data` puede escribir en `bootstrap/cache`.
- [ ] El log muestra `Permisos runtime de Laravel verificados`.
- [ ] `http://localhost:8082` carga sin excepción de permisos.
- [ ] `http://localhost:8082/admin` carga sin excepción de permisos.
- [ ] Un reinicio conserva el acceso de escritura.


## Storefront visual piloto v1.0.13

- [ ] Se genera `public/build/manifest.json`.
- [ ] Se genera `public/themes/shop/default/build/manifest.json`.
- [ ] Se genera `public/themes/admin/default/build/manifest.json`.
- [ ] Los tres manifests contienen CSS y JavaScript.
- [ ] Todos los assets declarados existen.
- [ ] Los assets Shop responden HTTP 200.
- [ ] Los assets Admin responden HTTP 200.
- [ ] `public/storage` es un enlace válido.
- [ ] Existe media piloto en `storage/app/public`.
- [ ] La portada Shop tiene layout, tipografía y navegación correctos.
- [ ] No hay textos superpuestos por estilos ausentes.
- [ ] El Admin continúa funcionando.
- [ ] El contenedor queda healthy con el healthcheck visual.


## Política de manifests v1.0.14

- [ ] El manifest raíz acepta JavaScript sin CSS independiente.
- [ ] El manifest Shop exige JavaScript y CSS.
- [ ] El manifest Admin exige JavaScript y CSS.
- [ ] Los assets existen y no están vacíos.
- [ ] El healthcheck aplica las mismas políticas.
- [ ] El flujo continúa hacia los builds Shop y Admin.
- [ ] Aparece `Bundles frontend raíz, Shop y Admin verificados`.


## Origen público de assets v1.0.15

- [ ] `APP_URL` contiene `http://localhost:8082`.
- [ ] `ASSET_URL` contiene `http://localhost:8082`.
- [ ] `config('app.asset_url')` resuelve el origen configurado.
- [ ] La portada referencia `/themes/shop/default/build/` con puerto `8082`.
- [ ] No existen solicitudes a `http://localhost/themes/...`.
- [ ] CSS Shop responde HTTP 200.
- [ ] JavaScript Shop responde HTTP 200.
- [ ] No aparece `app.component is not a function`.
- [ ] No aparece `app.mount is not a function`.
- [ ] El healthcheck conserva el encabezado Host público.


## Propagación de ASSET_URL v1.0.16

- [ ] `project-generator.env` contiene `ASSET_URL`.
- [ ] `service-store.env` contiene `ASSET_URL`.
- [ ] El contenedor recibe `ASSET_URL`.
- [ ] El entrypoint supera `validate_environment`.
- [ ] Laravel escribe `ASSET_URL` en `.env`.
- [ ] La Home carga assets desde `http://localhost:8082/themes/...`.


## Contrato de variables v1.0.17

- [ ] El archivo canónico coincide exactamente con el contrato.
- [ ] No existen claves duplicadas.
- [ ] Ninguna variable `required` está vacía.
- [ ] `DB_PREFIX` puede estar vacío.
- [ ] MySQL recibe exactamente su proyección.
- [ ] WordPress recibe exactamente su proyección.
- [ ] Service Store recibe exactamente su proyección.
- [ ] Los valores runtime coinciden con los canónicos.
- [ ] APP_URL y ASSET_URL coinciden.
- [ ] URLs y puertos son compatibles.
- [ ] `./jp validate environment` finaliza correctamente.

## Complete Implementation Protocol v1.0.19

- [x] GitHub consultado.
- [x] Commit y rama registrados.
- [x] ZIP más reciente verificado.
- [x] Hash de fuente validado.
- [x] Alcance aprobado identificado.
- [x] Estándar físico creado.
- [x] Decisiones materializadas.
- [x] Metadata y Review creados.
- [x] Backlog sincronizado.
- [x] Roadmap sincronizado.
- [x] Sprint sincronizado.
- [x] Post-MVP documentado.
- [x] Evidencia y métricas documentadas.
- [x] Gobierno de ideas documentado.
- [x] Gobierno de herramientas documentado.
- [x] Release notes creadas.
- [x] Inventario actualizado.
- [x] Manifests reconstruidos.
- [ ] `./jp verify release` ejecutado en Docker local.
- [ ] Sprint cerrado.
- [ ] EPIC-POST-MVP-001 activado.

## Repository sync automation v1.0.20

- [x] GitHub repository consulted.
- [x] Base branch identified.
- [x] Base commit and message identified.
- [x] Repository version identified.
- [x] ZIP source and SHA-256 verified.
- [x] Initial mismatch reported explicitly.
- [x] Automation protocol materialized.
- [x] Static tests executed.
- [ ] `./jp verify release` returns `PASSED`.
- [ ] Branch created.
- [ ] Atomic commits created and verified.
- [ ] Pull Request created and verified.
- [ ] Merge separately approved.


## WooCommerce demo v1.0.24

- [ ] WooCommerce 11.3.1 queda activo.
- [ ] Moneda COP y ubicación Colombia quedan configuradas.
- [ ] HPOS se habilita mediante `wp wc hpos enable --for-new-shop`.
- [ ] Existen las cuatro tablas HPOS: `wc_orders`, `wc_order_addresses`, `wc_order_operational_data` y `wc_orders_meta`.
- [ ] Existen y están asignadas las páginas Tienda, Carrito, Finalizar compra y Mi cuenta.
- [ ] Existen cuatro categorías de demostración.
- [ ] Hay al menos 1.000 productos demo publicados.
- [ ] Hay al menos 300 clientes demo ficticios.
- [ ] Hay al menos 1.000 pedidos demo ficticios.
- [ ] Están habilitados los métodos offline de prueba COD, BACS y cheque.
- [ ] Existe el cupón `JPEFDEMO10`.
- [ ] `./jp verify woocommerce` termina con `WOOCOMMERCE_VERIFIED`.
- [ ] Una segunda ejecución no duplica productos, clientes ni pedidos demo.
