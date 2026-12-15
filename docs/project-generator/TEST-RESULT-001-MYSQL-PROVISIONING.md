# Test Result 001 — MySQL Provisioning

## Fecha

2026-07-27

## Estado

`CHANGES_REQUIRED` en el candidato inicial.

## Evidencia recibida

La prueba local confirmó correctamente:

- detección de Docker Desktop apagado;
- creación de `jpef_shared_network`;
- creación del volumen `jpef_mysql_data`;
- inicio de Mailpit;
- inicio de phpMyAdmin;
- inicio y estado healthy de `jpef_mysql`.

## Fallo observado

Al preparar `jpef_wordpress`, el cliente MySQL intentó utilizar el socket Unix:

`/var/run/mysqld/mysqld.sock`

Resultado:

`ERROR 2002 (HY000): Can't connect to local MySQL server through socket`

## Causa

El aprovisionamiento administrativo dependía implícitamente del socket interno
predeterminado de la imagen MySQL. Esa dependencia no era necesaria y produjo
un fallo pese a que Docker reportaba el contenedor como healthy.

## Corrección v1.0.1

- Se fuerza conexión TCP a `127.0.0.1:3306`.
- Se añade un segundo gate de disponibilidad administrativa.
- El DDL solo se ejecuta después de una respuesta positiva por TCP.
- Si la conexión no está disponible, se muestran logs y el proceso falla
  explícitamente.

## Gate siguiente

Repetir desde una copia limpia:

`./jp generate all`

La prueba debe superar la creación de `jpef_wordpress` y continuar con la
instalación de WordPress.
