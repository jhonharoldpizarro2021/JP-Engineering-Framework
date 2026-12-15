# Production Readiness

## Estado actual

`MVP APPROVED — NOT PRODUCTION READY`

## Configuración piloto consolidada

- `APP_DEBUG=false`
- `BOOST_BROWSER_LOGS_WATCHER=false`
- Debugbar no se presenta en la interfaz.
- Assets compilados para raíz, Shop y Admin.
- Variables validadas antes de Docker.

## Gates pendientes para producción pública

- Resolver o aceptar formalmente los advisories de Composer.
- Administrar secretos fuera de archivos locales y del repositorio.
- Configurar dominio, HTTPS, proxy y cabeceras de seguridad.
- Definir backups y restauración probada de MySQL y medios.
- Incorporar contenido real, privacidad, términos y datos de contacto.
- Ejecutar pruebas de seguridad, carga, accesibilidad y rendimiento.
- Configurar observabilidad, logs, alertas y rotación.
- Definir estrategia de actualización de Bagisto y WordPress.

La aprobación del MVP autoriza avanzar al contenido real y al piloto
controlado, no exponer todavía el sistema como servicio productivo público.

## Governance gate v1.0.19

Antes de cualquier piloto público o release productivo se exige:

- Complete Implementation Protocol;
- evidencia física;
- sincronización documental;
- gobierno de herramientas;
- mínimo acceso;
- clasificación de pruebas;
- cierre verificable del Sprint.

Este gate no elimina los pendientes técnicos de producción ya registrados.
