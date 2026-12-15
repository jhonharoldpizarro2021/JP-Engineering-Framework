# JPEF Project Generator v1.1.17 — Release Candidate
Date: 2026-12-15. Framework VERSION remains 1.2.0. Documentation v2.0 is not a software version.
## Scope
- Source ZIP v1.1.17 RC recovered for generator code, launchers and runtime skeleton; one security correction below.
- Default/custom Apache and Nginx, WooCommerce HPOS, bulk synthetic fixture, Redis, HTTP checks and optional local sidecars phpMyAdmin, pgAdmin, Redis Insight.
- Historical v1.1.16 reports: three concurrent WooCommerce environments (8088/8089/8090), each 1000 products, 300 customers, 1000 orders. SQL import 3.38/2.56/2.45 seconds. These are historical results, not a fresh v1.1.17 runtime certification.
- On v1.1.17 the phpMyAdmin login screen was reported; authentication, Redis Insight and pgAdmin remain pending.
## Usage
Windows: INICIAR.bat or jp.ps1. Bash: ./jp. Use menu 3 for existing environment tools-up, tools-down and access. Administration services bound to loopback; use credentials generated locally. Never expose them publicly.
## Validation gates
ZIP CRC and source manifest verified; Bash syntax and mock integrity test performed. PHP lint, Windows PowerShell/CMD, Docker Compose runtime, sidecar no-recreation, checkout/persistence, and other generators remain pending. Do not promote to stable.
## Integration
Base main: 36a6e81f0d1b5e8454dd8d2bcdbc9b9929fa6b13. No existing historical path removed. Root governance files remain authoritative; stale ZIP root VERSION 1.0.0 is not imported. Historical metadata archived in source-v1.1.17. The source manifest describes the original ZIP, not the integrated repository.
The v2.0 documentation reflects the inspected ZIP, not the current Git root. See 10 Documentacion/Project Generator/Manual Integral v2.0.

## Publication exceptions
- Security correction: classic Bagisto bootstrap now requires ADMIN_PASSWORD of at least 12 characters; hardcoded fallback removed. PHP and Bagisto runtime regression pending.
- Four historical visual screenshots omitted from public integration; source ZIP retains them. Evidence manifest retained as historical source reference, not as proof of files in this checkout.
