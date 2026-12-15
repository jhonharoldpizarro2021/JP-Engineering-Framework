# Test Result 016 — ASSET_URL Runtime Propagation

## Fecha

2026-07-28

## Versión probada

`v1.0.15`

## Estado

`CHANGES_REQUIRED`

## Error observado

El contenedor JP Service Store terminó inmediatamente con:

`Falta la variable ASSET_URL.`

## Causa raíz

`ASSET_URL` sí estaba presente en:

`runtime/project-generator/project-generator.env`

pero no estaba incluida en la lista `service_store_keys` utilizada por el
generador para producir:

`runtime/project-generator/service-store.env`

Docker Compose carga el contenedor desde `service-store.env`. Por eso la
variable nunca llegó al entrypoint, aunque existiera en la configuración
canónica.

## Corrección v1.0.16

Se añadió `ASSET_URL` a `service_store_keys`.

La cadena de propagación queda:

1. `project-generator.env`;
2. `service-store.env`;
3. Docker Compose `env_file`;
4. entrypoint;
5. `.env` de Laravel;
6. `config('app.asset_url')`;
7. URLs públicas con puerto `8082`.

## Alcance

Corrección mínima. No cambia:

- Docker;
- MySQL;
- WordPress;
- builds Vite;
- manifests;
- permisos;
- storage;
- paquetes de Bagisto.
