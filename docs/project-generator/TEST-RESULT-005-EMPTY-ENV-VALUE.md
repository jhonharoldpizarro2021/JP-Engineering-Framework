# Test Result 005 — Empty Environment Value

## Fecha

2026-07-27

## Versión probada

`v1.0.4`

## Estado

`CHANGES_REQUIRED`

## Error observado

`Falta DB_PREFIX en runtime/project-generator/project-generator.env`

## Causa

La clave `DB_PREFIX` sí existía, pero su valor aprobado era vacío:

`DB_PREFIX=`

El generador utilizaba la misma validación para:

- claves obligatorias que deben tener contenido;
- claves obligatorias cuya representación válida puede ser vacía.

Como consecuencia, interpretó un valor vacío válido como una clave ausente.

## Corrección v1.0.5

Se separaron dos contratos:

### `require_env_value`

Exige que la clave exista y tenga contenido. Se conserva para:

- credenciales;
- nombres de recursos;
- identificadores;
- puertos;
- APP_KEY;
- bases y usuarios.

### `require_env_key`

Exige que la clave exista, pero permite un valor vacío. Se utiliza al
materializar el entorno de JP Service Store.

Esto admite correctamente:

`DB_PREFIX=`

sin debilitar la validación de credenciales ni de infraestructura.

## Gate siguiente

Ejecutar desde una copia limpia de v1.0.5:

`./jp cleanup previous-candidates`

`./jp generate all`
