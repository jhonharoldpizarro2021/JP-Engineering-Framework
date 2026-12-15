# Test Result 008 — WP-CLI Executable

## Fecha

2026-07-27

## Versión probada

`v1.0.7`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La prueba confirmó nuevamente:

- inicialización correcta de MySQL;
- ejecución de `01-project-databases.sql`;
- verificación de ambas bases y usuarios;
- gate `DATABASE_READY`;
- inicio posterior de phpMyAdmin y Mailpit;
- inicio posterior de WordPress;
- copia de WordPress;
- generación de `wp-config.php`;
- verificación de archivos y configuración.

## Error observado

`/usr/local/bin/docker-entrypoint.sh: exec: line 11: config: not found`

## Causa raíz

El generador invocaba:

`docker compose run --rm wp-cli config get ...`

`docker compose run` reemplaza el comando predeterminado de la imagen. El
entrypoint del contenedor recibió `config` como si fuera el ejecutable y
trató de ejecutar directamente ese nombre.

El subcomando correcto pertenece al ejecutable WP-CLI:

`wp config get ...`

El mismo defecto afectaba potencialmente a:

- `core is-installed`;
- `core install`;
- `language core`;
- `option get`.

## Corrección v1.0.8

Se añadió el wrapper único:

`wp_cli`

Todas las operaciones se ejecutan ahora como:

`docker compose run --rm wp-cli wp <subcomando>`

Esto conserva el entrypoint oficial de la imagen y proporciona
explícitamente el ejecutable `wp`.

## Gate siguiente

Ejecutar desde una copia limpia:

`./jp cleanup previous-candidates`

`./jp generate all`
