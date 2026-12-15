# Instrucciones de revisión local

## 1. Descomprimir

Descomprima el ZIP de entrega.

## 2. Abrir la raíz

Entre en:

`JP-Engineering-Framework`

## 3. Ejecutar

PowerShell:

`.\jp.ps1 generate all`

Git Bash:

`./jp generate all`

## 4. Esperar

El primer arranque descarga e instala WordPress y Bagisto. La duración
depende de la conexión y de Docker Desktop.

## 5. Revisar

- WordPress: `http://localhost:8080`
- phpMyAdmin: `http://localhost:8081`
- JP Service Store: `http://localhost:8082`
- Bagisto Admin: `http://localhost:8082/admin`
- Mailpit: `http://localhost:8025`

## 6. Credenciales

Se guardan localmente en:

- `03 Proyectos/generated/jhonpizarro/.env`
- `03 Proyectos/generated/jp-service-store/.env`

No deben compartirse ni versionarse.

## 7. Estado

`.\jp.ps1 status`

o:

`./jp status`

## 8. Detener

`.\jp.ps1 down`

o:

`./jp down`

Este comando conserva los volúmenes y los datos.


## Limpieza previa de candidatos v1.0.0-v1.0.2

Antes de la primera prueba de v1.0.3 ejecute desde la nueva copia:

`./jp cleanup legacy`

Este comando elimina únicamente los nombres y proyectos Compose conocidos de
las versiones experimentales anteriores.

Después ejecute:

`./jp generate all`

No copie la carpeta `runtime` desde un candidato anterior.


## Prueba de v1.0.4

Desde la copia nueva:

1. Elimine recursos de candidatos anteriores:

   `./jp cleanup previous-candidates`

2. Ejecute:

   `./jp generate all`

La salida deberá mostrar, en este orden:

- `Iniciando exclusivamente MySQL`;
- verificación del contrato WordPress;
- verificación del contrato JP Service Store;
- `Estado DATABASE_READY confirmado`;
- inicio de servicios auxiliares;
- inicio de WordPress;
- inicio de JP Service Store.

No continúe si una aplicación aparece antes de `DATABASE_READY`.
