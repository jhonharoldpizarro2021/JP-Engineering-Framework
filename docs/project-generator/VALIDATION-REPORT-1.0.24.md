# Informe de validación — Project Generator v1.0.24

Fecha: 2026-12-03

## Fuente

- Archivo: `JP-Engineering-Framework-Project-Generator-v1.0.23-Review-Candidate.zip`
- SHA-256: `ccd3a4310e8193d2ef00468c6b475afa26e1fa96dbaac23fddf68fa14cc5fb28`
- Integridad ZIP: PASS
- Entradas: 346

## Cambios aplicados

- Motor actualizado a v1.0.24.
- WooCommerce demo ampliado a 1.000 productos, 300 clientes y 1.000 pedidos.
- Seeder reanudable mediante marcadores de datos demo.
- Páginas Tienda, Carrito, Finalizar compra y Mi cuenta aseguradas.
- Métodos de pago offline de prueba: contra entrega, transferencia y cheque.
- HPOS habilitado con `wp wc hpos enable --for-new-shop`.
- Verificación de las cuatro tablas HPOS.
- Comando `./jp verify woocommerce`.
- Conversión de rutas host portable entre Git Bash/Windows y POSIX nativo.

## Pruebas ejecutadas

| Prueba | Resultado |
|---|---|
| Integridad ZIP fuente | PASS |
| Extracción | PASS |
| `bash -n tools/project-generator/bin/jp` | PASS |
| `php -l tools/project-generator/woocommerce-demo-seed.php` | PASS |
| YAML Compose WordPress | PASS |
| YAML Compose Service Store | PASS |
| YAML Compose compartido | PASS |
| `./jp help` ejecutado con Bash | PASS |
| Confirmación de comando `docker` | PASS — inspección estática |
| Docker CLI/runtime | BLOCKED — no instalado en el entorno de construcción |
| Instalación real WooCommerce | PENDING — requiere Docker Desktop |
| Creación real de registros | PENDING — requiere Docker Desktop |
| HPOS runtime y checkout HTTP | PENDING — requiere Docker Desktop/WordPress |

## Límite de aceptación

La validación estática pasó. No se declara que Docker, WordPress, WooCommerce, HPOS ni el checkout hayan sido ejecutados en runtime en este entorno. La aceptación funcional requiere ejecutar:

```bash
./jp generate woocommerce
./jp verify woocommerce
```

en el equipo Windows con Docker Desktop activo.
