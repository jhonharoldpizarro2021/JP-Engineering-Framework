# Test Result 002 — MySQL Root over TCP

## Fecha

2026-07-27

## Versión probada

`v1.0.1`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La segunda prueba local confirmó:

- creación de la red compartida;
- creación e inicio de `jpef_mysql`;
- inicio de `jpef_mailpit`;
- inicio de `jpef_phpmyadmin`;
- estado healthy de MySQL;
- avance hasta el aprovisionamiento de `jpef_wordpress`.

## Error observado

`ERROR 1045 (28000): Access denied for user 'root'@'127.0.0.1'`

## Causa raíz

La corrección v1.0.1 forzó TCP para evitar la carrera inicial del socket.
Sin embargo, la cuenta administrativa `root` de la imagen oficial está
configurada para administración local y no debe asumirse disponible como
`root@127.0.0.1`.

Además, `mysqladmin ping` no era una prueba suficiente de autenticación:
puede confirmar que el servidor está vivo incluso cuando las credenciales o
el host de la cuenta no permiten ejecutar consultas.

## Corrección v1.0.2

- Se vuelve a utilizar el socket Unix interno para administración local.
- Se elimina `mysqladmin ping` como gate autenticado.
- La disponibilidad se valida mediante una consulta real:
  `SELECT 1`.
- La creación de bases y usuarios utiliza la misma conexión autenticada.
- El proceso espera hasta que el socket exista y MySQL acepte la consulta.

## Gate siguiente

Ejecutar desde una copia limpia:

`./jp generate all`

La prueba debe crear correctamente `jpef_wordpress` y continuar con
WordPress.
