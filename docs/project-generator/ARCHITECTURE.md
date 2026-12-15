# Arquitectura del Generador de Proyectos MVP

## Objetivo

Validar que JP Engineering Framework sea el punto de entrada para crear
proyectos oficiales del ecosistema.

## Alcance

El MVP no es un generador universal. Solo conoce dos blueprints:

- WordPress.
- JP Service Store.

## Componentes

### Entry point

- `jp`
- `jp.ps1`

### Motor del generador

`tools/project-generator/bin/jp`

### Plantillas

`tools/project-generator/templates/`

### Proyectos generados

`03 Proyectos/generated/`

### Runtime local

`runtime/project-generator/`

## Base de datos compartida

Existe una única instancia MySQL:

`jpef_mysql`

Bases independientes:

- `jpef_wordpress`
- `jpef_service_store`

Usuarios independientes:

- `jpef_wordpress`
- `jpef_service_store`

Las contraseñas se generan localmente y se almacenan únicamente en archivos
`.env` ignorados por Git.

## Red compartida

Todos los proyectos utilizan:

`jpef_shared_network`

## Puertos locales

- WordPress: 8080
- phpMyAdmin: 8081
- JP Service Store: 8082
- Mailpit: 8025
- SMTP Mailpit: 1025

## Aislamiento

Cada proyecto conserva:

- su propio Compose project;
- sus propios contenedores;
- sus propios volúmenes;
- su propia base de datos;
- su propio usuario;
- sus propias credenciales.

## Idempotencia

El generador reconoce proyectos creados previamente mediante
`.jpef-generated`.

Las instalaciones de WordPress y Bagisto no se repiten destructivamente
después de completarse.


## Identidad de instancia

Cada copia limpia genera un identificador local persistente en:

`runtime/project-generator/shared/.env`

Los recursos Docker incorporan ese identificador. Esto evita que dos copias del
Framework compartan accidentalmente una base de datos o credenciales.

Ejemplo conceptual:

- `jpef_<id>_mysql`
- `jpef_<id>_mysql_data`
- `jpef_<id>_shared_network`

Los dos proyectos generados por una misma copia continúan utilizando exactamente
una sola instancia MySQL.

## Compatibilidad con candidatos anteriores

Los recursos globales de v1.0.0-v1.0.2 no se reutilizan.

Para retirarlos conscientemente:

`./jp cleanup legacy`


## Secuencia de bootstrap v1.0.4

La infraestructura utiliza un gate estricto:

`CONFIG_READY → MYSQL_INITIALIZING → DATABASE_READY → APPLICATIONS_STARTING`

Las aplicaciones no participan en la creación administrativa del servidor.

El aprovisionamiento inicial pertenece exclusivamente al entrypoint oficial de
MySQL mediante `/docker-entrypoint-initdb.d/`.
