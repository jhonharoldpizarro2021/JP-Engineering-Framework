# Security Advisory Gate — Bagisto v2.3.19

## Estado

`LOCAL_DEVELOPMENT_ALLOWED`

`PRODUCTION_BLOCKED`

## Evidencia

La materialización desde el lock file terminó, pero Composer reportó
advisories que afectan dependencias de Bagisto v2.3.19.

## Política

El Project Generator:

- no desactiva el bloqueo de paquetes inseguros;
- no ignora advisory IDs automáticamente;
- no fuerza actualizaciones incompatibles;
- no declara la instalación apta para producción.

## Requisito antes de producción

1. Ejecutar `composer audit`.
2. Conservar el reporte.
3. Clasificar severidad y explotabilidad.
4. Identificar versiones corregidas compatibles.
5. Aprobar actualizaciones o mitigaciones.
6. Repetir pruebas funcionales y de seguridad.
7. Levantar explícitamente el gate de producción.

El MVP actual solo valida la generación reproducible del entorno local.
