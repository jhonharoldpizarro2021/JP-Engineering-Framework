# Pilot Storefront Asset Gate

## Objetivo

Confirmar que el storefront predeterminado de Bagisto se renderiza con sus
estilos, JavaScript y media piloto antes de sustituirlo por el contenido
definitivo de JP Service Store.

## Bundles obligatorios

1. Laravel raíz:
   `public/build/manifest.json`
2. Bagisto Shop:
   `public/themes/shop/default/build/manifest.json`
3. Bagisto Admin:
   `public/themes/admin/default/build/manifest.json`

## Criterios de aprobación

- Los tres manifests son JSON válido.
- Cada manifest declara CSS y JavaScript.
- Todos los assets declarados existen y tienen contenido.
- Los assets responden HTTP 200.
- `/` responde HTTP 200.
- `/admin/login` responde HTTP 200.
- `public/storage` es un enlace válido.
- Existe media piloto en `storage/app/public`.
- La Home no presenta superposición causada por CSS ausente.
- Shop y Admin permanecen funcionales simultáneamente.

## Fuera de alcance

- diseño definitivo de JP Service Store;
- contenido comercial real;
- preparación final de producción.
