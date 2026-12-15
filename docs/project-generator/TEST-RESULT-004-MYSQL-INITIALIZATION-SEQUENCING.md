# Test Result 004 — MySQL Initialization Sequencing

## Fecha

2026-07-27

## Versión probada

`v1.0.3`

## Resultado

`CHANGES_REQUIRED`

## Hechos confirmados por los logs

MySQL utilizó un volumen nuevo y completó correctamente su secuencia oficial:

1. inicialización de archivos;
2. servidor temporal;
3. configuración interna;
4. apagado del servidor temporal;
5. arranque definitivo en el puerto 3306.

WordPress y JP Service Store todavía no habían iniciado cuando ocurrió el
error.

Por tanto, ninguna aplicación sobrescribió el servidor MySQL.

## Fallo

El generador no logró ejecutar su consulta administrativa posterior al
arranque.

## Debilidad arquitectónica

El generador dependía de una segunda fase de administración con root mediante
`docker exec`, aun cuando las credenciales se administraban por separado.

## Decisión v1.0.4

Se elimina todo aprovisionamiento administrativo post-start.

Antes de iniciar Docker se generan:

- identidad de instancia;
- contraseña root;
- credenciales WordPress;
- credenciales JP Service Store;
- bases;
- usuarios;
- APP_KEY.

La imagen oficial de MySQL recibe un script en
`/docker-entrypoint-initdb.d/` y crea bases, usuarios y privilegios durante su
primer arranque.

Después, el Framework valida cada contrato utilizando el usuario real del
proyecto.

WordPress y JP Service Store solo se inician después del estado
`DATABASE_READY`.

## Estado

`REVIEW — RETEST REQUIRED`
