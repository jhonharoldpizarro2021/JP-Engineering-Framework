# Test Result 014 — Root Manifest Policy

## Fecha

2026-07-27

## Versión probada

`v1.0.13`

## Estado

`CHANGES_REQUIRED`

## Resultado confirmado

El proyecto Vite raíz terminó correctamente:

- módulos procesados;
- manifest generado;
- JavaScript generado;
- build finalizado.

El proceso se detuvo porque el validador exigía simultáneamente JavaScript
y CSS.

## Causa

El bundle raíz de Laravel es válido con JavaScript aunque no genere un CSS
independiente.

Bagisto Shop y Admin sí requieren JavaScript y CSS para una representación
visual completa.

## Corrección v1.0.14

- política `javascript` para Laravel raíz;
- política `javascript-and-css` para Bagisto Shop;
- política `javascript-and-css` para Bagisto Admin;
- misma política durante build, reutilización idempotente y healthcheck;
- validación de existencia, tamaño y HTTP preservada.
