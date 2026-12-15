# Framework Decisions

## ADR propuesto — Alcance del flujo Custom en 2.0.0-rc.1

**Estado:** Propuesto para revisión del propietario.

Se concentra la creación Docker del candidato en Custom para que perfil, decisiones y diagnóstico sean explícitos y repetibles. Mantener rutas paralelas como alternativas certificadas ampliaría la matriz de errores y haría difícil determinar qué se probó. WordPress, WooCommerce demo y Bagisto integran el alcance de verificación; las opciones 10–14 no heredan esa cobertura. La decisión no elimina escenarios del roadmap ni certifica un flujo sin pruebas runtime.

## DEC-2026-001 — Complete Implementation Protocol

**Status:** Approved

Se adopta `standards/artificial-intelligence/ai-collaboration-protocol/`
como estándar operativo del comando:

`Ejecuta implementación completa.`

## DEC-2026-002 — Physical source hierarchy

**Status:** Approved

GitHub representa la última versión integrada. El ZIP exacto aprobado se usa
cuando contiene una versión más reciente todavía no integrada.

## DEC-2026-003 — Mandatory documentation synchronization

**Status:** Approved

Ningún release final se declara completo con decisiones únicamente
conversacionales.

## DEC-2026-004 — Post-MVP activation

**Status:** Approved

`EPIC-POST-MVP-001` se activa automáticamente después del cierre verificable
del Sprint MVP.

## DEC-2026-005 — Evidence and metrics

**Status:** Approved

Las afirmaciones requieren evidencia; los tiempos no disponibles no se
infieren.

## DEC-2026-006 — Tool governance

**Status:** Approved

Las herramientas se gobiernan por rol, mínimo acceso, privacidad y
autorización de escritura.

## DEC-2026-007 — Automatic repository synchronization

**Status:** Approved

`Ejecuta implementación completa.` puede crear rama, commits y Pull Request cuando todos los gates estén aprobados.

## DEC-2026-008 — No automatic merge

**Status:** Approved

El merge, release, eliminación de rama, force push y cambios de protección requieren autorización adicional.

## DEC-2026-009 — Mandatory remote verification

**Status:** Approved

Ningún commit o Pull Request se declara creado sin volver a consultar GitHub y verificar sus identificadores.
