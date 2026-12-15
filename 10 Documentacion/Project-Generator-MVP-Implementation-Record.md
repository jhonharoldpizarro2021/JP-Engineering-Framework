# Project Generator MVP — Implementation Record

**Estado:** Review Candidate  
**Fecha:** 2026-07-26  
**Fuente HEAD:** `719a468`  

## Objetivo

Incorporar la primera capacidad ejecutable del Framework para generar los
proyectos oficiales WordPress y JP Service Store.

## Entregables

- Entry point `jp`.
- Entry point `jp.ps1`.
- Motor de generación.
- Plantilla WordPress.
- Plantilla JP Service Store.
- Infraestructura MySQL compartida.
- Documentación.
- Checklist.
- Evidencia.
- Manifiesto SHA-256.

## Cierre

El acta final de aprobación se generará después de validar el flujo completo
en Docker desde una instalación limpia.


## Corrección v1.0.1

La primera prueba local detectó un fallo de aprovisionamiento por dependencia del
socket Unix interno de MySQL.

Se corrigió el generador para utilizar TCP en `127.0.0.1:3306` y un gate adicional
de disponibilidad antes de crear bases y usuarios.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.2

La prueba de v1.0.1 confirmó que la conexión TCP no era válida para la cuenta
administrativa root de la imagen MySQL.

Se sustituyó el gate `mysqladmin ping` por una consulta autenticada `SELECT 1`
y se utiliza el socket Unix interno únicamente después de que MySQL haya
completado su inicialización.

Estado: pendiente de tercera prueba local.


## Corrección v1.0.3

La revisión completa de logs demostró que el volumen global de MySQL estaba
siendo reutilizado entre candidatos. La imagen ignoró la nueva contraseña porque
el directorio de datos ya estaba inicializado.

El generador ahora utiliza recursos Docker con identidad por instancia y no
comparte accidentalmente volúmenes ni credenciales entre copias del Framework.

También se agregó detección y limpieza explícita de recursos legacy.

Estado: pendiente de tercera prueba local.


## Implementación v1.0.4

Se rediseñó completamente la secuencia de base de datos:

- configuración y credenciales antes de Docker;
- aprovisionamiento mediante initdb oficial;
- MySQL primero;
- verificación con usuarios de proyecto;
- gate `DATABASE_READY`;
- aplicaciones después del gate;
- eliminación del uso administrativo de root post-start.

Estado: candidato de revisión local.


## Corrección v1.0.5

La prueba de v1.0.4 detectó que `DB_PREFIX=` era una clave presente con valor
vacío válido, pero el generador la trataba como ausente.

Se separó la validación de existencia de clave de la validación de contenido
obligatorio. Las credenciales siguen siendo estrictas y Laravel puede conservar
variables opcionales vacías.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.6

La prueba v1.0.5 confirmó que WordPress copió sus archivos, generó su
configuración y mantuvo Apache activo. El fallo estaba en la comprobación
`docker exec` ejecutada desde Git Bash, que podía convertir la ruta Linux
`/var/www/html` en una ruta Windows.

Se desactivó la conversión MSYS y la comprobación se trasladó a un shell dentro
del contenedor.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.7

La prueba v1.0.6 superó la preparación de WordPress, pero falló en
`wp db check`. Ese comando utiliza el cliente externo `mysqlcheck` y no era un
gate apropiado después de que la base ya había sido validada mediante
`DATABASE_READY`.

Se eliminó ese probe. La instalación ahora utiliza el flujo oficial
`wp core is-installed` / `wp core install` y confirma el acceso final mediante
`wp option get siteurl`.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.8

La prueba v1.0.7 confirmó que la imagen `wordpress:cli` recibió `config` como
ejecutable debido a que `docker compose run` reemplazó su comando
predeterminado.

Se centralizaron todas las llamadas en el wrapper `wp_cli`, que envía
explícitamente el binario `wp` antes de cada subcomando.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.9

La prueba v1.0.8 completó la instalación de WordPress y activó `es_CO`. El flujo
se detuvo únicamente porque `wp option get siteurl` recibió el formato inválido
`plaintext`.

Se eliminó ese parámetro y se configuró un directorio temporal escribible para
el cache de WP-CLI.

Estado: pendiente de continuar hasta JP Service Store.


## Corrección v1.0.10

La prueba v1.0.9 materializó Bagisto, pero el registro del paquete local mediante
`composer require --with-all-dependencies` activó el solver de Composer. El
solver bloqueó paquetes afectados por advisories y revirtió los archivos
Composer.

El paquete local ahora se registra mediante PSR-4 y
`bootstrap/providers.php`, seguido de `composer dump-autoload`. No se desactiva
ningún control de seguridad y no se ejecuta `composer update`.

Además, se evita el restart loop y se separa el gate local del gate de
producción.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.11

La prueba v1.0.10 llegó al registro local del paquete, pero el nuevo script PHP
no estaba presente en la imagen porque el Dockerfile copiaba únicamente el
overlay y `create-admin.php`.

El Dockerfile ahora copia el directorio `docker/bootstrap/` completo hacia
`/opt/jpef-bootstrap/`.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.12

La prueba v1.0.11 confirmó que Laravel y Bagisto estaban instalados y conectados
a MySQL, pero Apache no podía escribir en `storage` ni `bootstrap/cache`.

La normalización original ocurría antes de que Composer y Artisan crearan
archivos como root. Ahora se repite al final y se valida mediante una operación
real ejecutada como `www-data`.

Estado: pendiente de nueva prueba local.


## Corrección v1.0.13

La prueba v1.0.12 confirmó el runtime completo, pero el storefront Shop no tenía
sus bundles temáticos compilados. El generador solo construía el Vite raíz.

Ahora se construyen y validan los bundles raíz, Shop y Admin. El healthcheck
comprueba los assets por HTTP y exige almacenamiento/media piloto.

Estado: pendiente de prueba visual piloto.


## Corrección v1.0.14

La prueba v1.0.13 confirmó que el bundle raíz era válido pero no producía CSS.
Se introdujeron contratos separados para raíz, Shop y Admin.

Estado: pendiente de prueba visual completa.


## Corrección v1.0.15

Los bundles de Shop se generaron, pero el HTML omitía `:8082` en sus URLs
absolutas. Se añadió un contrato explícito de origen público y se corrigió el
healthcheck para no almacenar una respuesta construida con el host interno.

Estado: pendiente de nueva prueba visual.

## Governance consolidation v1.0.19

Fuente integrada verificada:

- repositorio: `jhonharoldpizarro2021/JP-Engineering-Framework`;
- rama: `main`;
- commit: `719a468b3aca1ae8ca0dde4994c411c25f8157df`.

Fuente física de trabajo:

- `JP-Engineering-Framework-Project-Generator-MVP-v1.0.18-Consolidated-Release-Candidate.zip`;
- SHA-256:
  `91f2a67dabaa072f8128ac113e675b24bd3802041dd3ec859347169d9c1f818c`.

Se materializó el Complete Implementation Protocol y se sincronizaron
backlog, roadmap, Post-MVP, decisiones, metadata, review, evidencias,
métricas, gobierno de ideas, cierre, release y herramientas.

La implementación documental está terminada. El cierre del Sprint continúa
condicionado a la prueba local `./jp verify release`.
