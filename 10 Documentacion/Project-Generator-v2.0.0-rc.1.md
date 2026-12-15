# Project Generator 2.0.0-rc.1

El [manual vigente](../docs/project-generator/README.md) y el [registro de verificación y alcance](../docs/project-generator/RELEASE-NOTES-2.0.0-rc.1.md) son la referencia de esta candidata.

- Compatibilidad: se retiraron los comandos del motor Default y sus rutas de reset/limpieza. Los proyectos ya creados no se convierten ni se borran; la candidata genera nuevos proyectos en Custom.
- Reutilización: `infrastructure/docker/reuse.sh` decide si una imagen o capa necesita actualización. Los gestores WP-CLI y Composer guardan únicamente sus descargas reutilizables en un volumen aparte de las aplicaciones.
- Evidencia: `bin/jp` registra sesión, tiempo y estado localmente; `tests/` recoge comprobaciones específicas y simuladas. No confundirlas con pruebas de Docker y Windows.
- Seguridad: ninguna instalación debe usar datos de producción. Las fotos son de ejemplo; su fuente y licencia están bajo `demo-assets/SOURCES.txt`.
