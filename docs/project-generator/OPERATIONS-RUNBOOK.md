# Project Generator Operations Runbook

## Preparación

1. Descomprimir el Framework en una carpeta limpia.
2. Abrir Git Bash en la raíz.
3. Ejecutar `./jp cleanup previous-candidates`.
4. Ejecutar `./jp validate environment`.

## Generación

`./jp generate all`

## URLs

- WordPress: `http://localhost:8080`
- phpMyAdmin: `http://localhost:8081`
- JP Service Store: `http://localhost:8082`
- Bagisto Admin: `http://localhost:8082/admin`
- Mailpit: `http://localhost:8025`

## Verificación

- `./jp verify pilot`
- `./jp verify idempotency`
- `./jp verify release`
- `./jp status`

## Detención no destructiva

`./jp down`

## Eliminación destructiva

`./jp reset --confirm-destroy-data`

El reset elimina la instancia, los proyectos generados y sus volúmenes.
