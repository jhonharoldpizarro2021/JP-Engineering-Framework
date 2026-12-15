# Environment Contract

## Objetivo

Evitar fallos tardíos por variables:

- ausentes;
- vacías;
- duplicadas;
- no propagadas;
- declaradas en un archivo pero omitidas en otro;
- semánticamente incompatibles.

## Fuente de verdad

`tools/project-generator/config/environment-contract.tsv`

El contrato define:

- alcance;
- modo;
- nombre de variable.

Modos:

- `required`: la clave debe existir exactamente una vez y tener valor;
- `allow-empty`: la clave debe existir exactamente una vez, pero puede
  estar vacía. Actualmente se utiliza para `DB_PREFIX`.

## Alcances

- `canonical`: configuración completa del generador;
- `mysql`: variables entregadas al MySQL compartido;
- `wordpress`: variables entregadas a WordPress;
- `service-store`: variables entregadas a Laravel y Bagisto.

## Controles obligatorios

1. Todas las variables del archivo canónico deben estar declaradas.
2. No se aceptan variables desconocidas.
3. No se aceptan claves duplicadas.
4. Las variables requeridas no pueden estar vacías.
5. Las proyecciones runtime deben contener exactamente las claves de su
   alcance.
6. Cada valor proyectado debe coincidir con el valor canónico.
7. Se validan puertos, URLs, correos, booleanos, APP_KEY y DB_PREFIX.
8. `APP_URL` y `ASSET_URL` deben coincidir en el piloto.
9. Las URLs deben corresponder a los puertos publicados.

## Preflight

El generador valida el contrato antes de iniciar Docker y vuelve a
validarlo después de producir los archivos runtime.

Comando manual:

`./jp validate environment`

El error debe aparecer en el generador, antes de construir contenedores.
