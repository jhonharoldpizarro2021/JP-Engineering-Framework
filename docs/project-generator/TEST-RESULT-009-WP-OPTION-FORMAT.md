# Test Result 009 — WP Option Format

## Fecha

2026-07-27

## Versión probada

`v1.0.8`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La prueba avanzó correctamente por:

- inicialización de MySQL;
- ejecución de initdb;
- verificación de bases y usuarios;
- gate `DATABASE_READY`;
- inicio de WordPress;
- generación de `wp-config.php`;
- carga de configuración WP-CLI;
- instalación completa de WordPress;
- instalación y activación de `es_CO`.

El mensaje:

`Success: WordPress installed successfully.`

confirma que WordPress creó sus tablas y se conectó correctamente a la base
preparada.

## Error observado

`Invalid value specified for 'format'`

El generador ejecutaba:

`wp option get siteurl --format=plaintext`

`plaintext` no es un valor aceptado para la opción `--format` de este
comando. La salida predeterminada ya entrega el valor de la opción en texto.

## Advertencia secundaria

WP-CLI mostró:

`Failed to create directory '/.wp-cli/cache/'`

Esta advertencia no bloqueó la instalación ni la descarga del idioma, pero
reveló que el usuario no root del contenedor no tenía un HOME escribible.

## Corrección v1.0.9

- Se eliminó `--format=plaintext`.
- La verificación final utiliza:
  `wp option get siteurl`.
- El servicio WP-CLI define:
  - `HOME=/tmp`;
  - `WP_CLI_CACHE_DIR=/tmp/wp-cli-cache`.
- El cache queda en una ubicación temporal escribible.
- No se modifica la capa MySQL ni el gate `DATABASE_READY`.

## Gate siguiente

Ejecutar desde una copia limpia:

`./jp cleanup previous-candidates`

`./jp generate all`
