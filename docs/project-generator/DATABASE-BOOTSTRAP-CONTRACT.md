# Database Bootstrap Contract

## Fuente canónica

`runtime/project-generator/project-generator.env`

Este archivo se genera antes de iniciar Docker y es la única fuente editable
de verdad para credenciales y nombres de infraestructura.

Los archivos:

- `shared/mysql.env`;
- `wordpress.env`;
- `service-store.env`;
- `shared/initdb/01-project-databases.sql`;

son artefactos derivados y se regeneran desde la fuente canónica.

## Orden obligatorio

1. Generar la configuración canónica.
2. Generar el SQL de inicialización.
3. Generar Compose y archivos derivados.
4. Iniciar exclusivamente MySQL.
5. Esperar healthcheck.
6. Verificar la base y usuario de WordPress.
7. Verificar la base y usuario de JP Service Store.
8. Declarar `DATABASE_READY`.
9. Iniciar phpMyAdmin y Mailpit.
10. Iniciar WordPress.
11. Iniciar JP Service Store.

## Prohibiciones

- No crear bases mediante root después del arranque.
- No ejecutar DDL administrativo mediante `docker exec`.
- No declarar MySQL dentro de los Compose de los proyectos.
- No iniciar aplicaciones antes de `DATABASE_READY`.
- No regenerar credenciales sobre un volumen existente.
- No ejecutar scripts initdb en reinicios.

## Reinicios

Los scripts de `/docker-entrypoint-initdb.d/` solo se ejecutan cuando el
volumen MySQL está vacío.

En un reinicio el Framework verifica las credenciales existentes y continúa
sin modificar datos.
