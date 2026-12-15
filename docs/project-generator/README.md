# Project Generator MVP

Capacidad ejecutable del JP Engineering Framework para generar desde un único
punto de entrada:

- WordPress;
- WooCommerce sobre la misma instancia WordPress, con 1.000 productos, 300 clientes y 1.000 pedidos ficticios;
- JP Service Store con Bagisto v2.3.19;
- MySQL compartido con bases y usuarios separados;
- phpMyAdmin y Mailpit.

## Generación

`./jp cleanup previous-candidates`

`./jp validate environment`

`./jp generate woocommerce`\n\n`./jp generate all`

## Verificación

`./jp verify pilot`

`./jp verify idempotency`\n\n`./jp verify woocommerce`

`./jp verify release`

`./jp status`

## Resultado

Los proyectos se materializan en `03 Proyectos/generated/` y los secretos
locales permanecen en `runtime/project-generator/`, ambos excluidos de la
entrega oficial.

## Estado

`MVP APPROVED — CONSOLIDATED RELEASE CANDIDATE`

Consulte `SPRINT-CLOSURE-CANDIDATE.md` para el último gate operativo.

## Diagnóstico y menú interactivo (v1.0.25)

- `./jp doctor` — revisa Docker CLI, contexto Docker Desktop, Engine y Compose.
- `./jp menu` — menú interactivo de generación y operaciones seguras.
- Desde Windows, `INICIAR.bat` incluye la opción 7 para diagnóstico.
