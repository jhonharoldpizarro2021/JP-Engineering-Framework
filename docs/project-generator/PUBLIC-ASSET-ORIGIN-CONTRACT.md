# Public Asset Origin Contract

## Variables

- `APP_URL`: origen público de la aplicación.
- `ASSET_URL`: origen público de los assets.

Para la prueba piloto local ambas variables son:

`http://localhost:8082`

## Reglas

- El puerto forma parte del origen y no puede descartarse.
- Los assets del storefront deben usar `ASSET_URL`.
- El healthcheck interno no puede contaminar el response cache con un host
  distinto del origen público.
- La aplicación puede escuchar internamente en el puerto 80 mientras el
  encabezado `Host` representa correctamente el puerto publicado.
- No se modifica `vendor` ni el código interno de los paquetes Webkul.
