# Test Result 011 — Missing Bootstrap Script

## Fecha

2026-07-27

## Versión probada

`v1.0.10`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La prueba confirmó:

- Bagisto v2.3.19 fue materializado;
- las dependencias del lock file se instalaron;
- el overlay de JP Service Store se aplicó;
- el `.env` canónico se escribió;
- el flujo llegó al registro local del paquete;
- no se ejecutó `composer require`;
- no se ejecutó `composer update`;
- no ocurrió un restart loop.

## Error observado

`Could not open input file: /opt/jpef-bootstrap/register-local-package.php`

## Causa raíz

El archivo existía en el contexto de build:

`docker/bootstrap/register-local-package.php`

pero el Dockerfile solo copiaba:

- `docker/bootstrap/overlay/`;
- `docker/bootstrap/create-admin.php`.

El nuevo script no estaba incluido dentro de la imagen construida.

## Corrección v1.0.11

El Dockerfile ahora copia el directorio completo:

`COPY docker/bootstrap/ /opt/jpef-bootstrap/`

Esto garantiza que la imagen contenga:

- `register-local-package.php`;
- `create-admin.php`;
- `overlay/`;
- futuros artefactos de bootstrap añadidos bajo el mismo contrato.

## Gate siguiente

Desde una copia limpia:

`./jp cleanup previous-candidates`

`./jp generate all`
