# Test Result 013 — Storefront Asset Bundles

## Fecha

2026-07-27

## Versión probada

`v1.0.12`

## Estado

`CHANGES_REQUIRED`

## Evidencia

El runtime completo quedó operativo:

- WordPress;
- MySQL;
- Laravel;
- Bagisto;
- Shop;
- Admin;
- autenticación administrativa;
- permisos;
- HTTP 200.

El panel administrativo se visualizó correctamente.

La portada Shop cargó contenido, pero mostró:

- estilos incompletos;
- textos superpuestos;
- layout roto;
- imágenes ausentes o rotas.

## Causa

El generador solo compilaba el proyecto Vite raíz y comprobaba:

`public/build/manifest.json`

Bagisto v2.3.19 utiliza bundles separados para:

- raíz Laravel;
- `packages/Webkul/Shop`;
- `packages/Webkul/Admin`.

Los manifests temáticos son:

- `public/themes/shop/default/build/manifest.json`;
- `public/themes/admin/default/build/manifest.json`.

## Corrección v1.0.13

- Build raíz Laravel.
- Build independiente de Bagisto Shop.
- Build independiente de Bagisto Admin.
- Volúmenes `node_modules` separados para raíz, Shop y Admin.
- Verificación JSON de los tres manifests.
- Verificación de existencia y tamaño de todos los archivos declarados.
- Verificación HTTP de los assets desde el healthcheck.
- Limpieza de caches Laravel después de los builds.
- Verificación de `public/storage`.
- Verificación de existencia de media piloto.
- Healthcheck de portada, login Admin y bundles temáticos.

## Alcance

Esta versión valida una prueba piloto visual del storefront predeterminado.

No incorpora todavía el contenido definitivo de JP Service Store.

No levanta el gate de producción relacionado con:

- advisories de Composer;
- configuración de producción;
- `APP_DEBUG`;
- contenido definitivo;
- pruebas de seguridad y rendimiento.
