# Laravel Runtime Permissions Contract

## Directorios administrados

- `/var/www/html/storage`;
- `/var/www/html/bootstrap/cache`.

## Propiedad

`www-data:www-data`

## Modos

- directorios: `2775`;
- archivos: `0664`.

El bit setgid de los directorios conserva el grupo `www-data` para nuevos
archivos creados durante la ejecución.

## Momento de aplicación

1. después de crear los directorios;
2. después de instalar dependencias, assets y Bagisto;
3. inmediatamente antes de iniciar Apache;
4. en cada arranque del contenedor.

## Gate obligatorio

Antes de declarar la aplicación lista, el usuario `www-data` debe poder
escribir y eliminar archivos de prueba en:

- `storage/logs`;
- `storage/framework/cache`;
- `bootstrap/cache`.
