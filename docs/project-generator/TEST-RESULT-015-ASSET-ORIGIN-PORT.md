# Test Result 015 — Asset Origin and Public Port

## Fecha

2026-07-28

## Versión probada

`v1.0.14`

## Estado

`CHANGES_REQUIRED`

## Error observado

La portada fue abierta en:

`http://localhost:8082`

pero el HTML solicitó los bundles desde:

`http://localhost/themes/shop/default/build/...`

El puerto `8082` estaba ausente, por lo que el navegador intentó conectar
al puerto HTTP predeterminado y devolvió `ERR_CONNECTION_REFUSED`.

Los errores posteriores:

- `app.component is not a function`;
- `app.mount is not a function`;

fueron efectos en cascada: Vue y los bundles de Shop no llegaron a cargar.

## Causa raíz

Laravel genera URLs de assets mediante su `UrlGenerator`. El proyecto de
Bagisto v2.3.19 no declara `app.asset_url` en `config/app.php`.

Además, el healthcheck solicitaba primero `/` internamente con host
`localhost`, sin el puerto público. Como la portada usa response cache, esa
respuesta podía quedar almacenada con URLs absolutas construidas desde el
origen interno incorrecto.

## Corrección v1.0.15

- Se añade `ASSET_URL=http://localhost:8082` a la configuración canónica.
- Se registra `app.asset_url` en el `config/app.php` de la aplicación
  generada, sin modificar `vendor` ni los paquetes de Bagisto.
- La configuración es idempotente y se escribe atómicamente.
- El healthcheck usa `127.0.0.1:80` internamente, pero envía el encabezado
  `Host` derivado de `APP_URL`, incluido el puerto público.
- El healthcheck exige que la portada contenga el origen público correcto
  en los assets Shop.
- El healthcheck rechaza URLs absolutas que hayan perdido el puerto.
- Se limpia el cache después de los builds frontend.

## Resultado esperado

Los assets deben cargarse desde:

`http://localhost:8082/themes/shop/default/build/...`

y deben desaparecer los errores Vue derivados de bundles ausentes.
