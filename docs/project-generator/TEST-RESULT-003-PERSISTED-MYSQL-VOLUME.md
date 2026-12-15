# Test Result 003 — Persisted MySQL Volume

## Fecha

2026-07-27

## Evidencia revisada

Logs completos de MySQL 8.4.10 correspondientes a la prueba de v1.0.1.

## Hallazgo

El log muestra el arranque directo del servidor y no contiene la secuencia de
inicialización de un directorio de datos nuevo.

Se observan:

- creación del enlace del socket;
- inicio de InnoDB;
- servidor listo para conexiones.

No se observan mensajes de:

- inicialización de base de datos;
- creación inicial de usuarios;
- aplicación de `MYSQL_ROOT_PASSWORD`.

Esto demuestra que `jpef_mysql_data` ya contenía una instalación previa.

## Consecuencia

La imagen oficial no cambia la contraseña root de una base de datos
preexistente cuando cambia `MYSQL_ROOT_PASSWORD`.

Por lo tanto, v1.0.2 habría seguido fallando si reutilizaba ese mismo volumen,
incluso utilizando correctamente el socket Unix.

## Causa sistémica

Las versiones anteriores utilizaban nombres globales fijos:

- `jpef_mysql`;
- `jpef_mysql_data`;
- `jpef_shared_network`.

Al descomprimir otro candidato, este podía encontrar y reutilizar recursos de
una prueba anterior mientras generaba una contraseña nueva en su propio
runtime.

## Corrección v1.0.3

Cada copia limpia del Framework crea y conserva un identificador de instancia.

Ese identificador forma parte de:

- proyecto Compose;
- contenedores;
- red;
- volumen MySQL;
- volúmenes WordPress;
- volúmenes JP Service Store.

De esta manera, las credenciales generadas pertenecen exclusivamente al
volumen creado por la misma instancia.

También se incorporó:

- detección de recursos legacy;
- comando explícito `./jp cleanup legacy`;
- validación de puertos;
- diagnóstico claro de conflictos;
- conexión administrativa autenticada mediante `SELECT 1`.

## Estado

`REVIEW — RETEST REQUIRED`
