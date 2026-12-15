# Release Notes — Project Generator MVP v1.0.24

## Estado

`REVIEW CANDIDATE — DOCKER RUNTIME TEST REQUIRED`

## Base

- Base física: `JP-Engineering-Framework-Project-Generator-v1.0.23-Review-Candidate.zip`.
- SHA-256 de entrada: `ccd3a4310e8193d2ef00468c6b475afa26e1fa96dbaac23fddf68fa14cc5fb28`.
- Se preservó la estructura y los componentes existentes; no se sustituyó el motor ni se reconstruyó el Framework desde cero.

## Cambios implementados

- El generador conserva el comando Docker `docker` y el contexto `desktop-linux` cuando está disponible.
- La conversión de rutas host ya no depende de `cygpath` en Linux/macOS; en Git Bash usa rutas Windows y mantiene desactivada la conversión MSYS para rutas internas del contenedor.
- HPOS se habilita mediante `wp wc hpos enable --for-new-shop`, sin forzar directamente el flag de la característica.
- El seeder genera un catálogo de 1.000 productos, 4 categorías, 300 clientes y 1.000 pedidos ficticios.
- El seeder es reanudable: si se interrumpe, las ejecuciones posteriores completan los registros faltantes sin recrear los ya marcados.
- Se garantizan las páginas Tienda, Carrito, Finalizar compra y Mi cuenta.
- Se habilitan tres métodos offline de prueba: pago contra entrega, transferencia bancaria y cheque. No se configuran pasarelas de cobro real.
- Se incorpora `./jp verify woocommerce`, que valida plugin, moneda COP, HPOS, las cuatro tablas HPOS, páginas, métodos de pago y cantidades mínimas de datos demo.
- Se actualiza la versión del generador a `1.0.24`.

## Validaciones ejecutadas en este entorno

- Integridad del ZIP fuente y SHA-256: PASS.
- Extracción completa: PASS.
- Sintaxis Bash del motor: PASS.
- Sintaxis PHP del seeder: PASS.
- Parseo YAML de las tres plantillas Compose: PASS.
- Comprobación estática de rutas, comandos y puntos de integración: PASS.

## Validaciones pendientes

Este entorno de construcción no tiene Docker CLI ni Docker Desktop. No se declara como probado:
- instalación real de WordPress y WooCommerce;
- activación HPOS y creación física de tablas;
- creación de 1.000 productos, 300 clientes y 1.000 pedidos;
- navegación real de carrito y checkout;
- lanzamiento mediante `INICIAR.bat` en Windows.

La aprobación final requiere ejecutar el generador con Docker Desktop y correr `./jp verify woocommerce`.
