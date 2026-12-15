# Test Result 010 — Composer Security Solver

## Fecha

2026-07-27

## Versión probada

`v1.0.9`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

La prueba completó:

- MySQL compartido;
- initdb;
- bases y usuarios;
- `DATABASE_READY`;
- WordPress instalado y accesible;
- materialización de Bagisto v2.3.19;
- instalación inicial del lock file de Bagisto.

## Error observado

El contenedor falló al ejecutar:

`composer require jpef/service-store:@dev --with-all-dependencies`

Composer intentó resolver nuevamente las dependencias y bloqueó las
versiones candidatas porque estaban afectadas por advisories de seguridad.

Después del fallo, Composer revirtió `composer.json` y `composer.lock`.

Como el contenedor tenía `restart: unless-stopped`, el entrypoint volvió a
comenzar y repitió la operación.

## Decisión de seguridad

No se desactiva la protección de Composer.

No se agregan IDs a listas de exclusión.

No se cambia `audit.block-insecure` a `false`.

El paquete `JPEF/ServiceStore` no agrega dependencias externas. Es código
local dentro de `packages/JPEF/ServiceStore`, por lo cual no necesita
ejecutar el solver.

## Corrección v1.0.10

- Se elimina `composer require`.
- Se registra el namespace local en el `autoload.psr-4` raíz.
- Se registra manualmente el Service Provider en
  `bootstrap/providers.php`.
- Se ejecuta solamente `composer dump-autoload`.
- Se valida el registro con `php artisan service-store:check`.
- `composer create-project` utiliza `--no-scripts` para evitar
  `key:generate` antes de crear el `.env` canónico.
- El contenedor de JP Service Store utiliza `restart: "no"` durante el
  bootstrap para evitar ciclos infinitos ante un error.
- No se modifica la capa MySQL.

## Riesgo independiente

El log reportó advisories en el lock file de Bagisto v2.3.19.

Esto no impidió la instalación local inicial, pero bloquea cualquier
aprobación de producción hasta ejecutar y revisar formalmente
`composer audit`, clasificar los hallazgos y definir actualización o
mitigaciones.

## Gate siguiente

Desde una copia limpia:

`./jp cleanup previous-candidates`

`./jp generate all`
