# Test Result 006 — WordPress Git Bash Path Conversion

## Fecha

2026-07-27

## Versión probada

`v1.0.5`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La prueba superó completamente la capa de base de datos:

- MySQL inició primero;
- ambas bases y usuarios fueron verificados;
- se confirmó `DATABASE_READY`;
- phpMyAdmin y Mailpit iniciaron después;
- WordPress inició después del gate;
- la imagen oficial copió correctamente los archivos de WordPress;
- el entrypoint informó que generaba `wp-config.php`;
- Apache quedó ejecutándose normalmente.

## Error observado

El generador terminó con:

`WordPress no preparó wp-config.php`

Sin embargo, el propio log de WordPress confirmó la copia de
`wp-config-docker.php` para generar `wp-config.php`.

## Causa raíz

El generador fue ejecutado desde Git Bash sobre Windows.

La comprobación utilizaba:

`docker exec <contenedor> test -f /var/www/html/wp-config.php`

MSYS2 puede convertir argumentos que parecen rutas POSIX antes de pasarlos a
un ejecutable Windows como `docker.exe`. Por ello, la ruta interna
`/var/www/html/wp-config.php` podía convertirse en una ruta del host y la
comprobación devolvía falso aunque el archivo existiera dentro del
contenedor.

## Corrección v1.0.6

- Se añadió `docker_exec_linux`.
- Las operaciones dentro de contenedores desactivan la conversión MSYS con
  `MSYS_NO_PATHCONV=1`.
- La comprobación de rutas se ejecuta dentro de `sh -ec`.
- Se validan dos archivos:
  - `wp-includes/version.php`;
  - `wp-config.php`.
- Se comprueba también el estado del contenedor.
- Si el contenedor se detiene, se muestran logs inmediatamente.
- Se añadió el mensaje:
  `Archivos y configuración de WordPress verificados`.

## Gate siguiente

Ejecutar v1.0.6 desde una carpeta limpia:

`./jp cleanup previous-candidates`

`./jp generate all`
