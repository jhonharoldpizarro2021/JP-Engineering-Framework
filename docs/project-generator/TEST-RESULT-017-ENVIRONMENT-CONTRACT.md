# Test Result 017 — Environment Contract

## Fecha

2026-07-28

## Versión de origen

`v1.0.16`

## Hallazgo

`v1.0.16` corrigió la propagación concreta de `ASSET_URL`, pero todavía
dependía de listas manuales separadas y de validaciones parciales.

Eso permitía que una variable nueva pudiera:

- existir en el archivo canónico;
- faltar en la lista de proyección;
- llegar vacía;
- duplicarse;
- fallar solamente dentro del contenedor.

## Corrección v1.0.17

- contrato declarativo único;
- validación completa de todas las variables;
- distinción entre requerida y permitida vacía;
- rechazo de duplicados;
- rechazo de variables desconocidas;
- generación de runtime desde el contrato;
- comparación canónico-runtime;
- validación semántica;
- comando `./jp validate environment`;
- preflight antes de Docker;
- postflight después de generar los archivos runtime.

## Estado

`REVIEW — ENVIRONMENT CONTRACT RETEST REQUIRED`
