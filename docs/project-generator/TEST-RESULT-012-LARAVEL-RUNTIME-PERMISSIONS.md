# Test Result 012 — Laravel Runtime Permissions

## Fecha

2026-07-27

## Versión probada

`v1.0.11`

## Estado

`CHANGES_REQUIRED`

## Avance confirmado

La aplicación respondió en `http://localhost:8082`, resolvió la ruta de
Bagisto y realizó consultas válidas contra MySQL. Esto confirma:

- Apache y PHP activos;
- Laravel 11 cargado;
- Bagisto ejecutándose;
- canal, locales y monedas consultados;
- conexión funcional con la base compartida.

## Error observado

Laravel no podía escribir en:

- `storage/logs/laravel.log`;
- `storage/framework/cache/repository-cache-keys.json`;
- otros artefactos de `storage` y `bootstrap/cache`.

## Causa raíz

`storage` y `bootstrap/cache` son volúmenes Docker nombrados.

El entrypoint hacía un `chown` inicial, pero después ejecutaba como root:

- Composer;
- npm;
- comandos Artisan;
- instalación de Bagisto;
- limpieza y generación de caches.

Esos procesos podían crear archivos nuevos propiedad de root después del
primer ajuste. Apache ejecuta sus workers como `www-data`, por lo que las
solicitudes web no podían modificar esos archivos.

## Corrección v1.0.12

- Se define `umask 0002` durante el bootstrap.
- Se crea explícitamente toda la estructura runtime requerida.
- Se normaliza recursivamente propietario y grupo a `www-data:www-data`.
- Los directorios usan modo `2775` para heredar el grupo.
- Los archivos runtime usan modo `0664`.
- La normalización se ejecuta antes de la instalación.
- La normalización se repite después de Composer, npm y Artisan.
- Antes de iniciar Apache se ejecuta una prueba real como `www-data`.
- La prueba escribe y elimina archivos en:
  - `storage/logs`;
  - `storage/framework/cache`;
  - `bootstrap/cache`.
- La imagen instala explícitamente `util-linux` para disponer de `runuser`.

## Resultado esperado

El log debe mostrar:

- `Verificando permisos de ejecución de Laravel`;
- `Permisos runtime de Laravel verificados`;
- `JP Service Store listo en http://localhost:8082`.

La portada y el panel administrativo deben cargar sin errores de permisos.
