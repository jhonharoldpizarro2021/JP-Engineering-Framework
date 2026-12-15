# Release Notes — Project Generator MVP v1.0.23

## Estado

`REVIEW CANDIDATE — RUNTIME TEST REQUIRED`

## Base

- Paquete físico recuperado desde la Biblioteca: Project Generator v1.0.20.
- SHA-256 de la fuente: `6f369ab2f5cd129e1983a5c19a4f665ab7f6988899710e209abd25b428f3df74`.
- Se conserva el repositorio completo, sus estándares, documentación y plantillas.

## Cambios

- `INICIAR.bat` ofrece un menú para WordPress, WooCommerce demo, Bagisto y WordPress + Bagisto.
- `jp.ps1` localiza Git Bash de Git for Windows y rechaza el launcher WSL de `System32`.
- El motor selecciona el contexto `desktop-linux` si está disponible.
- Los argumentos destinados a rutas internas Linux no se convierten mediante MSYS; las rutas host de Compose y del seeder se convierten explícitamente a Windows.
- WooCommerce se instala en la instancia WordPress existente con versión fijada 11.3.1.
- Se configura COP/Colombia, HPOS y datos demo idempotentes: 8 productos, 4 categorías, 3 clientes, 3 pedidos, cupón `JPEFDEMO10`, pago contra entrega y zona de envío Colombia.
- Se mantienen los comandos existentes `wordpress`, `service-store` y `all`; se agrega `woocommerce` y el alias `bagisto`.

## Validaciones ejecutadas

- Integridad de la fuente v1.0.20 y SHA-256 verificados antes de modificarla.
- Sintaxis Bash (`bash -n`): PASS.
- Sintaxis PHP del seeder (`php -l`): PASS.
- Ayuda del generador (`./jp help`): PASS.
- Integridad ZIP y extracción limpia: se verifican en el paquete final.

## Validaciones pendientes

No se ejecutó Docker Desktop dentro del entorno de construcción. Por tanto, no se afirma que WordPress, WooCommerce, HPOS, Bagisto ni los datos demo hayan sido instalados en runtime.

En Windows, después de extraer el paquete en una ruta corta, ejecutar `INICIAR.bat` y validar WooCommerce. La aprobación de release requiere `./jp verify release` y comprobación manual del flujo WooCommerce.
