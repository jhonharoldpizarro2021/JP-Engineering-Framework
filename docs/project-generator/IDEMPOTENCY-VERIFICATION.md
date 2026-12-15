# Idempotency Verification

## Comando

`./jp verify idempotency`

## Procedimiento automatizado

1. Verifica infraestructura, WordPress, Storefront y Admin.
2. Escribe un sentinel técnico en WordPress.
3. Escribe un sentinel técnico en una tabla aislada de JP Service Store.
4. Captura un fingerprint sin secretos de recursos y datos.
5. Ejecuta nuevamente `./jp generate all`.
6. Comprueba que ambos sentinels continúen presentes.
7. Compara el fingerprint antes y después.
8. Produce un reporte en `runtime/project-generator/reports/`.

Si Bagisto ejecutara nuevamente `db:wipe` o WordPress fuera reinstalado, la
prueba fallaría porque los sentinels desaparecerían.

## Verificación completa

`./jp verify release`

Este comando ejecuta los gates de ambiente, piloto e idempotencia.
