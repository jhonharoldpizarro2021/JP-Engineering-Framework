# Test Result 007 — WP-CLI Database Check

## Fecha

2026-07-27

## Versión probada

`v1.0.6`

## Estado

`CHANGES_REQUIRED`

## Hechos confirmados

La prueba confirmó:

- MySQL inicializado desde un volumen nuevo;
- ejecución correcta de `01-project-databases.sql`;
- bases y usuarios verificados antes de WordPress;
- `DATABASE_READY`;
- WordPress copiado correctamente;
- `wp-config.php` generado;
- Apache activo;
- archivos y configuración WordPress verificados.

## Error observado

`WP-CLI no pudo conectarse a la base preparada`

El mensaje fue generado por un ciclo que ejecutaba:

`wp db check`

## Problema del criterio de validación

`wp db check` no comprueba la conexión mediante el motor PHP utilizado por
WordPress. El comando delega en el programa externo `mysqlcheck`.

Por ello, su fallo no demuestra que:

- la base no exista;
- el usuario no tenga privilegios;
- WordPress PHP no pueda conectarse.

La capa de base de datos ya había sido validada con clientes MySQL 8.4 y con
ambos usuarios reales antes de `DATABASE_READY`.

## Corrección v1.0.7

- Se eliminó `wp db check` del flujo de instalación.
- WP-CLI valida que puede leer `DB_HOST` y `DB_NAME` desde `wp-config.php`.
- `wp core is-installed` determina idempotencia.
- `wp core install` ejecuta la instalación estándar.
- Se utiliza `--locale=es_CO` durante la instalación.
- Se verifica nuevamente `wp core is-installed`.
- Se valida el acceso real mediante `wp option get siteurl`.
- Se conserva la instalación del paquete de idioma si fuera necesario.
- El servicio WP-CLI declara explícitamente `/var/www/html` como directorio
  de trabajo.
- Los errores de instalación ya no se ocultan durante reintentos.

## Gate siguiente

Ejecutar desde una copia limpia de v1.0.7:

`./jp cleanup previous-candidates`

`./jp generate all`
